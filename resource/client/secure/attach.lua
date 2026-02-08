O_["anti_attach"] = {}

O_["anti_attach"].AttachEntityToEntity = function(entity1, entity2, boneIndex, xPos, yPos, zPos, xRot, yRot, zRot, p9, useSoftPinning, collision, isPed, rotationOrder, syncRot)
    if (not IsPedAPlayer(entity1)) then
        return AttachEntityToEntity(entity1, entity2, boneIndex, xPos, yPos, zPos, xRot, yRot, zRot, p9, useSoftPinning, collision, isPed, rotationOrder, syncRot)
    end

    local pedOwner = NetworkGetEntityOwner(entity1)

    local p = promize:new()

    TriggerServerCallback("one:attachentity", function(cb)
        if (cb) then
            p:resolve(AttachEntityToEntity(entity1, entity2, boneIndex, xPos, yPos, zPos, xRot, yRot, zRot, p9, useSoftPinning, collision, isPed, rotationOrder, syncRot))
        end
    end, pedOwner)

    return Citizen.Await(p)
end

O_["anti_attach"].DetachEntity = function(entity, dynamic, collision)
    if (not IsPedAPlayer(entity)) then
        return DetachEntity(entity, dynamic, collision)
    end

    local pedOwner = NetworkGetEntityOwner(entity)

    local p = promize:new()

    TriggerServerCallback("one:detachentity", function(cb)
        if (cb) then
            p:resolve(DetachEntity(entity, dynamic, collision))
        end
    end, pedOwner)

    return Citizen.Await(p)
end

exports("anti_attach", function()
    return O_["anti_attach"]
end)
