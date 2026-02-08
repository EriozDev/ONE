local function detectStop(player)
    return function(resolve, reject)
        local callbackReceived = false

        CreateThread(function()
            Wait(15000)
            if not callbackReceived then
                callbackReceived = true
                reject("Stop ONE (1)")
            end
        end)

        TriggerClientCallback(player, "detect", function(result)
            if not callbackReceived then
                callbackReceived = true
                resolve(result)
            end
        end)
    end
end

CreateThread(function()
    while (true) do
        local players = O_["players"]:getPlayers()

        for i = 1, #players do
            local player = players[i]

            if (player and player.ped ~= 0 and player.ready == true) then
                local promise = detectStop(player.source)
                promise(
                    function(result)
                        if (not result) then
                            ONE_kickPlayer(player.source, 'Stop ONE (2)')
                        end
                    end,
                    function(error)
                        ONE_kickPlayer(player.source, error)
                    end
                )
            end
        end

        Wait(10 * 1000) -- Check every 10 seconds
    end
end)
