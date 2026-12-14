local UIPasses = require("scripts/managers/ui/ui_passes")
local DefaultPassStyles = require("scripts/ui/default_pass_styles")

local Vector3 = Vector3
local math_ceil = math.ceil
local math_floor = math.floor
local math_cos = math.cos
local math_sin = math.sin
local math_pi = math.pi
local math_min = math.min
local math_max = math.max
local math_clamp = math.clamp

local START_ANGLE = -math_pi * 0.5
local FULL_TURN = math_pi * 2
local stack_states = setmetatable({}, { __mode = "k" })
local linked_keyword_timing = {
	toxin_damage_debuff = "toxin",
	toxin_damage_debuff_monster = "toxin",
}

local function scale_point(x, y, scale)
	local pos_x = x > 0 and math_max(x * scale, 1) or x * scale
	local pos_y = y > 0 and math_max(y * scale, 1) or y * scale

	return Vector3(pos_x, 0, pos_y)
end

local function get_interval(template)
	local interval = template and template.interval

	if type(interval) == "number" then
		return interval
	end

	if type(interval) == "table" then
		local min_interval = interval[1]
		local max_interval = interval[2] or min_interval

		if type(min_interval) == "number" and type(max_interval) == "number" then
			return (min_interval + max_interval) * 0.5
		end
	end

	return nil
end

local function get_stack_progress(buff, template, duration)
	if not template or not template.interval_stack_removal or template.duration_func or template.duration_per_stack then
		return nil
	end

	local interval = get_interval(template)

	if not interval or interval <= 0 then
		return nil
	end

	local stack_count = type(buff.stack_count) == "function" and buff:stack_count() or nil
	local start_time = type(buff.start_time) == "function" and buff:start_time() or nil
	local extension_manager = Managers and Managers.state and Managers.state.extension
	local now = extension_manager
		and type(extension_manager.latest_fixed_t) == "function"
		and extension_manager:latest_fixed_t()

	if not stack_count or stack_count < 1 or not start_time or not now then
		return nil
	end

	local elapsed = now - start_time

	if elapsed < 0 then
		return nil
	end

	local first_removal = math_max(1, math_ceil(duration / interval))
	local stack_state = stack_states[buff]
	local total_stacks

	if not stack_state or stack_state.start_time ~= start_time then
		local removed = 0
		local first_removal_time = first_removal * interval

		if elapsed >= first_removal_time then
			removed = math_floor(elapsed / interval) - first_removal + 1
		end

		total_stacks = stack_count + math_max(removed, 0)
		stack_states[buff] = {
			start_time = start_time,
			stack_count = stack_count,
			total_stacks = total_stacks,
		}
	else
		if stack_count > stack_state.stack_count then
			stack_state.total_stacks = stack_state.total_stacks + (stack_count - stack_state.stack_count)
		end

		stack_state.stack_count = stack_count
		total_stacks = stack_state.total_stacks
	end

	local lifetime = (first_removal + total_stacks - 1) * interval

	if lifetime <= 0 then
		return nil
	end

	return math_clamp((lifetime - elapsed) / lifetime, 0, 1)
end

local function get_progress(buff, template)
	if not buff or type(buff.duration_progress) ~= "function" then
		return nil
	end

	local duration = type(buff.duration) == "function" and buff:duration() or nil
	local progress = buff:duration_progress()

	if type(progress) ~= "number" then
		return nil
	end

	if not duration and not (template and template.duration_func) then
		if progress < 1 then
			return progress
		end

		return nil
	end

	if duration then
		local stack_progress = get_stack_progress(buff, template, duration)

		if stack_progress then
			return stack_progress
		end
	end

	return progress
end

local function draw(pass, ui_renderer, ui_style, ui_content, position, size)
	if not ui_renderer or not ui_style or not position or not size then
		return
	end

	local progress = ui_style.progress

	if type(progress) ~= "number" or progress <= 0 then
		return
	end

	progress = math_clamp(progress, 0, 1)

	local gui = ui_renderer.gui
	local gui_triangle = Gui and Gui.triangle

	if not gui or not gui_triangle then
		return
	end

	local render_settings = ui_renderer.render_settings
	local alpha_multiplier = render_settings and render_settings.alpha_multiplier or 1
	local color_intensity_multiplier = render_settings and render_settings.color_intensity_multiplier or 1
	local style_color = ui_style.color or { 255, 255, 255, 255 }
	local color = Color(
		style_color[1] * alpha_multiplier,
		style_color[2] * color_intensity_multiplier,
		style_color[3] * color_intensity_multiplier,
		style_color[4] * color_intensity_multiplier
	)
	local layer = position[3]

	if render_settings and render_settings.start_layer then
		layer = render_settings.start_layer + layer
	end

	local scale = ui_renderer.scale or 1
	local center_x = position[1] + size[1] * 0.5
	local center_y = position[2] + size[2] * 0.5
	local radius = math_min(size[1], size[2]) * 0.5 * (ui_style.ring_scale or 1)
	local thickness_ratio = math_clamp(ui_style.thickness_ratio or 0.14, 0, 1)
	local inner_radius = math_max(radius * (1 - thickness_ratio), 0)

	if radius <= 0 then
		return
	end

	local sweep = FULL_TURN * progress
	local segments = math_max(1, math_ceil((ui_style.segments or 28) * progress))
	local step = sweep / segments
	local is_pie = inner_radius <= 0.001
	local center = scale_point(center_x, center_y, scale)

	for i = 0, segments - 1 do
		local angle_0 = START_ANGLE + step * i
		local angle_1 = angle_0 + step
		local cos_0 = math_cos(angle_0)
		local sin_0 = math_sin(angle_0)
		local cos_1 = math_cos(angle_1)
		local sin_1 = math_sin(angle_1)
		local outer_x_0 = center_x + cos_0 * radius
		local outer_y_0 = center_y + sin_0 * radius
		local outer_x_1 = center_x + cos_1 * radius
		local outer_y_1 = center_y + sin_1 * radius

		if is_pie then
			gui_triangle(
				gui,
				center,
				scale_point(outer_x_0, outer_y_0, scale),
				scale_point(outer_x_1, outer_y_1, scale),
				layer,
				color
			)
		else
			local inner_x_0 = center_x + cos_0 * inner_radius
			local inner_y_0 = center_y + sin_0 * inner_radius
			local inner_x_1 = center_x + cos_1 * inner_radius
			local inner_y_1 = center_y + sin_1 * inner_radius

			gui_triangle(
				gui,
				scale_point(inner_x_0, inner_y_0, scale),
				scale_point(outer_x_0, outer_y_0, scale),
				scale_point(outer_x_1, outer_y_1, scale),
				layer,
				color
			)
			gui_triangle(
				gui,
				scale_point(inner_x_0, inner_y_0, scale),
				scale_point(outer_x_1, outer_y_1, scale),
				scale_point(inner_x_1, inner_y_1, scale),
				layer,
				color
			)
		end
	end
end

local function init()
	return {}
end

if not DefaultPassStyles.ei_debuff_duration_ring then
	DefaultPassStyles.ei_debuff_duration_ring = {
		color = { 255, 255, 255, 255 },
		offset = { 0, 0, 0 },
	}
end

if not UIPasses.ei_debuff_duration_ring then
	UIPasses.ei_debuff_duration_ring = {
		init = init,
		draw = draw,
	}
end

return {
	get_progress = get_progress,
	linked_keyword_timing = linked_keyword_timing,
}
