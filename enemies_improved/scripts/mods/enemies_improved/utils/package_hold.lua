local mod = get_mod("enemies_improved")

local PACKAGES = {
	"packages/ui/hud/world_markers/world_markers",
	"packages/ui/hud/boss_health/boss_health",
	"packages/ui/views/scanner_display_view/scanner_display_view",
	"packages/ui/views/talent_builder_view/talent_builder_view",
	"packages/ui/views/masteries_overview_view/masteries_overview_view",
	"packages/ui/views/contracts_view/contracts_view",
	"packages/ui/material_sets/circumstances",
}

local REQUIRED_UI_PACKAGES = {
	"packages/ui/views/inventory_view/inventory_view",
	"packages/ui/views/inventory_weapons_view/inventory_weapons_view",
	"packages/ui/views/inventory_background_view/inventory_background_view",
	"packages/ui/views/inventory_weapon_details_view/inventory_weapon_details_view",
	"packages/ui/hud/player_weapon/player_weapon",
	"packages/ui/views/inventory_weapon_marks_view/inventory_weapon_marks_view",
	"packages/ui/views/cosmetics_inspect_view/cosmetics_inspect_view",
	"packages/ui/views/masteries_overview_view/masteries_overview_view",
	"packages/ui/views/mastery_view/mastery_view",
	"packages/ui/views/dlc_purchase_view/dlc_purchase_view",
	"packages/ui/views/talent_builder_view/ogryn",
	"packages/ui/views/talent_builder_view/talent_builder_view",
	"packages/ui/views/expedition_view/expedition_view",
	"packages/ui/views/inventory_cosmetics_view/inventory_cosmetics_view",
}

mod._required_ui_packages = REQUIRED_UI_PACKAGES

local function get_reference_name()
	if not mod or type(mod.get_name) ~= "function" then
		return
	end

	local name = mod:get_name()

	if type(name) ~= "string" or name == "" then
		return
	end

	return "DMF/" .. name .. "_keep_loaded"
end

local function hold_package(package_name)
	local package_manager = Managers and Managers.package
	local application = Application

	if
		type(package_name) ~= "string"
		or package_name == ""
		or not package_manager
		or type(package_manager.reference_count) ~= "function"
		or type(package_manager.load) ~= "function"
		or not application
		or type(application.can_get_resource) ~= "function"
	then
		return
	end

	local reference_name = get_reference_name()

	if not reference_name or package_manager:reference_count(package_name, reference_name) > 0 then
		return
	end

	if not application.can_get_resource("package", package_name) then
		return
	end

	package_manager:load(package_name, reference_name)
end

local function hold_packages(packages)
	packages = packages or PACKAGES

	if type(packages) ~= "table" then
		return
	end

	for i = 1, #packages do
		hold_package(packages[i])
	end
end

return hold_packages
