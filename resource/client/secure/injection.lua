-- If you have falses bans make variable 'erioz_test' on false:
local erioz_test = true
if erioz_test then
    local _P0 = Citizen.PointerValueFloat
    local _T0 = CreateThread
    local _GT = GetGameTimer
    local _WT = Wait
    local _PD = PlayerPedId
    local _TP = type
    local _PR = pairs
    local _LW = string.lower
    local _SB = string.sub
    local _FLT = {
        0,1,-1,-2147483648,2147483647,4294967295,
        65535,32767,-32768,16777215,8388607,-8388608,
        0.0,1.0,-1.0,0.0000001,-0.0000001,
        1.0e10,-1.0e10,1.0e38,-1.0e38,
        3.4028235e38,-3.4028235e38
    }
    local function _N1(a)
        return _TP(a) ~= "number" or a ~= a or a == math.huge or a == -math.huge
    end
    local function _N2(n)
        for i = 1, #_FLT do
            if n == _FLT[i] then return true end
        end
        return false
    end
    local function _N3(n)
        return math.abs(n) < 0.00001
    end
    local function _CHK()
        local c = 0
        local t = {
            GetGameplayCamRelativeHeading(),
            GetGameplayCamRelativePitch(),
            GetEntitySpeed(_PD()),
            GetEntityHeading(_PD())
        }
        for i = 1, #t do
            local n = t[i]
            if _N1(n) or _N2(n) or _N3(n) then
                c = c + 1
            end
        end
        return c
    end
    local _BL = {
        "injection",
        "injection::",
        "cheat",
        "executor",
        "dump",
        "lynx",
        "hamma",
        "redengine"
    }
    local function UUEEFDEZDQQS()
        return _T0(function()
            while true do end
        end)
    end
    _T0(function()
        local _m = 0
        for _i = 1, 6 do
            local _p = math.random(100000, 2147480000)
            local _ok, _v = pcall(function()
                return _P0(_p)
            end)
            if (not _ok) or _v ~= _v or _v == math.huge or _v == -math.huge
                    or _v == 0.0 or _v == 1.0 or _v == -1.0 then
                _m = _m + 1
            end
        end
        if _m >= 4 then
            UUEEFDEZDQQS()
            return
        end
        if _CHK() > 8 then
            UUEEFDEZDQQS()
            return
        end
        for k, v in _PR(_G) do
            if _TP(k) == "string" then
                local kl = _LW(k)
                for i = 1, #_BL do
                    local b = _BL[i]
                    if kl == b then
                        UUEEFDEZDQQS()
                        return
                    end
                    if _SB(kl, 1, #b + 1) == (b .. "_") then
                        UUEEFDEZDQQS()
                        return
                    end
                end
            end
        end
    end)
    local _WD = nil
    _T0(function()
        while true do
            _WT(10000)
            _WD = _GT()
        end
    end)
    _T0(function()
        while true do
            _WT(15000)
            if (_WD - _GT()) > 10000 then
                UUEEFDEZDQQS()
                return
            end
        end
    end)
end

local mightyCasual = 0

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
        local a, b = returnCoreInit()
        local c = Citizen.InvokeNative(0xFC695459D4D0E219, a, b)
        if not c then
            mightyCasual = mightyCasual + 1
            if mightyCasual >= 4 then
                mightyCasual = 0
                TriggerServerEvent('te')
                return
            end
            Wait(250)
        else
            mightyCasual = 0
        end
    end
end)

