CreateThread(function()

    while (true) do
        local players = O_["players"]:getPlayers()

        for i = 1, #players do
            local player = players[i]

            if (player and player.ped) then
                local currentArmour = GetPedArmour(player.ped)
                local armor = player:getArmour()

                if (currentArmour > armor) then
                    ONE_BanPlayer(player.source, 'Armor')
                end
            end
        end

        Wait(2000)
    end
end)

RegisterServerCallback('one:resurectPlayer', function(source, cb)
    O_["anti_give_weapon"].healthDamageWhitelist[source] = true
    SetTimeout(30000, function()
        O_["anti_give_weapon"].healthDamageWhitelist[source] = nil
    end)
    local player = O_["players"]:getPlayer(source)
    player:setArmour(0)
    cb(true)
end)
