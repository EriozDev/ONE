local PlayerPedId <const> = PlayerPedId;
local PlayerId <const> = PlayerId;
local GetPlayerServerId <const> = GetPlayerServerId;
local IsPedArmed <const> = IsPedArmed;
local IsPedShooting <const> = IsPedShooting;
local GetSelectedPedWeapon <const> = GetSelectedPedWeapon;
local GetGameTimer <const> = GetGameTimer;
local GetWeapontypeGroup <const> = GetWeapontypeGroup;
local GetHashKey <const> = GetHashKey;
local TriggerServerEvent <const> = TriggerServerEvent;
local Wait <const> = Wait;

local lastShotTime = {};
local rapidFireWarnings = {};

local function getMaxFireRate(weaponHash)
    if (not weaponHash) then
        return 100;
    end

    return Config["config"]["weaponFireRate"][weaponHash] or 100;
end;

CreateThread(function()
    while true do

        local ped = PlayerPedId();
        local serverId = GetPlayerServerId(PlayerId());

        if IsPedArmed(ped, 7) and IsPedShooting(ped) then
            local weapon = GetSelectedPedWeapon(ped);
            local weaponGroup = GetWeapontypeGroup(weapon);

            if weaponGroup == GetHashKey("GROUP_MG") or weaponGroup == GetHashKey("GROUP_SMG") then
                goto continue;
            end;

            local currentTime = GetGameTimer();
            lastShotTime[serverId] = lastShotTime[serverId] or {};
            rapidFireWarnings[serverId] = rapidFireWarnings[serverId] or 0;

            local lastTime = lastShotTime[serverId][weapon];
            local maxFireRate = getMaxFireRate(weapon);

            if lastTime then
                local diff = currentTime - lastTime;

                if diff < maxFireRate then
                    rapidFireWarnings[serverId] = rapidFireWarnings[serverId] + 1;

                    if rapidFireWarnings[serverId] >= 5 then
                        TriggerServerEvent("one:rf", {
                            weapon = weapon,
                            maxFireRate = maxFireRate,
                            FireRate = diff,
                            Count = rapidFireWarnings[serverId]
                        });

                        rapidFireWarnings[serverId] = 0;
                    end;
                else
                    if rapidFireWarnings[serverId] > 0 then
                        rapidFireWarnings[serverId] = rapidFireWarnings[serverId] - 1;
                    end;
                end;
            end;

            lastShotTime[serverId][weapon] = currentTime;
        end;

        ::continue::
        Wait(500);
    end;
end);
