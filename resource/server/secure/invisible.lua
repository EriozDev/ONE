O_["visibility"].attemps = {};

CreateThread(function()
    local _state = {
        [false] = 0,
        [true] = 1
    }
    while (true) do
        local players = O_["players"]:getPlayers()

        for i = 1, #players do
            local player = players[i]

            if (player) then
                local playerPed = player.ped

                if (playerPed ~= 0) then
                    local isVisible = IsEntityVisible(playerPed)
                    player.visible = player:isVisible()

                    if (player.visile ~= false) then
                        if (isVisible ~= (player.visible and _state[player.visible] or player.visible)) then
                            O_["visibility"].attemps[player.source] = (O_["visibility"].attemps[player.source] or 0) + 1

                            if (O_["visibility"].attemps[player.source] > 5) then
                                ONE_BanPlayer(player.source, 'Invisible')
                            end

                            SetTimeout(30000, function()
                                O_["visibility"].attemps[player.source] = (O_["visibility"].attemps[player.source] or 0) - 1
                            end)
                        end
                    end
                end
            end
        end

        Wait(2000)
    end
end)

RegisterNetEvent('one:alpha', function()
    local source = source
    if not source then
        return
    end

    ONE_BanPlayer(source, 'Alpha mod')
end)
