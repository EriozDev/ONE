CreateThread(function()
    while (true) do
        local players = O_["players"]:getPlayers()

        for i = 1, #players do
            local player = players[i]

            if (player and player.ped ~= 0 and player:getState("pedModel") ~= nil) then
                player:setPedModel(player:getState("pedModel"))
            elseif (player and player.ped ~= 0) then
                local currentModel = GetEntityModel(player.ped)
                local objModel = player:getModel()

                if (currentModel ~= objModel and objModel ~= nil) then
                    ONE_BanPlayer(player.source, 'Ped Model')
                end
            end
        end

        Wait(2000)
    end
end)
