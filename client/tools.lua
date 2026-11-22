--[[
    w_adminmenu — Client Admin Tools
    Noclip, God Mode, Invisibility, Coords HUD, Safe Teleport, Spectate, Spawning & Cleanup.
]]

AdminTools = {
    noclip    = false,
    godmode   = false,
    invisible = false,
    coordsHud = false,
    spectating = nil,
}

local function notify(msg, kind)
    lib.notify({ description = msg, type = kind or 'inform' })
end

local function loadModel(hash)
    if not IsModelValid(hash) then return false end
    RequestModel(hash)
    local timeout = GetGameTimer() + 5000
    while not HasModelLoaded(hash) and GetGameTimer() < timeout do
        Wait(25)
    end
    return HasModelLoaded(hash)
end

-- Safe teleport (loads collision & resolves ground Z when z <= 0.1)
function AdminTools.TeleportTo(x, y, z, heading)
    local ped = PlayerPedId()
    local entity = ped
    if IsPedOnMount(ped) then
        entity = GetMount(ped)
    elseif IsPedInAnyVehicle(ped, false) then
        entity = GetVehiclePedIsIn(ped, false)
    end

    local targetZ = tonumber(z) or 0.0
    if targetZ == 0.0 then
        -- Probe ground height from top down
        for probe = 250.0, -50.0, -25.0 do
            SetEntityCoordsNoOffset(entity, x, y, probe, false, false, false)
            RequestCollisionAtCoord(x, y, probe)
            Wait(40)
            local found, groundZ = GetGroundZAndNormalFor_3dCoord(x, y, probe)
            if found and groundZ ~= 0.0 then
                targetZ = groundZ + 1.0
                break
            end
        end
        if targetZ == 0.0 then targetZ = 100.0 end
    end

    SetEntityCoordsNoOffset(entity, x, y, targetZ, false, false, false)
    if heading then SetEntityHeading(entity, tonumber(heading) or 0.0) end
end

function AdminTools.TeleportToWaypoint()
    if not IsWaypointActive() then
        notify(locale('no_waypoint'), 'warning')
        return
    end
    local wp = GetWaypointCoords()
    AdminTools.TeleportTo(wp.x, wp.y, 0.0)
    notify(locale('teleported'), 'success')
end

-- Noclip (camera-aligned RedM flight)
local function camDirection()
    local rot = GetGameplayCamRot(2)
    local radZ = math.rad(rot.z)
    local radX = math.rad(rot.x)
    local cosX = math.abs(math.cos(radX))
    return vec3(-math.sin(radZ) * cosX, math.cos(radZ) * cosX, math.sin(radX))
end

function AdminTools.ToggleNoclip()
    AdminTools.noclip = not AdminTools.noclip
    local ped = PlayerPedId()

    if AdminTools.noclip then
        notify(locale('noclip_on'), 'success')
        lib.showTextUI(locale('noclip_hint'))

        CreateThread(function()
            local entity = ped
            if IsPedOnMount(ped) then entity = GetMount(ped)
            elseif IsPedInAnyVehicle(ped, false) then entity = GetVehiclePedIsIn(ped, false) end

            FreezeEntityPosition(entity, true)
            SetEntityCollision(entity, false, false)
            SetEntityInvincible(entity, true)
            if not AdminTools.invisible then
                SetEntityVisible(entity, false)
            end

            while AdminTools.noclip do
                Wait(0)
                local pos = GetEntityCoords(entity)
                local dir = camDirection()
                local rot = GetGameplayCamRot(2)
                local speed = (Config.Noclip and Config.Noclip.speed) or 0.85

                if IsDisabledControlPressed(0, 0x8FFC75D6) then -- Left Shift
                    speed = speed * ((Config.Noclip and Config.Noclip.fastMult) or 3.0)
                elseif IsDisabledControlPressed(0, 0xDB096B85) then -- Left Ctrl
                    speed = speed * ((Config.Noclip and Config.Noclip.slowMult) or 0.25)
                end

                local dx, dy, dz = 0.0, 0.0, 0.0
                -- W / S
                if IsDisabledControlPressed(0, 0x8FD015D8) then
                    dx = dx + dir.x * speed
                    dy = dy + dir.y * speed
                    dz = dz + dir.z * speed
                end
                if IsDisabledControlPressed(0, 0xD27782E3) then
                    dx = dx - dir.x * speed
                    dy = dy - dir.y * speed
                    dz = dz - dir.z * speed
                end
                -- A / D (strafe)
                local rightX, rightY = dir.y, -dir.x
                if IsDisabledControlPressed(0, 0x7065027D) then -- A
                    dx = dx - rightX * speed
                    dy = dy - rightY * speed
                end
                if IsDisabledControlPressed(0, 0xB4E465B4) then -- D
                    dx = dx + rightX * speed
                    dy = dy + rightY * speed
                end
                -- Q / E (up / down)
                if IsDisabledControlPressed(0, 0xDE794E3E) then -- Q
                    dz = dz + speed * 0.75
                end
                if IsDisabledControlPressed(0, 0xCEFD9220) then -- E
                    dz = dz - speed * 0.75
                end

                SetEntityCoordsNoOffset(entity, pos.x + dx, pos.y + dy, pos.z + dz, true, true, true)
                SetEntityHeading(entity, rot.z)
            end

            FreezeEntityPosition(entity, false)
            SetEntityCollision(entity, true, true)
            SetEntityInvincible(entity, AdminTools.godmode)
            SetEntityVisible(entity, not AdminTools.invisible)
            if not AdminTools.coordsHud then lib.hideTextUI() end
        end)
    else
        notify(locale('noclip_off'), 'inform')
    end
