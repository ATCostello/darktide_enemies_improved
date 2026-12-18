local mod = get_mod("enemies_improved")

local StimPool = mod:io_dofile("enemies_improved/scripts/mods/enemies_improved/utils/stimm_pool")
local DebuffStats = mod:io_dofile("enemies_improved/scripts/mods/enemies_improved/utils/debuff_stats")

local Managers_player = Managers.player
local ScriptUnit_has_extension = ScriptUnit.has_extension
local ScriptUnit_extension = ScriptUnit.extension
local Unit_alive = Unit.alive
local string_find = string.find
local string_match = string.match
local string_format = string.format
local tonumber = tonumber
local math_min = math.min
local math_max = math.max

local GREEN_BUFF = "mutator_stimmed_minion_green"
local GREEN_OGRYN_BUFF = "ogryn_mutator_stimmed_minion_green"
local DEFAULT_POOL_MULTIPLIER = 1
local MIN_POOL_MULTIPLIER = 0.05
local MAX_POOL_MULTIPLIER = 10

local function get_buff_extension(unit)
	if not unit or not Unit_alive(unit) then
		return nil
	end

	if not ScriptUnit_has_extension(unit, "buff_system") then
		return nil
	end

	return ScriptUnit_extension(unit, "buff_system")
end

local function get_buff_name(buff)
	if not buff then
		return nil
	end

	local name_getter = buff.template_name
	local name = type(name_getter) == "function" and name_getter(buff) or nil

	if type(name) ~= "string" then
		name = name_getter
	end

	return type(name) == "string" and name or nil
end

local function get_buff_template(buff)
	if not buff then
		return nil
	end

	local getter = buff.template

	if type(getter) == "function" then
		return getter(buff)
	end

	return getter
end

local function get_buff_stacks(buff)
	if not buff then
		return 1
	end

	local getter = buff.stack_count

	if type(getter) == "function" then
		return getter(buff) or 1
	end

	return 1
end

local function get_template_data(buff)
	if not buff then
		return nil
	end

	local getter = buff.template_data

	if type(getter) == "function" then
		return getter(buff)
	end

	return nil
end

local function find_green_buff(buff_extension)
	local buffs = buff_extension and buff_extension:buffs()

	if not buffs then
		return nil
	end

	for i = 1, #buffs do
		local buff = buffs[i]
		local name = get_buff_name(buff)

		if name == GREEN_BUFF or name == GREEN_OGRYN_BUFF then
			return buff
		end
	end

	return nil
end

local function green_buff_name_for_unit(unit)
	local breed = mod.get_unit_breed and mod.get_unit_breed(unit)
	local breed_name = breed and breed.name

	if type(breed_name) == "string" and string_find(breed_name, "ogryn", 1, true) then
		return GREEN_OGRYN_BUFF
	end

	return GREEN_BUFF
end

local function get_max_health(unit)
	if not unit or not Unit_alive(unit) then
		return 0
	end

	if not ScriptUnit_has_extension(unit, "health_system") then
		return 0
	end

	local health_extension = ScriptUnit_extension(unit, "health_system")

	if not health_extension or type(health_extension.max_health) ~= "function" then
		return 0
	end

	return health_extension:max_health() or 0
end

local function resolve_multiplier(multiplier)
	multiplier = tonumber(multiplier)

	if not multiplier then
		return DEFAULT_POOL_MULTIPLIER
	end

	return math_min(math_max(multiplier, MIN_POOL_MULTIPLIER), MAX_POOL_MULTIPLIER)
end

local function apply_green_stimm(unit, multiplier)
	if not mod.detect_alive(unit) then
		return false
	end

	local buff_extension = get_buff_extension(unit)

	if not buff_extension or type(buff_extension.add_internally_controlled_buff) ~= "function" then
		return false
	end

	local buff = find_green_buff(buff_extension)

	if not buff then
		local t = mod.get_time and mod.get_time() or 0

		buff_extension:add_internally_controlled_buff(green_buff_name_for_unit(unit), t)
		buff = find_green_buff(buff_extension)
	end

	if not buff then
		return false
	end

	local data = get_template_data(buff)

	if not data then
		return false
	end

	local max_health = get_max_health(unit)
	local pool = max_health * resolve_multiplier(multiplier)

	if pool <= 0 then
		pool = 1
	end

	data.health_pool = pool
	StimPool.clear(unit)

	return true
end

local function clear_green_stimm(unit)
	local buff_extension = get_buff_extension(unit)

	StimPool.clear(unit)

	if not buff_extension then
		return false
	end

	local buff = find_green_buff(buff_extension)

	if not buff then
		return false
	end

	local data = get_template_data(buff)

	if not data then
		return false
	end

	data.health_pool = 0

	return true
end

local function parse_args(args)
	local text = type(args) == "string" and args or ""
	local first, second = string_match(text, "^%s*(%S+)%s*(%S*)%s*$")

	if not first then
		return "all", nil, nil
	end

	if first == "target" or first == "all" then
		return first, nil, tonumber(second)
	end

	local radius = tonumber(first)

	if radius then
		if radius > 0 and radius < 1 and not second then
			return "all", nil, radius
		end

		return "radius", radius, tonumber(second)
	end

	return "all", nil, tonumber(second)
