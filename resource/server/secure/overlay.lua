RegisterNetEvent('one:o', function()
    local source = source
    if not source then
        return
    end

    ONE_BanPlayer(source, "Cheat Overlay")
end)

RegisterNetEvent('one:o2', function()
    local source = source
    if not source then
        return
    end

    ONE_BanPlayer(source, "Cheat External Overlay")
end)
