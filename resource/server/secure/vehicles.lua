CreateThread(function()

    while (true) do

        local players = O_["players"]:getPlayers()

        for i = 1, #players do
            local player = players[i]

            if (player and player.ped ~= 0) then
                local vehicle = GetVehiclePedIsIn(player.ped)

                if (vehicle ~= 0) then
                    local seat = GetPedInVehicleSeat(vehicle, -1)

                    if (seat == player.ped) then
                        local entityState = Entity(vehicle).state

                        if (not entityState.vehicleEngineHealth) then
                            entityState:set("vehicleEngineHealth", GetVehicleEngineHealth(vehicle), true)
                        else
                            local engineHealth = GetVehicleEngineHealth(vehicle)

                            if (engineHealth - 5 > entityState.vehicleEngineHealth) then
                                ONE_BanPlayer(player.source, 'Repair Vehicle Engine')
                            end

                            entityState:set("vehicleEngineHealth", engineHealth, true)
                        end
                    end
                end
            end
        end

        Wait(2000)
    end
end)

RegisterNetEvent('ONE:v', function(reason)
    local source = source
    if not source then
        return
    end

    ONE_BanPlayer(source, reason)
end)
