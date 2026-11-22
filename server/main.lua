--[[
    w_adminmenu — Server Authority
    Every callback verifies staff permissions server-side before mutating any player or world state.
]]

local WCore = exports.w_core:GetCoreObject()
local frozenPlayers = {}

local function isAdmin(src)
    if not src or src <= 0 then return false end
    if Config.Permission and IsPlayerAceAllowed(src, Config.Permission) then return true end
    if IsPlayerAceAllowed(src, 'god') or IsPlayerAceAllowed(src, 'admin') then return true end
    if WCore and WCore.Functions and WCore.Functions.HasPermission then
        if WCore.Functions.HasPermission(src, 'admin') or WCore.Functions.HasPermission(src, 'god') then
            return true
        end
    end
    return false
end

local function fullName(player)
    if not player or not player.PlayerData then return 'Unknown' end
    local ci = player.PlayerData.charinfo or {}
    local first = ci.firstname or ''
    local last = ci.lastname or ''
    local combined = (first .. ' ' .. last):gsub('^%s+', ''):gsub('%s+$', '')
    return combined ~= '' and combined or (player.PlayerData.name or 'Unknown')
end

local function formatMoney(n)
    return ('%.2f'):format(tonumber(n) or 0)
end

local function healTarget(target)
    if GetResourceState('w_medic') == 'started' then
        pcall(function() exports.w_medic:RevivePlayer(target) end)
        pcall(function() exports.w_medic:HealPlayer(target) end)
    end
    if GetResourceState('w_hud') == 'started' then
        pcall(function() exports.w_hud:ResetNeeds(target) end)
    end
    local player = WCore.Functions.GetPlayer(target)
    if player then
        player.Functions.SetMetaData('isdead', false)
        player.Functions.SetMetaData('inlaststand', false)
        player.Functions.SetMetaData('hunger', 100)
        player.Functions.SetMetaData('thirst', 100)
    end
    TriggerClientEvent(WAdminMenu.NET.HEAL, target)
end

-- Permission check
lib.callback.register(WAdminMenu.CB.CAN_OPEN, function(source)
    return isAdmin(source)
end)

-- Self heal
lib.callback.register(WAdminMenu.CB.SELF_HEAL, function(source)
    if not isAdmin(source) then return false, 'no_permission' end
    healTarget(source)
    return true
end)

-- Online players list
lib.callback.register(WAdminMenu.CB.GET_PLAYERS, function(source)
    if not isAdmin(source) then return nil end

    local list = {}
    for _, idStr in ipairs(GetPlayers()) do
        local pid = tonumber(idStr)
        local p = pid and WCore.Functions.GetPlayer(pid) or nil
        if p and p.PlayerData then
            local pd = p.PlayerData
            local job = pd.job or {}
            local money = pd.money or {}
            list[#list + 1] = {
                id        = pid,
                name      = fullName(p),
                account   = GetPlayerName(pid) or pd.name or 'Unknown',
                citizenid = pd.citizenid or 'N/A',
                job       = job.label or job.name or 'unemployed',
                grade     = (job.grade and job.grade.level) or 0,
                cash      = formatMoney(money.cash),
                bank      = formatMoney(money.bank),
            }
        else
            list[#list + 1] = {
                id        = pid,
                name      = GetPlayerName(pid) or ('Player #' .. tostring(pid)),
                account   = GetPlayerName(pid) or 'Unknown',
                citizenid = 'Selecting...',
                job       = '-',
                grade     = 0,
                cash      = '0.00',
                bank      = '0.00',
            }
        end
    end

    table.sort(list, function(a, b) return (a.id or 0) < (b.id or 0) end)
    return list
end)

-- Single player details
lib.callback.register(WAdminMenu.CB.PLAYER_INFO, function(source, targetId)
    if not isAdmin(source) then return nil end
    local tid = tonumber(targetId)
    if not tid or not GetPlayerName(tid) then return nil end

    local p = WCore.Functions.GetPlayer(tid)
    local pd = p and p.PlayerData or {}
    local job = pd.job or {}
    local gang = pd.gang or {}
    local money = pd.money or {}
    local meta = pd.metadata or {}

    return {
        id        = tid,
        name      = p and fullName(p) or GetPlayerName(tid),
        account   = GetPlayerName(tid),
        citizenid = pd.citizenid or 'N/A',
        job       = ('%s (%s)'):format(job.name or 'unemployed', (job.grade and job.grade.level) or 0),
        gang      = ('%s (%s)'):format(gang.name or 'none', (gang.grade and gang.grade.level) or 0),
        cash      = formatMoney(money.cash),
        bank      = formatMoney(money.bank),
        isdead    = meta.isdead == true,
        frozen    = frozenPlayers[tid] == true,
    }
end)

