local mod = get_mod("enemies_improved")

local ScriptWorld = require("scripts/foundation/utilities/script_world")

local P3D = {}
P3D.__index = P3D

local PENDING_KEY = "ei_preview_3d_pending"
local PACKAGE_REF = "enemies_improved_preview"

local WORLD_LAYER = 35
local CAMERA_FOV = 30
local FRAME_FILL = 1.375
local PREVIEW_ZOOM = 1.2
local FRAME_CENTRE = 0.52
local GUARD_FRAMES = 30
local LOAD_TIMEOUT = 30
local SPAWN_SEED = 7
local BASE_YAW = math.pi + 0.45
local FORCE_STREAM_TIMEOUT = 2
local FORCE_TEXTURE_TIMEOUT = 12
local STREAM_ATTEMPTS = 3
local STREAM_WAIT = 16
local LOD_SETTLE_FRAMES = 6

local LOD_NAMES = { "lod", "lod_shadow" }

local VIEWPORT_TYPE = "default"
local PREVIEW_LEVEL = "content/levels/ui/cosmetics_preview/cosmetics_preview"
local SHADING_ENVIRONMENT = "content/shading_environments/ui/inventory"

local LIGHT_UNIT = "core/units/light"
local LIGHT_FALLOFF_START = 1
local LIGHT_INTENSITY_SCALE = 0.3
local LIGHT_RIG = {
	{ { -1.1, -1.5, 2.3 }, { 1, 0.95, 0.88 }, 250, 12 }, -- key
	{ { 1.5, -1.3, 1.1 }, { 0.72, 0.8, 1 }, 90, 10 }, -- fill
	{ { 0.4, 2.2, 1.9 }, { 0.85, 0.9, 1 }, 140, 11 }, -- rim
}
local OUTLINE_LAYERS = { "minion_outline", "minion_outline_reversed_depth" }
local ShadingEnvironment = ShadingEnvironment

local world_counter = 0

local function crumb(msg)
	mod:info("[ei_preview] %s", msg)
end

local function save_settings()
	local S = mod.settings_api

	if S and type(S.save) == "function" then
		S.save()

		return
	end

	local dmf = get_mod("DMF")
	local save = dmf and dmf.save_unsaved_settings_to_file

	if type(save) == "function" then
		save()
	end
end

local function set_pending(value)
	if mod:get(PENDING_KEY) ~= value then
		mod:set(PENDING_KEY, value)
		save_settings()
	end
end

local function can_get(kind, name)
	if not name or name == "" or type(Application) ~= "table" or type(Application.can_get_resource) ~= "function" then
		return false
	end

	return Application.can_get_resource(kind, name) and true or false
end

-----------------------------------------------------------------------
-- Game modules
-----------------------------------------------------------------------

local deps, deps_error

local function get_deps()
	if deps then
		return deps
	end

	if deps_error then
		return nil, deps_error
	end

	deps = {
		UIWorldSpawner = require("scripts/managers/ui/ui_world_spawner"),
		MinionVisualLoadout = require("scripts/utilities/minion_visual_loadout"),
		VisualLoadoutCustomization = require(
			"scripts/extension_systems/visual_loadout/utilities/visual_loadout_customization"
		),
		VisualLoadoutLodGroup = require("scripts/extension_systems/visual_loadout/utilities/visual_loadout_lod_group"),
		ItemPackage = require("scripts/foundation/managers/package/utilities/item_package"),
		MasterItems = require("scripts/backend/master_items"),
		Items = require("scripts/utilities/items"),
		BreedQueries = require("scripts/utilities/breed_queries"),
	}

	if
		type(deps.UIWorldSpawner) ~= "table"
		or type(deps.UIWorldSpawner.new) ~= "function"
		or type(deps.MinionVisualLoadout) ~= "table"
		or type(deps.MinionVisualLoadout.resolve) ~= "function"
		or type(deps.VisualLoadoutCustomization) ~= "table"
		or type(deps.VisualLoadoutCustomization.spawn_item) ~= "function"
		or type(deps.VisualLoadoutLodGroup) ~= "table"
		or type(deps.VisualLoadoutLodGroup.try_init_and_fetch_lod_group) ~= "function"
		or type(deps.ItemPackage) ~= "table"
		or type(deps.ItemPackage.compile_item_dependencies) ~= "function"
		or type(deps.MasterItems) ~= "table"
		or type(deps.MasterItems.get_cached) ~= "function"
		or type(deps.Items) ~= "table"
		or type(deps.Items.base_unit) ~= "function"
		or type(deps.BreedQueries) ~= "table"
		or type(deps.BreedQueries.minion_breeds_by_name) ~= "function"
	then
		deps_error = "game modules: unexpected API shape"
		deps = nil

		return nil, deps_error
	end

	return deps
