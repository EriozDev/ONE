O_["entities_check"] = {
    ePopulationType = {
        ["VEHICLE"] = {
            [7] = true,
            [8] = true
        },
        ["PED"] = {
            [7] = true,
        },
        ["OBJECT"] = {
            [0] = true,
            [1] = true,
            [2] = true,
            [3] = true,
            [4] = true,
            [5] = true,
            [6] = true,
            [7] = true,
            [8] = true,
            [9] = true,
        }
    },
    eType = {
        [1] = "PED",
        [2] = "VEHICLE",
        [3] = "OBJECT",
    }
}

AddEventHandler("entityCreating", function(entity)
    if (not DoesEntityExist(entity)) then
        return;
    end

    local model <const> = GetEntityModel(entity)
    local populationType <const> = GetEntityPopulationType(entity)
    local entityType <const> = GetEntityType(entity)
    local firstOwner <const> = NetworkGetFirstEntityOwner(entity)
    local eType <const> = O_["entities_check"].eType[entityType] or "UNKNOWN"

    if (entityType == 0 or model == 0) then
        CancelEvent();
        return;
    end

    if (entity == GetPlayerPed(firstOwner)) then
        return;
    end

    if (O_["entities_check"].ePopulationType[eType][populationType]) then
        local spawnAttempt = 0;
        local script = GetEntityScript(entity)

        while (not script and spawnAttempt < 10) do
            script = GetEntityScript(entity);

            spawnAttempt = spawnAttempt + 1;

            Wait(100);
        end

        if (spawnAttempt >= 10) then
            CancelEvent();
            return;
        end


        return;
    else
        local coords <const> = GetEntityCoords(entity)
        local ownerCoords <const> = GetEntityCoords(GetPlayerPed(firstOwner))
        local dx <const> = coords.x - ownerCoords.x
        local dy <const> = coords.y - ownerCoords.y
        local dz <const> = coords.z - ownerCoords.z
        local distance <const> = math.sqrt(dx * dx + dy * dy + dz * dz)

        if (distance < 9.0) then
            CancelEvent();
        end
    end
end)

SetRoutingBucketPopulationEnabled(0, true)

-- CreateThread(function()
--     if (not O_["feature_enabled"]("anti_vehicle_custom")) then
--         return
--     end
--
--     SetConvar("sv_filterRequestControl", 4)
--     SetConvar("onesync_population", "false")
--     SetConvar("sv_experimentalOneSyncPopulation", "false")
--     SetConvar("sv_entityLockdown", "strict")
-- end)
