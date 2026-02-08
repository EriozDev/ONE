CreateThread(function()
    while (true) do

        local vehiclePool = GetAllVehicles()
        local players = O_["players"]:getPlayers()

        for i = 1, #vehiclePool do
            local vehicle = vehiclePool[i]
            if not DoesEntityExist(vehicle) then goto continue end

            local attachedTo = GetEntityAttachedTo(vehicle)
            if attachedTo ~= 0 and DoesEntityExist(attachedTo) then
                local entityType = GetEntityType(attachedTo)

                if tonumber(entityType) == 1 then
                    local pedOwner = NetworkGetEntityOwner(attachedTo)
                    if pedOwner and GetPlayerName(pedOwner) then
                        local vehicleOwner = NetworkGetEntityOwner(vehicle)

                        local player = O_["players"]:getPlayer(vehicleOwner)

                        if (player.attach ~= false) then
                            DeleteEntity(vehicle)
                            ONE_BanPlayer(player.source, "Attach entity")
                        end
                    end
                end

                if entityType == 2 then
                    local vehOwner = NetworkGetEntityOwner(vehicle)
                    local targetOwner = NetworkGetEntityOwner(attachedTo)

                    if vehOwner ~= targetOwner then
                        local playerSuspect = O_["players"]:getPlayer(vehOwner)
                        ONE_BanPlayer(playerSuspect.source, "Attach entity")
                    end
                end
            end
        end

        for i = 1, #players do
            local player = players[i]
            if not player or not player.source then goto continue end
            if (player.attach == true) then goto continue end

            local ped = GetPlayerPed(player.source)
            if not DoesEntityExist(ped) then goto continue end

            local attachedTo = GetEntityAttachedTo(ped)
            if attachedTo ~= 0 and DoesEntityExist(attachedTo) then
                local pedSuspect = NetworkGetEntityOwner(ped)
                local targetOwner = NetworkGetEntityOwner(attachedTo)

                if pedSuspect ~= targetOwner then
                    ONE_BanPlayer(player.source, "Attach entity")
                end
            end
        end

        :: continue ::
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
