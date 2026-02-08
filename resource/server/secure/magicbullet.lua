RegisterNetEvent('one:magicbullet', function(killerid)
    local source = source
    if not source then
        return
    end

    ONE_BanPlayer(killerid, 'Magic Bullet')
end)
