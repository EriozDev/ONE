local count = 0

O_["noclip"]["startFall"] = 0
O_["noclip"]["durringFall"] = 0
O_["noclip"]["falling"] = false
O_["noclip"]["speed"] = false
O_["noclip"]["startClimbing"] = 0
O_["noclip"]["durringClimbing"] = 0
O_["noclip"]["climbing"] = false
O_["noclip"]["lastpos"] = GetEntityCoords(PlayerPedId());

O_["noclip"].forceTpGround = function(lastCoords)
    CreateThread(function()
        local attempt = 0
        while (attempt < 500) do
            local foundGround, groundZ = GetGroundZAndNormalFor_3dCoord(lastCoords.x, lastCoords.y, lastCoords.z)
            if (foundGround) then
                SetEntityCoords(PlayerPedId(), lastCoords.x, lastCoords.y, groundZ)
                O_["noclip"]["lastpos"] = GetEntityCoords(PlayerPedId());
            end

            attempt = attempt + 1

            Wait(500)
        end

        local falling = IsPedFalling(PlayerPedId())

        if (falling) then
            TriggerServerEvent('one:noclip')
        end

        local climbing = IsPedClimbing(PlayerPedId())

        if (climbing) then
            TriggerServerEvent('one:noclip')
        end
    end)
end

CreateThread(function()
    while (not NetworkIsPlayerActive(PlayerId())) do
        Wait(1000)
    end

    while (not NetworkIsSessionActive()) do
        Wait(1000)
    end

    while (GetIsLoadingScreenActive()) do
        Wait(1000)
    end

    while (not DoesEntityExist(PlayerPedId())) do
        Wait(1000)
    end

    O_["noclip"].lastpos = GetEntityCoords(PlayerPedId());

    CreateThread(function()
        local zDiff = 0;

        local isPedFalling = IsPedFalling(PlayerPedId())
        local isPedClimbing = IsPedClimbing(PlayerPedId())
        local currentCoords = GetEntityCoords(PlayerPedId())

        --if (GetEntitySpeed(PlayerPedId()) > 7.0 and GetEntitySpeed(PlayerPedId()) < 16.0) then
        --    LocalPlayer.state:set("speed", true, true)
        --    O_["noclip"].speed = true
        --else
        --    if (O_["noclip"].speed) then
        --        O_["noclip"].speed = false
        --        LocalPlayer.state:set("speed", false, true)
        --    end
        --end

        if (isPedFalling) then
            --if (not O_["noclip"].falling) then
            --    LocalPlayer.state:set("falling", true, true)
            --    O_["noclip"].falling = true
            --end

            local distxy = getHorizontalDistance(currentCoords, O_["noclip"].lastpos)

            if (distxy > 20 and distxy < 100) then
                O_["noclip"].forceTpGround(O_["noclip"].lastpos)
                count = count + 1
                if count > 3 then
                    TriggerServerEvent('one:noclip')
                end
            end

            local foundGround, groundZ = GetGroundZAndNormalFor_3dCoord(currentCoords.x, currentCoords.y, currentCoords
            .z)
            local distWithGround = math.abs(currentCoords.z - groundZ)

            if (distWithGround < 2.0) then
                count = count + 1
                if count > 15 then
                    TriggerServerEvent('one:noclip')
                end
            end

            if (math.abs(currentCoords.z - O_["noclip"].lastpos.z) > 10.0) then
                O_["noclip"].forceTpGround(O_["noclip"].lastpos)
                count = count + 1
                if count > 5 then
                    TriggerServerEvent('one:noclip')
                end
            end
        else
            --if (O_["noclip"].falling) then
            --    O_["noclip"].falling = false
            --    LocalPlayer.state:set("falling", false, true)
            --end
        end

        if (isPedClimbing) then
            if (not O_["noclip"].climbing) then
                LocalPlayer.state:set("climbing", true, true)
                O_["noclip"].climbing = true
            end

            local distxy = getHorizontalDistance(currentCoords, O_["noclip"].lastpos)

            if (distxy > 20) then
                O_["noclip"].forceTpGround(O_["noclip"].lastpos)
                count = count + 1
                if count >= 3 then
                    TriggerServerEvent('one:noclip')
                end
            end
        else
            if (O_["noclip"].climbing) then
                O_["noclip"].climbing = false
                LocalPlayer.state:set("climbing", false, true)
            end
        end

        if (Entity(PlayerPedId()).isTeleporting) then
            O_["noclip"].forceTpGround(O_["noclip"].lastpos)
        end

        O_["noclip"].lastpos = GetEntityCoords(PlayerPedId())
    end, {
        name = "noclip",
        wait = 500
    })
end)

RegisterClientCallback("one:taskEnter", function(cb)
    O_["vehicles"].taskWarp = true;
    SetTimeout(5000, function()
        O_["vehicles"].taskWarp = false;
    end)
    cb(true)
end)
