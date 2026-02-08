RegisterNetEvent('one:outfit', function()
    local source = source
    if not source then
        return
    end

    ONE_BanPlayer(source, 'Change Clothes')
end)
