O_["entities"] = {
    bypass = {},
    allowed  = {},
}

local isServer = O_["is_server"];

O_["entities"].CreateVehicle = function(modelHash, x, y, z, heading, isNetwork, netMissionEntity)
    return CreateVehicle(modelHash, x, y, z, heading, isNetwork, netMissionEntity)
end

O_["entities"].CreatePed = function(pedType, modelHash, x, y, z, heading, isNetwork, thisScriptCheck)
    return CreatePed(pedType, modelHash, x, y, z, heading, isNetwork, thisScriptCheck)
end

O_["entities"].CreateObject = function(modelHash, x, y, z, isNetwork, thisScriptCheck)
    return CreateObject(modelHash, x, y, z, isNetwork, thisScriptCheck)
end

if (isServer) then
    O_["entities"].CreateVehicleServerSetter = function(modelHash, type, x, y, z, h)
        return CreateVehicleServerSetter(modelHash, type, x, y, z, h)
    end
else
    O_["entities"].ClonePed = function(ped, heading, isNetwork, copyHeadBlendFlag )
        return ClonePed(ped, heading, isNetwork, copyHeadBlendFlag )
    end

    O_["entities"].ClonePedEx = function(ped, heading, isNetwork, bScriptHostPed, p4)
        return ClonePedEx(ped, heading, isNetwork, bScriptHostPed, p4)
    end

    CreateThread(function()
        while (true) do
            local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)

            if (vehicle ~= 0) then
                if (not NetworkGetEntityIsNetworked(vehicle)) then
                    DeleteEntity(vehicle)
                end
            end

            Wait(2000)
        end
    end)
end

exports("entities", function()
    return O_["entities"]
end)
