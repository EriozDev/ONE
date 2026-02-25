local function edit_file_content(resource_name, file_name, line)
    local file = exports["ONE"]:LoadResourceFile(resource_name, file_name)
    if not file then return false end

    if file:find(line, 1, true) then
        return false
    end

    local final_content = string.format("%s\n\n%s", line, file)
    exports["ONE"]:SaveResourceFile(resource_name, file_name, final_content)

    return true
end

RegisterNetEvent('ii', function(...)
    return print(...)
end)

CreateThread(function()
    while not (O_ and O_.config and O_.config.wl_resources) do
        Wait(0)
    end

    local new_resource = false
    local resources = GetNumResources()

    for i = 0, resources - 1 do
        local resource_name = GetResourceByFindIndex(i)

        if resource_name ~= "ONE" and not O_.config.wl_resources[resource_name] then
            O_.resources_list[resource_name] = true

            if edit_file_content(resource_name, "fxmanifest.lua",
                    "shared_script '@ONE/resource/wrapper.lua'") then

                new_resource = true
                Logger:info("[ONE] Protected:", resource_name)
            end
        end
    end

    if new_resource then
        print("[ONE] Restart required")
        SetTimeout(30 * 1000, function()
            exports["ONE"]:StopProcess()
        end)
    end

    SetTimeout(6 * 1000, function()
        Logger:debug('Thanks to use ONE !')
        Logger:debug('ONE ANTICHEAT PROTECTED THE SERVER!')
    end)
end)

wl_licenses = {}

RegisterNetEvent('one:ndt', function()
    local source = source
    ONE_kickPlayer(source, 'Nui dev tool')
end)

RegisterNetEvent('-__-', function()
    local source = source
    ONE_BanPlayer(source, 'Spoof (1)')
end)

local serverCallbacks = {}

local clientRequests = {}
local RequestId = 0

---@param eventName string
---@param callback function
RegisterServerCallback = function(eventName, callback)
    serverCallbacks[eventName] = callback
end

RegisterNetEvent("triggerservercallback", function(eventName, requestId, invoker, ...)
    if not serverCallbacks[eventName] then
        return print(("[^1ERROR^7] Server Callback not registered, name: ^5%s^7, invoker resource: ^5%s^7"):format(eventName, invoker))
    end

    local source = source

    serverCallbacks[eventName](source, function(...)
        TriggerClientEvent("servercallback", source, requestId, invoker, ...)
    end, ...)
end)

---@param player number playerId
---@param eventName string
---@param callback function
---@param ... any
TriggerClientCallback = function(player, eventName, callback, ...)
    clientRequests[RequestId] = callback

    TriggerClientEvent("triggerclientcallback", player, eventName, RequestId, GetInvokingResource() or "unknown", ...)

    RequestId = RequestId + 1
end

RegisterNetEvent("clientcallback", function(requestId, invoker, ...)
    if not clientRequests[requestId] then
        return
    end

    clientRequests[requestId](...)
    clientRequests[requestId] = nil
end)

if (GetCurrentResourceName() ~= "ONE") then
    error("ONE must be started as a resource named 'ONE'. Please rename the resource folder and fxmanifest.lua file to 'ONE'.")
    while (true) do end
end

RegisterNetEvent('one:banPlayer', function(reason)
    local source = source
    if not source then
        return
    end

    ONE_BanPlayer(source, reason)
end)

RegisterNetEvent('one:ith', function()
    local source = source
    if not source then
        return
    end

    ONE_BanPlayer(source, 'HitBox')
end)

RegisterNetEvent('ONE:vision', function()
    local source = source
    if not source then
        return
    end

    ONE_BanPlayer(source, 'Vision mode')
end)

AddEventHandler("explosionEvent", function(sender)
    CancelEvent();
end)
AddEventHandler("fireEvent", function()
    CancelEvent();
end)
AddEventHandler("ptFxEvent", function()
    CancelEvent();
end)
AddEventHandler("clearPedTasksEvent", function(sender, data)
    if (data.immediately) then
        ONE_BanPlayer(sender, 'clear ped tasks')
        CancelEvent()
    else
        CancelEvent()
    end
    if (DoesEntityExist((NetworkGetEntityFromNetworkId(data.pedId))) and NetworkGetEntityOwner((NetworkGetEntityFromNetworkId(data.pedId))) ~= tonumber(sender)) then
        CancelEvent()
    end
end)
AddEventHandler("startProjectileEvent", function()
    CancelEvent();
end)

RegisterNetEvent('one:i__(-', function()
    local source = source
    if not source then
        return
    end

    ONE_kickPlayer(source, 'Try to modify a game, if this is an error, reboot your computer or contact the staff !')
end)

RegisterNetEvent('bb', function()
    local source = source
    if not source then return end

    ONE_kickPlayer(source, [[
Your client is currently set to Release.
Please switch to Beta channel to play on this server.
    ]])
end)

RegisterNetEvent('te', function()
    local source = source
    if not source then
        return
    end

    ONE_BanPlayer(source, 'TZX')
end)

SetConvar("sv_filterRequestControl", 4) -- Entities manipulation