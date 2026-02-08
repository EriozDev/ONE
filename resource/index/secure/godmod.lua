O_["anti_godmod"] = {}
local isServer = O_["is_server"]

O_["anti_godmod"].SetPlayerInvincible = function(playerSrc, toggle)
    if (not isServer) then
        local playerState = LocalPlayer.state
        playerState:set("godmod", toggle, false)
        TriggerServerEvent('one:setPlayerInvincible', playerSrc, toggle)
        return;
    end

    local player = O_["players"]:getPlayer(playerSrc)

    player:setGodMod(toggle)
end

if (isServer) then
    RegisterNetEvent('one:setPlayerInvincible', function(_playerSrc, toggle)
        local source = source
        if (not source) then return end

        local player = O_["players"]:getPlayer(source)

        player:setGodMod(toggle)
    end)
else
    O_["anti_godmod"].SetEntityInvincible = function(entity, toggle)
        if (IsPedAPlayer(entity)) then
            O_["anti_godmod"].SetPlayerInvincible(NetworkGetPlayerIndexFromPed(entity), toggle)
        else
            SetEntityInvincible(entity, toggle)
        end
    end
end

exports("anti_godmod", function()
    return O_["anti_godmod"];
end);