end

local function collect_units(mode, radius)
	local units = {}

	if mode == "target" then
		local aimed = mod.aimed_unit

		if aimed then
			for unit in next, aimed do
				if mod.detect_alive(unit) then
					units[#units + 1] = unit
					break
				end
			end
		end

		return units
	end

	local cache = mod.enemy_cache

	if not cache then
		return units
	end

	local player = Managers_player and Managers_player:local_player(1)
	local player_unit = player and player.player_unit
	local px, py, pz

	if player_unit and Unit_alive(player_unit) then
		local pos = Unit.world_position(player_unit, 1)

		if pos then
			px, py, pz = pos.x, pos.y, pos.z
		end
	end

	for unit in next, cache do
		if mod.detect_alive(unit) then
			if radius and px then
				local pos = Unit.world_position(unit, 1)

				if pos then
					local dx = pos.x - px
					local dy = pos.y - py
					local dz = pos.z - pz
					local distance_sq = dx * dx + dy * dy + dz * dz

					if distance_sq <= radius * radius then
						units[#units + 1] = unit
					end
				end
			else
				units[#units + 1] = unit
			end
		end
	end

	return units
end

local function echo_result(label, changed, total, multiplier)
	if total == 0 then
		mod:echo("No alive enemies found.")
		return
	end

	if multiplier then
		mod:echo(string_format("%s %d/%d enemy(s) (pool x%.2f max health).", label, changed, total, multiplier))
		return
	end

	mod:echo(string_format("%s %d/%d enemy(s).", label, changed, total))
end

local function stats_command(args)
	local fs = mod.frame_settings or {}

	mod:echo(
		string_format(
			"EI stats mode=%s names=%s",
			tostring(fs.debuffs_abrv),
			tostring(fs.debuff_names)
		)
	)

	local mode, radius = parse_args(args)
	local units = collect_units(mode, radius)
	local printed = 0

	for i = 1, #units do
		local buff_extension = get_buff_extension(units[i])
		local buffs = buff_extension and buff_extension:buffs()

		if buffs then
			for j = 1, #buffs do
				local buff = buffs[j]
				local name = get_buff_name(buff)

				if type(name) == "string" and mod.debuffs and mod.debuffs[name] then
					local template = get_buff_template(buff)
					local entry = {
						stacks = get_buff_stacks(buff),
						stat_buffs = template and template.stat_buffs,
						conditional_stat_buffs = template and template.conditional_stat_buffs,
					}
					local stats = DebuffStats.format_stats(entry)

					if stats == "" then
						stats = DebuffStats.short_name(name)
					end

					mod:echo(name .. " -> " .. stats)
					printed = printed + 1

					if printed >= 12 then
						mod:echo("... output limited to 12 lines")
						return
					end
				end
			end
		end
	end

	if printed == 0 then
		mod:echo("No tracked debuffs found on selected enemies.")
	end
end

local function register()
	mod:command(
		"ei_stimm",
		"Apply green stimm: [target|all|<radius>] [pool multiplier, default 1.0]",
		function(args)
			local mode, radius, multiplier = parse_args(args)
			local units = collect_units(mode, radius)
			local pool_multiplier = resolve_multiplier(multiplier)
			local changed = 0

			for i = 1, #units do
				if apply_green_stimm(units[i], pool_multiplier) then
					changed = changed + 1
				end
			end

			echo_result("Applied green stimm to", changed, #units, pool_multiplier)
		end
	)

	mod:command("ei_stimm_clear", "Clear debug green stimm from enemies: target, all, or a radius", function(args)
		local mode, radius = parse_args(args)
		local units = collect_units(mode, radius)
		local changed = 0

		for i = 1, #units do
			if clear_green_stimm(units[i]) then
				changed = changed + 1
			end
		end

		echo_result("Cleared green stimm from", changed, #units)
	end)

	mod:command("ei_stimm_status", "Show remaining green stimm pools on enemies: target, all, or a radius", function(args)
		local mode, radius = parse_args(args)
		local units = collect_units(mode, radius)
		local t = mod.get_time and mod.get_time() or nil
		local found = 0

		for i = 1, #units do
			local unit = units[i]
			local pool = StimPool.get_pool(unit, t)

			if pool > 0 then
				local max_health = get_max_health(unit)
				local fraction = max_health > 0 and math_min(pool / max_health, 1) or 0

				mod:echo(string_format("stimm %d: %.1f / %.1f HP, %.0f%% of bar", i, pool, max_health, fraction * 100))
				found = found + 1
			end
		end

		if found == 0 then
			mod:echo("No active green stimm pools on selected enemies.")
		end
	end)

	mod:command("ei_stats_debug", "Show current debuff name mode and computed stats for nearby debuffs", stats_command)
end

return {
	register = register,
}
