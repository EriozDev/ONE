O_["vehicles"] = {
    colors = {},
    secondaryColors = {},
};

O_["vehicles"].SetVehicleCustomPrimaryColour = function(vehicle, r, g, b)
    if (O_["is_server"]) then
        return SetVehicleCustomPrimaryColour(vehicle, r, g, b)
    end

    if (not DoesEntityExist(vehicle) or not IsEntityAVehicle(vehicle)) then
        return
    end

    if (O_["vehicles"].colors[vehicle]) then
        O_["vehicles"].colors[vehicle] = {r, g, b}
    else
        local isInVehicle = GetVehiclePedIsIn(PlayerPedId(), false)

        if (isInVehicle ~= 0) then
            O_["vehicles"].colors[vehicle] = {r, g, b}
        end
    end

    return SetVehicleCustomPrimaryColour(vehicle, r, g, b)
end

O_["vehicles"].SetVehicleCustomSecondaryColour = function(vehicle, r, g, b)
    if (O_["is_server"]) then
        return SetVehicleCustomSecondaryColour(vehicle, r, g, b)
    end

    if (not DoesEntityExist(vehicle) or not IsEntityAVehicle(vehicle)) then
        return
    end

    if (O_["vehicles"].secondaryColors[vehicle]) then
        O_["vehicles"].secondaryColors[vehicle] = {r, g, b}
    else
        local isInVehicle = GetVehiclePedIsIn(PlayerPedId(), false)

        if (isInVehicle ~= 0) then
            O_["vehicles"].secondaryColors[vehicle] = {r, g, b}
        end
    end

    return SetVehicleCustomSecondaryColour(vehicle, r, g, b)
end

O_["vehicles"].SetVehicleColours = function(vehicle, colorPrimary, colorSecondary)
    if (O_["is_server"]) then
        return SetVehicleColours(vehicle, colorPrimary, colorSecondary)
    end

    if (not DoesEntityExist(vehicle) or not IsEntityAVehicle(vehicle)) then
        return
    end

    SetVehicleColours(vehicle, colorPrimary, colorSecondary)

    local r, g, b = GetVehicleCustomPrimaryColour(vehicle)
    local sr, sg, sb = GetVehicleCustomSecondaryColour(vehicle)

    O_["vehicles"].colors[vehicle] = {r, g, b}
    O_["vehicles"].secondaryColors[vehicle] = {sr, sg, sb}
end

RegisterCommand("colors", function()
    O_["vehicles"].SetVehicleColours(GetVehiclePedIsIn(PlayerPedId()), 0 , 0)
end)

exports("anti_custom_vehicle", function()
    return O_["vehicles"]
end)
