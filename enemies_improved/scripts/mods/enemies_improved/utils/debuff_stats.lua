local mod = get_mod("enemies_improved")

local BuffSettings = require("scripts/settings/buff/buff_settings")
local stat_buff_types = BuffSettings and BuffSettings.stat_buff_types or {}

local math_abs = math.abs
local math_floor = math.floor
local math_min = math.min
local table_concat = table.concat
local table_sort = table.sort
local string_format = string.format
local next = next

local stat_codes = {
	attack_speed = "A",
	backstab_rending_multiplier = "Rn",
	bleeding_damage = "Bl",
	burning_damage = "Bu",
	captain_damage_taken_multiplier = "C",
	close_range_rending_multiplier = "Rn",
	critical_strike_rending_multiplier = "Rn",
	damage = "D",
	damage_taken_from_bleeding = "Bl",
	damage_taken_from_burning = "Bu",
	damage_taken_from_electrocution = "E",
	damage_taken_from_explosions = "X",
	damage_taken_from_kinetic = "K",
	damage_taken_from_prop_explosions = "P",
	damage_taken_from_toxic_gas_multiplier = "G",
	damage_taken_from_toxin = "T",
	damage_taken_modifier = "D",
	damage_taken_multiplier = "D",
	damage_taken_vs_burning_multiplier = "Bu",
	damage_taken_vs_taunted = "Ta",
	flanking_rending_multiplier = "Rn",
	health_segment_damage_taken_multiplier = "D",
	knocked_down_health_modifier = "H",
	max_health = "H",
	max_health_modifier = "H",
	max_health_multiplier = "H",
	melee_attack_speed = "A",
	melee_damage_taken_modifier = "M",
	melee_damage_taken_multiplier = "M",
	melee_rending_multiplier = "Rn",
	melee_rending_vs_staggered_multiplier = "Rn",
	melee_stagger_burning_reduction_modifier = "S",
	monster_damage_taken_multiplier = "Mo",
	movement_speed = "Mv",
	non_warp_damage_taken_multiplier = "W",
	ogryn_damage_taken_multiplier = "O",
	ranged_attack_speed = "A",
	ranged_critical_strike_rending_multiplier = "Rn",
	ranged_damage_taken_multiplier = "R",
	rending_debuff = "Rn",
	stagger = "S",
	stagger_damage = "S",
	stagger_duration = "S",
	toughness = "T",
	toughness_damage_taken_modifier = "T",
	toughness_damage_taken_multiplier = "T",
	warp_damage_taken_multiplier = "W",
	weakspot_damage = "Ws",
	weakspot_damage_taken = "Ws",
}

local contributions_scratch = {}
local representative_scratch = {}
local signature_scratch = {}
local formatted_entries = {}
local signature_entries = {}
local formatted_parts = {}
local formatted_pool = {}
local code_percentages = {}
local code_parts = {}

local function clear_table(t)
	for k in next, t do
		t[k] = nil
	end
end

local function round_percentage(percentage)
	local nearest = math_floor((percentage + 5) / 10) * 10

	if math_abs(percentage - nearest) <= 1 then
		percentage = nearest
	end

	return math_floor(percentage * 10 + 0.5) * 0.1
end

local function add_contribution(out, stat_name, value, stacks)
	local stat_buff_type = stat_buff_types[stat_name]

	if stat_buff_type == "multiplicative_multiplier" then
		out[stat_name] = (out[stat_name] or 1) * (value ^ stacks)
	elseif stat_buff_type == "additive_multiplier" then
		out[stat_name] = (out[stat_name] or 0) + value * stacks
	end
end

local function add_from_table(out, stat_buffs, stacks)
	if not stat_buffs then
		return
	end

	for stat_name, value in next, stat_buffs do
		if stat_name and value then
			add_contribution(out, stat_name, value, stacks)
		end
	end
end

local function add_entry(out, entry, representative_only)
	if not entry then
		return
	end

	local stacks = math_min(entry.stacks or 1, entry.max_stacks or math.huge)

	if not representative_only then
		add_from_table(out, entry.stat_buffs, stacks)
		add_from_table(out, entry.conditional_stat_buffs, stacks)
		return
	end

	clear_table(representative_scratch)
	add_from_table(representative_scratch, entry.stat_buffs, stacks)
	add_from_table(representative_scratch, entry.conditional_stat_buffs, stacks)

	local best_stat, best_value

	for stat_name, value in next, representative_scratch do
		if not best_stat or math_abs(value) > math_abs(best_value) then
			best_stat, best_value = stat_name, value
		end
	end

	if best_stat and best_value then
		local stat_buff_type = stat_buff_types[best_stat]

		if stat_buff_type == "multiplicative_multiplier" then
			out[best_stat] = (out[best_stat] or 1) * best_value
		else
			out[best_stat] = (out[best_stat] or 0) + best_value
		end
	end
end

local function cache_stats(entry)
	if not entry then
		return
	end

	local out = entry._stats or {}

	clear_table(out)
	add_entry(out, entry, false)
	entry._stats = out
end

local function reset_entry(entry)
	if not entry then
		return
	end

	entry._stats = nil
	entry._stat_contributions = nil
	entry.combined = nil
end

local function stat_code(stat_name)
	local code = stat_codes[stat_name]

	if code then
		return code
	end

	code = type(stat_name) == "string" and stat_name:match("^%a+") or nil

	if not code or code == "" then
		return "?"
	end

	if #code > 2 then
		code = code:sub(1, 2)
	end

	return code:upper()
