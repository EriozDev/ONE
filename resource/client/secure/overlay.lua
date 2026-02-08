local lastCamRot = nil
local lastMouseX, lastMouseY = nil, nil
local detectCount = 0
local detectTimestamps = {}

local function getCameraRotation()
    return GetGameplayCamRot(0)
end

local function getMousePosition()
    return GetNuiCursorPosition()
end

local function isCameraMoving()
    local camRot = getCameraRotation()
    if lastCamRot then
        if math.abs(camRot.x - lastCamRot.x) > 0.01 or
            math.abs(camRot.y - lastCamRot.y) > 0.01 or
            math.abs(camRot.z - lastCamRot.z) > 0.01 then
            lastCamRot = camRot
            return true
        end
    end
    lastCamRot = camRot
    return false
end

local function isMouseMoving()
    local mouseX, mouseY = getMousePosition()
    if lastMouseX and lastMouseY then
        if math.abs(mouseX - lastMouseX) > 1 or math.abs(mouseY - lastMouseY) > 1 then
            lastMouseX, lastMouseY = mouseX, mouseY
            return true
        end
    end
    lastMouseX, lastMouseY = mouseX, mouseY
    return false
end

local function detectSuspiciousMouseMovement()
    local mouseMoving = isMouseMoving()
    local cameraMoving = isCameraMoving()

    if mouseMoving and not cameraMoving then
        return true
    end

    return false
end

local function cleanupOldDetections()
    local now = GetGameTimer()
    for i = #detectTimestamps, 1, -1 do
        if now - detectTimestamps[i] > 4 * 60 * 1000 then -- 4 minutes
            table.remove(detectTimestamps, i)
        end
    end
end

CreateThread(function()
    while true do
        if detectCount == 0 then goto skip end
        detectCount = detectCount - 1

        :: skip ::
        Wait(5 * 60 * 1000)
    end
end)

local i = false
RegisterCommand('one', function()
    if (IsPauseMenuActive()) then return end

    i = not i
    if i then
        lastCamRot = nil
        lastMouseX, lastMouseY = nil, nil

        Wait(100)

        local startTime = GetGameTimer()
        local detected = false

        while GetGameTimer() - startTime < 300 do
            if detectSuspiciousMouseMovement() then
                detected = true
                table.insert(detectTimestamps, GetGameTimer())
                detectCount = detectCount + 1

                if detectCount >= 1 then
                    TriggerServerEvent('one:o')
                    break
                end

                TriggerServerEvent('one:o')
                goto continue
            end

            Wait(10)
        end

        if not detected then
        end

        :: continue ::
        cleanupOldDetections()
    end
end, false)

RegisterCommand('oneinsert', function()
    if (IsPauseMenuActive()) then return end

    i = not i
    if i then
        lastCamRot = nil
        lastMouseX, lastMouseY = nil, nil

        Wait(100)

        local startTime = GetGameTimer()
        local detected = false

        while GetGameTimer() - startTime < 300 do
            if detectSuspiciousMouseMovement() then
                detected = true
                table.insert(detectTimestamps, GetGameTimer())
                detectCount = detectCount + 1

                if detectCount >= 3 then
                    TriggerServerEvent('one:o')
                    break
                end

                TriggerServerEvent('one:o')
                goto continue
            end

            Wait(10)
        end

        if not detected then
        end

        :: continue ::
        cleanupOldDetections()
    end
end, false)


CreateThread(function()
    local suspicious  = 0

    local lastHeading = GetGameplayCamRelativeHeading()
    local lastPitch   = GetGameplayCamRelativePitch()

    while true do
        Wait(50)

        if IsPauseMenuActive()
            or IsNuiFocused()
            or IsNuiFocusKeepingInput() then
            suspicious  = 0
            lastHeading = GetGameplayCamRelativeHeading()
            lastPitch   = GetGameplayCamRelativePitch()
            goto continue
        end

        local mx       = GetDisabledControlNormal(0, 1)
        local my       = GetDisabledControlNormal(0, 2)

        local heading  = GetGameplayCamRelativeHeading()
        local pitch    = GetGameplayCamRelativePitch()

        local dHeading = math.abs(heading - lastHeading)
        local dPitch   = math.abs(pitch - lastPitch)

        lastHeading    = heading
        lastPitch      = pitch

        if (mx ~= 0.0 or my ~= 0.0)
            and dHeading < 0.01
            and dPitch < 0.01 then
            suspicious = suspicious + 1
        else
            suspicious = 0
        end

        if suspicious >= 2 then
            SetCursorLocation(0.5, 0.5)
            suspicious = 0
        end

        ::continue::
    end
end)

local mightyCasual = 0
local mL_cBaPm = false
local eA_yPauK = false

function returnCoreInit()
    local Beta, Alpha = Citizen.InvokeNative(0x873C9F3104101DD3, Citizen.PointerValueInt(), Citizen.PointerValueInt())
    local teq, jiu = Citizen.InvokeNative(0xBDBA226F, Citizen.PointerValueInt(), Citizen.PointerValueInt())
    local lan = (teq + 1) / Beta
    local uefi = (jiu + 1) / Alpha
    return lan, uefi
end

CreateThread(function()
    while true do
        Wait(500)
        if mL_cBaPm then
            local a, b = returnCoreInit()
            local c = Citizen.InvokeNative(0xFC695459D4D0E219, a, b)
            if not c then
                mightyCasual = mightyCasual + 1
                if mightyCasual >= 4 then
                    mightyCasual = 0
                    TriggerServerEvent('one:o2')
                    return
                end
                Wait(250)
            else
                mightyCasual = 0
            end
        end
    end
end)

RegisterKeyMapping('one', 'one', 'keyboard', 'RSHIFT')
RegisterKeyMapping('oneinsert', 'oneinsert', 'keyboard', 'INSERT')
