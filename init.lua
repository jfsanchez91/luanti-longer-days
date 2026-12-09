-- Longer Days - Graphical HUD for Luanti/VoxeLibre

local DAY_SPEED = 18
local NIGHT_SPEED = 72

local DAY_START = 0.25
local NIGHT_START = 0.75

local SEGMENTS = 20
local UPDATE_INTERVAL = 1

local huds = {}
local elapsed = 0
local last_speed = nil

local function get_phase()
	local tod = core.get_timeofday()
	local day_fraction = NIGHT_START - DAY_START

	if tod >= DAY_START and tod < NIGHT_START then
		return true, (tod - DAY_START) / day_fraction, DAY_SPEED, day_fraction * 1440 / DAY_SPEED
	end

	local night_fraction = 1 - day_fraction

	return false, ((tod - NIGHT_START) % 1) / night_fraction, NIGHT_SPEED, night_fraction * 1440 / NIGHT_SPEED
end

local function get_label(is_day, progress, total)
	local remaining = math.max(0, (1 - progress) * total * 60)
	local minutes = math.floor(remaining / 60)
	local seconds = math.floor(remaining % 60)

	return string.format("%s  %02d:%02d", is_day and "SUNSET" or "SUNRISE", minutes, seconds)
end

local function update_player(player)
	local name = player:get_player_name()
	local hud = huds[name]
	if not hud then
		return
	end

	local is_day, progress, _, total = get_phase()

	local texture = is_day and "longer_days_sun.png" or "longer_days_moon.png"

	local amount = math.min(SEGMENTS * 2, math.floor(progress * SEGMENTS * 2))

	player:hud_change(hud.bar, "text", texture)
	player:hud_change(hud.bar, "number", amount)

	player:hud_change(hud.label, "text", get_label(is_day, progress, total))

	player:hud_change(hud.label, "number", is_day and 0xFFE6A0 or 0xB8C6FF)
end

core.register_on_joinplayer(function(player)
	local name = player:get_player_name()
	local is_day, progress, _, total = get_phase()

	-- Graphical progress bar
	local bar = player:hud_add({
		type = "statbar",
		position = { x = 0.5, y = 0 },
		offset = { x = -120, y = 45 },
		text = is_day and "longer_days_sun.png" or "longer_days_moon.png",
		text2 = "longer_days_empty.png",
		number = math.floor(progress * SEGMENTS * 2),
		item = SEGMENTS * 2,
		size = { x = 12, y = 16 },
		direction = 0,
		z_index = 10,
	})

	-- Remaining time label
	local label = player:hud_add({
		type = "text",
		position = { x = 0.5, y = 0 },
		offset = { x = 0, y = 17 },
		alignment = { x = 0, y = 1 },
		text = get_label(is_day, progress, total),
		number = is_day and 0xFFE6A0 or 0xB8C6FF,
		z_index = 11,
	})

	huds[name] = {
		bar = bar,
		label = label,
	}

	core.log("action", string.format("[longer_days] %s joined. Day: 40 min, Night: 10 min", name))
end)

core.register_on_leaveplayer(function(player)
	huds[player:get_player_name()] = nil
end)

core.register_globalstep(function(dtime)
	elapsed = elapsed + dtime
	if elapsed < UPDATE_INTERVAL then
		return
	end
	elapsed = elapsed % UPDATE_INTERVAL

	local _, _, speed = get_phase()

	if speed ~= last_speed then
		core.settings:set("time_speed", tostring(speed))
		last_speed = speed
	end

	for _, player in ipairs(core.get_connected_players()) do
		update_player(player)
	end
end)
