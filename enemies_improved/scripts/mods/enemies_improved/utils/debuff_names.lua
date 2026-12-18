local mod = get_mod("enemies_improved")

local DebuffStats = mod:io_dofile("enemies_improved/scripts/mods/enemies_improved/utils/debuff_stats")

local table_concat = table.concat
local string_gsub = string.gsub
local string_starts = string.starts
local tostring = tostring

local list_parts = {}
local list_seen = {}

local function clear_table(t)
	for k in next, t do
		t[k] = nil
	end
end

local function display_name(entry, name)
	if type(name) ~= "string" or name == "" then
		return ""
	end

	local fs = mod.frame_settings or {}
	local loc = ""

	if fs.debuffs_abrv == "text_abrv" then
		loc = mod.custom_localize(name .. "_abrv")
	elseif fs.debuffs_abrv == "stats_only" then
		loc = DebuffStats.format_stats(entry)
	else
		loc = mod.custom_localize(name)
	end

	if loc == nil or loc == "" or (string_starts and string_starts(tostring(loc), "<")) then
		if fs.debuffs_abrv == "stats_only" then
			loc = DebuffStats.short_name(name)
		else
			loc = mod.custom_localize(name)
		end
	end

	if entry and entry.combined and fs.debuffs_abrv ~= "stats_only" then
		loc = string_gsub(tostring(loc or ""), "%s*%b()%s*", "")
		loc = string_gsub(loc, "%s+$", "")
	end

	return tostring(loc or "")
end

local function build_filtered(active, count, predicate)
	clear_table(list_parts)
	clear_table(list_seen)

	if not active then
		return ""
	end

	count = count or #active

	for i = 1, count do
		local entry = active[i]

		if not predicate or predicate(entry) then
			local name = entry and display_name(entry, entry.name)

			if name and name ~= "" and not list_seen[name] then
				list_seen[name] = true
				list_parts[#list_parts + 1] = name
			end
		end
	end

	return table_concat(list_parts, ", ")
end

local function build_list(active, count)
	return build_filtered(active, count, nil)
end

local function is_dot(entry)
	return entry and entry.type == "dot"
end

local function is_not_dot(entry)
	return not is_dot(entry)
end

local function build_lists(active, count, split_debuff_types)
	if not split_debuff_types then
		return build_filtered(active, count, nil), ""
	end

	return build_filtered(active, count, is_dot), build_filtered(active, count, is_not_dot)
end

return {
	build_list = build_list,
	build_lists = build_lists,
	display_name = display_name,
}
