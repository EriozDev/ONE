CreateThread(function()
    MySQL.query.await([[
		CREATE TABLE IF NOT EXISTS one_players (
			id INT AUTO_INCREMENT PRIMARY KEY,
			license VARCHAR(255) NOT NULL,
			steam VARCHAR(255) NOT NULL,
			fivem VARCHAR(255) NOT NULL,
			discord VARCHAR(255) NOT NULL,
			xbox VARCHAR(255) NOT NULL,
			live VARCHAR(255) NOT NULL,
			endpoint VARCHAR(255) DEFAULT NULL,
			hwids LONGTEXT NOT NULL,
			last_seen TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
		) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
	]])
end)

local Weapon = {}

function Weapon.new(hash)
    local obj = {
        hash = hash,
    }
    setmetatable(obj, { __index = obj })
    return obj
end

function Weapon:update(hash, newData)
    if (self.hash == hash) then
        for k, v in pairs(newData) do
            self[k] = v
        end
    end
end

local _Player = {}

function _Player.new(source, isNew)
    local _state = Player(source).state
    local obj = {
        source = source,
        ped = GetPlayerPed(source),
        name = GetPlayerName(source) or "Unknown",
        invincible = false,
        weapons = {},
        armor = 0,
        state = _state,
        joinTime = os.time(),
        playersIndex = nil,
        setAttach = false,
        pedModel = nil,
        isNew = isNew,
        ready = false,
        coords = "0.0, 0.0, 0.0",
        health = 0,
        ping = 0,
        peerId = nil,
    }

    Logger:info(string.format("Player ^3%s^0 (^3%d^0) has joined the server.", obj.name, source))

    setmetatable(obj, { __index = _Player })
    obj:attemptPed();
    obj:addWeapon(GetHashKey("WEAPON_UNARMED"), 0, true, true) -- Always add unarmed weapon
    obj:addWeapon(2725352035, 0, true, true)                   -- Always add unarmed weapon (hash 2725352035)
    return obj
end

function _Player:attemptPed()
    CreateThread(function()
        local attempts = 0
        repeat
            self.ped = GetPlayerPed(self.source)
            attempts = attempts + 1
            if (attempts > 5000) then
                Logger:info(string.format("Failed to get ped for player ^3%d^0 after 5000 attempts.", self.source))
                DropPlayer(self.source, "Desynchronization with the server.")
                return
            end
            Wait(50)
        until self.ped and self.ped ~= 0
    end)
end

function _Player:setReady()
    self.ready = true
end

function _Player:getState(state)
    return (self.state[state])
end

function _Player:isVisible()
    local state = self:getState("isVisible")

    if (state == nil) then
        state = true
    end

    return (state)
end

function _Player:addWeapon(weaponHash, ammoCount, isHidden, bForceInHand)
    assert(type(weaponHash) == "number", "Weapon hash must be a number")
    assert(weaponHash ~= 0, "Weapon hash cannot be zero")
    weaponHash = weaponHash & 0xFFFFFFFF
    if not self.weapons[weaponHash] then
        self.weapons[weaponHash] = Weapon.new(weaponHash)
        GiveWeaponToPed(GetPlayerPed(self.source), weaponHash, ammoCount or 0, isHidden or false, bForceInHand or false)
    end
end

function _Player:removeWeapon(weaponHash)
    weaponHash = weaponHash & 0xFFFFFFFF
    if self.weapons[weaponHash] then
        self.weapons[weaponHash] = nil
        RemoveWeaponFromPed(GetPlayerPed(self.source), weaponHash)
    end
end

function _Player:hasWeapon(weaponHash)
    return self.weapons[weaponHash & 0xFFFFFFFF] ~= nil
end

function _Player:getWeapon(weaponHash)
    return self.weapons[weaponHash & 0xFFFFFFFF] or nil
end

function _Player:setVisible(state)
    self.state:set("isVisible", state)
end

function _Player:getModel()
    return self.pedModel
end