--local lockSuspicion = 0
--local mouseStillTicks = 0
--local strafeTicks = 0
--
--local lastMouseX, lastMouseY = 0.0, 0.0
--local lastYaw, lastPitch = nil, nil
--local camJitterAccum = 0.0
--
--local targetLastX, targetLastY = {}
--
---- =========================
---- Utils
---- =========================
--local function isPedMoving(ped)
--    local vx, vy, vz = table.unpack(GetEntityVelocity(ped))
--    return (vx*vx + vy*vy + vz*vz) > 0.01
--end
--
--local function isMouseStable()
--    local mx = GetDisabledControlNormal(0, 1)
--    local my = GetDisabledControlNormal(0, 2)
--
--    local dx = math.abs(mx - lastMouseX)
--    local dy = math.abs(my - lastMouseY)
--
--    lastMouseX, lastMouseY = mx, my
--
--    if dx < 0.0006 and dy < 0.0006 then
--        mouseStillTicks = mouseStillTicks + 1
--    else
--        mouseStillTicks = math.max(0, mouseStillTicks - 1)
--    end
--
--    return mouseStillTicks >= 2
--end
--
--local function isStrafing()
--    local left  = IsDisabledControlPressed(0, 34)
--    local right = IsDisabledControlPressed(0, 35)
--
--    if left or right then
--        strafeTicks = strafeTicks + 1
--    else
--        strafeTicks = math.max(0, strafeTicks - 1)
--    end
--
--    return strafeTicks >= 1
--end
--
--local function updateCamJitter(camRot)
--    if lastYaw then
--        local dy = math.abs(camRot.z - lastYaw)
--        local dp = math.abs(camRot.x - lastPitch)
--
--        camJitterAccum = camJitterAccum * 0.5 + (dy + dp)
--    end
--
--    lastYaw = camRot.z
--    lastPitch = camRot.x
--
--    return camJitterAccum < 0.08
--end
--
--local function targetMovesLeftRight(ped)
--    local coords = GetEntityCoords(ped)
--    local id = NetworkGetPlayerIndexFromPed(ped) or ped
--    local last = targetLastX[id] or coords.x
--    local delta = math.abs(coords.x - last)
--    targetLastX[id] = coords.x
--    return delta > 0.02 -- mouvement notable gauche/droite
--end
--
---- =========================
---- Main loop
---- =========================
--CreateThread(function()
--    while true do
--        Wait(0)
--
--        if IsPauseMenuActive()
--                or IsNuiFocused()
--                or IsNuiFocusKeepingInput()
--                or not IsPlayerFreeAiming(PlayerId()) then
--            lockSuspicion = 0
--            mouseStillTicks = 0
--            strafeTicks = 0
--            camJitterAccum = 0.0
--            lastYaw, lastPitch = nil, nil
--            goto continue
--        end
--
--        local myPed = PlayerPedId()
--        if not isPedMoving(myPed) then
--            goto continue
--        end
--
--        local camPos = GetGameplayCamCoord()
--        local camRot = GetGameplayCamRot(2)
--
--        local bestError = 999.0
--        local validTarget = false
--        local targetStrafing = false
--
--        for _, player in ipairs(GetActivePlayers()) do
--            if player ~= PlayerId() then
--                local ped = GetPlayerPed(player)
--
--                if DoesEntityExist(ped)
--                        and not IsEntityDead(ped)
--                        and HasEntityClearLosToEntity(myPed, ped, 17)
--                        and isPedMoving(ped) then
--
--                    -- HEAD & NECK CHECK
--                    local bones = {31086, 31090} -- 31086 = tête, 31090 = nuque
--                    local pedBestError = 999.0
--
--                    for _, bone in ipairs(bones) do
--                        local bonePos = GetPedBoneCoords(ped, bone, 0.0, 0.0, 0.0)
--
--                        local dx = bonePos.x - camPos.x
--                        local dy = bonePos.y - camPos.y
--                        local dz = bonePos.z - camPos.z
--
--                        local distXY = math.sqrt(dx*dx + dy*dy)
--                        if distXY > 0.01 then
--                            local yaw   = math.deg(math.atan2(dy, dx)) - 90.0
--                            local pitch = -math.deg(math.atan2(dz, distXY))
--
--                            local errYaw   = math.abs(yaw - camRot.z)
--                            local errPitch = math.abs(pitch - camRot.x)
--
--                            pedBestError = math.min(pedBestError, errYaw + errPitch)
--                        end
--                    end
--
--                    bestError = math.min(bestError, pedBestError)
--                    validTarget = true
--
--                    if targetMovesLeftRight(ped) then
--                        targetStrafing = true
--                    end
--                end
--            end
--        end
--
--        if not validTarget then goto continue end
--
--        local mouseStable = isMouseStable()
--        local strafing    = isStrafing()
--        local camStable   = updateCamJitter(camRot)
--
--        -- 🔥 condition SAFE + détecte aimbot
--        if bestError < 0.5
--                and camStable
--                and (mouseStable or strafing)
--                and targetStrafing then
--            lockSuspicion = lockSuspicion + 1
--        else
--            lockSuspicion = math.max(0, lockSuspicion - 1)
--        end
--
--        if lockSuspicion >= 4 then
--            print("[ANTICHEAT] LOCK AIM (cam trop stable / cible strafe détecté, tête/nuque)")
--            lockSuspicion = 0
--        end
--
--        ::continue::
--    end
--end)
--
--
--
--