end

-----------------------------------------------------------------------
-- Static helpers
-----------------------------------------------------------------------
local FLOW_COMPONENT_CALLBACKS = {
	"enable_script_component",
	"disable_script_component",
	"call_script_component",
	"register_extensions",
	"delete_extension_registered_unit",
}

local function context_world_has_extension_manager()
	local ui = Managers and Managers.ui

	if not ui or type(ui.world_extension_manager) ~= "function" or type(Application) ~= "table" then
		return false
	end

	local flow_callback_context_world = Application.flow_callback_context_world

	if type(flow_callback_context_world) ~= "function" then
		return false
	end

	local world = flow_callback_context_world()

	if not world then
		return false
	end

	return ui:world_extension_manager(world) ~= nil
end

local function install_flow_guard()
	local callbacks = rawget(_G, "UIFlowCallbacks")

	if not callbacks or rawget(callbacks, "__ei_preview_guarded") then
		return
	end

	callbacks.__ei_preview_guarded = true

	for i = 1, #FLOW_COMPONENT_CALLBACKS do
		local name = FLOW_COMPONENT_CALLBACKS[i]
		local orig = callbacks[name]

		if type(orig) == "function" then
			callbacks[name] = function(params)
				if context_world_has_extension_manager() then
					return orig(params)
				end
			end
		end
	end
end

local BLOCK_KEY = "ei_preview_3d_blocked"

function P3D.supported(breed)
	if not breed then
		return false, "unknown enemy"
	end

	if not breed.base_unit or breed.base_unit == "" then
		return false, "no model"
	end

	local blocked = mod:get(BLOCK_KEY)

	if type(blocked) == "table" and blocked[breed.name] then
		return false, "skipped after a crash (toggle 3D to retry)"
	end

	return true
end

function P3D.pending()
	return mod:get(PENDING_KEY)
end

function P3D.trip_guard()
	local name = mod:get(PENDING_KEY)
	local disable_all = true

	if type(name) == "string" and name ~= "(world)" then
		local blocked = mod:get(BLOCK_KEY)

		blocked = type(blocked) == "table" and blocked or {}

		if next(blocked) == nil then
			disable_all = false
		end

		blocked[name] = true

		mod:set(BLOCK_KEY, blocked)
	end

	if disable_all then
		mod:set("ei_preview_3d_enabled", false)
	end

	mod:set(PENDING_KEY, nil)
	save_settings()

	return name, disable_all
end

function P3D.clear_blocked()
	if mod:get(BLOCK_KEY) ~= nil then
		mod:set(BLOCK_KEY, nil)
		save_settings()
	end
end

-----------------------------------------------------------------------
-- Creation / teardown
-----------------------------------------------------------------------

function P3D.new(view)
	local d, err = get_deps()

	if not d then
		return nil, err
	end

	if not (Managers.ui and Managers.package and Application.can_get_resource and GameParameters) then
		return nil, "engine managers missing"
	end

	install_flow_guard()

	world_counter = world_counter + 1

	local self = setmetatable({
		view = view,
		world_name = "ei_preview_world_" .. world_counter,
		viewport_name = "ei_preview_viewport_" .. world_counter,
		_state = "idle",
		_pkgs = {},
		_want = {},
		_retire = {},
		_retired = {},
		_wait = {},
		_parts = {},
		_frames = 0,
		_yaw = 0,
		aspect = 0.8,
	}, P3D)

	set_pending("(world)")
	crumb("create world " .. self.world_name)

	if type(view.view_name) ~= "string" then
		set_pending(nil)

		return nil, "world: no view name"
	end

	local ws = d.UIWorldSpawner.new(d.UIWorldSpawner, self.world_name, WORLD_LAYER, "ui", view.view_name)

	if not ws then
		set_pending(nil)

		return nil, "world: constructor returned nil"
	end

	self.ws = ws
	self._guard_set = true

	-- custom level was causing crashes, so forcing blank, as that works well.
	--if type(ws.spawn_level) == "function" and can_get("level", PREVIEW_LEVEL) then
	--	ws:spawn_level(PREVIEW_LEVEL)
	--
	--	crumb("level " .. PREVIEW_LEVEL)
	--else
	--	crumb("level skipped (unavailable)")
	--end

	crumb("create viewport")

	if type(ws.create_viewport) ~= "function" then
		if type(ws.destroy) == "function" then
			ws:destroy()
		end

		self.ws = nil

		set_pending(nil)

		return nil, "viewport: spawner has no create_viewport"
	end

	ws:create_viewport(
		nil,
		self.viewport_name,
		VIEWPORT_TYPE,
		1,
		SHADING_ENVIRONMENT,
		callback(self, "_shading_callback")
	)

	if type(ws._set_fov) == "function" then
		ws:_set_fov(CAMERA_FOV)
	end

	if type(ws.set_viewport_size) == "function" then
		ws:set_viewport_size(0.01, 0.01)
	end

	if type(ws.set_viewport_position) == "function" then
		ws:set_viewport_position(0, 0)
	end

	if type(ws.set_camera_rotation) == "function" then
		ws:set_camera_rotation(Quaternion.identity())
	end

	if type(ws.set_camera_position) == "function" then
		ws:set_camera_position(Vector3(0, -6, 1.2))
	end

	self:_spawn_lighting()

	local world = self.ws and self.ws:world()
	local base = {}

	if world then
		local units = World.units(world)

		if type(units) == "table" then
			for i = 1, #units do
				base[units[i]] = true
			end
		end
	end

	self._base_world_units = base

	return self