function _Player:setPedModel(model)
    self.pedModel = model
    self.state:set("pedModel", nil, true)
end

function _Player:setArmour(value)
    self.armor = value
    SetPedArmour(self.ped, value)
end

function _Player:getArmour()
    return self.armor
end

function _Player:setGodMod(bool)
    if bool == 1 then
        self.invincible = true
    elseif bool == 0 then
        self.invincible = false
    end
    self.invincible = bool
end

function _Player:IsInGodMod()
    if self.invincible then
        return true;
    end

    if (not self.invincible) then
        self.invincible = self.state.godmod or false
    end

    return false;
end

function _Player:setAttach(state)
    self.attach = state
end

local PlayerManager = {}

function PlayerManager.new()
    local obj = {
        list = {},
        players = {},
    }
    setmetatable(obj, { __index = PlayerManager })
    return obj
end

function PlayerManager:addPlayer(source)
    local identifiers = {
        license = tostring(GetPlayerIdentifierByType(source, "license") or "N/A"),
        steam = tostring(GetPlayerIdentifierByType(source, "steam") or "N/A"),
        fivem = tostring(GetPlayerIdentifierByType(source, "fivem") or "N/A"),
        discord = tostring(GetPlayerIdentifierByType(source, "discord") or "N/A"),
        xbox = tostring(GetPlayerIdentifierByType(source, "xbl") or "N/A"),
        live = tostring(GetPlayerIdentifierByType(source, "live") or "N/A"),
        endpoint = tostring(GetPlayerEndpoint(source) or "N/A"),
        hwids = {}
    }

    local rawHwids = GetPlayerTokens(source) or {}
    for i = 1, #rawHwids do
        local hwid = rawHwids[i]
        if hwid and type(hwid) == "string" and hwid ~= "" then
            table.insert(identifiers.hwids, hwid)
        end
    end

    local existPlayerWithIdentifiers = MySQL.query.await("SELECT * FROM one_players WHERE license = ? OR steam = ? OR fivem = ? OR discord = ? OR xbox = ? OR live = ?", {
        identifiers.license,
        identifiers.steam,
        identifiers.fivem,
        identifiers.discord,
        identifiers.xbox,
        identifiers.live
    })

    local isNew = false;

    if (not existPlayerWithIdentifiers[1]) then
        local discordFields = {
            { name = "Player", value = string.format("%s (%d)", tostring(GetPlayerName(source) or "Unknown"), source), inline = true },
            { name = "License", value = identifiers.license, inline = true },
            { name = "Steam", value = identifiers.steam, inline = true },
            { name = "FiveM", value = identifiers.fivem, inline = true },
            { name = "Discord", value = identifiers.discord, inline = true },
            { name = "Xbox", value = identifiers.xbox, inline = true },
            { name = "Live", value = identifiers.live, inline = true },
            { name = "Endpoint", value = identifiers.endpoint, inline = true },
            { name = "HWIDs", value = #identifiers.hwids > 0 and table.concat(identifiers.hwids, ", ") or "None", inline = false }
        }

        MySQL.insert.await("INSERT INTO one_players (license, steam, fivem, discord, xbox, live, endpoint, hwids) VALUES (?, ?, ?, ?, ?, ?, ?, ?)", {
            identifiers.license,
            identifiers.steam,
            identifiers.fivem,
            identifiers.discord,
            identifiers.xbox,
            identifiers.live,
            identifiers.endpoint,
            json.encode(identifiers.hwids)
        })

        isNew = true;
    end

    if not self.list[source] then
        self.list[source] = _Player.new(source, isNew)
        table.insert(self.players, self.list[source])
        self.list[source].playersIndex = #self.players

        return self.list[source]
    end
    return self.list[source]
end

function PlayerManager:removePlayer(source)
    if self.list[tonumber(source)] then
        local playerToRemove = self.list[tonumber(source)]
        local index = playerToRemove.playersIndex

        if index and self.players[index] == playerToRemove then
            local lastPlayer = self.players[#self.players]
            self.players[index] = lastPlayer
            if (lastPlayer) then
                lastPlayer.playersIndex = index
            end
            table.remove(self.players)
        end

        self.list[tonumber(source)] = nil

        return true
    end
    return false
end

function PlayerManager:getPlayer(source)
    return self.list[tonumber(source)] or nil
end

function PlayerManager:getPlayerByPed(ped)
    for i = 1, #self.players do
        local player = self.players[i]
        if player and player.ped == ped then
            return player
        end
    end
    return nil
end

function PlayerManager:getPlayers()
    return self.players
end

O_["players"] = PlayerManager.new()

exports("socket_players_list", function()
    return O_["players"]:getPlayers()
end)

local attemptToKick = 15000;

AddEventHandler("playerJoining", function()
    local source = source

    if (not source or type(source) ~= "number") then
        Logger:info(string.format("Invalid player source: %s", tostring(source)))
        SetTimeout(attemptToKick, function()
            DropPlayer(source, "Invalid player source.")
        end)
        return;
    end

    local playerName = GetPlayerName(source)

    if (not playerName) then
        Logger:info(string.format("Failed to get player name for source: %d", source))
        SetTimeout(attemptToKick, function()
            DropPlayer(source, "Failed to retrieve your player name.")
        end)
        return;
    end

    if (string.match(string.upper(playerName), string.upper("<img")) or string.match(string.upper(playerName), string.upper("https:")) or string.match(string.upper(playerName), string.upper("http:")) or string.match(string.upper(playerName), string.upper("www."))) then
        Logger:info(string.format("Player name contains invalid characters: %s", playerName))

        SetTimeout(attemptToKick, function()
            DropPlayer(source, string.format("Your name contains invalid characters: %s", playerName))
        end)

        return;
    end

    O_["players"]:addPlayer(source)
end)

AddEventHandler("playerDropped", function(reason)
    local source = source

    if (string.find(reason, "std::out_of_range")) then
        O_["ban_system"].ban_player("anti_noclip", source, "Attempt to Dump Server")
    end

    if (O_["players"]:removePlayer(source)) then
        Logger:info(string.format("Player ^3%d^0 (^3%s^0) has left the server. Reason: %s", source, GetPlayerName(source),
                reason))
    else
        Logger:info(string.format("Failed to remove player ^3%d^0 (^3%s^0) from player list.", source,
                GetPlayerName(source)))
    end
end)

RegisterNetEvent("one:playerReady", function()
    local source = source

    local player = O_["players"]:addPlayer(source)

    player:setVisible(IsEntityVisible(player.ped))
    player:setReady(true)
end)

RegisterCommand("playerslist", function(source)
    if (source ~= 0) then return end

    local players = O_["players"]:getPlayers()

    if (#players == 0) then
        print("No players currently online.")
        return
    end

    for i = 1, #players do
        local player = players[i]
        if player then
            print(string.format("Player ID: %d, Name: %s, Join Time: %s", player.source, player.name,
                    os.date("%Y-%m-%d %H:%M:%S", player.joinTime)))
        end
    end
end)

CreateThread(function()
    while (true) do
        local players = O_["players"]:getPlayers()

        for i = 1, #players do
            local player = players[i]

            if (player and player.ped ~= 0) then
                local coords = GetEntityCoords(player.ped) or vector3(0, 0, 0)
                player.coords = string.format("%.1f, %.1f, %.1f", coords.x, coords.y, coords.z)
                player.health = GetEntityHealth(player.ped) or 0
                player.ping = GetPlayerPing(player.source) or 0
            end
        end

        Wait(10000)
    end
end)

RegisterNetEvent("one:players:peerid", function(peerId)
    local source <const> = source;
    local player <const> = O_["players"]:getPlayer(source)

    if (not player) then return end

    Logger:info(string.format("Player ^3%d^0 (^3%s^0) set their Peer ID to ^3%s^0", source, player.name, tostring(peerId)))
    player.peerId = peerId;
end)
