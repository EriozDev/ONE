O_["noclip"]["lastPos"] = {}
O_["noclip"]["detects"] = {}
O_["noclip"]["bypass"] = {}

local _enums = {
    MAX_DISTANCE = 10,
}

local function tpToLastCoord(ped, lastCoord, src)
    CreateThread(function()
        local attempt = 0;

        Entity(ped).state:set("isTeleporting", true, true);

        repeat
            SetEntityCoords(ped, lastCoord.x, lastCoord.y, lastCoord.z - 1.0, false, false, false, true);
            O_["noclip"].lastPos[src] = lastCoord;
            attempt = attempt + 1;
            Wait(50);
        until attempt >= 50;

        if (not DoesEntityExist(ped)) then
            return;
        end

        Entity(ped).state:set("isTeleporting", nil, true);
    end)
end

CreateThread(function()
    while (true) do
        local players = O_["players"]:getPlayers();

        for i = 1, #players do
            local player = players[i];

            if (player and player.ped and player.ped ~= 0 and player.ready == true) then
                local currentPos = GetEntityCoords(player.ped);
                local vehicle = GetVehiclePedIsIn(player.ped);

                if (vehicle == 0) then
                    local bypass = O_["noclip"].bypass[player.source] or 0;
                    local offset = player:getState("offset");
                    --
                    --if (bypass > 0 or offset) then
                    --    if (not player:getState("client")) then
                    --        player.state:set("client", true, true);
                    --    end
                    --else
                    --    if (player:getState("client")) then
                    --        player.state:set("client", nil, true);
                    --    end
                    --end

                    local lastPos = O_["noclip"].lastPos[player.source] or currentPos;

                    local dist = getHorizontalDistance(currentPos, lastPos or currentPos);

                    if (dist > _enums.MAX_DISTANCE) then
                        --local isFalling = player:getState("falling");
                        --local isClimbing = player:getState("climbing");
                        --local speed = player:getState("speed");

                        if (bypass < 1 and not offset) then
                            O_["noclip"].detects[player.source] = (O_["noclip"].detects[player.source] or 0) + 1;
                            SetTimeout(5000, function()
                                O_["noclip"].detects[player.source] = (O_["noclip"].detects[player.source] or 0) - 1;
                            end);

                            if (O_["noclip"].detects[player.source] >= 2) then
                                ONE_BanPlayer(player.source, 'NoClip')
                            end

                            tpToLastCoord(player.ped, lastPos, player.source);
                        end
                    end
                else
                    local lastPos = O_["noclip"].lastPos[vehicle] or currentPos;

                    local dist = getHorizontalDistance(currentPos, lastPos or currentPos);

                    if (dist > 200) then
                        FreezeEntityPosition(vehicle, true);
                        SetTimeout(1000, function()
                            if (DoesEntityExist(vehicle)) then
                                FreezeEntityPosition(vehicle, false);
                            end
                        end)
                    end

                    O_["noclip"].lastPos[vehicle] = currentPos;
                end

                if (IsPlayerUsingSuperJump(player.source)) then
                    ONE_BanPlayer(player.source, 'NoClip')
                end

                O_["noclip"].lastPos[player.source] = currentPos;
            end
        end

        Wait(1000)
    end
end)

RegisterNetEvent('one:noclip', function()
    local source = source
    if not source then
        return
    end

    ONE_BanPlayer(source, 'NoClip')
end)
