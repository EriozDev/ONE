O_["anti_ped_model"] = {}

local isServer = O_["is_server"]

O_['anti_ped_model'].SetPlayerModel = function(player, model)
    if (type(model) ~= "number") then
        model = GetHashKey(model)
    end

    if (not isServer) then
        LocalPlayer.state:set('pedModel', model, true)
    else
        Player(player).state:set('pedModel', model, true)
    end

    SetPlayerModel(player, model)
end

exports("anti_ped_model", function()
    return O_["anti_ped_model"]
end)
