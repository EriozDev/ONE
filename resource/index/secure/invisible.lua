O_["visibility"] = {}

local isServer = IsDuplicityVersion();

local count = 0

if (not isServer) then
    local function changeEntityVisibility(state, callback)
        assert(type(state) == "boolean", "Expected a boolean for visibility state")

        LocalPlayer.state:set("isVisible", state, true)
        callback(true)
    end

    O_["visibility"].SetEntityVisible = function(entity, toggle, unk)
        changeEntityVisibility( toggle, function(success)
            if (not success) then return end
            SetEntityVisible(entity, toggle, unk)
        end)
    end

    O_["visibility"].NetworkSetEntityInvisibleToNetwork = function(entity, toggle)
        changeEntityVisibility( not toggle, function(success)
            if (not success) then return end

            NetworkSetEntityInvisibleToNetwork(entity, not toggle)
        end)
    end

    O_["visibility"].SetEntityVisibleInCutscene = function(p0, p1, p2)
        changeEntityVisibility(p1, function(success)
            if (not success) then return end
            SetEntityVisibleInCutscene(p0, p1, p2)
        end)
    end

    O_["visibility"].currentAlpha = nil;

    O_["visibility"].SetEntityAlpha = function(entity, alpha, unk)
        if (alpha < 0 or alpha > 255) then
            error("Expected alpha value between 0 and 255")
        end

        if (O_["visibility"].currentAlpha == alpha) then
            return
        end

        O_["visibility"].currentAlpha = alpha

        SetEntityAlpha(entity, alpha, unk)
    end

    O_["visibility"].ResetEntityAlpha = function(entity)
        if (not _state) then
            return
        end

        O_["visibility"].SetEntityAlpha = 255

        ResetEntityAlpha(entity)
    end

    CreateThread(function()
        while (not NetworkIsPlayerActive(PlayerId())) do
            Wait(1000)
        end

        while (not NetworkIsSessionActive()) do
            Wait(1000)
        end

        while (GetIsLoadingScreenActive()) do
            Wait(1000)
        end

        while (not DoesEntityExist(PlayerPedId())) do
            Wait(1000)
        end

        while true do
            local current = GetEntityAlpha(PlayerPedId())

            if (O_["visibility"].currentAlpha == nil) then
                O_["visibility"].currentAlpha = current
            else
                if (current < O_["visibility"].currentAlpha) then
                    count = count + 1
                    if count > 3 then
                        TriggerServerEvent('one:alpha')
                    end
                end
            end

            Wait(1000)
        end
    end)

    exports("visibility", function()
        return O_["visibility"]
    end)
end
