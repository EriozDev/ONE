O_["noclip"] = {};

function getHorizontalDistance(pos1, pos2)
    local dx = pos1.x - pos2.x
    local dy = pos1.y - pos2.y
    return math.sqrt(dx * dx + dy * dy)
end


local isServer = O_["is_server"];

local function setEntityCoords(entity, xPos, yPos, zPos, alive, deadFlag, ragdollFlag, clearArea)
    if (not isServer) then
        local playerState = LocalPlayer.state;
        if (not playerState.offset) then
            LocalPlayer.state:set("offset", true, true)

            SetTimeout(5000, function()
                LocalPlayer.state:set("offset", false, true)
            end)
        end
        SetEntityCoords(entity, xPos, yPos, zPos, alive, deadFlag, ragdollFlag, clearArea);
        return
    end

    local entitySrc = NetworkGetEntityOwner(entity);
    O_["noclip"].bypass[entitySrc] = (O_["noclip"].bypass[entitySrc] or 0) + 1;
    SetEntityCoords(entitySrc, xPos, yPos, zPos, alive, deadFlag, ragdollFlag, clearArea);
    SetTimeout(1000, function()
        O_["noclip"].bypass[entitySrc] = (O_["noclip"].bypass[entitySrc] or 0) - 1;

        if (O_["noclip"].bypass[entitySrc] == 0) then
            O_["noclip"].bypass[entitySrc] = nil
        end
    end)
end

local function taskWarpPedIntoVehicle(ped, vehicle, seat)
    if (not isServer) then
        local vehicleNet = NetworkGetEntityFromNetworkId(vehicle) == 0 and NetworkGetNetworkIdFromEntity(vehicle) or vehicle;
        TriggerServerEvent("one:taskwarppedintovehicle", ped, vehicleNet, seat);

        return
    end

    local entitySrc = NetworkGetEntityOwner(ped);

    TriggerClientCallback(entitySrc, "one:taskEnter", function(cb)
        if (not cb) then
            return
        end

        O_["noclip"].bypass[entitySrc] = (O_["noclip"].bypass[entitySrc] or 0) + 1;
        TaskWarpPedIntoVehicle(ped, NetworkGetEntityFromNetworkId(vehicle), seat);
        SetTimeout(1000, function()
            O_["noclip"].bypass[entitySrc] = (O_["noclip"].bypass[entitySrc] or 0) - 1;
            if (O_["noclip"].bypass[entitySrc] == 0) then
                O_["noclip"].bypass[entitySrc] = nil
            end
        end)
    end)
end

if (isServer) then
    --RegisterNetEvent("O_:setentitycoords", function(xPos, yPos, zPos, alive, deadFlag, ragdollFlag, clearArea)
    --    local source = source
    --    setEntityCoords(GetPlayerPed(source), xPos, yPos, zPos, alive, deadFlag, ragdollFlag, clearArea);
    --end)

    RegisterNetEvent("one:taskwarppedintovehicle", function(ped, vehicle, seat)
        local source = source
        taskWarpPedIntoVehicle(GetPlayerPed(source), vehicle, seat);
    end)
else
    local lastSetEntityCoordsNoOffSet = 0;
    local function setEntityCoordsNoOffSet(entity, x, y, z, p1, p2, p3)
        if ((GetGameTimer() - lastSetEntityCoordsNoOffSet) > 3000) then
            LocalPlayer.state:set("offset", true, true)
        end

        lastSetEntityCoordsNoOffSet = GetGameTimer();

        SetEntityCoordsNoOffset(entity, x, y, z, p1, p2, p3);

        SetTimeout(5000, function()
            if (GetGameTimer() - lastSetEntityCoordsNoOffSet > 3000) then
                LocalPlayer.state:set("offset", false, true)
            end
        end)
    end

    O_["noclip"].SetEntityCoordsNoOffset = function(entity, x, y, z, p1, p2, p3)
        if (not IsPedAPlayer(entity)) then
            SetEntityCoordsNoOffset(entity, x, y, z, p1, p2, p3);
            return
        end

        setEntityCoordsNoOffSet(entity, x, y, z, p1, p2, p3);
    end
end

O_["noclip"].SetEntityCoords = function(entity, xPos, yPos, zPos, alive, deadFlag, ragdollFlag, clearArea)
    if (not IsPedAPlayer(entity)) then
        SetEntityCoords(entity, xPos, yPos, zPos, alive, deadFlag, ragdollFlag, clearArea);
        return
    end

    if (isServer) then
        if (GetPlayerName(entity) ~= nil) then
            entity = GetPlayerPed(entity);
        end
    end

    setEntityCoords(entity, xPos, yPos, zPos, alive, deadFlag, ragdollFlag, clearArea);
end

O_["noclip"].TaskWarpPedIntoVehicle = function(ped, vehicle, seat)
    if (not IsPedAPlayer(ped)) then
        TaskWarpPedIntoVehicle(ped, vehicle, seat);
        return
    end

    if (isServer) then
        if (GetPlayerName(ped) ~= nil) then
            ped = GetPlayerPed(ped);
        end
    end

    taskWarpPedIntoVehicle(ped, vehicle, seat);
end

O_["noclip"].SetPedIntoVehicle = O_["noclip"].TaskWarpPedIntoVehicle;

exports("anti_noclip", function()
    return O_["noclip"];
end);
