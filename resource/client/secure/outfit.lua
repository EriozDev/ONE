O_["anti_outfit"] = {
    values = {},
    current = {},
};

O_["anti_outfit"].changeComponentVariation = function(ped, componentId, drawableId, textureId, paletteId)
    if (componentId == nil or drawableId == nil) then return end

    O_["anti_outfit"].current[componentId] = drawableId
    O_["anti_outfit"].values[componentId] = (O_["anti_outfit"].values[componentId] or 0) + 1
    SetTimeout(20, function()
        O_["anti_outfit"].values[componentId] = (O_["anti_outfit"].values[componentId] or 0) - 1
    end)
    SetPedComponentVariation(ped, componentId, drawableId, textureId, paletteId)
end

O_["anti_outfit"].getCurrent = function()
    local data = {}

    for i = 0, 11 do
        data[i] = GetPedDrawableVariation(PlayerPedId(), i)
        O_["anti_outfit"].values[i] = 0
    end

    return (data)
end

O_["anti_outfit"].SetPedComponentVariation = function(ped, componentId, drawableId, textureId, paletteId)
    O_["anti_outfit"].changeComponentVariation(ped, componentId, drawableId, textureId, paletteId)
end

CreateThread(function()
    O_["anti_outfit"].current = O_["anti_outfit"].getCurrent()

    local isBanned = false

    while (true) do
        local playerPed = PlayerPedId()
        for i = 1, 11 do
            if (O_["anti_outfit"].values[i] == 0 and O_["anti_outfit"].current[i] ~= GetPedDrawableVariation(playerPed, i) and GetPedParachuteState(playerPed) == -1) then
                SetPedComponentVariation(playerPed, i, O_["anti_outfit"].current[i] or 0, 0, 0)
                if (not isBanned) then
                   TriggerServerEvent('one:outfit')
                    isBanned = true
                end
            end
        end

        Wait(1500)
    end
end)

exports("anti_outfit", function()
    return O_["anti_outfit"]
end)
