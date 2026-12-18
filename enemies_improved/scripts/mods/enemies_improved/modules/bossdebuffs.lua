local mod = get_mod("enemies_improved")

local UIWidget = require("scripts/managers/ui/ui_widget")
local DebuffDurationRing = mod:io_dofile("enemies_improved/scripts/mods/enemies_improved/utils/debuff_duration_ring")
local get_buff_duration_progress = DebuffDurationRing and DebuffDurationRing.get_progress
local LINKED_KEYWORD_TIMING = DebuffDurationRing and DebuffDurationRing.linked_keyword_timing
local DebuffStats = mod:io_dofile("enemies_improved/scripts/mods/enemies_improved/utils/debuff_stats")
local DebuffNames = mod:io_dofile("enemies_improved/scripts/mods/enemies_improved/utils/debuff_names")
local HealthbarColours = mod:io_dofile("enemies_improved/scripts/mods/enemies_improved/utils/healthbar_colours")
local ScriptUnit_has_extension = ScriptUnit.has_extension
local ScriptUnit_extension = ScriptUnit.extension
local table_sort = table.sort
local math_min = math.min
local math_max = math.max
local math_lerp = math.lerp
local next = next
local Managers = Managers

local MAX_ROWS = 10
local BOSS_DEBUFF_X_START = 0
local NAME_FADE_IN = 0.15
local NAME_VISIBLE = 4.0
local NAME_FADE_OUT = 1
local NAME_TOTAL = NAME_FADE_IN + NAME_VISIBLE + NAME_FADE_OUT

local pool = {}

local fs = mod.frame_settings

local function find_dauntless_banner_unit(template_context)
	local owner_unit = template_context.owner_unit
	local unit = template_context.unit

	if not owner_unit or not unit or not Unit.alive(unit) then
		return nil
	end

	local player_unit_spawn = Managers.state and Managers.state.player_unit_spawn
	local player = player_unit_spawn and player_unit_spawn:owner(owner_unit)
	local owned_units = player and player.owned_units

	if not owned_units then
		return nil
	end

	local unit_position = Unit.world_position(unit, 1)
	local closest_banner
	local closest_distance_squared

	for banner_unit in next, owned_units do
		if Unit.alive(banner_unit) and Unit.get_data(banner_unit, "is_dauntless_banner") ~= nil then
			local banner_position = Unit.world_position(banner_unit, 1)
			local distance_squared = Vector3.distance_squared(banner_position, unit_position)

			if not closest_distance_squared or distance_squared < closest_distance_squared then
				closest_banner = banner_unit
				closest_distance_squared = distance_squared
			end
		end
	end

	return closest_banner
end

local function resolve_conditional_switch_stat_buffs(buff, template)
	local switch_stat_buffs = template.conditional_switch_stat_buffs
	local switch_func = template.conditional_switch_stat_buffs_func

	if not switch_stat_buffs or not switch_func then
		return nil
	end

	local template_data = buff.template_data and buff:template_data()
	local template_context = buff.template_context and buff:template_context()

	if not template_data or not template_context then
		return nil
	end

	local previous_source_unit = template_context.source_unit

	if not previous_source_unit or not Unit.alive(previous_source_unit) then
		template_context.source_unit = find_dauntless_banner_unit(template_context) or previous_source_unit
	end

	local index = switch_func(template_data, template_context)

	template_context.source_unit = previous_source_unit

	if not index then
		return nil
	end

	return switch_stat_buffs[index]
end