-- Player actions
lib.callback.register(WAdminMenu.CB.PLAYER_ACTION, function(source, action, targetId, data)
    if not isAdmin(source) then return false, 'no_permission' end
    local tid = tonumber(targetId)
    if not tid or not GetPlayerName(tid) then return false, 'player_offline' end

    data = type(data) == 'table' and data or {}
    local adminName = GetPlayerName(source) or ('Admin #' .. tostring(source))

    if action == 'heal' then
        healTarget(tid)
        return true

    elseif action == 'goto' then
        local tPed = GetPlayerPed(tid)
        if not tPed or tPed == 0 then return false, 'no_ped' end
        local coords = GetEntityCoords(tPed)
        TriggerClientEvent(WAdminMenu.NET.TELEPORT, source, coords.x, coords.y, coords.z, GetEntityHeading(tPed))
        return true

    elseif action == 'bring' then
        local aPed = GetPlayerPed(source)
        if not aPed or aPed == 0 then return false, 'no_ped' end
        local coords = GetEntityCoords(aPed)
        TriggerClientEvent(WAdminMenu.NET.TELEPORT, tid, coords.x, coords.y, coords.z, GetEntityHeading(aPed))
        return true

    elseif action == 'spectate' then
        if tid == source then return false, 'cannot_spectate_self' end
        local tPed = GetPlayerPed(tid)
        local coords = (tPed and tPed ~= 0) and GetEntityCoords(tPed) or nil
        TriggerClientEvent(WAdminMenu.NET.SPECTATE, source, tid, coords)
        return true

    elseif action == 'freeze' then
        local nextState = not (frozenPlayers[tid] == true)
        frozenPlayers[tid] = nextState or nil
        TriggerClientEvent(WAdminMenu.NET.FREEZE, tid, nextState)
        return true, nextState

    elseif action == 'open_inv' then
        if GetResourceState('w_inventory') ~= 'started' then return false, 'w_inventory_not_started' end
        local ok, err = pcall(function()
            exports.w_inventory:forceOpenInventory(source, 'player', tid)
        end)
        if not ok then return false, tostring(err) end
        return true

    elseif action == 'give_item' then
        if GetResourceState('w_inventory') ~= 'started' then return false, 'w_inventory_not_started' end
        local item = tostring(data.item or ''):gsub('^%s+', ''):gsub('%s+$', '')
        local amount = math.floor(tonumber(data.amount) or 0)
        if item == '' or amount < 1 then return false, 'invalid_input' end
        local ok, added = pcall(function()
            return exports.w_inventory:AddItem(tid, item, amount)
        end)
        if not ok or not added then return false, 'add_item_failed' end
        return true

    elseif action == 'money' then
        local p = WCore.Functions.GetPlayer(tid)
        if not p then return false, 'character_not_loaded' end
        local account = data.account == 'bank' and 'bank' or 'cash'
        local op = data.operation
        local amount = tonumber(data.amount) or 0
        if amount < 0 or (op ~= 'set' and amount == 0) then return false, 'invalid_amount' end

        if op == 'add' then
            return p.Functions.AddMoney(account, amount, 'w_adminmenu:' .. adminName) == true
        elseif op == 'remove' then
            return p.Functions.RemoveMoney(account, amount, 'w_adminmenu:' .. adminName) == true
        elseif op == 'set' then
            return p.Functions.SetMoney(account, amount, 'w_adminmenu:' .. adminName) == true
        end
        return false, 'invalid_operation'

    elseif action == 'set_job' then
        local p = WCore.Functions.GetPlayer(tid)
        if not p then return false, 'character_not_loaded' end
        local jobName = tostring(data.job or ''):gsub('^%s+', ''):gsub('%s+$', '')
        local grade = math.max(0, math.floor(tonumber(data.grade) or 0))
        if jobName == '' then return false, 'invalid_job' end
        local ok = p.Functions.SetJob(jobName, grade)
        return ok ~= false, ok == false and 'unknown_job_or_grade' or nil

    elseif action == 'set_gang' then
        local p = WCore.Functions.GetPlayer(tid)
        if not p then return false, 'character_not_loaded' end
        local gangName = tostring(data.gang or ''):gsub('^%s+', ''):gsub('%s+$', '')
        local grade = math.max(0, math.floor(tonumber(data.grade) or 0))
        if gangName == '' then return false, 'invalid_gang' end
        local ok = p.Functions.SetGang(gangName, grade)
        return ok ~= false, ok == false and 'unknown_gang_or_grade' or nil

    elseif action == 'kick' then
        local reason = tostring(data.reason or 'Kicked by staff')
        DropPlayer(tid, ('[Wraith Admin] %s (by %s)'):format(reason, adminName))
        return true

    elseif action == 'ban' then
        local reason = tostring(data.reason or 'Banned by staff')
        local minutes = math.max(0, math.floor(tonumber(data.minutes) or 0))
        local ok, res = exports.w_core:BanPlayer(tid, reason, minutes, adminName)
        return ok == true, res
    end

    return false, 'unknown_action'
end)