end

-- God Mode
function AdminTools.ToggleGodMode()
    AdminTools.godmode = not AdminTools.godmode
    local ped = PlayerPedId()
    SetEntityInvincible(ped, AdminTools.godmode)
    SetPlayerInvincible(PlayerId(), AdminTools.godmode)

    if AdminTools.godmode then
        SetEntityHealth(ped, GetEntityMaxHealth(ped))
        Citizen.InvokeNative(0xC6258F41D86676E0, ped, 0, 100) -- Health Core
        Citizen.InvokeNative(0xC6258F41D86676E0, ped, 1, 100) -- Stamina Core
        notify(locale('god_on'), 'success')
    else
        notify(locale('god_off'), 'inform')
    end
end

-- Invisibility
function AdminTools.ToggleInvisible()
    AdminTools.invisible = not AdminTools.invisible
    SetEntityVisible(PlayerPedId(), not AdminTools.invisible)
    notify(locale(AdminTools.invisible and 'invis_on' or 'invis_off'), AdminTools.invisible and 'success' or 'inform')
end

-- Live Coords HUD
function AdminTools.ToggleCoordsHud()
    AdminTools.coordsHud = not AdminTools.coordsHud
    if not AdminTools.coordsHud then
        if not AdminTools.noclip then lib.hideTextUI() end
        return
    end

    CreateThread(function()
        while AdminTools.coordsHud do
            local ped = PlayerPedId()
            local c = GetEntityCoords(ped)
            local h = GetEntityHeading(ped)
            lib.showTextUI(('X: %.2f  |  Y: %.2f  |  Z: %.2f  |  H: %.2f'):format(c.x, c.y, c.z, h))
            Wait(200)
        end
    end)
end

-- Spawn Horse or Vehicle
function AdminTools.SpawnEntity(modelName, kind)
    local hash = type(modelName) == 'number' and modelName or joaat(modelName)
    if not loadModel(hash) then
        notify(locale('spawn_invalid', tostring(modelName)), 'error')
        return
    end

    local ped = PlayerPedId()
    local pos = GetEntityCoords(ped)
    local h = GetEntityHeading(ped)
    local fwd = GetEntityForwardVector(ped)
    local sx, sy, sz = pos.x + fwd.x * 3.0, pos.y + fwd.y * 3.0, pos.z

    if kind == 'vehicle' or IsModelAVehicle(hash) then
        local veh = CreateVehicle(hash, sx, sy, sz, h, true, false, false, false)
        if veh and veh ~= 0 then
            SetEntityAsMissionEntity(veh, true, true)
            SetPedIntoVehicle(ped, veh, -1)
            notify(locale('spawned', tostring(modelName)), 'success')
        end
    else
        local ent = CreatePed(hash, sx, sy, sz, h, true, true, true, true)
        if ent and ent ~= 0 then
            Citizen.InvokeNative(0x283978A15512B2FE, ent, true) -- _SET_RANDOM_OUTFIT_VARIATION
            SetEntityAsMissionEntity(ent, true, true)
            notify(locale('spawned', tostring(modelName)), 'success')
        end
    end

    SetModelAsNoLongerNeeded(hash)
