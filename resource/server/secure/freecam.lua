RegisterNetEvent('one:freecam', function()
    local source = source
    if not source then
        return
    end

    ONE_BanPlayer(source, "FreeCam")
end)

CreateThread(function()
    local _types = {
        ["plane"] = 50.0,
        ["heli"] = 50.0
    }
    while true do
        local players = O_["players"]:getPlayers()

        for i = 1, #players do
            local player = players[i]

            if (player and player.ped ~= 0) then
                local coords = GetEntityCoords(player.ped)
                local getPlayerFocusPos = GetPlayerFocusPos(player.source)

                if (not player:getState("freecam") and not player:getState("spectator")) then
                    local dist = #(coords - getPlayerFocusPos)
                    if (dist < 3000) then
                        local max = 10.0;
                        local vehicle = GetVehiclePedIsIn(player.ped, false)
                        if (vehicle ~= 0) then
                            max = _types[GetVehicleType(vehicle)] or 10.0
                        end
                        if (dist > max) then
                            ONE_BanPlayer(player.source, "FreeCam")
                        end
                    end
                end
            end

        end
        Wait(1000)
    end
end)
