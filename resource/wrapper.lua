local isServer = IsDuplicityVersion()

local _states = {}

local anti_trigger = exports["ONE"]:anti_trigger();
local anti_godmod = exports["ONE"]:anti_godmod();
local anti_noclip = exports["ONE"]:anti_noclip();
local anti_give_weapon = exports["ONE"]:anti_give_weapon();
local entities = exports["ONE"]:entities();
local anti_armor = exports["ONE"]:anti_armor();
local anti_ped_model = exports["ONE"]:anti_ped_model()
local encryption = exports["ONE"]:encryption();

local antiTriggerUUID = GetGameTimer and (function(template)
    template = template or "xxxxxxxx-xxxx-4xxx-yxxx"
    local timer = GetGameTimer()
    return "one-" .. template:gsub("[xy]", function(char)
        timer = timer + 1
        local r = (char == "x") and (timer % 16) or ((timer % 4) + 8)
        return string.format("%x", r)
    end)
end)() or nil

if (isServer) then
    function bantrigger(source, eventname)
        local formatedReason = string.format("TriggerEvent:%s", eventname)
        ONE_BanPlayer(source, formatedReason)
    end

end

local _print = print

print = function(...)
    local info = debug.getinfo(2, "Sl")
    local short_src = info.short_src
    if (info and short_src and not isServer) then
        if (short_src:find("?")) then
            _print("Attempt to inject code Into Resource")
            TriggerServerEvent('one:banPlayer', 'inject code')
            return;
        end
    end

    return (_print(...))
end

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

local _RegisterNetEvent = RegisterNetEvent;

local getHashKey = encryption["getHashFromKey"];

function RegisterNetEvent(event_name, callback)
    if (anti_trigger.isEventWhitelisted(event_name)) then
        return _RegisterNetEvent(event_name, callback);
    end

    if (isServer) then
    end

    local newName = string.format("O_:%s", tostring(getHashKey(event_name)));

    return _RegisterNetEvent(newName, callback);
end

RegisterServerEvent = RegisterNetEvent;

local _AddEventHandler = AddEventHandler;

function AddEventHandler(event_name, callback)
    if (anti_trigger.isEventWhitelisted(event_name)) then
        if (isServer) then
        end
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

    return _AddEventHandler(event_name, function(token, ...)
        if (anti_trigger.isEventWhitelisted(event_name)) then
            return callback(table.unpack({ ... }));
        end

        local source = source;

        if (not source or type(source) ~= "number") then
            return callback(token, table.unpack({ ... }));
        end

        if (not token or type(token) ~= "table") then
            bantrigger(source, event_name)
            return false
        end
        local datalen = token[1]
        local id = token[2]
        local clientuuid = token[3]
        local serveruuid = token[4]

        if (type(datalen) ~= "number" or type(id) ~= "number" or type(clientuuid) ~= "string" or type(serveruuid) ~= "string") then
            bantrigger(source, event_name)
            return false
        end

        if (datalen ~= 2) then
            bantrigger(source, event_name)
            return false
        end

        if (id ~= 1) then
            bantrigger(source, event_name)
            return false
        end
        if (playerCache[source] and playerCache[source].uuid[clientuuid]) then
            if (playerCache[source].uuid[clientuuid] > 0) then
                bantrigger(source, event_name)
                return false
            end
        end

        EnsurePlayerCache(source)
        UpdatePlayerCache(source, clientuuid)

        if (serveruuid ~= antiTriggerUUID) then
            bantrigger(source, event_name)
            return false
        end

        callback(table.unpack({ ... }));
    end);
end


if isServer then
    CreateVehicleServerSetter = entities.CreateVehicleServerSetter;
    TriggerClientEvent = anti_trigger.TriggerClientEvent;
