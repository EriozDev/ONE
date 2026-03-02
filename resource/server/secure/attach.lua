CreateThread(function()
    while true do
        local vehiclePool = GetAllVehicles()
        local players = O_["players"]:getPlayers()

        for i = 1, #vehiclePool do
            local vehicle = vehiclePool[i]
            if not DoesEntityExist(vehicle) then goto veh_continue end

            local attachedTo = GetEntityAttachedTo(vehicle)
            if attachedTo ~= 0 and DoesEntityExist(attachedTo) then

                local entityType = GetEntityType(attachedTo)
                local vehicleOwner = NetworkGetEntityOwner(vehicle)
                local targetOwner = NetworkGetEntityOwner(attachedTo)

                if entityType == 1 then

                    if vehicleOwner and targetOwner and vehicleOwner ~= targetOwner then
                        local suspect = O_["players"]:getPlayer(vehicleOwner)

                        if suspect and suspect.source and suspect.attach ~= true then
                            DeleteEntity(vehicle)
                            ONE_BanPlayer(suspect.source, "Illegal entity attach (vehicle -> ped)")
                        end
                    end
                end

                if entityType == 2 then -- Vehicle

                    if vehicleOwner and targetOwner and vehicleOwner ~= targetOwner then
                        local suspect = O_["players"]:getPlayer(vehicleOwner)

                        if suspect and suspect.source and suspect.attach ~= true then
                            DeleteEntity(vehicle)
                            ONE_BanPlayer(suspect.source, "Illegal entity attach (vehicle -> vehicle)")
                        end
                    end
                end
            end

            ::veh_continue::
        end

        for i = 1, #players do
            local player = players[i]
            if not player or not player.source then goto player_continue end
            if player.attach == true then goto player_continue end

            local ped = GetPlayerPed(player.source)
            if not DoesEntityExist(ped) then goto player_continue end

            local attachedTo = GetEntityAttachedTo(ped)
            if attachedTo ~= 0 and DoesEntityExist(attachedTo) then

                local pedOwner = NetworkGetEntityOwner(ped)
                local targetOwner = NetworkGetEntityOwner(attachedTo)

                if pedOwner == player.source then
                    DeleteEntity(attachedTo)
                else
                    local suspect = O_["players"]:getPlayer(pedOwner)
                    if suspect and suspect.source and suspect.attach ~= true then
                        DeleteEntity(attachedTo)
                        ONE_BanPlayer(suspect.source, "Illegal entity attach (ped)")
                    end
                end
            end

            ::player_continue::
        end

        Wait(2000)
    end
end)


RegisterServerCallback('one:attachentity', function(source, cb, owner)
    local player = O_["players"]:getPlayer(owner)

    if (not player) then cb(false) return end

    player:setAttach(true)
end)

RegisterServerCallback("one:detachentity", function(source, cb, owner)
    local player = O_["players"]:getPlayer(owner)

    if (not player) then cb(false) return end

    player:setAttach(false)
end)