end

-- Delete closest horse or vehicle
function AdminTools.DeleteNearby()
    local ped = PlayerPedId()
    local pos = GetEntityCoords(ped)
    local target = nil

    if IsPedInAnyVehicle(ped, false) then
        target = GetVehiclePedIsIn(ped, false)
    elseif IsPedOnMount(ped) then
        target = GetMount(ped)
    else
        local bestDist = 8.0
        for _, veh in ipairs(GetGamePool('CVehicle')) do
            local d = #(GetEntityCoords(veh) - pos)
            if d < bestDist then bestDist, target = d, veh end
        end
        for _, p in ipairs(GetGamePool('CPed')) do
            if p ~= ped and not IsPedAPlayer(p) and Citizen.InvokeNative(0x772A1969F649E902, GetEntityModel(p)) then
                local d = #(GetEntityCoords(p) - pos)
                if d < bestDist then bestDist, target = d, p end
            end
        end
    end

    if target and DoesEntityExist(target) then
        NetworkRequestControlOfEntity(target)
        Wait(100)
        SetEntityAsMissionEntity(target, true, true)
        DeleteEntity(target)
        notify(locale('deleted_entity'), 'success')
    else
        notify(locale('nothing_nearby'), 'warning')
    end
end

-- Spectate toggle
function AdminTools.ToggleSpectate(targetServerId, coords)
    if AdminTools.spectating == targetServerId or not targetServerId then
        NetworkSetInSpectatorMode(false, PlayerPedId())
        AdminTools.spectating = nil
        notify(locale('spectate_off'), 'inform')
        return
    end

    if coords then
        RequestCollisionAtCoord(coords.x, coords.y, coords.z)
    end
    local targetPlayer = GetPlayerFromServerId(targetServerId)
    local targetPed = targetPlayer ~= -1 and GetPlayerPed(targetPlayer) or 0
    if targetPed and targetPed ~= 0 and targetPed ~= PlayerPedId() then
        NetworkSetInSpectatorMode(true, targetPed)
        AdminTools.spectating = targetServerId
        notify(locale('spectate_on', tostring(targetServerId)), 'success')
    else
        notify(locale('player_offline'), 'error')
    end
end

-- Server-driven net events
RegisterNetEvent(WAdminMenu.NET.TELEPORT, function(x, y, z, h)
    AdminTools.TeleportTo(x, y, z, h)
    notify(locale('teleported'), 'success')
end)

RegisterNetEvent(WAdminMenu.NET.FREEZE, function(state)
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, state == true)
    notify(locale(state and 'frozen_on' or 'frozen_off'), state and 'warning' or 'success')
end)

RegisterNetEvent(WAdminMenu.NET.HEAL, function()
    local ped = PlayerPedId()
    if IsEntityDead(ped) and GetResourceState('w_creators') == 'started' then
        local c = GetEntityCoords(ped)
        pcall(function() exports.w_creators:Resurrect(c, GetEntityHeading(ped), 'admin') end)
    end
    SetEntityHealth(ped, GetEntityMaxHealth(ped))
    Citizen.InvokeNative(0xC6258F41D86676E0, ped, 0, 100)
    Citizen.InvokeNative(0xC6258F41D86676E0, ped, 1, 100)
    notify(locale('healed'), 'success')
end)

RegisterNetEvent(WAdminMenu.NET.SPECTATE, function(tid, coords)
    AdminTools.ToggleSpectate(tid, coords)
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if AdminTools.noclip or AdminTools.coordsHud then
        AdminTools.noclip = false
        AdminTools.coordsHud = false
        pcall(lib.hideTextUI)
    end
    if AdminTools.spectating then
        NetworkSetInSpectatorMode(false, PlayerPedId())
    end
    local ped = PlayerPedId()
    if ped and ped ~= 0 then
        FreezeEntityPosition(ped, false)
        SetEntityCollision(ped, true, true)
        SetEntityVisible(ped, true)
        SetEntityInvincible(ped, false)
    end
end)
