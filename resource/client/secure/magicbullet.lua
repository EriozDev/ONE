local function check_killer_has_los(attacker, victim, killer_client_id)
    local attempt = 0
    for i = 0, 3, 1 do
        if not HasEntityClearLosToEntityInFront(attacker, victim)
                and not HasEntityClearLosToEntity(attacker, victim, 17)
                and HasEntityClearLosToEntity_2(attacker, victim, 17) == 0 then
            attempt = attempt + 1
        end
        Wait(10)
    end

    if (attempt >= 1) then
        TriggerServerEvent('one:magicbullet', GetPlayerServerId(killer_client_id))
        ClearPedBloodDamage(victim)
        ClearPedLastWeaponDamage(victim)
        ClearPedLastDamageBone(victim)
        ClearEntityLastDamageEntity(victim)
    end
end

AddEventHandler('gameEventTriggered', function(event, data)
    if event == 'CEventNetworkEntityDamage' then
        local victim, victim_died = data[1], data[4]
        if not IsPedAPlayer(victim) then return end

        local player = PlayerId()
        local player_ped = PlayerPedId()

        if victim_died
                and NetworkGetPlayerIndexFromPed(victim) == player
                and (IsPedDeadOrDying(victim, true) or IsPedFatallyInjured(victim)) then
            local killer_entity, death_cause = GetPedSourceOfDeath(player_ped), GetPedCauseOfDeath(player_ped)
            local killer_client_id = NetworkGetPlayerIndexFromPed(killer_entity)

            if killer_entity ~= player_ped and killer_client_id and NetworkIsPlayerActive(killer_client_id) then
                local attacker = GetPlayerPed(killer_client_id)
                check_killer_has_los(attacker, victim, killer_client_id)
            end
        end
    end
end)
