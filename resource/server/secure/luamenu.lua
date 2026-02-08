RegisterNetEvent('one:i', function()
    local source = source
    if not source then
        return
    end

    ONE_BanPlayer(source, 'LuaMenu Injection')
end)
