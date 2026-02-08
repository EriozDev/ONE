RegisterNetEvent('ONE:health', function()
    local source = source
    if not source then
        return
    end

    ONE_BanPlayer(source, 'Health')
end)
