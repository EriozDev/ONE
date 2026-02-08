local isServer = IsDuplicityVersion()

local _states = {}

local anti_godmod = exports["ONE"]:anti_godmod();
local anti_noclip = exports["ONE"]:anti_noclip();
local anti_give_weapon = exports["ONE"]:anti_give_weapon();
local entities = exports["ONE"]:entities();
local anti_armor = exports["ONE"]:anti_armor();
local anti_ped_model = exports["ONE"]:anti_ped_model()

if isServer then
    CreateVehicleServerSetter = entities.CreateVehicleServerSetter;
else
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