end

local function short_name(name)
	if type(name) ~= "string" or name == "" then
		return ""
	end

	clear_table(formatted_parts)

	local word_count = 0

	for word in name:gmatch("[^_]+") do
		word_count = word_count + 1
		formatted_parts[word_count] = word
	end

	if word_count == 0 then
		return ""
	end

	clear_table(code_parts)

	if word_count == 1 then
		local word = formatted_parts[1]
		local code = word:sub(1, 3)

		if #word > 5 then
			code = code .. word:sub(-1)
		end

		return code:upper()
	end

	if word_count <= 3 then
		for i = 1, word_count do
			code_parts[i] = formatted_parts[i]:sub(1, 1)
		end

		return table_concat(code_parts, "", 1, word_count):upper()
	end

	for i = 1, 3 do
		code_parts[i] = formatted_parts[i]:sub(1, 1)
	end

	code_parts[4] = formatted_parts[word_count]:sub(1, 2)

	return table_concat(code_parts, "", 1, 4):upper()
end

local function contribution_percentage(stat_name, contribution)
	local stat_buff_type = stat_buff_types[stat_name]
	local percentage

	if stat_buff_type == "multiplicative_multiplier" then
		percentage = (contribution - 1) * 100
	elseif stat_buff_type == "additive_multiplier" then
		percentage = contribution * 100
	else
		return nil
	end

	return round_percentage(percentage)
end

local function format_percentage(percentage)
	if percentage == math_floor(percentage) then
		return tostring(math_floor(percentage))
	end

	return string_format("%.1f", percentage)
end

local function best_percentage(stat_buffs, stacks)
	if not stat_buffs then
		return nil
	end

	stacks = stacks or 1
	local best

	for stat_name, value in next, stat_buffs do
		if stat_name and value then
			local percentage

			if stat_buff_types[stat_name] == "multiplicative_multiplier" then
				percentage = round_percentage((value ^ stacks - 1) * 100)
			elseif stat_buff_types[stat_name] == "additive_multiplier" then
				percentage = round_percentage(value * stacks * 100)
			end

			if percentage and percentage ~= 0 then
				if not best or math_abs(percentage) > math_abs(best) then
					best = percentage
				end
			end
		end
	end

	return best
end

local function combined_percentage(entry)
	if not entry or not entry._stat_contributions then
		return nil
	end

	local total = 0

	for stat_name, contribution in next, entry._stat_contributions do
		local percentage = contribution_percentage(stat_name, contribution)

		if percentage then
			total = total + percentage
		end
	end

	if total == 0 then
		return nil
	end

	return round_percentage(total)
end

local function format_stats(entry)
	clear_table(contributions_scratch)

	if entry then
		if entry._stats then
			for stat_name, value in next, entry._stats do
				contributions_scratch[stat_name] = value
			end
		else
			add_entry(contributions_scratch, entry, false)
		end
	end

	clear_table(code_percentages)

	for stat_name, contribution in next, contributions_scratch do
		local percentage = contribution_percentage(stat_name, contribution)

		if percentage and percentage ~= 0 then
			local code = stat_code(stat_name)
			code_percentages[code] = (code_percentages[code] or 0) + percentage
		end
	end

	clear_table(formatted_entries)

	local count = 0

	for code, percentage in next, code_percentages do
		percentage = round_percentage(percentage)

		if percentage ~= 0 then
			count = count + 1
			local formatted = formatted_pool[count] or {}
			formatted_pool[count] = formatted
			formatted.code = code
			formatted.percentage = percentage
			formatted_entries[count] = formatted
		end
	end

	table_sort(formatted_entries, function(a, b)
		return a.code < b.code
	end)

	clear_table(formatted_parts)

	local part_count = math_min(count, 4)

	for i = 1, part_count do
		local formatted = formatted_entries[i]
		local sign = formatted.percentage >= 0 and "+" or ""
		formatted_parts[i] = formatted.code .. sign .. format_percentage(formatted.percentage) .. "%"
	end

	if count > part_count then
		formatted_parts[part_count + 1] = "+"
	end

	return table_concat(formatted_parts, ", ", 1, count > part_count and part_count + 1 or part_count)
end

local function stat_signature(entry)
	clear_table(signature_scratch)

	if entry then
		if entry._stats then
			for stat_name, value in next, entry._stats do
				signature_scratch[stat_name] = value
			end
		else
			add_entry(signature_scratch, entry, false)
		end
	end

	clear_table(signature_entries)

	local count = 0

	for stat_name in next, signature_scratch do
		local code = stat_code(stat_name)

		if code ~= "?" then
			local found = false

			for i = 1, count do
				if signature_entries[i] == code then
					found = true
					break
				end
			end

			if not found then
				count = count + 1
				signature_entries[count] = code
			end
		end
	end

	table_sort(signature_entries)

	return table_concat(signature_entries, "|", 1, count)
end

local function group_key(entry, fallback)
	local fs = mod.frame_settings

	if not fs or fs.debuff_group_by ~= "applied_stats" then
		return fallback
	end

	local signature = stat_signature(entry)

	if signature == "" then
		return "entry:" .. tostring(entry)
	end

	return "stats:" .. signature
end

return {
	add_entry = add_entry,
	best_percentage = best_percentage,
	cache_stats = cache_stats,
	combined_percentage = combined_percentage,
	format_stats = format_stats,
	group_key = group_key,
	reset_entry = reset_entry,
	short_name = short_name,
}
