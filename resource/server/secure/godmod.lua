CreateThread(function()

    while (true) do
        local players = O_["players"]:getPlayers()

        for i = 1, #players do
            local player = players[i]

            if (player and player.ped) then
                local inGodMod = GetPlayerInvincible(player.source)
                local objectInGodMod = player:IsInGodMod()

                if (inGodMod == 1 and not objectInGodMod) then
                    ONE_BanPlayer(player.source, "Godmod (1)")
                end

                if (inGodMod == 1 and objectInGodMod == 0) then
                    ONE_BanPlayer(player.source, "Godmod (2)")

                end
            end
        end

        Wait(2000)
    end
end)
