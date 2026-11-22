--[[
    w_adminmenu — Client Menu UI (100% w_lib native interfaces)
    Uses lib.registerContext, lib.showContext, lib.inputDialog, lib.alertDialog, lib.notify, lib.setClipboard.
]]

local function notify(msg, kind)
    lib.notify({ description = msg, type = kind or 'inform' })
end

local function buildStaticMenus()
    -- Main Menu
    lib.registerContext({
        id = WAdminMenu.MENU.MAIN,
        title = locale('menu_title'),
        options = {
            {
                title = locale('cat_self'),
                description = locale('cat_self_desc'),
                icon = 'shield-halved',
                menu = WAdminMenu.MENU.SELF,
            },
            {
                title = locale('cat_players'),
                description = locale('cat_players_desc'),
                icon = 'users',
                event = WAdminMenu.EV.OPEN_PLAYERS,
            },
            {
                title = locale('cat_world'),
                description = locale('cat_world_desc'),
                icon = 'globe',
                menu = WAdminMenu.MENU.WORLD,
            },
            {
                title = locale('cat_dev'),
                description = locale('cat_dev_desc'),
                icon = 'code',
                menu = WAdminMenu.MENU.DEV,
            },
        },
    })

    -- Self / Admin Tools
    lib.registerContext({
        id = WAdminMenu.MENU.SELF,
        title = locale('cat_self'),
        menu = WAdminMenu.MENU.MAIN,
        options = {
            { title = locale('self_noclip'),    description = locale('self_noclip_desc'),    icon = 'feather',       event = WAdminMenu.EV.SELF_ACT, args = 'noclip' },
            { title = locale('self_god'),       description = locale('self_god_desc'),       icon = 'heart-pulse',   event = WAdminMenu.EV.SELF_ACT, args = 'god' },
            { title = locale('self_invis'),     description = locale('self_invis_desc'),     icon = 'eye-slash',     event = WAdminMenu.EV.SELF_ACT, args = 'invis' },
            { title = locale('self_heal'),      description = locale('self_heal_desc'),      icon = 'kit-medical',   event = WAdminMenu.EV.SELF_ACT, args = 'heal' },
            { title = locale('self_tpm'),       description = locale('self_tpm_desc'),       icon = 'location-dot',  event = WAdminMenu.EV.SELF_ACT, args = 'tpm' },
            { title = locale('self_tp_coords'), description = locale('self_tp_coords_desc'), icon = 'compass',       event = WAdminMenu.EV.SELF_ACT, args = 'tp_coords' },
            { title = locale('self_tp_town'),   description = locale('self_tp_town_desc'),   icon = 'map-pin',       menu  = WAdminMenu.MENU.TOWNS },
            { title = locale('self_spawn'),     description = locale('self_spawn_desc'),     icon = 'horse',         menu  = WAdminMenu.MENU.SPAWN },
            { title = locale('self_del_near'),  description = locale('self_del_near_desc'),  icon = 'trash',         event = WAdminMenu.EV.SELF_ACT, args = 'del_near' },
        },
    })

    -- Towns Submenu
    local townOpts = {}
    for i = 1, #Config.Towns do
        local t = Config.Towns[i]
        townOpts[#townOpts + 1] = {
            title = t.label,
            icon = 'map-pin',
            event = WAdminMenu.EV.TP_TOWN,
            args = i,
        }
    end
    lib.registerContext({
        id = WAdminMenu.MENU.TOWNS,
        title = locale('self_tp_town'),
        menu = WAdminMenu.MENU.SELF,
        options = townOpts,
    })

    -- Spawn Submenu
    local spawnOpts = {
        {
            title = locale('spawn_custom'),
            description = locale('spawn_custom_desc'),
            icon = 'keyboard',
            event = WAdminMenu.EV.SPAWN_ENTITY,
            args = { custom = true },
        },
    }
    for i = 1, #Config.SpawnPresets do
        local s = Config.SpawnPresets[i]
        spawnOpts[#spawnOpts + 1] = {
            title = s.label,
            description = s.model,
            icon = s.kind == 'vehicle' and 'wagon-covered' or 'horse',
            event = WAdminMenu.EV.SPAWN_ENTITY,
            args = { model = s.model, kind = s.kind },
        }
    end
    lib.registerContext({
        id = WAdminMenu.MENU.SPAWN,
        title = locale('self_spawn'),
        menu = WAdminMenu.MENU.SELF,
        options = spawnOpts,
    })

    -- World & Server Menu
    lib.registerContext({
        id = WAdminMenu.MENU.WORLD,
        title = locale('cat_world'),
        menu = WAdminMenu.MENU.MAIN,
        options = {
            { title = locale('world_announce'),    description = locale('world_announce_desc'),    icon = 'bullhorn',     event = WAdminMenu.EV.WORLD_ACT, args = 'announce' },
            { title = locale('world_weather'),     description = locale('world_weather_desc'),     icon = 'cloud-sun',    menu  = WAdminMenu.MENU.WEATHERS },
            { title = locale('world_time'),        description = locale('world_time_desc'),        icon = 'clock',        event = WAdminMenu.EV.WORLD_ACT, args = 'time' },
            { title = locale('world_freeze_time'), description = locale('world_freeze_time_desc'), icon = 'snowflake',    event = WAdminMenu.EV.WORLD_ACT, args = 'freeze_time' },
            { title = locale('world_dyn_weather'), description = locale('world_dyn_weather_desc'), icon = 'wind',         event = WAdminMenu.EV.WORLD_ACT, args = 'dynamic_weather' },
            { title = locale('world_blackout'),    description = locale('world_blackout_desc'),    icon = 'moon',         event = WAdminMenu.EV.WORLD_ACT, args = 'blackout' },
            { title = locale('world_bans'),        description = locale('world_bans_desc'),        icon = 'ban',          event = WAdminMenu.EV.OPEN_BANS },
        },
    })

    -- Weather Presets
    local weatherOpts = {}
    for i = 1, #Config.Weathers do
        local wName = Config.Weathers[i]
        weatherOpts[#weatherOpts + 1] = {
            title = wName,
            icon = 'cloud',
            event = WAdminMenu.EV.SET_WEATHER,
            args = wName,
        }
    end
    lib.registerContext({
        id = WAdminMenu.MENU.WEATHERS,
        title = locale('world_weather'),
        menu = WAdminMenu.MENU.WORLD,
        options = weatherOpts,
    })

    -- Developer Tools
    lib.registerContext({
        id = WAdminMenu.MENU.DEV,
        title = locale('cat_dev'),
        menu = WAdminMenu.MENU.MAIN,
        options = {
            { title = locale('dev_coords_hud'), description = locale('dev_coords_hud_desc'), icon = 'crosshairs', event = WAdminMenu.EV.DEV_ACT, args = 'coords_hud' },
            { title = locale('dev_copy_vec3'),  icon = 'copy', event = WAdminMenu.EV.DEV_ACT, args = 'copy_vec3' },
            { title = locale('dev_copy_vec4'),  icon = 'copy', event = WAdminMenu.EV.DEV_ACT, args = 'copy_vec4' },
            { title = locale('dev_copy_tbl'),   icon = 'copy', event = WAdminMenu.EV.DEV_ACT, args = 'copy_tbl' },
        },
    })
