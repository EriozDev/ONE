CreateThread(function()
    while (true) do
        local players = O_["players"]:getPlayers()

        for i = 1, #players do
            local player = players[i]

            if (player) then
                local playerPed = player.ped
                local weaponHashInHand = GetSelectedPedWeapon(playerPed)

                if (weaponHashInHand ~= 0) then
                    local hasWeapon = player:hasWeapon(weaponHashInHand)

                    if (not hasWeapon) then
                        RemoveWeaponFromPed(playerPed, weaponHashInHand)
                        ONE_BanPlayer(player.source, "Give Weapon")
                    else
                        local weaponDamage = GetPlayerWeaponDamageModifier(player.source)
                        local meleeDamage = GetPlayerMeleeWeaponDamageModifier(player.source)

                        if (weaponDamage > 1.0 or meleeDamage > 1.0) then
                            ONE_BanPlayer(player.source, "Modify weapon damage")
                        end
                    end
                else
                    for _,v in pairs(player.weapons) do
                        GiveWeaponToPed(playerPed, v.hash, 255, false, false)
                    end
                end

                local weaponState = player:getState("weapon")

                if (weaponState) then
                    local hasWeapon = player:hasWeapon(weaponState)

                    if (not hasWeapon) then
                        RemoveWeaponFromPed(playerPed, weaponState)
                        ONE_BanPlayer(player.source, "Give Weapon (2)")
                    end
                end
            end
        end

        Wait(2000)
    end
end)

function GetEntityFromNetId(netId)
    if not netId or netId == 0 then return nil end

    local entity = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(entity) then
        return entity
    end

    return nil
end

O_["anti_give_weapon"].whitelist = {};
O_["anti_give_weapon"].healthDamageWhitelist = {};
AddEventHandler("weaponDamageEvent", function(sender, data)
    local weaponHash = data.weaponType or 0

    O_["anti_give_weapon"].whitelist[sender] = O_["anti_give_weapon"].whitelist[sender] or {}

    if (not O_["anti_give_weapon"].whitelist[sender][weaponHash]) then
        local player = O_["players"]:getPlayer(sender)

        if (not player) then return end

        if (not player:hasWeapon(weaponHash)) then
            ONE_BanPlayer(targetPlayer, "Give weapon")
            RemoveWeaponFromPed(player.ped, weaponHash)
            CancelEvent()
            return
        end
    end

    local targetEntity = GetEntityFromNetId(data.hitGlobalId)

    local targetPlayer = O_["players"]:getPlayerByPed(targetEntity)

    if (targetPlayer) then
        if (weaponHash == GetHashKey('WEAPON_UNARMED') or tonumber(weaponHash) == 2725352035) then
            local attackerCoords = GetEntityCoords(GetPlayerPed(sender))
            local victimCoords = GetEntityCoords(targetEntity)
            local distance = #(attackerCoords - victimCoords)

            if (distance > 5.0) then
                ONE_BanPlayer(sender, "manipulate weapons")
                CancelEvent()
                return
            end
        end

        if (not O_["anti_give_weapon"].healthDamageWhitelist[targetPlayer.source]) then
            local currentHealth = GetEntityHealth(targetPlayer.ped)
            SetTimeout(100, function()
                if (O_["anti_give_weapon"].healthDamageWhitelist[targetPlayer.source]) then return end
                if (weaponHash == 0 or weaponHash == 2725352035 or weaponHash == GetHashKey("WEAPON_UNARMED")) then return end

                local newHealth = GetEntityHealth(targetPlayer.ped)
                if (newHealth >= currentHealth) then
                    ONE_BanPlayer(targetPlayer, "Heal")
                    CancelEvent()
                    return
                end

                O_["anti_give_weapon"].healthDamageWhitelist[targetPlayer.source] = true;

                SetTimeout(30000, function()
                    O_["anti_give_weapon"].healthDamageWhitelist[targetPlayer.source] = nil;
                end)
            end)
        end
    end

    O_["anti_give_weapon"].whitelist[sender][weaponHash] = true
end)
