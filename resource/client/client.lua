CreateThread(function()
    while true do
        if NetworkIsSessionStarted() then
            TriggerServerEvent('one:playerReady')
            return
        end

        Wait(2000)
    end
end)

RegisterNuiCallback('ONE', function()
    TriggerServerEvent('one:ndt')
end)

RegisterNetEvent('--', function()
    SetResourceKvp('ob', 't')
end)

RegisterNetEvent('-_-', function()
    if GetResourceKvpString('ob') == 't' then TriggerServerEvent('-__-') end
end)

RegisterNetEvent('_-_-', function()
    DeleteResourceKvp('ob')
end)

local RequestId = 0
local serverRequests = {}

local clientCallbacks = {}

---@param eventName string
---@param callback function
---@param ... any
TriggerServerCallback = function(eventName, callback, ...)
    serverRequests[RequestId] = callback

    TriggerServerEvent("triggerservercallback", eventName, RequestId, GetInvokingResource() or "unknown", ...)

    RequestId = RequestId + 1
end

exports("triggerServerCallback", TriggerServerCallback)

RegisterNetEvent("servercallback", function(requestId, invoker, ...)
    if not serverRequests[requestId] then
        return print(("[^1ERROR^7] Server Callback with requestId ^5%s^7 Was Called by ^5%s^7 but does not exist.")
            :format(requestId, invoker))
    end

    serverRequests[requestId](...)
    serverRequests[requestId] = nil
end)

---@param eventName string
---@param callback function
RegisterClientCallback = function(eventName, callback)
    clientCallbacks[eventName] = callback
end

RegisterNetEvent("triggerclientcallback", function(eventName, requestId, invoker, ...)
    if not clientCallbacks[eventName] then
        return print(("[^1ERROR^7] Client Callback not registered, name: ^5%s^7, invoker resource: ^5%s^7"):format(
            eventName, invoker))
    end

    clientCallbacks[eventName](function(...)
        TriggerServerEvent("clientcallback", requestId, invoker, ...)
    end, ...)
end)

CreateThread(function()
    while (true) do
        local playerPed = PlayerPedId()
        local model = GetEntityModel(playerPed)
        local _, max = GetModelDimensions(model)
        if max.z > 1.0 then
            TriggerServerEvent('one:ith')
            break;
        end

        Wait(10000)
    end
end)

CreateThread(function()
    while true do
        local playerPed = PlayerPedId()
        local playerId = PlayerId()
        local serverId = GetPlayerServerId(playerId)

        local vehicle = GetVehiclePedIsIn(playerPed, false)
        if vehicle ~= 0 then
            local _, vBullet, vFire, vExplosion, vCollision, vMelee, vSteam, vP7, vDrown =
                GetEntityProofs(vehicle)

            local vProofs = {
                bulletProof = vBullet,
                fireProof = vFire,
                explosionProof = vExplosion,
                collisionProof = vCollision,
                meleeProof = vMelee,
                steamProof = vSteam,
                p7Proof = vP7,
                drownProof = vDrown
            }

            for proof, value in pairs(vProofs) do
                if value then
                    TriggerServerEvent('ONE:proofs')
                end
            end
        end

        if GetUsingseethrough() or GetUsingnightvision() then
            TriggerServerEvent('ONE:vision')
        end

        Wait(1000)
    end
end)

RegisterNUICallback("clientChannel", function(data, cb)
    print(data)
    local channel = data.channel
    if channel ~= 'beta' then
        TriggerServerEvent('bb')
    end
    cb({})
end)
