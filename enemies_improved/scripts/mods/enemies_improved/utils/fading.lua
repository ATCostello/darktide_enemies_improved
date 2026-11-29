local mod = get_mod("enemies_improved")
mod:io_dofile("enemies_improved/scripts/mods/enemies_improved/enemies_improved_localization")

local Managers_player = Managers.player
local Managers_ui = Managers.ui
local next = next
local Unit_world_position = Unit.world_position
local Camera_world_position = Camera.world_position
local Camera_world_rotation = Camera.world_rotation
local Quaternion_forward = Quaternion.forward
local math_sqrt = math.sqrt
local math_clamp = math.clamp
local math_abs = math.abs
local table_sort = table.sort

local DEPTH_THRESHOLD = 0.05
local MAX_STACK_DIST_SQ = 100
local MAX_DEPTH_STACK = 100
local ALIGNMENT_NEAR = 0.96
local ALIGNMENT_FAR = 0.96

local function _marker_depth_sort(a, b)
	return a.depth < b.depth
end

-----------------------------------------------------------------------
-- Marker Distance * Fade
-----------------------------------------------------------------------
mod.world_to_screen = function(self, world_markers, world_pos)
	local camera = self:_get_camera()

	if not camera then
		return nil
	end

	return Camera.world_to_screen(camera, world_pos)
end