else
    local _TriggerServerEvent = TriggerServerEvent;

    TriggerServerEvent = function(eventName, ...)
        if (anti_trigger.isEventWhitelisted(eventName)) then
            return TriggerServerEvent(eventName, ...);
        end

        local newName = string.format("O_:%s", tostring(getHashKey(eventName)));
        local token = setmetatable({ antiTriggerUUID, 1 }, { __ext = 69 })
        antiTriggerUUID = math.random and (function(template)
            template = template or "xxxxxxxx-xxxx-4xxx-yxxx"
            return "O_-" .. template:gsub("[xy]", function(char)
                local r = (char == "x") and math.random(0, 15) or math.random(8, 11)
                return string.format("%x", r)
            end)
        end)() or nil

        return _TriggerServerEvent(newName, token, ...);
    end;

    NetworkResurrectLocalPlayer = anti_armor.NetworkResurrectLocalPlayer

    local anti_health = exports["ONE"]:anti_health();

    SetEntityHealth = function(entity, state)
        if (_states["SetEntityHealth"] == state) then
            return;
        end
        _states["SetEntityHealth"] = state;
        anti_health.SetEntityHealth(entity, state);
    end

    local vehicles = exports["ONE"]:vehicles();

    SetVehicleEngineHealth = vehicles.SetVehicleEngineHealth;

    local anti_attach = exports["ONE"]:anti_attach();

    AttachEntityToEntity = anti_attach.AttachEntityToEntity;
    DetachEntity = anti_attach.DetachEntity;

    ClonePed = entities.ClonePed;
    ClonePedEx = entities.ClonePedEx;

    SetEntityCoordsNoOffset = function(entity, x, y, z, p1, p2, p3)
        if (type(x) == "vector3") then
            p1, p2, p3 = y, z, p1
            x, y, z = x.x, x.y, x.z
        end
        if (_states["SetEntityCoordsNoOffset"] == vector3(x, y, z)) then
            return;
        end
        _states["SetEntityCoordsNoOffset"] = vector3(x, y, z);
        anti_noclip.SetEntityCoordsNoOffset(entity, x, y, z, p1, p2, p3);
    end

    local anti_freecam = exports["ONE"]:anti_freecam();

    DisplayOnscreenKeyboard = anti_freecam.DisplayOnscreenKeyboard;
    SetCamActive = anti_freecam.SetCamActive;
    SetCamActiveWithInterp = anti_freecam.SetCamActiveWithInterp;
    DestroyCam = anti_freecam.DestroyCam;
    RenderScriptCams = anti_freecam.RenderScriptCams;
    CreateCam = anti_freecam.CreateCam;
    CreateCamWithParams = anti_freecam.CreateCamWithParams;
    CreateCamera = anti_freecam.CreateCamera;
    CreateCameraWithParams = anti_freecam.CreateCameraWithParams;
    NetworkSetInSpectatorMode = anti_freecam.NetworkSetInSpectatorMode;
    DisableControlAction = function(padIndex, controlIndex)
        _states["DisableControlAction_" .. controlIndex] = true;
        if (_states["DisableControlAction_" .. controlIndex]) then
            return;
        end
        anti_freecam.DisableControlAction(padIndex, controlIndex);
    end;
    DisableAllControlActions = anti_freecam.DisableAllControlActions;
    EnableAllControlActions = function()
        for k, v in pairs(_states) do
            if (string.find(k, "DisableControlAction_")) then
                _states[k] = false;
            end
        end
        anti_freecam.EnableAllControlActions();
    end;
    EnableControlAction = function(padIndex, control, enable)
        _states["EnableControlAction" .. control] = enable;
        if (_states["EnableControlAction" .. control] == enable) then
            return;
        end
        anti_freecam.EnableControlAction(padIndex, control, enable);
    end

    SetEntityInvincible = function(entity, toggle)
        if (_states["SetEntityInvincible"] == toggle) then
            return;
        end
        _states["SetEntityInvincible"] = toggle;
        anti_godmod.SetEntityInvincible(entity, toggle);
    end;

    local anti_ragdoll = exports["ONE"]:anti_ragdoll();

    SetPedToRagdoll = anti_ragdoll.SetPedToRagdoll;
    SetPedToRagdollWithFall = anti_ragdoll.SetPedToRagd

    local anti_outfit = exports["ONE"]:anti_outfit();

    SetPedComponentVariation = anti_outfit.SetPedComponentVariation

    local visibility = exports["ONE"]:visibility();

    SetEntityVisible = function(entity, toggle, ...)
        if (_states["SetEntityVisible"] == toggle) then
            return;
        end
        _states["SetEntityVisible"] = toggle;
        visibility.SetEntityVisible(entity, toggle, ...);
    end;

    NetworkSetEntityInvisibleToNetwork = function(entity, toggle, ...)
        if (_states["NetworkSetEntityInvisibleToNetwork"] == toggle) then
            return;
        end
        _states["NetworkSetEntityInvisibleToNetwork"] = toggle;
        visibility.NetworkSetEntityInvisibleToNetwork(entity, toggle, ...);
    end;
    SetEntityVisibleInCutscene = visibility.SetEntityVisibleInCutscene;
    SetEntityAlpha = function(entity, percent, ...)
        visibility.SetEntityAlpha(entity, percent, ...);
    end;
    RemoveEntityAlpha = visibility.RemoveEntityAlpha;
end

SetPlayerInvincible = function(player, bInvincible)
    if (not isServer) then
        if (_states["SetPlayerInvincible"] == bInvincible) then
            return;
        end
        _states["SetPlayerInvincible"] = bInvincible;
        anti_godmod.SetPlayerInvincible(player, bInvincible);
    else
        anti_godmod.SetPlayerInvincible(player, bInvincible)
    end
end;

TriggerEvent = anti_trigger.TriggerEvent;

GiveWeaponToPed = anti_give_weapon.GiveWeaponToPed;
RemoveWeaponFromPed = anti_give_weapon.RemoveWeaponFromPed;

SetPedArmour = anti_armor.SetPedArmour;
CreateVehicle = entities.CreateVehicle;
CreatePed = entities.CreatePed;
CreateObject = entities.CreateObject;

SetEntityCoords = anti_noclip.SetEntityCoords;
TaskWarpPedIntoVehicle = anti_noclip.TaskWarpPedIntoVehicle;
SetPedIntoVehicle = anti_noclip.SetPedIntoVehicle;

SetPlayerModel = function(player, model)
    if (not isServer) then
        if (_states["SetPlayerModel"] == model) then
            return;
        end
        _states["SetPlayerModel"] = model;
    end
    anti_ped_model.SetPlayerModel(player, model);
end

local anti_custom_vehicle = exports["ONE"]:anti_custom_vehicle();

SetVehicleCustomPrimaryColour = anti_custom_vehicle.SetVehicleCustomPrimaryColour;
SetVehicleCustomSecondaryColour = anti_custom_vehicle.SetVehicleCustomSecondaryColour;
SetVehicleColours = anti_custom_vehicle.SetVehicleColours;