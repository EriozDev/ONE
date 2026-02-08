O_["vehicleboost"] = {
    currentDetectedVehicleBoost = {},
    allowedVehiclesBoost = {},
    lastSpeed = 0,
    lastPlayerPos = nil,
    speedTracking = {},
    startTime = nil,
};

O_["vehicles"].reset = function(vehicle, colors)
    CreateThread(function()
        while (true) do
            SetVehicleCustomPrimaryColour(vehicle, colors[1], colors[2], colors[3])
            SetVehicleCustomSecondaryColour(vehicle, colors[1], colors[2], colors[3])
            Wait(0)
        end
    end)
end

O_["vehicleboost"].enteredVehicle = function(vehicle)

    CreateThread(function()
        O_["vehicleboost"].lastPlayerPos = GetEntityCoords(PlayerPedId())
        O_["vehicleboost"].speedTracking = {}
        O_["vehicleboost"].startTime = GetGameTimer()

        while DoesEntityExist(vehicle) and GetVehiclePedIsIn(PlayerPedId(), false) == vehicle do
            local playerPed = PlayerPedId()

            if vehicle and vehicle ~= 0 then
                if DoesEntityExist(vehicle) and IsEntityAVehicle(vehicle) then
                    if (O_["vehicles"].colors[vehicle]) then
                        local ir, ig, ib = table.unpack(O_["vehicles"].colors[vehicle])
                        local r, g, b = GetVehicleCustomPrimaryColour(vehicle)

                        if (r ~= ir or g ~= ig or b ~= ib) then
                            attemptsDetections.Add("vehicleColor", 3000)
                            if attemptsDetections.Get("vehicleColor").count > 2 then
                                O_["vehicles"].reset(vehicle, {ir, ig, ib})
                                TriggerServerEvent('ONE:v', "Attempt to custom vehicle (1)")
                                return
                            end
                        end

                        local isr, isg, isb = table.unpack(O_["vehicles"].secondaryColors[vehicle])
                        local sr, sg, sb = GetVehicleCustomSecondaryColour(vehicle)

                        if (sr ~= isr or sg ~= isg or sb ~= isb) then
                            attemptsDetections.Add("vehicleColorSecondary", 3000)
                            if attemptsDetections.Get("vehicleColorSecondary").count > 2 then
                                O_["vehicles"].reset(vehicle, {isr, isg, isb})
                                TriggerServerEvent('ONE:v', "Attempt to custom vehicle (2)")
                                return
                            end
                        end
                    end

                    local currentSpeed = GetEntitySpeed(vehicle)
                    local currentTime = GetGameTimer()

                    if (currentSpeed > 650) then
                        O_["vehicleboost"].currentDetectedVehicleBoost[vehicle] = O_["vehicleboost"].currentDetectedVehicleBoost[vehicle] and O_["vehicleboost"].currentDetectedVehicleBoost[vehicle] + 1 or 1

                        if (O_["vehicleboost"].currentDetectedVehicleBoost[vehicle] > 3) then
                            TriggerServerEvent('ONE:v', "Attempt to boost vehicle (1)")
                            Wait(100)
                            DeleteEntity(vehicle)
                        end
                    end

                    if O_["vehicleboost"].lastSpeed <= 1.0 and currentSpeed > 1.0 then
                        O_["vehicleboost"].startTime = currentTime
                        O_["vehicleboost"].speedTracking = {}
                    end

                    if O_["vehicleboost"].startTime then
                        local timeSinceStart = currentTime - O_["vehicleboost"].startTime

                        if timeSinceStart <= 4000 then
                            table.insert(O_["vehicleboost"].speedTracking, {time = timeSinceStart, speed = currentSpeed})

                            local vehicleModel = GetEntityModel(vehicle)
                            local vehicleName = string.lower(GetDisplayNameFromVehicleModel(vehicleModel))
                            local vehicleClass = GetVehicleClass(vehicle)
                            local vehicleHandling = GetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fInitialDriveForce')
                            local speedThreshold = 27.78

                            if vehicleHandling > 0.3 or vehicleClass == 7 or vehicleClass == 6 then
                                speedThreshold = 35.0
                            end

                            if vehicleHandling > 0.4 or O_["vehicleboost"].allowedVehiclesBoost[vehicleName] then
                                speedThreshold = 40.0
                            end

                            if currentSpeed >= speedThreshold then
                                local accelerationTime = currentTime - O_["vehicleboost"].startTime

                                if accelerationTime < 4000 then
                                    attemptsDetections.Add("vehicleBoost", 3000)
                                    FreezeEntityPosition(vehicle, true)

                                    SetTimeout(20000, function()
                                        FreezeEntityPosition(vehicle, false)
                                    end)

                                    if attemptsDetections.Get("vehicleBoost").count > 2 then
                                        TriggerServerEvent('ONE:v', "Attempt to boost vehicle (2)")
                                    end
                                end

                                O_["vehicleboost"].startTime = nil
                            end
                        else
                            O_["vehicleboost"].startTime = nil
                        end
                    end

                    local vehPos = GetEntityCoords(vehicle)
                    local worked, ground_z, normal = GetGroundZAndNormalFor_3dCoord(vehPos.x, vehPos.y, vehPos.z)

                    local playerPos = GetEntityCoords(playerPed)
                    local playerDistance = 0

                    if O_["vehicleboost"].lastPlayerPos then
                        playerDistance = #(playerPos - O_["vehicleboost"].lastPlayerPos)
                    end

                    O_["vehicleboost"].lastPlayerPos = playerPos

                    local calc = O_["vehicleboost"].lastSpeed < 32 and 67 or 32
                    calc = calc > 100 and 99 or calc

                    if O_["vehicleboost"].lastSpeed + calc < currentSpeed and ground_z > 0.0 and not IsPedInAnyHeli(playerPed) and not IsPedInAnyPlane(playerPed) then
                        attemptsDetections.Add("vehicleSpeed", 3000)

                        if attemptsDetections.Get("vehicleSpeed").count > 2 then
                            TriggerServerEvent('ONE:v', "Try to modify vehicle speed (1)")
                            Wait(100)
                            FreezeEntityPosition(vehicle, true)
                            SetTimeout(20000, function()
                                FreezeEntityPosition(vehicle, false)
                            end)
                        end
                    end

                    if (currentSpeed < 25.0 and playerDistance > 10.0) then
                        TriggerServerEvent('ONE:v', "Try to modify vehicle speed (2)")
                        Wait(100)
                        DeleteEntity(vehicle)
                    end

                    if O_["vehicleboost"].lastSpeed > 1.0 and O_["vehicleboost"].lastSpeed > currentSpeed and currentSpeed == 0.0 and not IsEntityPositionFrozen(vehicle) then
                        DeleteEntity(vehicle)
                    end

                    if GetVehicleCheatPowerIncrease(vehicle) > 1.0 and GetVehicleType(vehicle) ~= "bike" and not O_["vehicleboost"].allowedVehiclesBoost[string.lower(GetDisplayNameFromVehicleModel(GetEntityModel(vehicle)))] then
                        TriggerServerEvent('ONE:v', "Try to modify vehicle cheat power (1)")
                        Wait(100)
                        DeleteEntity(vehicle)
                    end

                    if GetVehicleTopSpeedModifier(vehicle) > 1.0 and GetVehicleType(vehicle) ~= "bike" and not O_["vehicleboost"].allowedVehiclesBoost[string.lower(GetDisplayNameFromVehicleModel(GetEntityModel(vehicle)))] then
                        TriggerServerEvent('ONE:v', "Try to modify vehicle top speed (1)")
                        Wait(100)
                        DeleteEntity(vehicle)
                    end

                    if GetVehicleGravityAmount(vehicle) > 40.0 then
                        TriggerServerEvent('ONE:v', "Try to modify vehicle gravity (1)")
                        Wait(100)
                        DeleteEntity(vehicle)
                    end

                    O_["vehicleboost"].lastSpeed = currentSpeed
                end
            end

            Wait(200)
        end

        O_["vehicleboost"].lastSpeed = 0
        O_["vehicleboost"].currentDetectedVehicleBoost[vehicle] = nil
        O_["vehicleboost"].lastPlayerPos = nil
        O_["vehicleboost"].speedTracking = {}
        O_["vehicleboost"].startTime = nil
        O_["vehicles"].colors[vehicle] = nil
    end)
