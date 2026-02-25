local isServer = O_["is_server"];

local antiTriggerUUID = math.random and (function(template)
    template = template or "xxxxxxxx-xxxx-4xxx-yxxx"
    return template:gsub("[xy]", function(char)
        local r = (char == "x") and math.random(0, 15) or math.random(8, 11)
        return string.format("%x", r)
    end)
end)() or nil

do
    local orig_extend_get = msgpack.extend_get
    msgpack.extend_clear(69)
    msgpack.extend_get = function(extType)
        if extType == 69 then
            return nil
        end
        return orig_extend_get(extType)
    end

    local customExtension = {
        __ext = 69,
        __pack = function(obj, extType)
            if type(obj) == "table" and extType == 69 then
                return msgpack.pack({ #obj, 1, obj[1] })
            end
            return 0
        end,
        __unpack = function(data)
            if not isServer then
                return 0
            end

            local unpacked = msgpack.unpack(data)

            if unpacked[2] == 1 then
                return { unpacked[1], unpacked[2], unpacked[3], antiTriggerUUID }
            end
            return 0
        end,
        __metatable = "nil",
        __tostring = function() return "nil" end,
        __call = function(self, ...)
            local instance = {}
            local uuid = antiTriggerUUID
            return setmetatable(instance, {
                __index = self,
                __ext = 69,
                __pack = self.__pack,
                __unpack = self.__unpack,
                __metatable = self.__metatable,
                __tostring = self.__tostring,
                __len = function() return uuid end
            })
        end
    }

    local customExtensionProxy = setmetatable({}, customExtension)
    msgpack.extend(customExtension)
end

local playerCache = {}

local function ResetPlayerCache(src)
    playerCache[src] = playerCache[src] or {}
    playerCache[src].count = 0
    playerCache[src].uuid = {}
end

local function EnsurePlayerCache(src)
    if not playerCache[src] then
        playerCache[src] = {}
        ResetPlayerCache(src)
    end
end

local function UpdatePlayerCache(src, uuid)
    if not playerCache[src] then return end
    playerCache[src].uuid = playerCache[src].uuid or {}
    local cur = playerCache[src].uuid[uuid] or 0
    if (playerCache[src].count or 0) > 1000 then
        ResetPlayerCache(src)
    end
    playerCache[src].uuid[uuid] = cur + 1
    playerCache[src].count = (playerCache[src].count or 0) + 1
end

O_["anti_trigger"] = {
    whitelist = {
        ["gameEventTriggered"] = true,
        ["onClientResourceStart"] = true,
        ["onClientResourceStop"] = true,
        ["onResourceStart"] = true,
        ["onResourceStarting"] = true,
        ["onResourceStop"] = true,
        ["playerConnecting"] = true,
        ["playerDropped"] = true,
        ["populationPedCreating"] = true,
        ["rconCommand"] = true,
        ["entityCreated"] = true,
        ["entityCreating"] = true,
        ["entityRemoved"] = true,
        ["onResourceListRefresh"] = true,
        ["onServerResourceStart"] = true,
        ["onServerResourceStop"] = true,
        ["playerEnteredScope"] = true,
        ["playerJoining"] = true,
        ["onPlayerJoining"] = true,
        ["playerLeftScope"] = true,
        ["ptFxEvent"] = true,
        ["removeAllWeaponsEvent"] = true,
        ["startProjectileEvent"] = true,
        ["weaponDamageEvent"] = true,
        ["CEventName"] = true,
        ["entityDamaged"] = true,
        ["mumbleConnected"] = true,
        ["mumbleDisconnected"] = true,
        ["__cfx_nui:exit"] = true,
        ["__cfx_internal:commandFallback"] = true,
        ["giveWeaponEvent"] = true,
        ["RemoveWeaponEvent"] = true,
        ["explosionEvent"] = true,
        ["onPlayerDropped"] = true,
        ["fireEvent"] = true,
        ["vehicleComponentControlEvent"] = true,
        ["playerSpawned"] = true,
    }
};

O_["anti_trigger"].isEventWhitelisted = function(event_name)
    if (O_["anti_trigger"].whitelist[event_name] or string.find(event_name, "__cfx") or string.find(event_name, "export") or GlobalState[event_name] or GetResourceKvpString(string.format("O__whitelisted_event_%s", event_name)) == "true") then
        return (true)
    end
end

local _RegisterNetEvent = RegisterNetEvent;
function RegisterNetEvent(event_name, callback)
    if (O_["anti_trigger"].isEventWhitelisted(event_name)) then
        return _RegisterNetEvent(event_name, callback);
    end

    local newName = string.format("O_:%s", tostring(getHashKey(event_name)));

    return _RegisterNetEvent(newName, callback);
end
RegisterServerEvent = RegisterNetEvent;

local _AddEventHandler = AddEventHandler;
function AddEventHandler(event_name, callback)
    if (O_["anti_trigger"].isEventWhitelisted(event_name)) then
        return _AddEventHandler(event_name, callback);
    end

    if (not string.find(event_name, "O_")) then
        event_name = string.format("O_:%s", tostring(getHashKey(event_name)));
    end

    if (not isServer) then
        return _AddEventHandler(event_name, function(encrypted_nonce, ...)
            return callback(encrypted_nonce, table.unpack({ ... }));
        end);
    end

    return _AddEventHandler(event_name, function(encrypted_nonce, ...)
        local source = source;

        if (not source or type(source) ~= "number") then
            return callback(table.unpack({ ... }));
        end

        local response = O_["anti_trigger"].CheckPlayer(event_name, source, encrypted_nonce);

        if (not response) then
            return;
        end

        callback(table.unpack({ ... }));
    end);
end

local _TriggerEvent = TriggerEvent;
O_["anti_trigger"].TriggerEvent = function(event_name, ...)
    if (O_["anti_trigger"].isEventWhitelisted(event_name)) then
        return _TriggerEvent(event_name, ...);
    end

    local newName = string.format("O_:%s", tostring(getHashKey(event_name)));

    return _TriggerEvent(newName, ...);
end
TriggerEvent = O_["anti_trigger"].TriggerEvent;

if (isServer) then
    local function kick(src, event, reason)
        O_["ban_system"].ban_player("anti_trigger", src, string.format("%s (%s)", reason, event))
        local reasonFormated = string.format("TriggerEvent:%s", event)
        ONE_BanPlayer(src, reasonFormated)
        return false
    end

    O_["anti_trigger"].CheckPlayer = function(event_name, player_source, token)
        if type(player_source) ~= "number" then return true end

        if (not token or type(token) ~= "table") then
            return false
        end
        local datalen = token[1]
        local id = token[2]
        local clientuuid = token[3]
        local serveruuid = token[4]

        if (datalen ~= 2) then
            return false
        end

        if (id ~= 1) then
            return false
        end
        if (playerCache[player_source] and playerCache[player_source].uuid[clientuuid]) then
            return false
        end

        EnsurePlayerCache(player_source)
        UpdatePlayerCache(player_source, clientuuid)

        if (serveruuid ~= antiTriggerUUID) then
            return false
        end

        return true
    end

    AddEventHandler("playerDropped", function(reason)
        local src = source
        playerCache[src] = nil
    end)

    local _TriggerClientEvent = TriggerClientEvent;

    O_["anti_trigger"].TriggerClientEvent = function(event_name, ...)
        if (O_["anti_trigger"].isEventWhitelisted(event_name)) then
            return _TriggerClientEvent(event_name, ...);
        end

        local newName = string.format("O_:%s", tostring(getHashKey(event_name)));

        return _TriggerClientEvent(newName, ...);
    end

    TriggerClientEvent = O_["anti_trigger"].TriggerClientEvent;
else
    local _TriggerServerEvent = TriggerServerEvent;

    O_["anti_trigger"].TriggerServerEvent = function(eventName, ...)
        local newName = string.format("O_:%s", tostring(getHashKey(eventName)));
        local token = setmetatable({ antiTriggerUUID, 1 }, { __ext = 69 })
        antiTriggerUUID = math.random and (function(template)
            template = template or "xxxxxxxx-xxxx-4xxx-yxxx"
            return template:gsub("[xy]", function(char)
                local r = (char == "x") and math.random(0, 15) or math.random(8, 11)
                return string.format("%x", r)
            end)
        end)() or nil
        return _TriggerServerEvent(newName, token, ...);
    end

    TriggerServerEvent = O_["anti_trigger"].TriggerServerEvent;
end

exports("anti_trigger", function()
    return (O_["anti_trigger"]);
end);