end

local function openAdminMenu()
    local allowed = lib.callback.await(WAdminMenu.CB.CAN_OPEN, false)
    if not allowed then
        notify(locale('no_permission'), 'error')
        return
    end
    buildStaticMenus()
    lib.showContext(WAdminMenu.MENU.MAIN)
end

-- Self actions
AddEventHandler(WAdminMenu.EV.SELF_ACT, function(action)
    if action == 'noclip' then
        AdminTools.ToggleNoclip()
    elseif action == 'god' then
        AdminTools.ToggleGodMode()
    elseif action == 'invis' then
        AdminTools.ToggleInvisible()
    elseif action == 'heal' then
        local ok = lib.callback.await(WAdminMenu.CB.SELF_HEAL, false)
        if not ok then notify(locale('no_permission'), 'error') end
    elseif action == 'tpm' then
        AdminTools.TeleportToWaypoint()
    elseif action == 'tp_coords' then
        local input = lib.inputDialog(locale('self_tp_coords'), {
            { type = 'number', label = locale('lbl_x'), required = true },
            { type = 'number', label = locale('lbl_y'), required = true },
            { type = 'number', label = locale('lbl_z'), default = 0 },
        })
        if not input then return end
        AdminTools.TeleportTo(tonumber(input[1]) or 0, tonumber(input[2]) or 0, tonumber(input[3]) or 0)
        notify(locale('teleported'), 'success')
    elseif action == 'del_near' then
        AdminTools.DeleteNearby()
    end
end)

AddEventHandler(WAdminMenu.EV.TP_TOWN, function(idx)
    local t = Config.Towns[tonumber(idx) or 0]
    if not t then return end
    AdminTools.TeleportTo(t.coords.x, t.coords.y, t.coords.z, t.coords.w)
    notify(locale('teleported'), 'success')
end)