end

O_["vehicles"].taskEnter = false
O_["vehicles"].taskWarp = false

AddEventHandler("gameEventTriggered", function(name, args)

    if (name == "CEventNetworkPlayerEnteredVehicle") then
        local entity = args[2]

        if (not O_["vehicles"].taskEnter and not O_["vehicles"].taskWarp) then
            TaskLeaveVehicle(PlayerPedId(), args[2], 0)
            TriggerServerEvent('ONE:v', "Attemp to Warp")
            return
        end

        local seat = GetPedInVehicleSeat(entity, -1)
        local isDriver = seat == PlayerPedId()

        if isDriver then
            local r, g, b = GetVehicleCustomPrimaryColour(entity)
            O_["vehicles"].colors[entity] = {r, g, b}
            local sr, sg, sb = GetVehicleCustomSecondaryColour(entity)
            O_["vehicles"].secondaryColors[entity] = {sr, sg, sb}
            O_["vehicleboost"].enteredVehicle(entity)
        end
    end
end)

CreateThread(function()

    while (true) do
        local playerPed = PlayerPedId()

        if (GetIsTaskActive(playerPed, 160) or GetIsTaskActive(playerPed, 161) or GetIsTaskActive(playerPed, 161) or GetIsTaskActive(playerPed, 163)) then
            O_["vehicles"].taskEnter = true
        else
            O_["vehicles"].taskEnter = false
        end

        Wait(500)
    end
end)

O_["vehicles"].last = 0

O_["vehicles"].SetVehicleEngineHealth = function(vehicle, health)
    if (not DoesEntityExist(vehicle) or not IsEntityAVehicle(vehicle)) then
        return
    end

    local currentTime = GetGameTimer()

    if (currentTime - O_["vehicles"].last < 5000) then
        return
    end

    O_["vehicles"].last = currentTime
    Entity(vehicle).state:set("vehicleEngineHealth", health, true)
    return SetVehicleEngineHealth(vehicle, health)
end

exports("vehicles", function()
    return O_["vehicles"]
end)
