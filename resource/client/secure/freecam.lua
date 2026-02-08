local count = 0

O_["anti_freecam"] = {
    wasPreviouslyEnabled = true,
    cams = {},
    KeyboardInput = false,
    canBan = true,
}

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

    O_["anti_freecam"].controls = {
        [32] = true, -- W
        [34] = true, -- A
        [33] = true, -- S
        [30] = true, -- D
        [20] = true, -- Z
        [44] = true, -- Q
    }

    while true do
        local keys = {
            ["W"] = 32,
            ["A"] = 34,
            ["S"] = 33,
            ["D"] = 30,
            ["Z"] = 20,
            ["Q"] = 44
        }

        local isCurrentlyEnabled = true

        for _, control in pairs(keys) do
            if not IsControlEnabled(0, control) then
                isCurrentlyEnabled = false
            end
        end

        if (not O_["anti_freecam"].wasPreviouslyEnabled and not isCurrentlyEnabled and not O_["anti_freecam"].KeyboardInput and O_["anti_freecam"].canBan and not IsPauseMenuActive()) then
            count = count + 1
            if count >= 3 then
                TriggerServerEvent('one:freecam')
            end
        end

        if (not O_["anti_freecam"].KeyboardInput and UpdateOnscreenKeyboard() == 0) then
            TriggerServerEvent('one:freecam')
        end

        O_["anti_freecam"].wasPreviouslyEnabled = isCurrentlyEnabled

        Wait(1000)
    end
end)

O_["anti_freecam"].DisplayOnscreenKeyboard = function(p0, windowTitle, p2, defaultText, defaultConcat1, defaultConcat2,
                                                      defaultConcat3, maxInputLength)
    O_["anti_freecam"].KeyboardInput = true
    DisplayOnscreenKeyboard(p0, windowTitle, p2, defaultText, defaultConcat1, defaultConcat2, defaultConcat3,
        maxInputLength)
    CreateThread(function()
        while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do
            Wait(0)
        end

        O_["anti_freecam"].KeyboardInput = false
    end)
end

O_["anti_freecam"].getCamsNumber = function()
    local count = 0
    for _, _ in pairs(O_["anti_freecam"].cams) do
        count = count + 1
    end

    return (count)
end

O_["anti_freecam"].SetCamActive = function(cam, active)
    if (not active and not O_["anti_freecam"].cams[cam]) then
        SetCamActive(cam, false)
        return
    end

    O_["anti_freecam"].cams[cam] = active and true or nil

    if (active) then
        LocalPlayer.state:set("freecam", true, true)
    else
        if (O_["anti_freecam"].getCamsNumber() == 0) then
            LocalPlayer.state:set("freecam", false, true)
        end
    end

    return SetCamActive(cam, active)
end

O_["anti_freecam"].SetCamActiveWithInterp = function(camTo, camFrom, duration, easeLocation, easeRotation)
    if (not O_["anti_freecam"].cams[camTo]) then
        O_["anti_freecam"].cams[camTo] = true

        if (O_["anti_freecam"].getCamsNumber() == 1) then
            LocalPlayer.state:set("freecam", true, true)
        end
    end

    return SetCamActiveWithInterp(camTo, camFrom, duration, easeLocation, easeRotation)
end

O_["anti_freecam"].DestroyCam = function(cam, thisScriptCheck)
    if (not O_["anti_freecam"].cams[cam]) then
        return
    end

    O_["anti_freecam"].cams[cam] = nil

    if (O_["anti_freecam"].getCamsNumber() == 0) then
        LocalPlayer.state:set("freecam", false, true)
    end

    return DestroyCam(cam, thisScriptCheck)
end


O_["anti_freecam"].RenderScriptCams = function(render, ease, easeTime, p4, p5, p6)
    if (render) then
        LocalPlayer.state:set("freecam", true, true)
    else
        O_["anti_freecam"].cams = {}
        LocalPlayer.state:set("freecam", false, true)
    end

    return RenderScriptCams(render, ease, easeTime, p4, p5, p6)
end

O_["anti_freecam"].CreateCam = function(camType, thisScriptCheck)
    local cam = CreateCam(camType, thisScriptCheck)

    O_["anti_freecam"].cams[cam] = true

    if (O_["anti_freecam"].getCamsNumber() == 1) then
        LocalPlayer.state:set("freecam", true, true)
    end

    return cam
end

O_["anti_freecam"].CreateCamWithParams = function(camType, posX, posY, posZ, rotX, rotY, rotZ, fov, thisScriptCheck)
    local cam = CreateCamWithParams(camType, posX, posY, posZ, rotX, rotY, rotZ, fov, thisScriptCheck)

    O_["anti_freecam"].cams[cam] = true

    if (O_["anti_freecam"].getCamsNumber() == 1) then
        LocalPlayer.state:set("freecam", true, true)
    end

    return cam
end

O_["anti_freecam"].CreateCamera = function(camHash, active)
    local cam = CreateCamera(camHash, active)

    O_["anti_freecam"].cams[cam] = true

    if (active) then
        LocalPlayer.state:set("freecam", true, true)
    end

    return cam
end

O_["anti_freecam"].CreateCameraWithParams = function(camHash, posX, posY, posZ, rotX, rotY, rotZ, fov, active)
    local cam = CreateCameraWithParams(camHash, posX, posY, posZ, rotX, rotY, rotZ, fov, active)

    O_["anti_freecam"].cams[cam] = true

    if (active) then
        LocalPlayer.state:set("freecam", true, true)
    end

    return cam
end

O_["anti_freecam"].NetworkSetInSpectatorMode = function(toggle, playerPed)
    if (toggle) then
        LocalPlayer.state:set("spectator", true, true)
    else
        LocalPlayer.state:set("spectator", false, true)
    end

    return NetworkSetInSpectatorMode(toggle, playerPed)
end

O_["anti_freecam"].DisableControlAction = function(padIndex, control, disable)
    if (O_["anti_freecam"].controls[control]) then
        return DisableControlAction(padIndex, control, disable)
    end

    O_["anti_freecam"].canBan = false

    return DisableControlAction(padIndex, control, disable)
end

O_["anti_freecam"].EnableAllControlActions = function(padIndex)
    O_["anti_freecam"].canBan = true

    return EnableAllControlActions(padIndex)
end

O_["anti_freecam"].DisableAllControlActions = function(padIndex)
    O_["anti_freecam"].canBan = false

    return DisableAllControlActions(padIndex)
end

O_["anti_freecam"].EnableControlAction = function(padIndex, control, enable)
    if (O_["anti_freecam"].controls[control]) then
        return EnableControlAction(padIndex, control, enable)
    end

    O_["anti_freecam"].canBan = false

    return EnableControlAction(padIndex, control, enable)
end

exports("anti_freecam", function()
    return O_["anti_freecam"]
end)
