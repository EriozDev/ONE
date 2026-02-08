RegisterNetEvent('one:sM', function()
    local src = source;

    if not src then
        return false;
    end;

    ONE_BanPlayer(src, "Silent Aim")
end)