local function create_boss_debuff_widget_definition(group_index, x_offset, y_offset)
	local passes = {}
	local content = {}
	local style = {}
	local base_y = y_offset
	local boss_icon_scale = fs.boss_debuff_icon_size or 1
	local ts = fs.text_scale or 1
	local boss_font_size = fs.boss_debuff_stack_font_size or 14
	local icon_sz = 27 * boss_icon_scale * ts
	local stacks_hidden = fs.debuff_stacks_enable == false and fs.debuff_stacks_percentage_enable == false
	local row_height = stacks_hidden and icon_sz or math.max(icon_sz, boss_font_size * ts)
	local row_step = row_height + 4 * ts
	local x_shift = x_offset

	for i = 1, MAX_ROWS do
		local icon_id = "debuff_icon_" .. i
		local ring_id = "debuff_duration_ring_" .. i
		local stack_text_id = "stack_counter_" .. i
		local name_text_id = "debuff_name_" .. i
		local name_slot = i
		local row_offset_y = base_y + ((i - 1) * row_step)
		local ring_size = icon_sz + 6 * ts
		local ring_gap = (ring_size - icon_sz) * 0.5

		content[icon_id] = nil
		content[stack_text_id] = ""
		content[name_text_id] = ""

		passes[#passes + 1] = {
			pass_type = "texture",
			style_id = icon_id .. "_shadow",
			value_id = icon_id,
			visibility_function = function(content, style)
				return content[icon_id] ~= nil and fs.debuff_icons
			end,
		}
		style[icon_id .. "_shadow"] = {
			scale_to_material = true,
			horizontal_alignment = "left",
			vertical_alignment = "center",
			offset = { BOSS_DEBUFF_X_START + 1 + x_shift, row_offset_y + 1, 5 },
			default_offset = { BOSS_DEBUFF_X_START + 1 + x_shift, row_offset_y + 1, 5 },
			size = { icon_sz + 1, icon_sz + 1 },
			default_size = { icon_sz + 1, icon_sz + 1 },
			color = { 255, 0, 0, 0 },
			default_alpha = 255,
		}

		passes[#passes + 1] = {
			pass_type = "ei_debuff_duration_ring",
			style_id = ring_id,
			visibility_function = function(content, style)
				return content[icon_id] ~= nil
					and fs.debuff_duration_ring
					and (style.progress or 0) > 0
			end,
		}
		style[ring_id] = {
			horizontal_alignment = "left",
			vertical_alignment = "center",
			offset = { BOSS_DEBUFF_X_START - ring_gap + x_shift, row_offset_y, 5 },
			default_offset = { BOSS_DEBUFF_X_START - ring_gap + x_shift, row_offset_y, 5 },
			size = { ring_size, ring_size },
			default_size = { ring_size, ring_size },
			color = { 255, 255, 255, 255 },
			progress = 0,
			thickness_ratio = 0.14,
			segments = 28,
		}

		passes[#passes + 1] = {
			pass_type = "texture",
			style_id = icon_id,
			value_id = icon_id,
			visibility_function = function(content, style)
				return content[icon_id] ~= nil and fs.debuff_icons
			end,
		}
		style[icon_id] = {
			scale_to_material = true,
			horizontal_alignment = "left",
			vertical_alignment = "center",
			offset = { BOSS_DEBUFF_X_START + x_shift, row_offset_y, 6 },
			default_offset = { BOSS_DEBUFF_X_START + x_shift, row_offset_y, 6 },
			size = { icon_sz, icon_sz },
			default_size = { icon_sz, icon_sz },
			color = { 255, 255, 255, 255 },
			default_alpha = 255,
		}

		passes[#passes + 1] = {
			pass_type = "text",
			style_id = stack_text_id,
			value_id = stack_text_id,
			visibility_function = function(content, style)
				local v = content[stack_text_id]
				return v ~= nil and v ~= ""
			end,
		}
		style[stack_text_id] = {
			horizontal_alignment = "left",
			vertical_alignment = "center",
			text_horizontal_alignment = "left",
			text_vertical_alignment = "center",
			offset = { BOSS_DEBUFF_X_START + 145 + x_shift, row_offset_y, 8 },
			default_offset = { BOSS_DEBUFF_X_START + 145 + x_shift, row_offset_y, 8 },
			font_type = "proxima_nova_bold",
			font_size = 14 * ts,
			default_font_size = 14 * ts,
			text_color = { 220, 220, 220, 220 },
			size = { 100, 20 },
			default_size = { 100, 20 },
			drop_shadow = true,
			shadow_offset = { 1, 1 },
			shadow_color = { 255, 0, 0, 0 },
			default_alpha = 255,
		}

		passes[#passes + 1] = {
			pass_type = "text",
			style_id = name_text_id,
			value_id = name_text_id,
			visibility_function = function(content, style)
				local v = content[name_text_id]

				if v == nil or v == "" then
					return false
				end

				if fs.debuff_names_list then
					return (fs.split_debuff_types and name_slot == 2) or name_slot == 1
				end

				return true
			end,
		}
		style[name_text_id] = {
			horizontal_alignment = "left",
			vertical_alignment = "center",
			text_horizontal_alignment = "left",
			text_vertical_alignment = "center",
			offset = { BOSS_DEBUFF_X_START + 35 + x_shift, row_offset_y, 7 },
			default_offset = { BOSS_DEBUFF_X_START + 35 + x_shift, row_offset_y, 7 },
			font_type = "proxima_nova_bold",
			font_size = 13 * ts,
			default_font_size = 13 * ts,
			text_color = { 200, 200, 200, 200 },
			size = { 110, 22 },
			default_size = { 110, 22 },
			truncated = true,
			max_lines = 1,
			drop_shadow = true,
			shadow_offset = { 1, 1 },
			shadow_color = { 255, 0, 0, 0 },
			default_alpha = 255,
		}
	end

	return {
		scenegraph_id = "background",
		passes = passes,
		content = content,
		style = style,
	}
end

