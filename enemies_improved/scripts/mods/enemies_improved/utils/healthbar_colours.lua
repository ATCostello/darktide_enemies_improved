local mod = get_mod("enemies_improved")

local ScriptUnit_has_extension = ScriptUnit.has_extension

local fallback_colour = { 255, 255, 0, 0 }
local category_cache = {}

local function unit_breed(unit)
	if not unit or not Unit.alive(unit) then
		return nil
	end

	local unit_data_extension = ScriptUnit_has_extension(unit, "unit_data_system")

	return unit_data_extension and unit_data_extension:breed() or nil
end

local function breed_category(unit, breed, breed_name)
	if not breed_name then
		return nil
	end

	local cached = category_cache[breed_name]

	if cached ~= nil then
		return cached or nil
	end

	local category = breed and mod.find_breed_category and mod.find_breed_category(unit, breed) or nil

	if not category then
		local unit_data_breed = unit_breed(unit)

		if unit_data_breed then
			category = mod.find_breed_category and mod.find_breed_category(unit, unit_data_breed) or nil
		end
	end

	category_cache[breed_name] = category or false

	return category
end

local function resolve(unit, breed, breed_type)
	if not unit or not Unit.alive(unit) then
		return fallback_colour
	end

	breed = breed or unit_breed(unit)

	if not breed then
		return fallback_colour
	end

	breed_type = breed_type or (mod.find_breed_category and mod.find_breed_category(unit, breed)) or "enemy"

	local fs = mod.frame_settings
	local colour = mod.BREED_COLOURS and mod.BREED_COLOURS[breed_type]
		or mod.BREED_COLOURS and mod.BREED_COLOURS.melee_horde
		or fallback_colour
	local breed_name = breed.name

	if breed_name and fs and fs.breed_healthbar_enabled and fs.breed_healthbar_enabled[breed_name] then
		local individual_type = breed_category(unit, breed, breed_name)

		if not individual_type and breed.tags and mod.find_breed_category_by_tags then
			individual_type = mod.find_breed_category_by_tags(breed.tags, breed_name)
		end

		if individual_type == breed_type and mod.BREED_COLOURS_OVERRIDE then
			colour = mod.BREED_COLOURS_OVERRIDE[breed_name] or colour
		end
	end

	if fs and fs.healthbar_weakened_enable and mod.is_weakened and mod.is_weakened(unit, breed) then
		colour = fs.healthbar_weakened_colour or colour
	end

	return colour
end

return {
	breed_category = breed_category,
	resolve = resolve,
}
