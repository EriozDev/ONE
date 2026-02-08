O_["anti_give_weapon"] = {}

local isServer = O_["is_server"];

local function giveWeapon(ped, hash, ammoCount, isHidden, bForceInHand)
    if (not isServer) then
        TriggerServerEvent("one:giveweapon", hash, ammoCount, isHidden, bForceInHand);
        return (true);
    end

    if (type(hash) ~= "number") then
        hash = GetHashKey(hash);
    end

    local player = O_["players"]:getPlayerByPed(ped);

    if (player) then
        player:addWeapon(hash, ammoCount or 0, isHidden, bForceInHand);
        return (true);
    else
        GiveWeaponToPed(ped, hash, ammoCount or 0, isHidden, bForceInHand);
    end

    return (false);
end

local function removeWeapon(ped, hash)
    if (not isServer) then
        TriggerServerEvent("one:removeweapon", hash)
        return (true);
    end

    if (type(hash) ~= "number") then
        hash = GetHashKey(hash);
    end

    local player = O_["players"]:getPlayerByPed(ped);

    if (player) then
        player:removeWeapon(hash);
        return (true);
    else
        if (HasPedGotWeapon(ped, hash, false)) then
            RemoveWeaponFromPed(ped, hash);
            return (true);
        else
            return (false);
        end
    end
end

if (isServer) then
    RegisterNetEvent("one:giveweapon", function(weaponHash, ammoCount, isHidden, bForceInHand)
        local source = source;

        local ped = GetPlayerPed(source);

        local success = giveWeapon(ped, weaponHash, ammoCount, isHidden, bForceInHand);

        if (not success) then
        else
        end
    end);

    RegisterNetEvent("one:removeweapon", function(weaponHash)
        local source = source;

        local ped = GetPlayerPed(source);

        local success = removeWeapon(ped, weaponHash);

        if (not success) then
        else
        end
    end);
else
    AddEventHandler("gameEventTriggered", function(name, args)

        if (name == "CEventNetworkEntityDamage") then
            local attacker = args[1]
            local weapon = args[3]

            if (attacker ~= PlayerPedId()) then return end

            if (weapon == 0) then
                TriggerServerEvent('one:w')
            end
        end
    end)

    CreateThread(function()
        local lastWeapon = nil;
        while (true) do
            local weapon = GetSelectedPedWeapon(PlayerPedId())

            if (weapon ~= 0) then
                if (lastWeapon ~= weapon) then
                    lastWeapon = weapon;
                    LocalPlayer.state:set("weapon", weapon, true);
                else
                    if (lastWeapon ~= weapon) then
                        lastWeapon = nil
                        LocalPlayer.state:set("weapon", nil, true);
                    end
                end
            end

            Wait(2000)
        end
    end)
end

O_["anti_give_weapon"].GiveWeaponToPed = function(ped, weaponHash, ammoCount, isHidden, bForceInHand)
    if (not IsPedAPlayer(ped)) then
        GiveWeaponToPed(ped, weaponHash, ammoCount, isHidden, bForceInHand);
        return;
    end

    local success = giveWeapon(ped, weaponHash, ammoCount, isHidden, bForceInHand);

    if (isServer) then
        if (not success) then
        else
        end
    end
end

O_["anti_give_weapon"].RemoveWeaponFromPed = function(ped, weaponHash)
    if (not IsPedAPlayer(ped)) then
        RemoveWeaponFromPed(ped, weaponHash);
        return;
    end

    local success = removeWeapon(ped, weaponHash)

    if (isServer) then
        if (not success) then
        else
        end
    end
end

exports("anti_give_weapon", function()
    return O_["anti_give_weapon"];
end);