end

function P3D:_spawn_lighting()
	local ws = self.ws

	if self._lights_spawned or not ws then
		return
	end

	local world = ws:world()

	if not world then
		return
	end

	self._lights_spawned = true
	self._lights = {}

	if not can_get("unit", LIGHT_UNIT) then
		crumb("light unit missing: " .. LIGHT_UNIT)

		return
	end

	for i = 1, #LIGHT_RIG do
		local spec = LIGHT_RIG[i]
		local pos = spec[1]
		local unit = World.spawn_unit_ex(world, LIGHT_UNIT, nil, Vector3(pos[1], pos[2], pos[3]), Quaternion.identity())

		if not unit or not Unit.alive(unit) then
			crumb("light unit " .. i .. " failed: " .. tostring(unit))

			return
		end

		self._lights[#self._lights + 1] = unit

		local light = type(Unit.num_lights) == "function" and Unit.num_lights(unit) > 0 and Unit.light(unit, 1)

		if light then
			local colour = spec[2]

			Light.set_enabled(light, true)
			Light.set_type(light, "omni")
			Light.set_color_filter(light, Vector3(colour[1], colour[2], colour[3]))
			Light.set_intensity(light, spec[3] * LIGHT_INTENSITY_SCALE)
			Light.set_falloff_start(light, LIGHT_FALLOFF_START)
			Light.set_falloff_end(light, spec[4])
			Light.set_volumetric_intensity(light, 0)
			Light.set_casts_shadows(light, false)
		else
			crumb("light unit " .. i .. " has no usable light")
		end
	end

	crumb("lighting rig on (" .. #self._lights .. " lights)")
end

function P3D:_destroy_lighting()
	local world = self.ws and self.ws:world()
	local lights = self._lights

	if world and lights then
		for i = #lights, 1, -1 do
			if Unit.alive(lights[i]) then
				World.destroy_unit(world, lights[i])
			end
		end
	end

	self._lights = nil
end

-----------------------------------------------------------------------
-- Package ownership
-----------------------------------------------------------------------

local function _pm_release(pm, id)
	if type(pm) ~= "table" or type(pm.release) ~= "function" or id == nil then
		return false
	end

	pm:release(id)

	return true
end

function P3D:_retire_stale()
	local pkgs, want, retire, retired = self._pkgs, self._want, self._retire, self._retired
	local moved = 0

	for name in pairs(pkgs) do
		if not want[name] and not retired[name] then
			retired[name] = true
			retire[#retire + 1] = name
			moved = moved + 1
		end
	end

	if moved > 0 then
		crumb(string.format("retired %d packages (%d held)", moved, self:_held_count()))
	end
end

function P3D:_release_retired_packages()
	local pkgs, retire, retired, wait = self._pkgs, self._retire, self._retired, self._wait
	local pm = Managers and Managers.package
	local released = 0

	for i = #retire, 1, -1 do
		local name = retire[i]
		local id = pkgs[name]

		if _pm_release(pm, id) then
			released = released + 1
		end

		pkgs[name] = nil
		retired[name] = nil
		table.remove(retire, i)

		for j = #wait, 1, -1 do
			if wait[j] == name then
				table.remove(wait, j)
			end
		end
	end

	return released
end

function P3D:_release_all_packages()
	local pkgs, retire, retired, want, wait = self._pkgs, self._retire, self._retired, self._want, self._wait
	local pm = Managers and Managers.package

	for name, id in pairs(pkgs) do
		_pm_release(pm, id)
		pkgs[name] = nil
	end

	table.clear(retire)
	table.clear(retired)
	table.clear(want)
	table.clear(wait)
end

function P3D:_held_count()
	local count = 0

	for _ in pairs(self._pkgs) do
		count = count + 1
	end

	return count
end

function P3D:_un_retire(name)
	local retire, retired = self._retire, self._retired

	if retired[name] then
		for i = #retire, 1, -1 do
			if retire[i] == name then
				table.remove(retire, i)

				break
			end
		end

		retired[name] = nil
	end
end

function P3D:_clear_subject()
	local ws = self.ws
	local spawner = ws and ws:unit_spawner()
	local parts = self._parts

	if spawner then
		for i = #parts, 1, -1 do
			local part = parts[i]
			local atts = part.attachments

			if atts then
				for j = #atts, 1, -1 do
					if Unit.alive(atts[j]) then
						spawner:mark_for_deletion(atts[j])
					end
				end
			end

			if Unit.alive(part.unit) then
				spawner:mark_for_deletion(part.unit)
			end
		end

		if self.unit and Unit.alive(self.unit) then
			spawner:mark_for_deletion(self.unit)
		end

		if type(spawner.remove_pending_units) == "function" then
			spawner:remove_pending_units()
		end
	end

	local world = self.ws and self.ws:world()
	local protected = self._base_world_units

	if world then
		local progress = true
		local passes = 0

		while progress and passes < 12 do
			passes = passes + 1
			progress = false

			local units = World.units(world)

			if type(units) == "table" then
				for i = 1, #units do
					local unit = units[i]

					if Unit.alive(unit) and not (protected and protected[unit]) then
						World.destroy_unit(world, unit)

						progress = true
					end
				end
			end
		end
	end

	self._parts = {}
	self._spawned = nil
	self._settle = nil
	self.unit = nil
	self._ol_applied = nil
	self._yaw_applied = nil
	self.head_z = nil
	self._streaming = nil

	self:_retire_stale()
	self:_release_retired_packages()
end

function P3D:destroy()
	if self._destroyed then
		return
	end

	self._destroyed = true

	set_pending(nil)

	self:_clear_subject()
	self:_destroy_lighting()
	self:_release_all_packages()

	local ws = self.ws

	self.ws = nil

	if ws then
		local world = type(ws.world) == "function" and ws:world() or nil
		local level_name = type(ws._level_name) == "string" and ws._level_name or nil

		if world and level_name and type(ScriptWorld.destroy_level) == "function" then
			crumb("destroy level")
			ScriptWorld.destroy_level(world, level_name)
			ws._level = nil
			ws._level_name = nil
		end

		if type(ws.destroy) == "function" then
			crumb("destroy world")
			ws:destroy()
		end
	end
end

-----------------------------------------------------------------------
-- Subject
-----------------------------------------------------------------------

function P3D:_fail(reason)
	self._state = "failed"
	self.reason = reason
	self._frames = 0
	self._streaming = nil

	self:_retire_stale()

	crumb("failed: " .. tostring(reason))
end

function P3D:state()
	return self._state, self.reason
end

function P3D:_plan(breed)
	local d = deps

	if type(breed) ~= "table" or type(d) ~= "table" or type(d.MasterItems.get_cached) ~= "function" then
		return false
	end

	local defs = d.MasterItems.get_cached()

	if type(defs) ~= "table" then
		return false
	end

	local picks = {}
	local inventory = breed.inventory
		and d.MinionVisualLoadout.resolve(breed.inventory, nil, nil, breed.name, SPAWN_SEED)
	local slots = inventory and inventory.slots

	if slots then
		local names = {}

		for slot_name in pairs(slots) do
			names[#names + 1] = slot_name
		end

		table.sort(names)

		for i = 1, #names do
			local slot_name = names[i]
			local slot = slots[slot_name]
			local items = slot and slot.items
			local skip = type(slot_name) ~= "string"
				or type(slot) ~= "table"
				or slot.is_material_override_slot
				or slot.starts_invisible
				or type(items) ~= "table"
				or items.is_material_override_slot
				or #items == 0
				or string.find(slot_name, "^slot_fx_") ~= nil
				or (slot.is_weapon and slot_name ~= breed.spawn_inventory_slot)

			if not skip then
				local item_name = items[1]
				local item = type(item_name) == "string" and defs[item_name] or nil

				if item then
					local outline = slot.use_outline

					if outline == nil and mod.breed_missing_outline_tag(breed.name) then
						outline = true
					end

					picks[#picks + 1] = { slot = slot_name, name = item_name, item = item, outline = outline }
				end
			end
		end
	end

	local set = {}

	if type(breed.base_unit) ~= "string" then
		return false
	end

	set[breed.base_unit] = true

	if breed.state_machine then
		set[breed.state_machine] = true
	end

	for i = 1, #picks do
		local item = picks[i].item

		if item and type(item.resource_dependencies) == "table" then
			d.ItemPackage.compile_item_dependencies(item, defs, set)
		end
	end

	local names = {}

	for name in pairs(set) do
		names[#names + 1] = name
	end

	table.sort(names)

	self._picks = picks
	self._defs = defs
	self._names = names

	return true
end

function P3D:_request_packages()
	local pm = Managers and Managers.package
	local names = self._names
	local pkgs, want, wait = self._pkgs, self._want, self._wait

	if
		type(pm) ~= "table"
		or type(pm.load) ~= "function"
		or type(pm.has_loaded) ~= "function"
		or type(names) ~= "table"
		or type(pkgs) ~= "table"
		or type(want) ~= "table"
		or type(wait) ~= "table"
	then
		return false
	end

	local first = self.breed and self.breed.base_unit
	local state_machine = self.breed and self.breed.state_machine
	local requested = 0
	local skipped = 0

	table.clear(want)
	table.clear(wait)

	for i = 1, #names do
		local name = names[i]

		if can_get("package", name) then
			want[name] = true

			if pkgs[name] then
				self:_un_retire(name)

				if not pm:has_loaded(name) then
					wait[#wait + 1] = name
				end
			else
				local prioritize = name == first or name == state_machine
				local id = pm:load(name, PACKAGE_REF, nil, prioritize)

				if id then
					pkgs[name] = id
					requested = requested + 1

					if not pm:has_loaded(name) then
						wait[#wait + 1] = name
					end
				end
			end
		else
			skipped = skipped + 1
		end
	end

	crumb(
		string.format(
			"%s: %d packages requested, %d reused, %d waiting, %d without package, %d held",
			self.breed_name,
			requested,
			#names - requested - skipped,
			#wait,
			skipped,
			self:_held_count()
		)
	)

	return true
end

function P3D:set_breed(breed_name)
	if self._destroyed or not self.ws then
		return
	end

	self:_clear_subject()

	table.clear(self._want)

	self.breed_name = breed_name
	self.breed = nil
	self.reason = nil
	self._state = "loading"
	self._load_time = 0
	self._frames = 0
	self._spawned = nil

	local breed = deps.BreedQueries.minion_breeds_by_name()[breed_name]
	local ok, why = P3D.supported(breed)

	if not ok then
		return self:_fail(why)
	end

	self.breed = breed

	set_pending(breed_name)

	self._guard_set = true

	if not self:_plan(breed) then
		return self:_fail("loadout: invalid data")
	end

	crumb("request packages " .. breed_name)

	if not self:_request_packages() then
		return self:_fail("package manager unavailable")
	end
end

local function slot_units_ok(d, slot_data, defs, breed_name, depth)
	if depth > 8 then
		return true
	end

	local sub = slot_data.item

	if type(sub) == "string" then
		sub = (sub ~= "") and defs[sub] or nil
	end

	if sub then
		local base = d.Items.base_unit(sub, breed_name, false)

		if base and base ~= "" and not can_get("unit", base) then
			return false, base
		end

		if sub.attachments then
			for _, child in pairs(sub.attachments) do
				local ok, miss = slot_units_ok(d, child, defs, breed_name, depth + 1)

				if not ok then
					return false, miss
				end
			end
		end
	end

	if slot_data.children then
		for _, child in pairs(slot_data.children) do
			local ok, miss = slot_units_ok(d, child, defs, breed_name, depth + 1)

			if not ok then
				return false, miss
			end
		end
	end

	return true
end

local function item_units_ok(d, item, defs, breed_name)
	local base = d.Items.base_unit(item, breed_name, false)

	if base and base ~= "" and not can_get("unit", base) then
		return false, base
	end

	if item.attachments then
		for _, slot_data in pairs(item.attachments) do
			local ok, miss = slot_units_ok(d, slot_data, defs, breed_name, 1)

			if not ok then
				return false, miss
			end
		end
	end

	return true
end

function P3D:_shading_callback(world, shading_env, viewport, default_env)
	local ws = self.ws

	if ws and world and type(ws._shading_callback) == "function" then
		ws:_shading_callback(world, shading_env, viewport, default_env)
	end

	if shading_env and ShadingEnvironment and type(ShadingEnvironment.set_vector3) == "function" then
		ShadingEnvironment.set_vector3(shading_env, "outline_color_alpha", Vector3(1, 0.5, 100))
	end
end

function P3D:_outline_set_layers(unit, on)
	if not unit then
		return
	end

	for i = 1, #OUTLINE_LAYERS do
		Unit.set_material_layer(unit, OUTLINE_LAYERS[i], on)
	end

	Unit.set_unit_culling(unit, false, true)
end

local function set_outline_colour(unit, vec)
	if not unit then
		return
	end

	for i = 1, #OUTLINE_LAYERS do
		Unit.set_vector3_for_material(unit, OUTLINE_LAYERS[i], "outline_color", vec)
	end
end

function P3D:_apply_outline()
	local unit = self.unit

	if not unit then
		return
	end

	local want = self._ol_on and true or false
	local key = want and (self._ol_r * 65536 + self._ol_g * 256 + self._ol_b) or -1
	local prev = self._ol_applied

	if prev == key then
		return
	end

	if want ~= (prev ~= nil and prev ~= -1) then
		crumb(want and "outline layers on" or "outline layers off")
		self:_outline_set_layers(unit, want)
	end

	if want then
		local vec = Vector3(self._ol_r / 255, self._ol_g / 255, self._ol_b / 255)

		set_outline_colour(unit, vec)

		local parts = self._parts

		for i = 1, #parts do
			local part = parts[i]

			if part.outline then
				set_outline_colour(part.unit, vec)

				local atts = part.attachments

				if atts then
					for j = 1, #atts do
						set_outline_colour(atts[j], vec)
					end
				end
			end
		end
	end

	self._ol_applied = key
end

function P3D:set_outline(r, g, b)
	if r == nil then
		self._ol_on = false
	else
		self._ol_on = true
		self._ol_r, self._ol_g, self._ol_b = r, g, b
	end

	if self._state == "ready" then
		self:_apply_outline()
	end
end

function P3D:set_yaw(yaw)
	self._yaw = yaw

	local unit = self.unit

	if unit and Unit.alive(unit) and self._yaw_applied ~= yaw then
		self._yaw_applied = yaw

		Unit.set_local_rotation(unit, 1, Quaternion.axis_angle(Vector3(0, 0, 1), BASE_YAW + yaw))
	end
end

function P3D:_frame()
	local ws, unit, breed = self.ws, self.unit, self.breed

	if not (ws and unit and breed) or not Unit.alive(unit) then
		return
	end

	local base_h = breed.base_height or 1.8
	local head = base_h

	if Unit.has_node(unit, "j_head") then
		head = Unit.world_position(unit, Unit.node(unit, "j_head")).z
	end

	self.head_z = head

	local tan_half = math.tan(math.rad(CAMERA_FOV) * 0.5)
	local height = math.max(head + 0.25, base_h)
	local span = height * FRAME_FILL
	local width = height * (base_h > 2.3 and 0.9 or 0.6)

	span = math.max(span, (width * 1.15) / math.max(self.aspect, 0.2))
	span = span * PREVIEW_ZOOM

	local centre = height * FRAME_CENTRE
	local dist = (span * 0.5) / tan_half

	self.centre_z = centre
	self.span_z = span

	if type(ws.set_camera_position) == "function" then
		ws:set_camera_position(Vector3(0, -dist, centre))
	end
end

function P3D:frame()
	return self.centre_z, self.span_z
end

function P3D:set_rect(x, y, w, h, aspect)
	self.aspect = aspect or self.aspect

	local ws = self.ws

	if not ws then
		return
	end

	if type(ws.set_viewport_size) == "function" then
		ws:set_viewport_size(w, h)
	end

	if type(ws.set_viewport_position) == "function" then
		ws:set_viewport_position(x, y)
	end

	if not self._rect_logged and RESOLUTION_LOOKUP then
		self._rect_logged = true

		crumb(
			string.format(
				"viewport %.3f %.3f %.3f %.3f -> %dx%d of %dx%d (scale %s)",
				x or 0,
				y or 0,
				w or 0,
				h or 0,
				math.floor((w or 0) * (RESOLUTION_LOOKUP.width or 0) + 0.5),
				math.floor((h or 0) * (RESOLUTION_LOOKUP.height or 0) + 0.5),
				RESOLUTION_LOOKUP.width or 0,
				RESOLUTION_LOOKUP.height or 0,
				tostring(RESOLUTION_LOOKUP.scale)
			)
		)
	end

	if self._state == "ready" then
		self:_frame()
	end
end

function P3D:_subject_units()
	local units = {}

	if self.unit then
		units[1] = self.unit
	end

	for i = 1, #self._parts do
		local part = self._parts[i]

		if part.unit then
			units[#units + 1] = part.unit
		end

		if part.attachments then
			for j = 1, #part.attachments do
				units[#units + 1] = part.attachments[j]
			end
		end
	end

	return units
end

function P3D:_force_highest_lod()
	local units = self:_subject_units()
	local groups, objects_pinned, bare = 0, 0, 0
	local world = self.ws and self.ws:world()
	local group_select = LODGroup and type(LODGroup.set_static_select) == "function" and LODGroup.set_static_select
	local group_bv = LODGroup
		and type(LODGroup.compile_time_bounding_volume) == "function"
		and LODGroup.compile_time_bounding_volume
	local group_override = LODGroup
		and type(LODGroup.override_bounding_volume) == "function"
		and LODGroup.override_bounding_volume
	local object_select = LODObject and type(LODObject.set_static_select) == "function" and LODObject.set_static_select

	for i = 1, #units do
		local unit = units[i]

		if unit and Unit.alive(unit) then
			for j = 1, #LOD_NAMES do
				local name = LOD_NAMES[j]
				local group = Unit.has_lod_group(unit, name) and Unit.lod_group(unit, name)

				if group then
					groups = groups + 1

					if group_select then
						group_select(group, 0)
					end

					local bv = group_bv and group_bv(group)

					if bv and group_override then
						group_override(group, bv)
					end
				elseif Unit.has_lod_object(unit, name) then
					objects_pinned = objects_pinned + 1
					local object = Unit.lod_object(unit, name)

					if object and object_select then
						object_select(object, 0)
					end
				else
					bare = bare + 1
				end
			end
		end
	end

	if self._settle == LOD_SETTLE_FRAMES then
		crumb(
			string.format("lod %d units: %d groups, %d objects, %d without lod", #units, groups, objects_pinned, bare)
		)
		crumb(
			"world blur "
				.. tostring(world and World.get_data(world, "fullscreen_blur"))
				.. ", texture_quality "
				.. tostring(GameParameters.texture_quality)
		)
	end
end

function P3D:_spawn()
	local d, ws, breed = deps, self.ws, self.breed
	local pm = Managers.package

	if not can_get("unit", breed.base_unit) then
		return self:_fail("model not resident")
	end

	local valid = {}

	for i = 1, #self._picks do
		local pick = self._picks[i]
		local ok, missing = item_units_ok(d, pick.item, self._defs, breed.name)

		if ok then
			valid[#valid + 1] = pick
		else
			crumb("skip item " .. pick.name .. " (unit not resident: " .. tostring(missing) .. ")")
		end
	end

	set_pending(breed.name)

	self._guard_set = true

	crumb("spawn " .. breed.name)

	local rotation = Quaternion.axis_angle(Vector3(0, 0, 1), BASE_YAW + self._yaw)
	local spawner = ws:unit_spawner()

	if not spawner or type(spawner.spawn_unit) ~= "function" then
		return self:_fail("spawn: no unit spawner")
	end

	local unit = spawner:spawn_unit(breed.base_unit, Vector3(0, 0, 0), rotation)

	if not unit or not Unit.alive(unit) then
		return self:_fail("spawn: " .. tostring(unit))
	end

	self.unit = unit
	self._yaw_applied = self._yaw

	local sm = breed.state_machine

	if sm and pm:has_loaded(sm) and Unit.alive(unit) then
		Unit.set_animation_state_machine(unit, sm)
	end

	local ev = breed.spawn_anim_state

	if ev and Unit.alive(unit) and Unit.has_animation_event(unit, ev) then
		Unit.animation_event(unit, ev)
	end

	local group_select = LODGroup and type(LODGroup.set_static_select) == "function" and LODGroup.set_static_select
	local object_select = LODObject and type(LODObject.set_static_select) == "function" and LODObject.set_static_select
	local lod_group = d.VisualLoadoutLodGroup.try_init_and_fetch_lod_group(unit, "lod")
	local lod_shadow_group = d.VisualLoadoutLodGroup.try_init_and_fetch_lod_group(unit, "lod_shadow")

	if lod_group then
		if group_select then
			group_select(lod_group, 0)
		end
	elseif Unit.has_lod_object(unit, "lod") then
		local object = Unit.lod_object(unit, "lod")

		if object and object_select then
			object_select(object, 0)
		end
	end

	if lod_shadow_group then
		if group_select then
			group_select(lod_shadow_group, 0)
		end
	elseif Unit.has_lod_object(unit, "lod_shadow") then
		local object = Unit.lod_object(unit, "lod_shadow")

		if object and object_select then
			object_select(object, 0)
		end
	end

	local world = ws:world()

	if not world then
		return self:_fail("spawn: no world")
	end

	local attach = {
		from_script_component = true,
		from_ui_profile_spawner = false,
		is_minion = true,
		force_highest_lod_step = true,
		world = world,
		character_unit = unit,
		item_definitions = self._defs,
	}

	local units = { unit }

	for i = 1, #valid do
		local pick = valid[i]

		if not pick or type(pick.name) ~= "string" or type(pick.item) ~= "table" then
			crumb("attach skipped " .. tostring(pick and pick.name))
		else
			crumb("attach " .. pick.name)

			if type(d.VisualLoadoutCustomization.spawn_item) ~= "function" then
				crumb("attach skipped " .. pick.name .. ": customizer unavailable")
			else
				local item_unit, atts =
					d.VisualLoadoutCustomization.spawn_item(pick.item, attach, unit, false, false, false, nil, nil)

				if item_unit then
					local child_units = {}
					local seen = { [item_unit] = true }

					if type(atts) == "table" then
						for _, list in pairs(atts) do
							if type(list) == "table" then
								for k = 1, #list do
									local child = list[k]

									if child and not seen[child] then
										seen[child] = true
										child_units[#child_units + 1] = child
									end
								end
							end
						end
					end

					local part = {
						unit = item_unit,
						attachments = child_units,
						outline = pick.outline,
					}

					self._parts[#self._parts + 1] = part
					units[#units + 1] = item_unit

					for j = 1, #child_units do
						units[#units + 1] = child_units[j]
					end
				else
					crumb("attach failed " .. pick.name .. ": no unit")
				end
			end
		end
	end

	self:_frame()

	self:_retire_stale()

	self._spawned = true
	self._state = "ready"
	self._frames = 0
	self._settle = LOD_SETTLE_FRAMES

	self:_force_highest_lod()

	self:_stream_start(units)
end

-----------------------------------------------------------------------
-- Streaming
-----------------------------------------------------------------------

function P3D:_stream_start(units, attempt)
	local can_meshes = type(Unit.force_stream_meshes) == "function"
	local can_textures = type(Unit.force_stream_textures) == "function"
	local mesh_timeout = GameParameters.force_stream_mesh_timeout or FORCE_STREAM_TIMEOUT
	local pending = 0
	local building = true
	local timed_out = false

	attempt = attempt or 1

	self._streaming = can_meshes or can_textures
	self._stream_time = 0

	if not self._streaming then
		crumb("streaming not available")

		return self:_stream_done(false)
	end

	local function finish()
		if timed_out and attempt < STREAM_ATTEMPTS then
			crumb(string.format("stream timeout on attempt %d, retrying", attempt))

			return self:_stream_start(units, attempt + 1)
		end

		return self:_stream_done(timed_out)
	end

	local function complete(stream_timeout)
		if stream_timeout then
			timed_out = true
		end

		pending = pending - 1

		if not building and pending <= 0 then
			finish()
		end
	end

	for i = 1, #units do
		local unit = units[i]

		if Unit.alive(unit) then
			Unit.set_unit_culling(unit, false, true)

			if can_meshes then
				pending = pending + 1

				Unit.force_stream_meshes(unit, complete, true, mesh_timeout)
			end

			if can_textures then
				pending = pending + 1

				Unit.force_stream_textures(unit, complete, true, FORCE_TEXTURE_TIMEOUT)
			end
		end
	end

	building = false

	if pending <= 0 then
		return finish()
	end

	crumb(string.format("streaming %d units (%d pending, attempt %d)", #units, pending, attempt))
end

function P3D:_stream_done(timeout)
	if not self._streaming then
		return
	end

	local elapsed = self._stream_time or 0

	self._streaming = nil

	self._state = "ready"
	self._frames = 0

	crumb(
		string.format(
			"%s after %.1fs (%s)",
			timeout and "stream gave up" or "stream complete",
			elapsed,
			tostring(self.breed and self.breed.name)
		)
	)

	if self._ol_on then
		self._ol_applied = nil

		self:_apply_outline()
	end
end

function P3D:update(dt, t)
	if self._destroyed or not self.ws then
		return
	end

	local state = self._state

	if self._streaming then
		self._stream_time = self._stream_time + dt

		if self._stream_time > STREAM_WAIT then
			self:_stream_done(true)
		end
	end

	if state == "loading" and not self._spawned then
		self._load_time = self._load_time + dt

		local pm = Managers.package
		local wait = self._wait
		local done = true

		for i = 1, #wait do
			if not pm:has_loaded(wait[i]) then
				done = false

				break
			end
		end

		if done then
			self:_spawn()
		elseif self._load_time > LOAD_TIMEOUT then
			self:_fail("timed out loading")
		end
	end

	if type(self.ws.update) == "function" then
		self.ws.update(self.ws, dt, t)
	end

	if self._settle and self._settle > 0 then
		self._settle = self._settle - 1

		self:_force_highest_lod()
	end

	if self._guard_set and self._state ~= "loading" then
		self._frames = self._frames + 1

		if self._frames >= GUARD_FRAMES then
			self._guard_set = false

			set_pending(nil)
		end
	end
end

return P3D