mod.apply_marker_fade = function(self)
	local fs = mod.frame_settings
	local markers_by_id = mod._markers_by_id

	if not markers_by_id then
		return
	end

	local ui_manager = Managers_ui
	local hud = ui_manager and ui_manager:get_hud()
	local world_markers = hud and hud._elements and hud:element("HudElementWorldMarkers")

	if not world_markers then
		return
	end

	local player = Managers_player:local_player(1)
	if not player then
		return
	end

	local player_unit = player.player_unit
	if not player_unit or not mod.detect_alive(player_unit) then
		return
	end

	local camera = world_markers:_get_camera()
	if not camera then
		return
	end

	local cam_pos = Camera_world_position(camera)
	local cam_rot = Camera_world_rotation(camera)
	local cam_forward = Quaternion_forward(cam_rot)

	local wp = Unit_world_position(player_unit, 1)
	if not wp then
		return
	end

	local px, py, pz = wp.x, wp.y, wp.z
	local cx, cy, cz = cam_pos.x, cam_pos.y, cam_pos.z
	local fx, fy, fz = cam_forward.x, cam_forward.y, cam_forward.z

	local STACK_FADE_FACTOR = fs.depth_fading_amount or 0.7
	local global_opacity = fs.global_opacity or 1

	if fs.adjust_ads_opacity then
		global_opacity = fs.global_opacity
				and ((fs.is_ads and fs.global_opacity * fs.ads_opacity_mult) or fs.global_opacity)
			or (fs.is_ads and 1 * fs.ads_opacity_mult)
			or 1

		if global_opacity > 1 then
			global_opacity = 1
		elseif global_opacity < 0 then
			global_opacity = 0
		end
	end

	local marker_list = mod._marker_list
	if not marker_list then
		marker_list = {}
		mod._marker_list = marker_list
	end

	local list_count = #marker_list
	for i = 1, list_count do
		marker_list[i] = nil
	end

	local enemy_cache = mod.enemy_cache
	local resolved_draw_distance = mod.resolved_draw_distance
	local detect_alive = mod.detect_alive

	-- BUILD MARKER LIST
	for _, marker in next, markers_by_id do
		local unit = marker and marker.unit
		if unit and detect_alive(unit) then
			local t = marker.type
			if t == "enemies_improved" or t == "enemy_utility_debuff" then
				local mwp = Unit_world_position(unit, 1)
				if mwp then
					local x, y, z = mwp.x, mwp.y, mwp.z

					local dx = x - px
					local dy = y - py
					local dz = z - pz
					local dist_sq = dx * dx + dy * dy + dz * dz

					local tx = x - cx
					local ty = y - cy
					local tz = z - cz
					local depth = tx * fx + ty * fy + tz * fz

					local idx = #marker_list + 1
					local entry = marker_list[idx]
					if not entry then
						entry = {}
						marker_list[idx] = entry
					end

					entry.marker = marker
					entry.x, entry.y, entry.z = x, y, z
					entry.dist_sq = dist_sq
					entry.depth = depth

					local cache_entry = enemy_cache and enemy_cache[unit]
					local breed_name = cache_entry and cache_entry.breed_name
					entry.fade_distance = resolved_draw_distance(breed_name)
				end
			end
		end
	end

	local marker_count = #marker_list
	if marker_count == 0 then
		return
	end

	table_sort(marker_list, _marker_depth_sort)

	-- MAIN LOOP
	for i = 1, marker_count do
		local data = marker_list[i]
		local marker = data.marker

		local draw_distance = data.fade_distance or fs.draw_distance
		local fade_start = draw_distance * 0.9
		local fade_end = draw_distance
		local dist_fade_start_sq = fade_start * fade_start
		local dist_fade_end_sq = fade_end * fade_end

		local fade
		local dist_sq = data.dist_sq

		if dist_sq >= (dist_fade_end_sq - 0.01) then
			fade = 0
		elseif dist_sq > dist_fade_start_sq then
			local t = (dist_sq - dist_fade_start_sq) / (dist_fade_end_sq - dist_fade_start_sq)
			fade = (1 - t) * (1 - t)
		else
			fade = 1
		end

		local depth_fade = 1
		local data_x, data_y, data_z = data.x, data.y, data.z
		local data_depth = data.depth

		for j = 1, i - 1 do
			local front = marker_list[j]

			local dx = front.x - data_x
			local dy = front.y - data_y
			local dz = front.z - data_z
			local dist_sq_between = dx * dx + dy * dy + dz * dz

			if dist_sq_between < MAX_STACK_DIST_SQ then
				local ftx = front.x - cx
				local fty = front.y - cy
				local ftz = front.z - cz

				local dtx = data_x - cx
				local dty = data_y - cy
				local dtz = data_z - cz

				local front_len_sq = ftx * ftx + fty * fty + ftz * ftz
				local data_len_sq = dtx * dtx + dty * dty + dtz * dtz

				if front_len_sq > 0 and data_len_sq > 0 then
					local inv_front_len = 1 / math_sqrt(front_len_sq)
					local inv_data_len = 1 / math_sqrt(data_len_sq)
					local alignment = (ftx * dtx + fty * dty + ftz * dtz) * (inv_front_len * inv_data_len)
					local depth_delta = data_depth - front.depth

					if depth_delta > DEPTH_THRESHOLD and depth_delta < MAX_DEPTH_STACK then
						local t = math_clamp(depth_delta / MAX_DEPTH_STACK, 0, 1)
						local required_alignment = ALIGNMENT_NEAR + (ALIGNMENT_FAR - ALIGNMENT_NEAR) * t

						if alignment > required_alignment then
							local scaled = 1 - (1 - STACK_FADE_FACTOR) * (1 - t) * (1 - t)
							depth_fade = depth_fade * scaled
						end
					end
				end
			end
		end

		local final_alpha = math_clamp(fade * depth_fade * global_opacity, 0, 1)
		local widget = marker.widget

		if widget then
			if marker.type == "enemies_improved" then
				marker._ei_fade_alpha = final_alpha
				widget.alpha_multiplier = (marker.alpha_multiplier or 1) * final_alpha
			elseif math_abs((marker._last_alpha or 1) - final_alpha) >= 0.02 then
				marker._last_alpha = final_alpha
				marker.alpha_multiplier = final_alpha

				local style = widget.style
				if style then
					for key, style_data in next, style do
						if key ~= "damage_numbers" then
							local default_alpha = style_data.default_alpha
							if default_alpha then
								local a = default_alpha * final_alpha
								local color = style_data.color
								if color then
									color[1] = a
								end
								local text_color = style_data.text_color
								if text_color then
									text_color[1] = a
								end
							end
						end
					end
				end
			end
		end
	end
end
