local BAN_MESSAGE = [[
ONE AntiCheat

You are permanently banned for cheating.
Ban ID: %s

If you think it's an error, contact server staff.
]]

local function generateBanId()
    local chars = "abcdefghijklmnopqrstuvwxyz0123456789"
    local banid = ""
    for i = 1, 24 do
        local r = math.random(#chars)
        banid = banid .. chars:sub(r, r)
    end
    return banid
end

local function getPlayerIdentifiersFull(src)
    local identifiers = {
        license = nil,
        license2 = nil,
        steam = nil,
        discord = nil,
        xbl = nil,
        live = nil,
        fivem = nil
    }

    for _, id in pairs(GetPlayerIdentifiers(src) or {}) do
        if id:find("license:") then identifiers.license = id end
        if id:find("license2:") then identifiers.license2 = id end
        if id:find("steam:") then identifiers.steam = id end
        if id:find("discord:") then identifiers.discord = id end
        if id:find("xbl:") then identifiers.xbl = id end
        if id:find("live:") then identifiers.live = id end
        if id:find("fivem:") then identifiers.fivem = id end
    end

    return identifiers
end

local function getPlayerTokensFull(src)
    local tokens = {}
    for i = 0, 5 do
        local token = GetPlayerToken(src, i)
        if token and token ~= "" then
            table.insert(tokens, token)
        end
    end
    return tokens
end

CreateThread(function()
    exports.oxmysql:execute([[
        CREATE TABLE IF NOT EXISTS one_bans (
            id INT AUTO_INCREMENT PRIMARY KEY,
            banid VARCHAR(24) NOT NULL UNIQUE,
            identifiers LONGTEXT NOT NULL,
            tokens LONGTEXT NOT NULL,
            ip VARCHAR(45) NOT NULL,
            reason TEXT NOT NULL,
            admin VARCHAR(64) NOT NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
end)

local function LogBan(src, name, license, reason, resource, banid)
    local date = os.date("%d/%m/%Y %H:%M:%S")
    local msg = ([[Ban Anticheat
%s

[A] %s [%s] (%s)
Méthode : %s
BanID : %s]]):format(
        date,
        name,
        src,
        license or "unknown",
        reason or "No reason",
        banid
    )
    LOG:send("bans", msg, true, "red")
end

local function LogUnban(banid)
    local date = os.date("%d/%m/%Y %H:%M:%S")
    local msg = ([[Ban Anticheat
%s
[U] Unban effectué | BanID : %s | By : CONSOLE]]):format(
        date,
        banid
    )
    LOG:send("bans", msg, true, "red")
end

local function LogBannedConnection(name, src, banid)
    local date = os.date("%d/%m/%Y %H:%M:%S")
    local msg = ([[Ban Anticheat
%s
%s [%s]
Tentative de connexion
BanID : %s]]):format(
        date,
        name,
        src,
        banid
    )
    LOG:send("bans", msg, true, "orange")
end

function ONE_BanPlayer(src, reason)
    local admin = "ONE Anticheat"
    local banid = generateBanId()
    local identifiers = getPlayerIdentifiersFull(src)
    local tokens = getPlayerTokensFull(src)
    local ip = GetPlayerEndpoint(src)
    local name = GetPlayerName(src)
    local mainId = identifiers.license or identifiers.steam or "unknown"

    exports.oxmysql:insert(
        "INSERT INTO one_bans (banid, identifiers, tokens, ip, reason, admin) VALUES (?, ?, ?, ?, ?, ?)",
        {
            banid,
            json.encode(identifiers),
            json.encode(tokens),
            ip,
            reason or "No reason",
            admin
        },
        function()
            LogBan(src, name, mainId, reason or "No reason", "ANTICHEAT", banid)
            DropPlayer(src, BAN_MESSAGE:format(banid))
        end
    )
end

function ONE_kickPlayer(src, reason)
    LogBan(src, GetPlayerName(src), GetPlayerIdentifierByType(src, 'license'), reason, "ANTICHEAT", 'kick')
    DropPlayer(src, reason)
end

AddEventHandler("playerConnecting", function(name, setKickReason, deferrals)
    deferrals.defer()
    Wait(0)

    local src = source
    if not src then
        deferrals.done()
        return
    end

    local playerIds = {}
    for _, id in pairs(GetPlayerIdentifiers(src) or {}) do
        playerIds[id] = true
    end

    local ip = GetPlayerEndpoint(src)

    exports.oxmysql:query(
        "SELECT banid, identifiers, ip FROM one_bans",
        {},
        function(result)
            if not result then
                deferrals.done()
                return
            end

            for _, ban in ipairs(result) do
                local bannedIds = json.decode(ban.identifiers) or {}

                if ban.ip == ip then
                    LogBannedConnection(name, src, ban.banid)
                    deferrals.done(BAN_MESSAGE:format(ban.banid))
                    return
                end

                for _, v in pairs(bannedIds) do
                    if v and playerIds[v] then
                        LogBannedConnection(name, src, ban.banid)
                        deferrals.done(BAN_MESSAGE:format(ban.banid))
                        return
                    end
                end
            end

            deferrals.done()
        end
    )
end)

AddEventHandler("playerJoining", function(src)
    local tokens = getPlayerTokensFull(src)
    if not tokens or #tokens == 0 then return end

    exports.oxmysql:query(
        "SELECT banid, tokens FROM one_bans",
        {},
        function(result)
            if not result then return end

            for _, ban in ipairs(result) do
                local bannedTokens = json.decode(ban.tokens) or {}

                for _, t in ipairs(tokens) do
                    for _, bt in ipairs(bannedTokens) do
                        if t == bt then
                            LogBannedConnection(GetPlayerName(src), src, ban.banid)
                            DropPlayer(src, BAN_MESSAGE:format(ban.banid))
                            return
                        end
                    end
                end
            end
        end
    )
end)

RegisterCommand("one_unban", function(src, args)
    if src ~= 0 then return end

    local banid = args[1]
    if not banid or #banid ~= 24 then
        print("[ONE] Invalid BanID")
        return
    end

    exports.oxmysql:execute(
        "DELETE FROM one_bans WHERE banid = ?",
        { banid },
        function(result)
            local affected = result and result.affectedRows or 0
            if affected > 0 then
                LogUnban(banid)
                print("[ONE] Unban success:", banid)
            else
                print("[ONE] BanID not found:", banid)
            end
        end
    )
end)
