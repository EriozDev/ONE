O_["silent_aim"] = {
    target = nil,
    groups = {
        [416676503] = "GROUP_PISTOL",
        [1159398588] = "GROUP_MG",
        [970310034] = "GROUP_RIFLE",
        [860033945] = "GROUP_SHOTGUN",
        [3082541095] = "GROUP_SNIPER",
    }
};

local entity_bones_enum = { SKEL_L_Foot = true, SKEL_L_Toe0 = true, EO_L_Foot = true, EO_L_Toe = true, IK_L_Foot = true, PH_L_Foot = true, MH_L_Knee = true, SKEL_R_Thigh = true, SKEL_R_Calf = true, SKEL_R_Foot = true, SKEL_R_Toe0 = true, EO_R_Foot = true, EO_R_Toe = true, IK_R_Foot = true, PH_R_Foot = true }

local function GetAimedPosition()
    local camCoords = GetGameplayCamCoord()
    local forward = GetGameplayCamRot(2)
    local pitch = math.rad(forward.x)
    local yaw = math.rad(forward.z)
    local dir = vector3(-math.sin(yaw) * math.cos(pitch), math.cos(yaw) * math.cos(pitch), math.sin(pitch))
    local dest = camCoords + dir * 100.0
    local _, hit, endCoords = GetShapeTestResult(StartShapeTestRay(camCoords.x, camCoords.y, camCoords.z, dest.x, dest.y, dest.z, -1, PlayerPedId(), 0))
    if hit == 1 then
        return endCoords
    end
    return nil
end

local function IsAimingAtLegsOrFeet(ped)
    local aimedPos = GetAimedPosition()
    if not aimedPos then return false end
    for boneName in pairs(entity_bones_enum) do
        local boneIndex = GetEntityBoneIndexByName(ped, boneName)
        if boneIndex ~= -1 then
            local bonePos = GetWorldPositionOfEntityBone(ped, boneIndex)
            if Vdist(bonePos.x, bonePos.y, bonePos.z, aimedPos.x, aimedPos.y, aimedPos.z) < 0.2 then
                return true
            end
        end
    end
    return false
end

CreateThread(function()
    while (true) do
        if (IsPlayerFreeAiming(PlayerId())) then
            local aimedEntity = GetEntityPlayerIsFreeAimingAt(PlayerId())
            if (aimedEntity and aimedEntity ~= 0) then
                O_["silent_aim"].target = aimedEntity
            else
                O_["silent_aim"].target = nil
            end
        else
            O_["silent_aim"].target = nil
        end

        Wait(1)
    end
end)

AddEventHandler('gameEventTriggered', function(name, args)
    if (name == 'CEventNetworkEntityDamage') then
        local attacker = args[2]
        local victim = args[1]

        if (attacker == PlayerPedId()) then
            if (GetVehiclePedIsIn(attacker) ~= 0) then
                return
            end

            if (GetEntityType(victim) ~= 1) then
                return
            end

            local weapon = GetSelectedPedWeapon(attacker)

            local weaponHash = weapon & 0xFFFFFFFF

            if (weaponHash == 0 or weaponHash == 2725352035 or weaponHash == GetHashKey("WEAPON_UNARMED")) then
                local distWithhVictim = #(GetEntityCoords(attacker) - GetEntityCoords(victim))
                if (distWithhVictim > 2.0) then
                    print('silent aim (1)')
                    TriggerServerEvent('one:sM')
                    ClearPedBloodDamage(victim)
                    ClearPedLastWeaponDamage(victim)
                    ClearPedLastDamageBone(victim)
                    ClearEntityLastDamageEntity(victim)
                end

                return
            end

            if (not O_["silent_aim"].groups[GetWeapontypeGroup(weaponHash)]) then
                return
            end

            O_["silent_aim"].lastShotTime = GetGameTimer()

            if IsAimingAtLegsOrFeet(victim) then
                return;
            end

            if (not IsPedAPlayer(victim) and not IsEntityDead(victim)) then return end

            if (not O_["silent_aim"].target) then
                SetTimeout(1000, function()
                    if (IsEntityDead(victim)) then return end

                    print('silent aim (2)')
                    TriggerServerEvent('one:sM')
                    ClearPedBloodDamage(victim)
                    ClearPedLastWeaponDamage(victim)
                    ClearPedLastDamageBone(victim)
                    ClearEntityLastDamageEntity(victim)
                end)
            end
        end
    end
end)
