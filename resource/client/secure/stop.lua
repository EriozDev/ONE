local function crashPlayer()
    while (true) do
        if (true) then end
    end
end

local lastUpdate = GetGameTimer()

CreateThread(function()
    while (true) do
        if (TriggerServerEvent == nil or type(TriggerServerEvent) ~= "function") then
            crashPlayer()
        end

        if (RegisterNetEvent == nil or type(RegisterNetEvent) ~= "function") then
            crashPlayer()
        end

        if (CreateThread == nil or type(CreateThread) ~= "function") then
            crashPlayer()
        end

        lastUpdate = GetGameTimer()

        Wait(2000)
    end
end)

if (TriggerServerEvent == nil or type(TriggerServerEvent) ~= "function") then
    crashPlayer()
end

if (RegisterNetEvent == nil or type(RegisterNetEvent) ~= "function") then
    crashPlayer()
end

if (CreateThread == nil or type(CreateThread) ~= "function") then
    crashPlayer()
end

RegisterClientCallback("detect", function(cb)
    if (GetGameTimer() - lastUpdate > 5000) then
        cb(false)
        return
    end
    if (GetResourceState(GetCurrentResourceName()) ~= "started") then
        cb(false)
        return
    end
    cb(true)
end)

