O_["anti_health"] = {
    lastHealth = nil,
    damaged = false,
}

O_["anti_health"].ChangeHealth = function(entity, health)
    if (GetEntityMaxHealth(entity) == 170 and health > 175) then
        health = 175
    elseif (GetEntityMaxHealth(entity) == 200 and health > 200) then
        health = 200
    end
    if DoesEntityExist(entity) then
        SetEntityHealth(entity, health)
        O_["anti_health"].lastHealth = health
    end
end

CreateThread(function()

    while (true) do
        local currentHealth = GetEntityHealth(PlayerPedId())

        if (currentHealth > 200) then
            TriggerServerEvent('ONE:health')
        end

        if (O_["anti_health"].lastHealth ~= nil  and currentHealth > 150 and currentHealth > O_["anti_health"].lastHealth) then
            TriggerServerEvent('ONE:health')
        end

        O_["anti_health"].lastHealth = GetEntityHealth(PlayerPedId())

        if (HasEntityBeenDamagedByAnyPed(PlayerPedId())) then
            if (not O_["anti_health"].damaged) then
                attemptsDetections.Add("anti_heal", 3000)
                if (attemptsDetections.Get("anti_heal").count >= 2) then
                    TriggerServerEvent('ONE:health')
                end
            end
        end

        Wait(2000)
    end
end)

AddEventHandler("entityDamaged", function(victim, culprit, weapon, baseDamage)
    if (victim == PlayerPedId()) then
        O_["anti_health"].damaged = true

        if (GetPlayerInvincible(PlayerId()) or GetPlayerInvincible_2(PlayerId())) then
            return
        end

        local currentHealth = GetEntityHealth(PlayerPedId())

        if (O_["anti_health"].lastHealth  and currentHealth >= O_["anti_health"].lastHealth or currentHealth >= 200) then
            TriggerServerEvent('ONE:health')
        end
    end
end)

O_["anti_health"].SetEntityHealth = function(entity, health)
    if (IsPedAPlayer(entity)) then
        O_["anti_health"].ChangeHealth(entity, health)
    else
        SetEntityHealth(entity, health)
    end
end

exports("anti_health", function()
    return O_["anti_health"]
end)