AddEventHandler(WAdminMenu.EV.SPAWN_ENTITY, function(args)
    if type(args) ~= 'table' then return end
    if args.custom then
        local input = lib.inputDialog(locale('spawn_custom'), {
            { type = 'input', label = locale('lbl_model'), required = true },
            {
                type = 'select',
                label = locale('lbl_kind'),
                default = 'ped',
                options = {
                    { value = 'ped', label = 'Horse / Ped' },
                    { value = 'vehicle', label = 'Wagon / Vehicle' },
                },
            },
        })
        if not input then return end
        AdminTools.SpawnEntity(input[1], input[2])
    else
        AdminTools.SpawnEntity(args.model, args.kind)
    end
end)

-- Online Players list
AddEventHandler(WAdminMenu.EV.OPEN_PLAYERS, function()
    local players = lib.callback.await(WAdminMenu.CB.GET_PLAYERS, false)
    if not players then
        notify(locale('no_permission'), 'error')
        return
    end

    local opts = {}
    if #players == 0 then
        opts[1] = { title = locale('players_empty'), disabled = true }
    else
        for i = 1, #players do
            local p = players[i]
            opts[#opts + 1] = {
                title = ('[%d] %s'):format(p.id, p.name),
                description = locale('player_entry_desc', p.citizenid, p.job, p.grade, p.cash),
                icon = 'user',
                event = WAdminMenu.EV.OPEN_PLAYER,
                args = p.id,
            }
        end
    end

    lib.registerContext({
        id = WAdminMenu.MENU.PLAYERS,
        title = locale('players_title', #players),
        menu = WAdminMenu.MENU.MAIN,
        options = opts,
    })
    lib.showContext(WAdminMenu.MENU.PLAYERS)
end)

-- Single Player Action Submenu
AddEventHandler(WAdminMenu.EV.OPEN_PLAYER, function(targetId)
    local info = lib.callback.await(WAdminMenu.CB.PLAYER_INFO, false, targetId)
    if not info then
        notify(locale('player_offline'), 'error')
        return
    end

    lib.registerContext({
        id = WAdminMenu.MENU.PLAYER_ACT,
        title = ('[%d] %s'):format(info.id, info.name),
        menu = WAdminMenu.MENU.PLAYERS,
        options = {
            {
                title = locale('p_info'),
                icon = 'id-card',
                readOnly = true,
                metadata = {
                    { label = 'Account',    value = info.account },
                    { label = 'Citizen ID', value = info.citizenid },
                    { label = 'Job',        value = info.job },
                    { label = 'Gang',       value = info.gang },
                    { label = 'Cash',       value = '$' .. info.cash },
                    { label = 'Bank',       value = '$' .. info.bank },
                },
            },
            { title = locale('p_heal'),      icon = 'kit-medical',  event = WAdminMenu.EV.PLAYER_ACT, args = { id = info.id, name = info.name, action = 'heal' } },
            { title = locale('p_goto'),      icon = 'location-dot', event = WAdminMenu.EV.PLAYER_ACT, args = { id = info.id, name = info.name, action = 'goto' } },
            { title = locale('p_bring'),     icon = 'person-arrow-down-to-line', event = WAdminMenu.EV.PLAYER_ACT, args = { id = info.id, name = info.name, action = 'bring' } },
            { title = locale('p_spectate'),  icon = 'eye',          event = WAdminMenu.EV.PLAYER_ACT, args = { id = info.id, name = info.name, action = 'spectate' } },
            { title = locale('p_freeze'),    icon = 'snowflake',    event = WAdminMenu.EV.PLAYER_ACT, args = { id = info.id, name = info.name, action = 'freeze' } },
            { title = locale('p_inv'),       icon = 'briefcase',    event = WAdminMenu.EV.PLAYER_ACT, args = { id = info.id, name = info.name, action = 'open_inv' } },
            { title = locale('p_give_item'), icon = 'box-open',     event = WAdminMenu.EV.PLAYER_ACT, args = { id = info.id, name = info.name, action = 'give_item' } },
            { title = locale('p_money'),     icon = 'dollar-sign',  event = WAdminMenu.EV.PLAYER_ACT, args = { id = info.id, name = info.name, action = 'money' } },
            { title = locale('p_set_job'),   icon = 'briefcase',    event = WAdminMenu.EV.PLAYER_ACT, args = { id = info.id, name = info.name, action = 'set_job' } },
            { title = locale('p_set_gang'),  icon = 'users-gear',   event = WAdminMenu.EV.PLAYER_ACT, args = { id = info.id, name = info.name, action = 'set_gang' } },
            { title = locale('p_kick'),      icon = 'door-open',    event = WAdminMenu.EV.PLAYER_ACT, args = { id = info.id, name = info.name, action = 'kick' } },
            { title = locale('p_ban'),       icon = 'ban',          event = WAdminMenu.EV.PLAYER_ACT, args = { id = info.id, name = info.name, action = 'ban' } },
        },
    })
    lib.showContext(WAdminMenu.MENU.PLAYER_ACT)
end)

AddEventHandler(WAdminMenu.EV.PLAYER_ACT, function(args)
    if type(args) ~= 'table' then return end
    local id, act, name = args.id, args.action, args.name or tostring(args.id)
    local payload = {}

    if act == 'give_item' then
        local input = lib.inputDialog(locale('p_give_item'), {
            { type = 'input',  label = locale('lbl_item'), required = true },
            { type = 'number', label = locale('lbl_amount'), default = 1, min = 1, required = true },
        })
        if not input then return end
        payload = { item = input[1], amount = input[2] }

    elseif act == 'money' then
        local input = lib.inputDialog(locale('p_money'), {
            {
                type = 'select',
                label = locale('lbl_account'),
                default = 'cash',
                options = {
                    { value = 'cash', label = 'Cash' },
                    { value = 'bank', label = 'Bank' },
                },
            },
            {
                type = 'select',
                label = locale('lbl_operation'),
                default = 'add',
                options = {
                    { value = 'add',    label = 'Add' },
                    { value = 'remove', label = 'Remove' },
                    { value = 'set',    label = 'Set' },
                },
            },
            { type = 'number', label = locale('lbl_amount'), min = 0, required = true },
        })
        if not input then return end
        payload = { account = input[1], operation = input[2], amount = input[3] }

    elseif act == 'set_job' then
        local input = lib.inputDialog(locale('p_set_job'), {
            { type = 'input',  label = locale('lbl_job'), required = true },
            { type = 'number', label = locale('lbl_grade'), default = 0, min = 0, required = true },
        })
        if not input then return end
        payload = { job = input[1], grade = input[2] }

    elseif act == 'set_gang' then
        local input = lib.inputDialog(locale('p_set_gang'), {
            { type = 'input',  label = locale('lbl_gang'), required = true },
            { type = 'number', label = locale('lbl_grade'), default = 0, min = 0, required = true },
        })
        if not input then return end
        payload = { gang = input[1], grade = input[2] }

    elseif act == 'kick' then
        local input = lib.inputDialog(locale('p_kick'), {
            { type = 'input', label = locale('lbl_reason'), required = true },
        })
        if not input then return end
        local confirm = lib.alertDialog({
            header = locale('p_kick'),
            content = locale('kick_confirm_body', name, input[1]),
            cancel = true,
            labels = { confirm = locale('confirm'), cancel = locale('cancel') },
        })
        if confirm ~= 'confirm' then return end
        payload = { reason = input[1] }

    elseif act == 'ban' then
        local input = lib.inputDialog(locale('p_ban'), {
            { type = 'input',  label = locale('lbl_reason'), required = true },
            { type = 'number', label = locale('lbl_minutes'), default = 0, min = 0, required = true },
        })
        if not input then return end
        local durLabel = (tonumber(input[2]) or 0) == 0 and locale('ban_permanent') or (tostring(input[2]) .. ' min')
        local confirm = lib.alertDialog({
            header = locale('p_ban'),
            content = locale('ban_confirm_body', name, durLabel, input[1]),
            cancel = true,
            labels = { confirm = locale('confirm'), cancel = locale('cancel') },
        })
        if confirm ~= 'confirm' then return end
        payload = { reason = input[1], minutes = input[2] }
    end

    local ok, detail = lib.callback.await(WAdminMenu.CB.PLAYER_ACTION, false, act, id, payload)
    if ok then
        notify(locale('action_done'), 'success')
    else
        notify(locale('action_failed', tostring(detail or 'error')), 'error')
    end
end)

-- World actions
AddEventHandler(WAdminMenu.EV.WORLD_ACT, function(action)
    local payload = {}

    if action == 'announce' then
        local input = lib.inputDialog(locale('world_announce'), {
            { type = 'input',    label = locale('lbl_title'), default = 'Announcement', required = true },
            { type = 'textarea', label = locale('lbl_message'), required = true },
            { type = 'number',   label = locale('lbl_seconds'), default = 10, min = 3, max = 120, required = true },
        })
        if not input then return end
        payload = { title = input[1], message = input[2], seconds = input[3] }

    elseif action == 'time' then
        local input = lib.inputDialog(locale('world_time'), {
            { type = 'number', label = locale('lbl_hour'),   default = 12, min = 0, max = 23, required = true },
            { type = 'number', label = locale('lbl_minute'), default = 0,  min = 0, max = 59, required = true },
        })
        if not input then return end
        payload = { hour = input[1], minute = input[2] }
    end

    local ok, err = lib.callback.await(WAdminMenu.CB.WORLD_ACTION, false, action, payload)
    if ok then
        notify(locale('action_done'), 'success')
    else
        notify(err == 'weathersync_missing' and locale('weathersync_missing') or locale('action_failed', tostring(err)), 'error')
    end
end)

AddEventHandler(WAdminMenu.EV.SET_WEATHER, function(weatherName)
    local ok, err = lib.callback.await(WAdminMenu.CB.WORLD_ACTION, false, 'weather', { weather = weatherName })
    if ok then
        notify(locale('action_done'), 'success')
    else
        notify(err == 'weathersync_missing' and locale('weathersync_missing') or locale('action_failed', tostring(err)), 'error')
    end
end)

-- Active Bans
AddEventHandler(WAdminMenu.EV.OPEN_BANS, function()
    local bans = lib.callback.await(WAdminMenu.CB.GET_BANS, false)
    if not bans then
        notify(locale('no_permission'), 'error')
        return
    end

    local opts = {}
    if #bans == 0 then
        opts[1] = { title = locale('bans_empty'), disabled = true }
    else
        for i = 1, #bans do
            local b = bans[i]
            local exp = b.expire >= 2147483647 and locale('ban_permanent') or tostring(b.expire)
            opts[#opts + 1] = {
                title = ('#%d · %s'):format(b.id, b.name),
                description = ('%s · By: %s · %s'):format(b.reason, b.bannedby, exp),
                icon = 'ban',
                event = WAdminMenu.EV.UNBAN_PROMPT,
                args = b,
            }
        end
    end

    lib.registerContext({
        id = WAdminMenu.MENU.BANS,
        title = locale('bans_title', #bans),
        menu = WAdminMenu.MENU.WORLD,
        options = opts,
    })
    lib.showContext(WAdminMenu.MENU.BANS)
end)

AddEventHandler(WAdminMenu.EV.UNBAN_PROMPT, function(ban)
    if type(ban) ~= 'table' or not ban.id then return end
    local confirm = lib.alertDialog({
        header = locale('unban_confirm_title', ban.id),
        content = locale('unban_confirm_body', ban.name or 'Unknown', ban.reason or ''),
        cancel = true,
        labels = { confirm = locale('confirm'), cancel = locale('cancel') },
    })
    if confirm ~= 'confirm' then return end

    local ok, err = lib.callback.await(WAdminMenu.CB.UNBAN, false, ban.id)
    if ok then
        notify(locale('unbanned', ban.id), 'success')
    else
        notify(locale('action_failed', tostring(err)), 'error')
    end
end)

-- Developer Tools
AddEventHandler(WAdminMenu.EV.DEV_ACT, function(action)
    if action == 'coords_hud' then
        AdminTools.ToggleCoordsHud()
        return
    end

    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local h = GetEntityHeading(ped)
    local text = nil

    if action == 'copy_vec3' then
        text = ('vec3(%.2f, %.2f, %.2f)'):format(c.x, c.y, c.z)
    elseif action == 'copy_vec4' then
        text = ('vec4(%.2f, %.2f, %.2f, %.2f)'):format(c.x, c.y, c.z, h)
    elseif action == 'copy_tbl' then
        text = ('{ x = %.2f, y = %.2f, z = %.2f, w = %.2f }'):format(c.x, c.y, c.z, h)
    end

    if text then
        lib.setClipboard(text)
        notify(locale('copied', text), 'success')
    end
end)

-- Command & Keybind
if Config.Command and Config.Command ~= '' then
    RegisterCommand(Config.Command, function()
        openAdminMenu()
    end, false)
end

if Config.Keybind and Config.Keybind ~= '' then
    lib.addKeybind({
        name = 'w_adminmenu_open',
        description = 'Open Wraith Admin Menu',
        defaultKey = Config.Keybind,
        onPressed = function()
            openAdminMenu()
        end,
    })
end

-- Live locale switch
AddEventHandler('w_lib:setLocale', function(lang)
    w.locale(lang == 'ar' and 'ar' or 'en')
end)
