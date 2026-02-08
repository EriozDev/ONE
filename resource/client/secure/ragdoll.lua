O_["anti_ragdoll"] = {
    lastRagdoll = 0
}

O_["anti_ragdoll"].AllowPlayerPedRagdoll = function()
    O_["anti_ragdoll"].lastRagdoll = GetGameTimer()
    SetPedCanRagdoll(PlayerPedId(), true)
end

CreateThread(function()
    while (true) do
        local playerPed = PlayerPedId()
        local timeNow = GetGameTimer()

        if
        IsPedFalling(playerPed) or
                IsPlayerDead(PlayerId()) or
                timeNow - O_["anti_ragdoll"].lastRagdoll < 10000
        then
            SetPedCanRagdoll(playerPed, true)
        else
            SetPedCanRagdoll(playerPed, false)
        end

        Wait(500)
    end
end)

O_["anti_ragdoll"].SetPedToRagdoll = function(ped, minTime, maxTime, ragdollType, bAbortIfInjured, bAbortIfDead, bForceScriptControl)
    O_["anti_ragdoll"].AllowPlayerPedRagdoll()
    return SetPedToRagdoll(ped, minTime, maxTime, ragdollType, bAbortIfInjured, bAbortIfDead, bForceScriptControl)
end

O_["anti_ragdoll"].SetPedToRagdollWithFall = function(ped, minTime, maxTime, nFallType, dirX, dirY, dirZ, fGroundHeight, grab1X, grab1Y, grab1Z, grab2X, grab2Y, grab2)
    O_["anti_ragdoll"].AllowPlayerPedRagdoll()
    return SetPedToRagdollWithFall(ped, minTime, maxTime, nFallType, dirX, dirY, dirZ, fGroundHeight, grab1X, grab1Y, grab1Z, grab2X, grab2Y, grab2)
end

exports("anti_ragdoll", function()
    return O_["anti_ragdoll"]
end)