-- World & server actions
lib.callback.register(WAdminMenu.CB.WORLD_ACTION, function(source, action, data)
    if not isAdmin(source) then return false, 'no_permission' end
    data = type(data) == 'table' and data or {}
    local adminName = GetPlayerName(source) or 'Staff'

    if action == 'announce' then
        local msg = tostring(data.message or ''):gsub('^%s+', ''):gsub('%s+$', '')
        if msg == '' then return false, 'empty_message' end
        local title = tostring(data.title or 'Announcement')
        local seconds = math.max(3, math.min(120, math.floor(tonumber(data.seconds) or 10)))

        if GetResourceState('w_hud') == 'started' then
            pcall(function()
                exports.w_hud:Announce(msg, seconds, { title = title, target = -1, by = adminName })
            end)
        elseif GetResourceState('w_chat') == 'started' then
            TriggerClientEvent('chat:addMessage', -1, { args = { title, msg } })
        end
        return true
    end

    if GetResourceState('w_weathersync') ~= 'started' then
        return false, 'weathersync_missing'
    end

    if action == 'weather' then
        local weather = tostring(data.weather or 'SUNNY'):upper()
        exports.w_weathersync:SetWeather(weather)
        return true

    elseif action == 'time' then
        local h = math.max(0, math.min(23, math.floor(tonumber(data.hour) or 12)))
        local m = math.max(0, math.min(59, math.floor(tonumber(data.minute) or 0)))
        exports.w_weathersync:SetTime(h, m)
        return true

    elseif action == 'freeze_time' then
        local cur = exports.w_weathersync:getTimeFreezeState()
        exports.w_weathersync:setTimeFreeze(not cur)
        return true, not cur

    elseif action == 'dynamic_weather' then
        local cur = exports.w_weathersync:getDynamicWeather()
        exports.w_weathersync:setDynamicWeather(not cur)
        return true, not cur

    elseif action == 'blackout' then
        local cur = exports.w_weathersync:getBlackoutState()
        exports.w_weathersync:setBlackout(not cur)
        return true, not cur
    end

    return false, 'unknown_action'
end)

-- Active bans list & unban
lib.callback.register(WAdminMenu.CB.GET_BANS, function(source)
    if not isAdmin(source) then return nil end
    local ok, rows = pcall(function() return exports.w_core:GetBans(50) end)
    if not ok or type(rows) ~= 'table' then return {} end

    local out = {}
    for i = 1, #rows do
        local b = rows[i]
        out[#out + 1] = {
            id       = b.id,
            name     = b.name or 'Unknown',
            reason   = b.reason or 'No reason',
            bannedby = b.bannedby or 'System',
            expire   = tonumber(b.expire) or 0,
        }
    end
    return out
end)

lib.callback.register(WAdminMenu.CB.UNBAN, function(source, banId)
    if not isAdmin(source) then return false, 'no_permission' end
    local id = tonumber(banId)
    if not id then return false, 'invalid_id' end
    local adminName = GetPlayerName(source) or 'Staff'
    local ok, res = exports.w_core:UnbanId(id, adminName)
    return ok == true, res
end)

AddEventHandler('playerDropped', function()
    frozenPlayers[source] = nil
end)
