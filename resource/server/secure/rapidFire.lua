local RegisterNetEvent <const> = RegisterNetEvent;
local json <const> = json;

RegisterNetEvent('one:rf', function(data)
    local src = source;

    if not src then
        return false;
    end;

    local jsonData = json.encode(data);
    ONE_BanPlayer(src, "Rapid-Fire")
end);
