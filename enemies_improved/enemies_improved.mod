return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`enemies_improved` encountered an error loading the Darktide Mod Framework.")

		new_mod("enemies_improved", {
			mod_script       = "enemies_improved/scripts/mods/enemies_improved/enemies_improved",
			mod_data         = "enemies_improved/scripts/mods/enemies_improved/enemies_improved_data",
			mod_localization = "enemies_improved/scripts/mods/enemies_improved/enemies_improved_localization",
		})
	end,
	packages = {
		"packages/ui/hud/world_markers/world_markers",
		"packages/ui/hud/boss_health/boss_health",
		"packages/ui/views/scanner_display_view/scanner_display_view",
		"packages/ui/views/talent_builder_view/talent_builder_view",
		"packages/ui/views/masteries_overview_view/masteries_overview_view",
		"packages/ui/views/contracts_view/contracts_view",
		"packages/ui/material_sets/circumstances",
		"packages/ui/views/inventory_cosmetics_view/inventory_cosmetics_view",
	},
}
