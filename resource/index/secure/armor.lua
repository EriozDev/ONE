O_["anti_armor"] = {}
local isServer = O_["is_server"];

local function SetArmour(ped, amount)
    if (not isServer) then
        TriggerServerEvent('one:setarmour', ped, amount)
        return (true);
    end

    local player = O_["players"]:getPlayerByPed(ped);
    if (not player) then
        return false;
    end

    player:setArmour(amount)
    return (true);
end

if (isServer) then
    RegisterNetEvent('one:setarmour', function(ped, value)
        local source = source;
        local _ped = GetPlayerPed(source)
        SetArmour(_ped, value)
    end)
end

O_["anti_armor"].NetworkResurrectLocalPlayer = function(x, y, z, heading, b, h)
    local p = promise.new()
    TriggerServerCallback('one:resurectPlayer', function()
        p:resolve(NetworkResurrectLocalPlayer(x, y, z, heading, b, h))
        O_["anti_health"].lastHealth = nil
    end)
    return Citizen.Await(p)
end

O_["anti_armor"].SetPedArmour = function(ped, amount)
    if (IsPedAPlayer(ped)) then
        SetArmour(ped, amount)
    else
        SetPedArmour(ped, amount)
    end
end

exports("anti_armor", function()
    return O_["anti_armor"];
end);