local function scan_boss_debuffs(unit, widget)
	local fs = mod.frame_settings
	local buff_extension = ScriptUnit_has_extension(unit, "buff_system")

	if not buff_extension then
		local active = widget._active or {}

		for i = 1, #active do
			active[i] = nil
		end

		widget._active = active
		widget._active_count = 0
		return false
	end

	local keywords = buff_extension:keywords()
	local buffs = buff_extension:buffs()
	local active = widget._active or {}
	local active_count = 0
	local split_debuff_types = fs.split_debuff_types
	local keyword_progress = {}

	for i = 1, #active do
		active[i] = nil
	end

	if keywords then
		for keyword, _ in pairs(keywords) do
			local debuff_data = mod.debuffs[keyword]
			if debuff_data then
				local debuff_type = debuff_data.type
				if debuff_type == "dot" and fs.debuff_keyword_enable then
					active_count = active_count + 1
					local entry = pool[#pool]
					if entry then
						pool[#pool] = nil
					else
						entry = {}
					end
					entry.name = keyword
					entry.stacks = 1
					entry.max_stacks = 1
					entry.duration = nil
					entry.duration_progress = nil
					entry.keyword = true
					entry.stat_buffs = nil
					entry.conditional_stat_buffs = nil
					entry.type = "dot"
					active[active_count] = entry
				elseif debuff_type == "utility" and fs.debuff_keyword_enable then
					active_count = active_count + 1
					local entry = pool[#pool]
					if entry then
						pool[#pool] = nil
					else
						entry = {}
					end
					entry.name = keyword
					entry.stacks = 1
					entry.max_stacks = 1
					entry.duration = nil
					entry.duration_progress = nil
					entry.keyword = true
					entry.stat_buffs = nil
					entry.conditional_stat_buffs = nil
					entry.type = "utility"
					active[active_count] = entry
				end
			end
		end
	end

	if buffs then
		for i = 1, #buffs do
			local buff = buffs[i]
			local name = buff:template_name()
			local debuff_data = mod.debuffs[name]
			local template = buff:template()
			local duration_progress

			if fs.debuff_duration_ring then
				duration_progress = get_buff_duration_progress and get_buff_duration_progress(buff, template)

				if duration_progress then
					local buff_duration = type(buff.duration) == "function" and buff:duration() or nil
					local remaining = buff_duration and buff_duration * duration_progress or duration_progress
					local direct = keyword_progress[name]

					if not direct or remaining > direct.remaining then
						keyword_progress[name] = {
							progress = duration_progress,
							remaining = remaining,
						}
					end

					local template_keywords = template.keywords

					if template_keywords then
						for keyword_index = 1, #template_keywords do
							local keyword = template_keywords[keyword_index]
							local current = keyword_progress[keyword]

							if not current or remaining > current.remaining then
								keyword_progress[keyword] = {
									progress = duration_progress,
									remaining = remaining,
								}
							end
						end
					end

					local conditional_keywords = template.conditional_keywords

					if conditional_keywords and keywords then
						for keyword_index = 1, #conditional_keywords do
							local keyword = conditional_keywords[keyword_index]

							if keywords[keyword] then
								local current = keyword_progress[keyword]

								if not current or remaining > current.remaining then
									keyword_progress[keyword] = {
										progress = duration_progress,
										remaining = remaining,
									}
								end
							end
						end
					end
				end
			end

			if debuff_data then
				local debuff_type = debuff_data.type
				if debuff_type == "dot" and fs.debuff_dot_enable ~= false then
					local stacks = buff.stack_count and buff:stack_count() or buff.stacks and buff:stacks() or 1
					active_count = active_count + 1
					local entry = active[active_count]
					if not entry then
						entry = pool[#pool]
						if entry then
							pool[#pool] = nil
						else
							entry = {}
						end
						active[active_count] = entry
					end
					local conditional_stat_buffs = template.conditional_stat_buffs

					if template.conditional_switch_stat_buffs then
						conditional_stat_buffs = resolve_conditional_switch_stat_buffs(buff, template)
							or conditional_stat_buffs
					end

					entry.name = name
					entry.stacks = stacks
					entry.max_stacks = template.max_stacks
					entry.duration = nil
					entry.duration_progress = duration_progress
					entry.keyword = nil
					entry.stat_buffs = template.stat_buffs
					entry.conditional_stat_buffs = conditional_stat_buffs
					entry.type = "dot"
				elseif debuff_type == "utility" and fs.debuff_utility_enable ~= false then
					local stacks = buff.stack_count and buff:stack_count() or buff.stacks and buff:stacks() or 1
					active_count = active_count + 1
					local entry = active[active_count]
					if not entry then
						entry = pool[#pool]
						if entry then
							pool[#pool] = nil
						else
							entry = {}
						end
						active[active_count] = entry
					end
					if name == "increase_damage_taken" then
						template.max_stacks = 1
					end
					local conditional_stat_buffs = template.conditional_stat_buffs

					if template.conditional_switch_stat_buffs then
						conditional_stat_buffs = resolve_conditional_switch_stat_buffs(buff, template)
							or conditional_stat_buffs
					end

					entry.name = name
					entry.stacks = stacks
					entry.max_stacks = template.max_stacks
					entry.duration = nil
					entry.duration_progress = duration_progress
					entry.keyword = nil
					entry.stat_buffs = template.stat_buffs
					entry.conditional_stat_buffs = conditional_stat_buffs
					entry.type = "utility"
				elseif debuff_type == "buff" and fs.debuff_buffs_enable ~= false then
					local stacks = buff.stack_count and buff:stack_count() or buff.stacks and buff:stacks() or 1
					active_count = active_count + 1
					local entry = active[active_count]
					if not entry then
						entry = pool[#pool]
						if entry then
							pool[#pool] = nil
						else
							entry = {}
						end
						active[active_count] = entry
					end
					local conditional_stat_buffs = template.conditional_stat_buffs

					if template.conditional_switch_stat_buffs then
						conditional_stat_buffs = resolve_conditional_switch_stat_buffs(buff, template)
							or conditional_stat_buffs
					end

					entry.name = name
					entry.stacks = stacks
					entry.max_stacks = template.max_stacks
					entry.duration = nil
					entry.duration_progress = duration_progress
					entry.keyword = nil
					entry.stat_buffs = template.stat_buffs
					entry.conditional_stat_buffs = conditional_stat_buffs
					entry.type = "buff"
				end
			end
		end
	end

	for i = 1, active_count do
		local entry = active[i]

		if entry.duration_progress == nil and fs.debuff_duration_ring then
			local keyword_name = entry.keyword and entry.name or (LINKED_KEYWORD_TIMING and LINKED_KEYWORD_TIMING[entry.name])
			local keyword_entry = keyword_name and keyword_progress[keyword_name]

			if keyword_entry then
				entry.duration_progress = keyword_entry.progress
			elseif entry.keyword or entry.type ~= "buff" then
				entry.duration_progress = 1
			end
		end
	end

	for i = active_count + 1, #active do
		local pooled_entry = active[i]

		DebuffStats.reset_entry(pooled_entry)
		pool[#pool + 1] = pooled_entry
		active[i] = nil
	end

	for i = 1, active_count do
		DebuffStats.cache_stats(active[i])
	end

	-- Combine same-type debuffs
	if (fs.debuffs_combine or fs.debuff_group_by == "applied_stats") and active_count > 1 then
		local combined_count = 0
		local combined = widget._combined or {}
		local grouped_dot_map = widget._grouped_dot or {}
		local grouped_utility_map = widget._grouped_util or {}

		for k in next, grouped_dot_map do
			grouped_dot_map[k] = nil
		end
		for k in next, grouped_utility_map do
			grouped_utility_map[k] = nil
		end

		for i = 1, active_count do
			local entry = active[i]
			local name = entry.name
			local max_stacks = entry.max_stacks
			local icon = mod.debuffs
					and mod.debuffs[name]
					and mod.debuffs[name].group
					and mod.debuff_styles[mod.debuffs[name].group]
					and mod.debuff_styles[mod.debuffs[name].group].icon
				or nil
			icon = icon or name
			local debuff_type = entry.type
			local group_key = DebuffStats.group_key(entry, icon)

			local existing

			if debuff_type == "dot" then
				existing = grouped_dot_map[group_key]
			elseif debuff_type == "utility" or debuff_type == "buff" then
				existing = grouped_utility_map[group_key]
			end

			if existing then
				existing.stacks = (existing.stacks or 0) + (entry.stacks or 0)
				existing.max_stacks = (existing.max_stacks or 0) + (entry.max_stacks or 0)
				local duration = nil
				if existing.duration or entry.duration then
					duration = (existing.duration or 0) + (entry.duration or 0)
				end
				existing.duration = duration

				if entry.duration_progress and (not existing.duration_progress or entry.duration_progress > existing.duration_progress) then
					existing.duration_progress = entry.duration_progress
				end
				if entry.stat_buffs then
					existing.stat_buffs = existing.stat_buffs or {}
					for stat_name, val in pairs(entry.stat_buffs) do
						existing.stat_buffs[stat_name] = val
					end
				end
				if entry.conditional_stat_buffs then
					existing.conditional_stat_buffs = existing.conditional_stat_buffs or {}
					for stat_name, val in pairs(entry.conditional_stat_buffs) do
						existing.conditional_stat_buffs[stat_name] = val
					end
				end

				existing._stats = existing._stats or {}
				DebuffStats.add_entry(existing._stats, entry, false)
				existing._stat_contributions = existing._stat_contributions or {}
				DebuffStats.add_entry(existing._stat_contributions, entry, true)
			else
				combined_count = combined_count + 1
				local new_entry = {
					name = name,
					stacks = entry.stacks,
					max_stacks = entry.max_stacks,
					duration = entry.duration,
					duration_progress = entry.duration_progress,
					stat_buffs = entry.stat_buffs and table.clone(entry.stat_buffs) or nil,
					conditional_stat_buffs = entry.conditional_stat_buffs and table.clone(entry.conditional_stat_buffs)
						or nil,
					combined = true,
					type = debuff_type,
				}
				new_entry._stats = {}
				DebuffStats.add_entry(new_entry._stats, entry, false)
				new_entry._stat_contributions = {}
				DebuffStats.add_entry(new_entry._stat_contributions, entry, true)
				combined[combined_count] = new_entry
				if debuff_type == "dot" then
					grouped_dot_map[group_key] = new_entry
				elseif debuff_type == "utility" or debuff_type == "buff" then
					grouped_utility_map[group_key] = new_entry
				end
			end
		end

		for i = 1, combined_count do
			active[i] = combined[i]
		end
		for i = combined_count + 1, active_count do
			active[i] = nil
		end
		active_count = combined_count
	end

	if active_count > 0 then
		table_sort(active, function(a, b)
			return a.stacks > b.stacks
		end)
	end

	widget._active = active
	widget._active_count = active_count
	return active_count > 0
end

local function update_debuff_display(dt, t, widget)
	local fs = mod.frame_settings
	local content = widget.content
	local style = widget.style
	local state_table = widget._state or {}
	local active = widget._active or {}
	local active_count = widget._active_count or 0

	local slide_speed = 16
	local fade_speed = 10
	local stack_speed = 8

	local active_lookup = {}
	local boss_stack_font_size = fs.boss_debuff_stack_font_size or 14
	local x_shift = widget._x_shift or 0
	local y_shift = widget._y_shift or 0
	local ts = fs.text_scale or 1
	local split_gap = 34 * ts

	if fs.debuff_names_list then
		local first_text, second_text = DebuffNames.build_lists(active, active_count, fs.split_debuff_types)

		for i = 1, MAX_ROWS do
			content["debuff_icon_" .. i] = nil
			content["stack_counter_" .. i] = ""
			content["debuff_name_" .. i] = ""

			local ring_style = style["debuff_duration_ring_" .. i]

			if ring_style then
				ring_style.progress = 0
			end
		end

		local name_anchor_style = style.debuff_name_1
		local shared_x = (name_anchor_style and name_anchor_style.default_offset[1])
			or (BOSS_DEBUFF_X_START + 35 + x_shift)
		local shared_alignment = "left"
		local shared_text_alignment = "left"

		local function position_list(slot, list_text, y_base)
			if list_text == "" then
				return
			end

			local list_style = style["debuff_name_" .. slot]

			if not list_style then
				return
			end

			list_style.default_font_size = list_style.default_font_size or 13 * ts
			list_style.default_size[1] = list_style.default_size[1] or 110
			list_style.default_size[2] = list_style.default_size[2] or 22
			list_style.font_size = list_style.default_font_size
			list_style.size[1] = list_style.default_size[1]
			list_style.size[2] = list_style.default_size[2]
			list_style.default_offset[1] = shared_x
			list_style.default_offset[2] = y_base
			list_style.offset[1] = shared_x
			list_style.offset[2] = y_base
			list_style.horizontal_alignment = shared_alignment
			list_style.text_horizontal_alignment = shared_text_alignment
			list_style.truncated = true
			list_style.max_lines = 1
		end

		if fs.split_debuff_types then
			content.debuff_name_1 = first_text
			content.debuff_name_2 = second_text
			position_list(1, first_text, y_shift - split_gap)
			position_list(2, second_text, y_shift + split_gap)
		else
			content.debuff_name_1 = first_text
			position_list(1, first_text, y_shift)
		end

		return
	end

	for index = 1, active_count do
		local debuff = active[index]
		local name = debuff.name
		local stacks = debuff.stacks
		local duration = debuff.duration
		local max_stacks = debuff.max_stacks
		local stat_buffs = debuff.stat_buffs
		local conditional_stat_buffs = debuff.conditional_stat_buffs
		local y_base = 0

		if fs.split_debuff_types then
			if debuff.type == "dot" then
				y_base = -split_gap
			elseif debuff.type == "utility" or debuff.type == "buff" then
				y_base = split_gap
			end
		end

		local state = state_table[name]
		if not state then
			state = {
				alpha = 0,
				scale = 0,
				icon_scale = 1.25,
				prev_stacks = stacks,
				y = y_base,
				name_time = 0,
				name_visible = true,
			}
			state_table[name] = state
		end

		local alpha = state.alpha + dt * 255 * fade_speed
		state.alpha = (alpha < 255) and alpha or 255

		local lerp_t = dt * slide_speed
		if lerp_t > 1 then
			lerp_t = 1
		end
		state.y = math_lerp(state.y, y_base, lerp_t)

		if stacks ~= state.prev_stacks then
			if stacks > state.prev_stacks then
				state.scale = 1
			elseif stacks < state.prev_stacks then
				state.scale = -0.5
			end
		end
		state.prev_stacks = stacks

		local stack_lerp_t = dt * stack_speed
		if stack_lerp_t > 1 then
			stack_lerp_t = 1
		end
		state.scale = math_lerp(state.scale, 0, stack_lerp_t)

		local icon_lerp_t = dt * 6
		if icon_lerp_t > 1 then
			icon_lerp_t = 1
		end
		state.icon_scale = math_lerp(state.icon_scale, 0, icon_lerp_t)

		if fs.debuff_names and state.name_visible then
			state.name_time = state.name_time + dt
			if state.name_time >= NAME_TOTAL and fs.debuff_names_fade == true then
				state.name_visible = false
			end
		end

		active_lookup[name] = true
	end

	for name, state in pairs(state_table) do
		if not active_lookup[name] then
			local alpha = state.alpha - dt * 255 * fade_speed
			if alpha <= 0 then
				state_table[name] = nil
			else
				state.alpha = alpha
			end
		end
	end

	widget._state = state_table

	-- Draw rows
	local dot_index = 0
	local util_index = 0
	local is_horizontal = true
	local boss_icon_scale = fs.boss_debuff_icon_size or 1
	local boss_font_size = fs.boss_debuff_stack_font_size or 14
	local base_icon = 27 * boss_icon_scale * ts
	local stacks_hidden = fs.debuff_stacks_enable == false and fs.debuff_stacks_percentage_enable == false
	local row_step = (stacks_hidden and base_icon or math.max(base_icon, boss_font_size * ts)) + 4 * ts
	local col_step = (stacks_hidden and (base_icon + 5 * ts) or (base_icon + boss_font_size * ts * 3 + 5 * ts))
		* (fs.debuff_gap_padding_scale or 1)
	local stack_offset_x = base_icon + 5 * ts
	local name_offset_x = base_icon + 8 * ts

	for i = 1, MAX_ROWS do
		local icon_id = "debuff_icon_" .. i
		local stack_text_id = "stack_counter_" .. i
		local name_text_id = "debuff_name_" .. i

		local icon_style = style[icon_id]
		local icon_shadow_style = style[icon_id .. "_shadow"]
		local ring_style = style["debuff_duration_ring_" .. i]
		local stack_text_style = style[stack_text_id]
		local name_text_style = style[name_text_id]

		local debuff = active[i]

		if debuff then
			if icon_style then
				icon_style.size[1] = base_icon
				icon_style.size[2] = base_icon
				icon_style.default_size[1] = base_icon
				icon_style.default_size[2] = base_icon
			end
			if icon_shadow_style then
				icon_shadow_style.size[1] = base_icon + 1
				icon_shadow_style.size[2] = base_icon + 1
				icon_shadow_style.default_size[1] = base_icon + 1
				icon_shadow_style.default_size[2] = base_icon + 1
			end
			if ring_style then
				local ring_size = base_icon + 6 * ts

				ring_style.size[1] = ring_size
				ring_style.size[2] = ring_size
				ring_style.default_size[1] = ring_size
				ring_style.default_size[2] = ring_size
			end

			local row_i
			if fs.split_debuff_types then
				if debuff.type == "dot" then
					dot_index = dot_index + 1
					row_i = dot_index
				elseif debuff.type == "utility" or debuff.type == "buff" then
					util_index = util_index + 1
					row_i = util_index
				end
			else
				row_i = i
			end

			local name = debuff.name
			local state = state_table[name]
			local stacks = debuff.stacks
			local duration = debuff.duration
			local max_stacks = debuff.max_stacks
			local stat_buffs = debuff.stat_buffs
			local conditional_stat_buffs = debuff.conditional_stat_buffs

			local col_offset = (row_i - 1) * col_step
			local row_offset_y = 0

			if fs.split_debuff_types then
				if debuff.type == "dot" then
					row_offset_y = -split_gap
				elseif debuff.type == "utility" or debuff.type == "buff" then
					row_offset_y = split_gap
				end
			end

			if is_horizontal then
				local o = icon_shadow_style.offset
				o[1] = BOSS_DEBUFF_X_START + 1 + col_offset + x_shift
				o[2] = row_offset_y + 1 + y_shift
				o = icon_shadow_style.default_offset
				o[1] = BOSS_DEBUFF_X_START + 1 + col_offset + x_shift
				o[2] = row_offset_y + 1 + y_shift

				o = icon_style.offset
				o[1] = BOSS_DEBUFF_X_START + col_offset + x_shift
				o[2] = row_offset_y + y_shift
				o = icon_style.default_offset
				o[1] = BOSS_DEBUFF_X_START + col_offset + x_shift
				o[2] = row_offset_y + y_shift

				o = stack_text_style.offset
				o[1] = BOSS_DEBUFF_X_START + stack_offset_x + col_offset + x_shift
				o[2] = row_offset_y + y_shift
				o = stack_text_style.default_offset
				o[1] = BOSS_DEBUFF_X_START + stack_offset_x + col_offset + x_shift
				o[2] = row_offset_y + y_shift

				content[name_text_id] = ""
			else
				row_offset_y = (row_i - 1) * row_step

				if fs.split_debuff_types then
					if debuff.type == "dot" then
						row_offset_y = -split_gap - ((row_i - 1) * row_step)
					elseif debuff.type == "utility" or debuff.type == "buff" then
						row_offset_y = split_gap + ((row_i - 1) * row_step)
					end
				end

				local o = icon_shadow_style.offset
				o[1] = BOSS_DEBUFF_X_START + 1 + x_shift
				o[2] = row_offset_y + 1 + y_shift
				o = icon_shadow_style.default_offset
				o[1] = BOSS_DEBUFF_X_START + 1 + x_shift
				o[2] = row_offset_y + 1 + y_shift

				o = icon_style.offset
				o[1] = BOSS_DEBUFF_X_START + x_shift
				o[2] = row_offset_y + y_shift
				o = icon_style.default_offset
				o[1] = BOSS_DEBUFF_X_START + x_shift
				o[2] = row_offset_y + y_shift

				o = stack_text_style.offset
				o[1] = BOSS_DEBUFF_X_START + (145 * ts) + x_shift
				o[2] = row_offset_y + y_shift
				o = stack_text_style.default_offset
				o[1] = BOSS_DEBUFF_X_START + (145 * ts) + x_shift
				o[2] = row_offset_y + y_shift

				o = name_text_style.offset
				o[1] = BOSS_DEBUFF_X_START + name_offset_x + x_shift
				o[2] = row_offset_y + y_shift
				o = name_text_style.default_offset
				o[1] = BOSS_DEBUFF_X_START + name_offset_x + x_shift
				o[2] = row_offset_y + y_shift
			end

			if ring_style then
				local ring_size_multiplier = fs.debuff_duration_ring_size or 1

				ring_style.thickness_ratio = fs.debuff_duration_ring_thickness or 0.14

				if fs.debuff_icons then
					local ring_gap = (ring_style.default_size[1] - icon_style.default_size[1]) * 0.5

					ring_style.offset[1] = icon_style.default_offset[1] - ring_gap
					ring_style.offset[2] = icon_style.default_offset[2]
					ring_style.default_offset[1] = icon_style.default_offset[1] - ring_gap
					ring_style.default_offset[2] = icon_style.default_offset[2]
					ring_style.ring_scale = ring_size_multiplier
				else
					local font_size = stack_text_style.default_font_size or boss_font_size * ts
					local ring_size = math_max(font_size * 1.5, 16)
					local text_size_y = stack_text_style.default_size[2] or 20

					ring_style.size[1] = ring_size
					ring_style.size[2] = ring_size
					ring_style.default_size[1] = ring_size
					ring_style.default_size[2] = ring_size
					ring_style.offset[1] = stack_text_style.default_offset[1]
					ring_style.offset[2] = stack_text_style.default_offset[2] + text_size_y * 0.5 - ring_size * 0.5
					ring_style.default_offset[1] = ring_style.offset[1]
					ring_style.default_offset[2] = ring_style.offset[2]
					ring_style.ring_scale = ring_size_multiplier
				end
			end

			local at_max_stacks = false
			if not duration and max_stacks and stacks >= max_stacks then
				stacks = max_stacks
				at_max_stacks = true
			end

			if state then
				local debuff_group = mod.debuffs and mod.debuffs[name] and mod.debuffs[name].group
				local debuff_icon = debuff_group
					and mod.debuff_styles[debuff_group]
					and mod.debuff_styles[debuff_group].icon
				content[icon_id] = debuff_icon or "content/ui/materials/icons/generic/danger"

				-- Percentage calculation
				local stack_buff_percentage = ""

				if debuff.combined then
					stack_buff_percentage = DebuffStats.combined_percentage(debuff) or ""
				elseif stat_buffs then
					stack_buff_percentage = DebuffStats.best_percentage(stat_buffs, stacks) or ""
				elseif conditional_stat_buffs then
					stack_buff_percentage = DebuffStats.best_percentage(conditional_stat_buffs, stacks) or ""
				end

				local stack_str = ""
				if fs.debuff_stacks_enable and duration then
					stack_str = duration .. "s"
				elseif fs.debuff_stacks_percentage_enable ~= false and stack_buff_percentage ~= "" then
					stack_str = stack_buff_percentage .. "%"
				elseif fs.debuff_stacks_enable then
					if fs.debuff_stacks_show_x then
						if fs.debuff_stacks_show_x_space then
							stack_str = "x " .. stacks
						else
							stack_str = "x" .. stacks
						end
					else
						stack_str = tostring(stacks)
					end
				end
				content[stack_text_id] = stack_str

				if is_horizontal then
					content[name_text_id] = ""
				elseif fs.debuff_names then
					if state.name_visible then
						local loc = ""
						if fs.debuffs_abrv == "text_abrv" then
							loc = mod.custom_localize(name .. "_abrv")
						elseif fs.debuffs_abrv == "stats_only" then
							loc = DebuffStats.format_stats(debuff)
						else
							loc = mod.custom_localize(name)
						end
						if loc == "" or loc == nil or string.starts(tostring(loc), "<") then
							if fs.debuffs_abrv == "stats_only" then
								loc = DebuffStats.short_name(name)
							else
								loc = mod.custom_localize(name)
							end
						end
						if debuff.combined and fs.debuffs_abrv ~= "stats_only" then
							loc = string.gsub(loc, "%s*%b()%s*", "")
							loc = string.gsub(loc, "%s+$", "")
						end
						content[name_text_id] = loc
					else
						content[name_text_id] = ""
					end
				else
					content[name_text_id] = ""
				end

				local colour = debuff_group
						and mod.debuff_styles[debuff_group]
						and mod.debuff_styles[debuff_group].colour
					or { 255, 255, 255, 255 }

				icon_style.color[2] = colour[2] or 255
				icon_style.color[3] = colour[3] or 255
				icon_style.color[4] = colour[4] or 255

				if fs.debuff_stagger_enable and mod.debuffs[name] and mod.debuffs[name].group == "stagger" then
					icon_style.color[2] = fs.outline_stagger_colour[2] or 100
					icon_style.color[3] = fs.outline_stagger_colour[3] or 200
					icon_style.color[4] = fs.outline_stagger_colour[4] or 255
				end

				if ring_style then
					local progress = debuff.duration_progress

					ring_style.progress = type(progress) == "number" and math_min(math_max(progress, 0), 1) or 0

					if fs.debuff_duration_ring_colour_mode == "custom" then
						local ring_colour = fs.debuff_duration_ring_colour or { 255, 255, 255, 255 }
						ring_style.color[1] = ring_colour[1] or 255
						ring_style.color[2] = ring_colour[2] or 255
						ring_style.color[3] = ring_colour[3] or 255
						ring_style.color[4] = ring_colour[4] or 255
					else
						ring_style.color[1] = icon_style.color[1] or 255
						ring_style.color[2] = icon_style.color[2]
						ring_style.color[3] = icon_style.color[3]
						ring_style.color[4] = icon_style.color[4]
					end
				end

				if fs.debuff_max_stacks_colour_toggle and at_max_stacks then
					stack_text_style.text_color[2] = fs.debuff_max_stacks_colour[2] or 255
					stack_text_style.text_color[3] = fs.debuff_max_stacks_colour[3] or 255
					stack_text_style.text_color[4] = fs.debuff_max_stacks_colour[4] or 255
				elseif fs.debuff_stacks_icon_colour then
					stack_text_style.text_color[2] = colour[2] or 255
					stack_text_style.text_color[3] = colour[3] or 255
					stack_text_style.text_color[4] = colour[4] or 255
				else
					stack_text_style.text_color[2] = fs.secondary_colour[2] or 220
					stack_text_style.text_color[3] = fs.secondary_colour[3] or 220
					stack_text_style.text_color[4] = fs.secondary_colour[4] or 220
				end

				stack_text_style.font_size = boss_stack_font_size * ts
			end
		else
			content[icon_id] = nil
			content[stack_text_id] = nil
			content[name_text_id] = nil

			if ring_style then
				ring_style.progress = 0
			end
		end
	end
end

local has_toughness_bar = function(widget)
	if not widget then
		return false
	end

	local toughness_widget = widget.toughness

	return toughness_widget and toughness_widget.visible or false
end

local get_bar_offsets = function(widget)
	local x_offset = 0
	local y_offset = 0

	if not widget then
		return x_offset, y_offset
	end

	local health_widget = widget.health

	if not health_widget then
		return x_offset, y_offset
	end

	if health_widget.offset then
		x_offset = health_widget.offset[1] or 0
		y_offset = health_widget.offset[2] or 0
	end

	local bar_style = health_widget.style and health_widget.style.bar

	if bar_style and bar_style.offset then
		x_offset = x_offset + (bar_style.offset[1] or 0)
		y_offset = y_offset + (bar_style.offset[2] or 0)
	end

	return x_offset, y_offset
end

local function ensure_boss_debuff_widget(self, widget_group, group_index)
	if not self or not widget_group then
		return nil
	end

	local widget = widget_group.boss_debuff

	if widget then
		return widget
	end

	local x_offset, y_offset = get_bar_offsets(widget_group)
	local definition = create_boss_debuff_widget_definition(group_index, x_offset, y_offset)
	local health_widget = widget_group.health

	if health_widget and health_widget.scenegraph_id then
		definition.scenegraph_id = health_widget.scenegraph_id
	end

	widget = self:_create_widget("boss_debuffs_" .. group_index, definition)
	widget._active = {}
	widget._active_count = 0
	widget._state = {}
	widget._combined = {}
	widget._grouped_dot = {}
	widget._grouped_util = {}
	widget._x_shift = x_offset
	widget._y_shift = y_offset
	widget._has_toughness = has_toughness_bar(widget_group)
	widget_group.boss_debuff = widget

	return widget
end

local function clear_boss_debuff_widget(widget)
	if not widget then
		return
	end

	local content = widget.content
	local style = widget.style

	for i = 1, MAX_ROWS do
		content["debuff_icon_" .. i] = nil
		content["stack_counter_" .. i] = nil
		content["debuff_name_" .. i] = nil

		local ring_style = style and style["debuff_duration_ring_" .. i]
		if ring_style then
			ring_style.progress = 0
		end
	end

	widget._active = {}
	widget._active_count = 0
	widget._state = {}
	widget._combined = {}
	widget._grouped_dot = {}
	widget._grouped_util = {}
end

local boss_bar_recolour_ids = { "bar", "ghost" }
local boss_bar_capture_ids = { "bar", "ghost", "max", "background" }
local boss_bar_base_colours = {}
local boss_bar_applied_groups = {}

local function copy_colour(colour)
	if type(colour) ~= "table" then
		return { 255, 255, 255, 255 }
	end

	return { colour[1] or 255, colour[2] or 255, colour[3] or 255, colour[4] or 255 }
end

local function set_style_colour(style, colour, preserve_alpha)
	if not style or not colour or type(style.color) ~= "table" then
		return
	end

	local new_colour = copy_colour(colour)

	if preserve_alpha then
		new_colour[1] = style.color[1]
	end

	style.color = new_colour
end

local function capture_widget_colours(widget)
	local colours = {}

	if not widget or not widget.style then
		return colours
	end

	for i = 1, #boss_bar_capture_ids do
		local style_id = boss_bar_capture_ids[i]
		local style = widget.style[style_id]

		if style and type(style.color) == "table" then
			colours[style_id] = copy_colour(style.color)
		end
	end

	return colours
end

local function capture_boss_bar_colours(widget_group, group_index)
	if not widget_group or boss_bar_base_colours[group_index] then
		return
	end

	boss_bar_base_colours[group_index] = {
		health = capture_widget_colours(widget_group.health),
		toughness = capture_widget_colours(widget_group.toughness),
	}
end

local function restore_boss_bar_colours(widget_group, group_index)
	if not widget_group or not boss_bar_applied_groups[group_index] then
		return
	end

	local base = boss_bar_base_colours[group_index]

	if not base then
		boss_bar_applied_groups[group_index] = nil
		return
	end

	local widgets = {
		health = widget_group.health,
		toughness = widget_group.toughness,
	}

	for widget_name, widget in pairs(widgets) do
		local saved = base[widget_name]

		if widget and widget.style and saved then
			for i = 1, #boss_bar_capture_ids do
				local style_id = boss_bar_capture_ids[i]
				local style = widget.style[style_id]
				local colour = saved[style_id]

				if style and colour then
					style.color = copy_colour(colour)
				end
			end
		end
	end

	boss_bar_applied_groups[group_index] = nil
end

local function apply_boss_bar_colours(widget_group, unit, group_index)
	local widget = widget_group and widget_group.health

	if not widget or not widget.style or not unit or not Unit.alive(unit) then
		return
	end

	local colour = HealthbarColours.resolve(unit)

	if not colour then
		return
	end

	for i = 1, #boss_bar_recolour_ids do
		local style_id = boss_bar_recolour_ids[i]
		set_style_colour(widget.style[style_id], colour, style_id == "ghost")
	end

	boss_bar_applied_groups[group_index] = true
end

-- Hooks
mod:hook_safe("HudElementBossHealth", "init", function(self, parent, draw_layer, start_scale)
	local groups = self._widget_groups
	if not groups then
		return
	end

	for group_index in next, boss_bar_base_colours do
		boss_bar_base_colours[group_index] = nil
	end
	for group_index in next, boss_bar_applied_groups do
		boss_bar_applied_groups[group_index] = nil
	end

	-- apply offsets and debuffs
	for i = 1, #groups do
		if groups[i] then
			capture_boss_bar_colours(groups[i], i)
			ensure_boss_debuff_widget(self, groups[i], i)
		end
	end
end)

mod:hook_safe("HudElementBossHealth", "update", function(self, dt, t, ui_renderer, render_settings, input_service)
	local fs = mod.frame_settings

	if not fs.hb_toggle_base_boss_healthbar then
		self:_set_active(false)
	end

	local widget_groups = self._widget_groups
	if not widget_groups then
		return
	end

	for i = 1, #widget_groups do
		capture_boss_bar_colours(widget_groups[i], i)
	end

	local use_ei_colours = fs.hb_boss_use_ei_colours == true
	local colour_occupied = {}
	local enabled = fs.debuff_boss_healthbar_enable and fs.debuff_enable and self._is_active
	local active_targets_array = self._active_targets_array or {}
	local num_active_targets = #active_targets_array
	local num_health_bars_to_update = enabled and math.min(num_active_targets, self._max_health_bars or 2) or 0
	local occupied = {}

	if use_ei_colours then
		local num_bars = math.min(num_active_targets, self._max_health_bars or 2)

		for i = 1, num_bars do
			local widget_group_index = num_active_targets > 1 and i + 1 or i
			local widget_group = widget_groups[widget_group_index]
			local target = active_targets_array[i]
			local unit = target and target.unit

			if widget_group and unit and Unit.alive(unit) then
				colour_occupied[widget_group_index] = true
				apply_boss_bar_colours(widget_group, unit, widget_group_index)
			end
		end
	end

	for i = 1, num_health_bars_to_update do
		local widget_group_index = num_active_targets > 1 and i + 1 or i
		local widget_group = widget_groups[widget_group_index]
		local target = active_targets_array[i]
		local unit = target and target.unit

		if unit and Unit.alive(unit) then
			if not widget_group and self._get_or_create_widget_group then
				widget_group = self:_get_or_create_widget_group(widget_group_index)
			end

			local debuff_widget = ensure_boss_debuff_widget(self, widget_group, widget_group_index)

			if debuff_widget then
				occupied[widget_group_index] = true

				local x_offset, y_offset = get_bar_offsets(widget_group)

				debuff_widget._x_shift = x_offset
				debuff_widget._y_shift = y_offset
				debuff_widget._has_toughness = has_toughness_bar(widget_group)

				scan_boss_debuffs(unit, debuff_widget)
				update_debuff_display(dt, t, debuff_widget)
			end
		end
	end

	for i = 1, #widget_groups do
		if not occupied[i] and widget_groups[i] then
			clear_boss_debuff_widget(widget_groups[i].boss_debuff)
		end
	end

	for i = 1, #widget_groups do
		local widget_group = widget_groups[i]

		if not use_ei_colours or not colour_occupied[i] then
			restore_boss_bar_colours(widget_group, i)
		end
	end
end)

mod:hook_safe("HudElementBossHealth", "event_boss_encounter_end", function(self, unit, boss_extension)
	local widget_groups = self._widget_groups
	if not widget_groups then
		return
	end

	local active_targets_array = self._active_targets_array or {}
	local num_active = #active_targets_array
	local occupied = {}

	for i = 1, num_active do
		local idx = num_active > 1 and i + 1 or i
		occupied[idx] = true
	end

	for i = 1, #widget_groups do
		local widget_group = widget_groups[i]

		if widget_group and not occupied[i] then
			clear_boss_debuff_widget(widget_group.boss_debuff)
			restore_boss_bar_colours(widget_group, i)
		end
	end
end)
