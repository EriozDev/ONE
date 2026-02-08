LOG = {}

LOG.path = {
    { label = 'bans', webhook = Config.webhook },
}

LOG.colors = {
    vert   = 3066993,  -- green
    orange = 16753920, -- orange / jaune foncé
    rouge  = 16711680, -- vrai rouge clair
    violet = 10181046, -- purple
    gris   = 8421504   -- grey #808080
}

function LOG:send(label, message, embed, color)
    local webhook = nil

    for _, v in ipairs(self.path) do
        if v.label == label then
            webhook = v.webhook
            break
        end
    end

    if not webhook then
        print('[LOG] Aucun webhook trouvé pour le label : ' .. label)
        return
    end

    local data = {}

    if embed then
        local embedColor = self.colors[color] or self.colors.violet
        data.embeds = { {
                            description = "**" .. message .. "**",
                            color = embedColor,
                            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
                        } }
    else
        data.content = message
    end

    PerformHttpRequest(webhook, function(err, text, headers)
        if err ~= 204 then
        end
    end, 'POST', json.encode(data), { ['Content-Type'] = 'application/json' })
end
