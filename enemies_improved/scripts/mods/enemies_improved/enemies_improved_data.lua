local mod = get_mod("enemies_improved")
local next = next
local fs = mod.frame_settings

mod.debuff_styles = {
	x = {
		icon = "content/ui/materials/icons/weapons/actions/linesman",
		colour = { 255, 200, 150, 110 },
	},

	generic = {
		icon = "content/ui/materials/icons/weapons/actions/linesman",
		colour = { 255, 200, 150, 110 },
	},

	bleed = {
		icon = "content/ui/materials/icons/presets/preset_13",
		colour = { 255, 255, 0, 0 },
	},

	fire = {
		icon = "content/ui/materials/icons/presets/preset_20",
		colour = { 255, 250, 150, 20 },
	},

	warp = {
		icon = "content/ui/materials/icons/circumstances/havoc/havoc_mutator_ember",
		colour = { 255, 120, 200, 255 },
	},

	shock = {
		icon = "content/ui/materials/icons/presets/preset_11",
		colour = { 255, 255, 255, 0 },
	},

	toxin = {
		icon = "content/ui/materials/icons/circumstances/havoc/havoc_mutator_nurgle",
		colour = { 255, 50, 255, 20 },
	},

	holy = {
		icon = "content/ui/materials/icons/system/escape/achievements",
		colour = { 255, 255, 225, 0 },
	},

	rending = {
		icon = "content/ui/materials/icons/circumstances/havoc/havoc_mutator_rotten_armor",
		colour = { 255, 172, 115, 255 },
	},

	arbites = {
		icon = "content/ui/materials/icons/circumstances/havoc/havoc_mutator_rampaging_enemies",
		colour = { 255, 0, 144, 255 },
	},

	rage = {
		icon = "content/ui/materials/icons/presets/preset_18",
		colour = { 255, 255, 117, 255 },
	},

	stagger = {
		icon = "content/ui/materials/icons/throwables/hud/small/party_non_grenade",
		colour = { 255, 150, 200, 255 },
	},

	blind = {
		icon = "content/ui/materials/icons/circumstances/ventilation_purge_01",
		colour = { 255, 200, 200, 200 },
	},

	taunt = {
		icon = "content/ui/materials/icons/circumstances/havoc/havoc_mutator_rampaging_enemies",
		colour = { 255, 255, 90, 40 },
	},

	damage_taken = {
		icon = "content/ui/materials/hud/interactions/icons/enemy",
		colour = { 255, 255, 185, 100 },
	},

	melee_damage_taken = {
		icon = "content/ui/materials/hud/interactions/icons/enemy_priority",
		colour = { 255, 255, 242, 99 },
	},

	hit_mass_multiplier = {
		icon = "content/ui/materials/icons/circumstances/havoc/havoc_mutator_skin",
		colour = { 255, 255, 100, 99 },
	},

	stagger_damage = {
		icon = "content/ui/materials/hud/interactions/icons/enemy",
		colour = { 255, 255, 185, 100 },
	},

	bleed_damage = {
		icon = "content/ui/materials/hud/interactions/icons/enemy",
		colour = { 255, 255, 185, 100 },
	},

	toxin_damage = {
		icon = "content/ui/materials/hud/interactions/icons/enemy",
		colour = { 255, 255, 185, 100 },
	},

	empowered = {
		icon = "content/ui/materials/icons/circumstances/havoc/havoc_mutator_nurgle",
		colour = { 255, 80, 255, 80 },
	},

	stimmed = {
		icon = "content/ui/materials/icons/circumstances/havoc/havoc_mutator_stimmed_minions",
		colour = { 255, 80, 220, 255 },
	},

	bolstered = {
		icon = "content/ui/materials/icons/circumstances/havoc/havoc_mutator_rampaging_enemies",
		colour = { 255, 255, 140, 40 },
	},

	corrupted = {
		icon = "content/ui/materials/icons/circumstances/havoc/havoc_mutator_nurgle",
		colour = { 255, 180, 80, 255 },
	},

	toughened = {
		icon = "content/ui/materials/icons/circumstances/havoc/havoc_mutator_skin",
		colour = { 255, 230, 200, 140 },
	},

	enraged = {
		icon = "content/ui/materials/icons/circumstances/havoc/havoc_mutator_final_toll",
		colour = { 255, 255, 60, 60 },
	},

	garden = {
		icon = "content/ui/materials/icons/circumstances/havoc/havoc_mutator_encroaching_garden",
		colour = { 255, 120, 255, 120 },
	},

	parasite = {
		icon = "content/ui/materials/icons/circumstances/havoc/havoc_mutator_parasite",
		colour = { 255, 200, 100, 255 },
	},

	flies = {
		icon = "content/ui/materials/icons/circumstances/havoc/havoc_mutator_ember",
		colour = { 255, 180, 200, 120 },
	},

	immune = {
		icon = "content/ui/materials/icons/circumstances/havoc/havoc_mutator_rotten_armor",
		colour = { 255, 180, 180, 180 },
	},
}

mod.debuff_style_default_colours = {}

for group, style in next, mod.debuff_styles do
	mod.debuff_style_default_colours[group] = style.colour and table.clone(style.colour) or { 255, 255, 255, 255 }
end

mod.debuffs = {
	-- Keyword debuffs (states)
	bleeding = { name = "bleeding", type = "dot", group = "bleed" },
	electrocuted = { name = "electrocuted", type = "dot", group = "shock" },
	burning = { name = "burning", type = "dot", group = "fire" },
	holy = { name = "holy", type = "dot", group = "holy" },

	-- DOT
	bleed = { name = "bleed", type = "dot", group = "bleed" },
	bleed_long = { name = "bleed_long", type = "dot", group = "bleed" },

	flamer_assault = { name = "flamer_assault", type = "dot", group = "fire" },
	flame_grenade_liquid_area = { name = "flame_grenade_liquid_area", type = "dot", group = "fire" },

	warp_fire = { name = "warp_fire", type = "dot", group = "warp" },

	shock_effect = { name = "shock_effect", type = "dot", group = "shock" },

	neurotoxin_interval_buff = { name = "neurotoxin_interval_buff", type = "dot", group = "toxin" },
	neurotoxin_interval_buff2 = { name = "neurotoxin_interval_buff2", type = "dot", group = "toxin" },
	neurotoxin_interval_buff3 = { name = "neurotoxin_interval_buff3", type = "dot", group = "toxin" },
	exploding_toxin_interval_buff = { name = "exploding_toxin_interval_buff", type = "dot", group = "toxin" },

	-- UTILITY
	rending_debuff = { name = "rending_debuff", type = "utility", group = "rending" },
	rending_debuff_medium = { name = "rending_debuff_medium", type = "utility", group = "rending" },
	rending_burn_debuff = { name = "rending_burn_debuff", type = "utility", group = "rending" },
	saw_rending_debuff = { name = "saw_rending_debuff", type = "utility", group = "rending" },
	shotgun_special_rending_debuff = { name = "shotgun_special_rending_debuff", type = "utility", group = "rending" },

	increase_impact_received_while_staggered = {
		name = "increase_impact_received_while_staggered",
		type = "utility",
		group = "rending",
	},
	increase_damage_received_while_staggered = {
		name = "increase_damage_received_while_staggered",
		type = "utility",
		group = "stagger_damage",
	},

	power_maul_sticky_tick = { name = "power_maul_sticky_tick", type = "utility", group = "generic" },

	increase_damage_taken = { name = "increase_damage_taken", type = "utility", group = "damage_taken" },
	psyker_force_staff_quick_attack_debuff = {
		name = "psyker_force_staff_quick_attack_debuff",
		type = "utility",
		group = "warp",
	},

	psyker_heavy_swings_shock = { name = "psyker_heavy_swings_shock", type = "utility", group = "shock" },
	psyker_heavy_swings_shock_improved = {
		name = "psyker_heavy_swings_shock_improved",
		type = "utility",
		group = "shock",
	},
	psyker_protectorate_spread_chain_lightning_interval = {
		name = "psyker_protectorate_spread_chain_lightning_interval",
		type = "utility",
		group = "shock",
	},
	psyker_protectorate_spread_chain_lightning_interval_improved = {
		name = "psyker_protectorate_spread_chain_lightning_interval_improved",
		type = "utility",
		group = "shock",
	},
	psyker_protectorate_spread_charged_chain_lightning_interval = {
		name = "psyker_protectorate_spread_charged_chain_lightning_interval",
		type = "utility",
		group = "shock",
	},
	psyker_protectorate_spread_charged_chain_lightning_interval_improved = {
		name = "psyker_protectorate_spread_charged_chain_lightning_interval_improved",
		type = "utility",
		group = "shock",
	},

	psyker_discharge_damage_debuff = {
		name = "psyker_discharge_damage_debuff",
		type = "utility",
		group = "damage_taken",
	},

	ogryn_recieve_damage_taken_increase_debuff = {
		name = "ogryn_recieve_damage_taken_increase_debuff",
		type = "utility",
		group = "damage_taken",
	},
	ogryn_taunt_increased_damage_taken_buff = {
		name = "ogryn_taunt_increased_damage_taken_buff",
		type = "utility",
		group = "damage_taken",
	},
	ogryn_staggering_damage_taken_increase = {
		name = "ogryn_staggering_damage_taken_increase",
		type = "utility",
		group = "melee_damage_taken",
	},

	veteran_improved_tag_debuff = { name = "veteran_improved_tag_debuff", type = "utility", group = "damage_taken" },

	zealot_bled_enemies_take_more_damage_effect = {
		name = "zealot_bled_enemies_take_more_damage_effect",
		type = "utility",
		group = "bleed_damage",
	},

	adamant_drone_enemy_debuff = { name = "adamant_drone_enemy_debuff", type = "utility", group = "damage_taken" },
	adamant_drone_talent_debuff = { name = "adamant_drone_talent_debuff", type = "utility", group = "arbites" },

	adamant_melee_weakspot_hits_count_as_stagger_debuff = {
		name = "adamant_melee_weakspot_hits_count_as_stagger_debuff",
		type = "utility",
		group = "rending",
	},
	adamant_staggered_enemies_deal_less_damage_debuff = {
		name = "adamant_staggered_enemies_deal_less_damage_debuff",
		type = "utility",
		group = "rending",
	},
	adamant_staggering_increases_damage_taken = {
		name = "adamant_staggering_increases_damage_taken",
		type = "utility",
		group = "stagger_damage",
	},
	adamant_staggering_enemies_take_more_damage = {
		name = "adamant_staggering_enemies_take_more_damage",
		type = "utility",
		group = "damage_taken",
	},

	-- Cryptic debuffs
	cryptic_servo_skull_debuff = {
		name = "cryptic_servo_skull_debuff",
		type = "utility",
		group = "damage_taken",
	},
	cryptic_overload_keystone_increase_damage_taken_debuff = {
		name = "cryptic_overload_keystone_increase_damage_taken_debuff",
		type = "utility",
		group = "damage_taken",
	},

	-- Sister Novitiate Debuffs
	dauntless_ability_banner_vs_monsters_damage_taken_multiplier = {
		name = "dauntless_ability_banner_vs_monsters_damage_taken_multiplier",
		type = "utility",
		group = "damage_taken",
	},
	hordes_buff_dauntless_banner_ogryn_time_bomb = {
		name = "hordes_buff_dauntless_banner_ogryn_time_bomb",
		type = "utility",
		group = "damage_taken",
	},
	dauntless_taunted = {
		name = "dauntless_taunted",
		type = "utility",
		group = "taunt",
	},

	-- New weapon debuffs
	phosphor_rending_debuff = {
		name = "phosphor_rending_debuff",
		type = "utility",
		group = "rending",
	},
	phosphor_burn = {
		name = "phosphor_burn",
		type = "utility",
		group = "hit_mass_multiplier",
	},

	broker_punk_rage_improved_shout_debuff = {
		name = "broker_punk_rage_improved_shout_debuff",
		type = "utility",
		group = "rage",
	},

	shock_grenade_interval = { name = "shock_grenade_interval", type = "utility", group = "stagger" },
	staggered = { name = "staggered", type = "utility", group = "stagger" },

	in_smoke_fog = { name = "in_smoke_fog", type = "utility", group = "blind" },
	concealed = { name = "concealed", type = "utility", group = "blind" },

	toxin_damage_debuff = { name = "toxin_damage_debuff", type = "utility", group = "toxin" },
	toxin_damage_debuff_monster = { name = "toxin_damage_debuff_monster", type = "utility", group = "toxin" },
	broker_passive_toxin_infected_enemies_take_increased_damage_debuff = {
		name = "broker_passive_toxin_infected_enemies_take_increased_damage_debuff",
		type = "utility",
		group = "toxin_damage",
	},

	weapon_malfunction = { name = "weapon_malfunction", type = "utility", group = "generic" },

	-- Enemy buffs (positive effects)
	empowered_poxwalker = { name = "empowered_poxwalker", type = "buff", group = "empowered" },
	empowered_by_pox_gas = { name = "empowered_by_pox_gas", type = "buff", group = "empowered" },
	empowered_poxwalker_with_duration = {
		name = "empowered_poxwalker_with_duration",
		type = "buff",
		group = "empowered",
	},
	empowered_twin = { name = "empowered_twin", type = "buff", group = "empowered" },

	mutator_stimmed_minion_blue = { name = "mutator_stimmed_minion_blue", type = "buff", group = "stimmed" },
	mutator_stimmed_minion_green = { name = "mutator_stimmed_minion_green", type = "buff", group = "stimmed" },
	mutator_stimmed_minion_red = { name = "mutator_stimmed_minion_red", type = "buff", group = "stimmed" },
	mutator_stimmed_minion_yellow = { name = "mutator_stimmed_minion_yellow", type = "buff", group = "stimmed" },
	mutator_stimmed_minion_purple = { name = "mutator_stimmed_minion_purple", type = "buff", group = "stimmed" },
	ogryn_mutator_stimmed_minion_blue = {
		name = "ogryn_mutator_stimmed_minion_blue",
		type = "buff",
		group = "stimmed",
	},
	ogryn_mutator_stimmed_minion_green = {
		name = "ogryn_mutator_stimmed_minion_green",
		type = "buff",
		group = "stimmed",
	},
	ogryn_mutator_stimmed_minion_red = { name = "ogryn_mutator_stimmed_minion_red", type = "buff", group = "stimmed" },
	ogryn_mutator_stimmed_minion_yellow = {
		name = "ogryn_mutator_stimmed_minion_yellow",
		type = "buff",
		group = "stimmed",
	},
	grudge_mark_captain_stimmed = { name = "grudge_mark_captain_stimmed", type = "buff", group = "stimmed" },

	havoc_bolstering = { name = "havoc_bolstering", type = "buff", group = "bolstered" },
	havoc_corrupted_enemies = { name = "havoc_corrupted_enemies", type = "buff", group = "corrupted" },
	havoc_toughened_skin = { name = "havoc_toughened_skin", type = "buff", group = "toughened" },
	havoc_enraged_enemies = { name = "havoc_enraged_enemies", type = "buff", group = "enraged" },
	mutator_minion_nurgle_blessing_tougher = {
		name = "mutator_minion_nurgle_blessing_tougher",
		type = "buff",
		group = "empowered",
	},
	mutator_rotten_armor = { name = "mutator_rotten_armor", type = "buff", group = "toughened" },
	havoc_encroaching_garden = { name = "havoc_encroaching_garden", type = "buff", group = "garden" },
	havoc_nurgle_elite_moral_improve = {
		name = "havoc_nurgle_elite_moral_improve",
		type = "buff",
		group = "parasite",
	},
	grudge_mark_separation_anxiety_enraged = {
		name = "grudge_mark_separation_anxiety_enraged",
		type = "buff",
		group = "enraged",
	},
	grudge_mark_houndmaster_pack_alpha_enraged = {
		name = "grudge_mark_houndmaster_pack_alpha_enraged",
		type = "buff",
		group = "enraged",
	},

	blessed_by_the_garden = { name = "blessed_by_the_garden", type = "buff", group = "garden" },
	blessed_by_the_garden_immunity = { name = "blessed_by_the_garden_immunity", type = "buff", group = "garden" },
	blessed_by_nurgle_parasite = { name = "blessed_by_nurgle_parasite", type = "buff", group = "parasite" },
	expedition_nurgle_flies = { name = "expedition_nurgle_flies", type = "buff", group = "flies" },
}

mod.default_debuffs = table.clone(mod.debuffs)

-- keyword (state) debuffs that are disabled by default
mod.default_disabled_debuffs = {
	bleeding = true,
	electrocuted = true,
	burning = true,
}

-- add debuff selector entries
mod.debuff_list = {}

for _, debuff in next, mod.debuffs do
	mod.debuff_list[#mod.debuff_list + 1] = {
		text = debuff.name,
		value = debuff.name,
		sort = debuff.name,
		icon = mod.debuff_styles[debuff.group].icon,
		icon_style = {
			color = mod.debuff_styles[debuff.group].colour,
			default_color = mod.debuff_styles[debuff.group].colour,
			hover_color = mod.debuff_styles[debuff.group].colour,
		},
		icon_colour = mod.debuff_styles[debuff.group].colour,
	}
end

table.sort(mod.debuff_list, function(a, b)
	return a.sort < b.sort
end)

-- add debuff group selector entries
mod.debuff_groups_list = {}

for group_name, debuff in next, mod.debuff_styles do
	mod.debuff_groups_list[#mod.debuff_groups_list + 1] = {
		text = group_name,
		value = group_name,
		sort = group_name,
		icon = mod.debuff_styles[group_name].icon,
		icon_style = {
			color = mod.debuff_styles[group_name].colour,
			default_color = mod.debuff_styles[group_name].colour,
			hover_color = mod.debuff_styles[group_name].colour,
		},
		icon_colour = mod.debuff_styles[group_name].colour,
	}
end

table.sort(mod.debuff_groups_list, function(a, b)
	return a.sort < b.sort
end)

local healthbar_colour_presets = {
	{
		text = "red",
		value = "red",
	},
	{
		text = "colourful",
		value = "colourful",
	},
}

mod.ICON_BACKGROUND_SHAPES = {
	hexagon = {
		value = "content/ui/materials/frames/talents/talent_icon_container",
		scale = 1,
		y_offset = 0,
		material_values = {
			frame = "content/ui/textures/frames/horde/hex_frame_horde",
			icon_mask = "content/ui/textures/frames/horde/hex_frame_horde_mask",
			intensity = 0,
			saturation = 0.65,
		},
	},
	square = {
		value = "content/ui/materials/icons/list_buttons/box",
		scale = 1.5,
		y_offset = 0,
	},
	diamond = {
		value = "content/ui/materials/icons/difficulty/difficulty_indicator_full",
		scale = 1.5,
		y_offset = 0.2,
	},
	shield = {
		value = "content/ui/materials/icons/presets/preset_04",
		scale = 1.5,
		y_offset = 2,
	},
	circle = {
		value = "content/ui/materials/backgrounds/scanner/scanner_drill_circle_filled",
		scale = 1,
		y_offset = 0,
	},
}

mod.ICON_COLOURS = {
	melee_horde = { 255, 150, 60, 60 },
	ranged_horde = { 255, 150, 60, 60 },
	elite = { 255, 0, 120, 255 },
	captain = { 255, 255, 140, 0 },
	disabler = { 255, 255, 255, 0 },
	witch = { 255, 255, 0, 180 },
	monster = { 255, 180, 0, 255 },
	sniper = { 255, 255, 0, 0 },
	far = { 255, 0, 255, 120 },
	special = { 255, 40, 230, 230 },
	enemy = { 255, 200, 200, 200 },
	glow = { 255, 200, 170, 80 },
	glow_default = { 255, 200, 170, 80 },
	shield = { 255, 50, 150, 255 },
}

mod.ICON_SETTINGS = {
	melee_horde = {
		enabled = false,
		scale = 1,
		icon_scale = 1,
		glow_intensity = 0,
		default_glow_intensity = 0,
	},
	ranged_horde = {
		enabled = false,
		scale = 1,
		icon_scale = 1,
		glow_intensity = 0,
		default_glow_intensity = 0,
	},
	elite = {
		enabled = true,
		scale = 1,
		icon_scale = 1,
		glow_intensity = 50,
		default_glow_intensity = 50,
	},
	captain = {
		enabled = true,
		scale = 1,
		icon_scale = 1,
		glow_intensity = 100,
		default_glow_intensity = 100,
	},
	disabler = {
		enabled = true,
		scale = 1,
		icon_scale = 1.2,
		glow_intensity = 0,
		default_glow_intensity = 0,
	},
	witch = {
		enabled = true,
		scale = 1,
		icon_scale = 1.2,
		glow_intensity = 100,
		default_glow_intensity = 100,
	},
	monster = {
		enabled = true,
		scale = 1,
		icon_scale = 1,
		glow_intensity = 100,
		default_glow_intensity = 100,
	},
	sniper = {
		enabled = true,
		scale = 1,
		icon_scale = 1,
		glow_intensity = 0,
		default_glow_intensity = 0,
	},
	far = {
		enabled = true,
		scale = 1,
		icon_scale = 0.8,
		glow_intensity = 0,
		default_glow_intensity = 0,
	},
	special = {
		enabled = true,
		scale = 1,
		icon_scale = 1,
		glow_intensity = 0,
		default_glow_intensity = 0,
	},
	shield = {
		enabled = false,
		scale = 1,
		icon_scale = 1,
		glow_intensity = 0,
		default_glow_intensity = 0,
	},
	enemy = {
		enabled = false,
		scale = 1,
		icon_scale = 1,
		glow_intensity = 0,
		default_glow_intensity = 0,
	},
}

mod.OUTLINE_COLOURS = {
	melee_horde = { 255, 150 / 4, 60 / 4, 60 / 4 },
	ranged_horde = { 255, 150 / 4, 60 / 4, 60 / 4 },
	elite = { 255, 0, 120 / 4, 255 / 4 },
	captain = { 255, 255 / 4, 140 / 4, 0 },
	disabler = { 255, 255 / 4, 255 / 4, 0 },
	witch = { 255, 255 / 4, 0, 180 / 4 },
	monster = { 255, 180 / 4, 0, 255 / 4 },
	sniper = { 255, 255 / 4, 0, 0 },
	far = { 255, 0, 255 / 4, 120 / 4 },
	special = { 255, 40 / 4, 230 / 4, 230 / 4 },
	enemy = { 255, 200 / 4, 200 / 4, 200 / 4 },
	shield = { 255, 50 / 4, 150 / 4, 255 / 4 },
}

mod.ICON_COLOURS_DEFAULT = table.clone(mod.ICON_COLOURS)
mod.ICON_SETTINGS_DEFAULT = table.clone(mod.ICON_SETTINGS)
mod.OUTLINE_COLOURS_DEFAULT = table.clone(mod.OUTLINE_COLOURS)
mod.breed_names = mod.gather_enemy_names_by_breed_types()
mod.BREED_COLOURS_OVERRIDE = {}
mod.OUTLINE_COLOURS_OVERRIDE = {}

local hb_frames = {
	{
		text = "panel_main_lower_frame",
		value = "content/ui/materials/frames/masteries/panel_main_lower_frame",
	},
	{
		text = "heavy_frame_top",
		value = "content/ui/materials/bars/heavy/frame_top",
	},
	{
		text = "simple",
		value = "content/ui/materials/bars/simple/frame",
	},
	{
		text = "contracts_progress_overall_fill",
		value = "content/ui/materials/bars/contracts_progress_overall_fill",
	},
	{
		text = "nothing",
		value = "",
	},
}

local damage_number_types = {
	{
		text = "readable",
		value = "readable",
	},
	{
		text = "floating",
		value = "floating",
	},
	{
		text = "flashy",
		value = "flashy",
	},
}

local enemy_type_options = {
	{
		text = "enemy_type",
		value = "enemy_type",
	},
	{
		text = "enemy_name",
		value = "enemy_name",
	},
	{
		text = "armour_type",
		value = "armour_type",
	},
	{
		text = "health",
		value = "health",
	},
	{
		text = "nothing",
		value = "nothing",
	},
}

local override_options = {
	{
		text = "dont_override",
		value = "dont_override",
	},
	{
		text = "true_override",
		value = "true_override",
	},
	{
		text = "false_override",
		value = "false_override",
	},
}

local hb_text_alignment_options = {
	{
		text = "left",
		value = "left",
	},
	{
		text = "center",
		value = "center",
	},
	{
		text = "right",
		value = "right",
	},
}

mod.outline_types = {
	{ text = "minion_outline", value = "minion_outline" },
	{ text = "minion_outline_reversed_depth", value = "minion_outline_reversed_depth" },
	{ text = "minion_outline_combat_ability", value = "minion_outline_combat_ability" },
	{ text = "minion_outline_combat_ability_reversed_depth", value = "minion_outline_combat_ability_reversed_depth" },
	{ text = "minion_outline_psyker", value = "minion_outline_psyker" },

	{ text = "scanning", value = "scanning" },
	{ text = "scanning_reversed_depth", value = "scanning_reversed_depth" },

	{ text = "player_outline_target", value = "player_outline_target" },
	{ text = "player_outline_knocked_down", value = "player_outline_knocked_down" },
	{ text = "player_outline_knocked_down_reversed_depth", value = "player_outline_knocked_down_reversed_depth" },
	{ text = "player_outline_general", value = "player_outline_general" },
	{ text = "player_outline_general_depth", value = "player_outline_general_depth" },
}

mod.settings_widgets = {}

local fonts = mod._get_font_options()

table.insert(mod.settings_widgets, {
	setting_id = "editor_settings",
	type = "group",
	tab = "Visual Editor",
	tooltip = "open_editor_tooltip",
	sub_widgets = {
		{
			setting_id = "open_editor",
			tooltip = "open_editor_tooltip",
			type = "button",
			button_text = "open_editor_button",
			button_trigger = "pressed",
			function_name = "open_editor",
		},
		{
			setting_id = "open_editor_keybind",
			tooltip = "open_editor_keybind_tooltip",
			type = "keybind",
			default_value = {},
			keybind_global = false,
			keybind_trigger = "pressed",
			keybind_type = "function_call",
			function_name = "open_editor",
		},
	},
})

-- GENERAL SETTINGS
table.insert(mod.settings_widgets, {
	setting_id = "general_settings",
	type = "group",
	tab = "General",
	sub_widgets = {

		{
			setting_id = "draw_distance",
			type = "numeric",
			default_value = 30,
			step_size_value = 5,
			range = {
				5,
				100,
			},
			tooltip = "draw_distance_tooltip",
		},
		{
			setting_id = "global_opacity",
			type = "numeric",
			default_value = 1,
			decimals_number = 2,
			step_size_value = 0.1,
			range = {
				0.1,
				1,
			},
			tooltip = "global_opacity_tooltip",
		},
	},
})

table.insert(mod.settings_widgets, {
	setting_id = "general_visibility_settings",
	type = "group",
	tab = "General",
	sub_widgets = {
		{
			setting_id = "markers_show_only_aimed",
			type = "checkbox",
			default_value = false,
			tooltip = "markers_show_only_aimed_tooltip",
		},
		{
			setting_id = "aim_cone_angle",
			type = "numeric",
			default_value = 16,
			decimals_number = 1,
			step_size_value = 0.5,
			range = {
				1,
				45,
			},
			tooltip = "aim_cone_angle_tooltip",
		},
		{
			setting_id = "only_tagged_enemies_mode",
			type = "dropdown",
			default_value = "off",
			tooltip = "only_tagged_enemies_mode_tooltip",
			options = {
				{ text = "only_tagged_enemies_mode_off", value = "off" },
				{ text = "only_tagged_enemies_mode_only_tagged", value = "only_tagged" },
				{ text = "only_tagged_enemies_mode_force_enable_tagged", value = "force_enable_tagged" },
			},
		},
		{
			setting_id = "remove_tag_skull",
			type = "checkbox",
			default_value = true,
			tooltip = "remove_tag_skull_tooltip",
		},
		{
			setting_id = "adjust_ads_opacity",
			type = "checkbox",
			default_value = true,
			tooltip = "adjust_ads_opacity_tooltip",
		},
		{
			setting_id = "ads_opacity_mult",
			type = "numeric",
			default_value = 0.7,
			decimals_number = 2,
			step_size_value = 0.05,
			range = {
				0,
				2,
			},
			tooltip = "ads_opacity_mult_tooltip",
		},
		{
			setting_id = "enable_depth_fading",
			type = "checkbox",
			default_value = true,
			tooltip = "enable_depth_fading_tooltip",
		},
		{
			setting_id = "depth_fading_amount",
			type = "numeric",
			default_value = 0.7,
			decimals_number = 2,
			step_size_value = 0.05,
			range = {
				0,
				1,
			},
			tooltip = "depth_fading_amount_tooltip",
		},
		--[[{
			setting_id = "spatial_culling",
			type = "checkbox",
			default_value = true,
			tooltip = "spatial_culling_tooltip",
		},]]
		{
			setting_id = "max_active_enemies",
			type = "numeric",
			default_value = 10,
			decimals_number = 0,
			step_size_value = 1,
			range = {
				5,
				50,
			},
			tooltip = "max_active_enemies_tooltip",
		},
		{
			setting_id = "only_in_meatgrinder",
			type = "checkbox",
			default_value = false,
			tooltip = "only_in_meatgrinder_tooltip",
		},
		{
			setting_id = "always_show_in_meatgrinder",
			type = "checkbox",
			default_value = false,
			tooltip = "always_show_in_meatgrinder_tooltip",
		},
		--[[{
			setting_id = "check_line_of_sight",
			type = "checkbox",
			default_value = true,
			tooltip = "check_line_of_sight_tooltip",
		},]]
	},
})

table.insert(mod.settings_widgets, {
	setting_id = "general_font_settings",
	type = "group",
	tab = "General",
	sub_widgets = {
		{
			setting_id = "font_type",
			type = "dropdown",
			options = fonts,
			default_value = "mono_tide_bold",
			tooltip = "font_type_tooltip",
		},
		{
			setting_id = "mod_name_pizazz_toggle",
			type = "checkbox",
			default_value = true,
			tooltip = "mod_name_pizazz_tooltip",
		},
		{
			setting_id = "text_scale",
			type = "numeric",
			default_value = 0.9,
			decimals_number = 2,
			step_size_value = 0.1,
			range = {
				0.5,
				1.5,
			},
			tooltip = "text_scale_tooltip",
		},
		--[[{
			setting_id = "global_scale",
			type = "numeric",
			default_value = 1,
			decimals_number = 2,
			step_size_value = 0.1,
			range = {
				0.5,
				1.5,
			},
			tooltip = "global_scale_tooltip",
		},]]
		{
			setting_id = "main_font_colour",
			type = "group",
			sub_widgets = {
				{
					setting_id = "main_font_colour_R",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "main_font_colour_tooltip",
				},
				{
					setting_id = "main_font_colour_G",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "main_font_colour_tooltip",
				},
				{
					setting_id = "main_font_colour_B",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "main_font_colour_tooltip",
				},
			},
		},
		{
			setting_id = "secondary_font_colour",
			type = "group",
			sub_widgets = {
				{
					setting_id = "secondary_font_colour_R",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "secondary_font_colour_tooltip",
				},
				{
					setting_id = "secondary_font_colour_G",
					type = "numeric",
					default_value = 225,
					range = {
						0,
						255,
					},
					tooltip = "secondary_font_colour_tooltip",
				},
				{
					setting_id = "secondary_font_colour_B",
					type = "numeric",
					default_value = 150,
					range = {
						0,
						255,
					},
					tooltip = "secondary_font_colour_tooltip",
				},
			},
		},
	},
})

-- SPECIAL ATTACKS
table.insert(mod.settings_widgets, {
	setting_id = "special_attack_settings",
	type = "group",
	tab = "Special Attacks",
	sub_widgets = {
		{
			setting_id = "marker_specials_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "marker_specials_enable_tooltip",
		},
		{
			setting_id = "healthbar_specials_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "healthbar_specials_enable_tooltip",
		},
		{
			setting_id = "outline_specials_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "outline_specials_enable_tooltip",
		},
		{
			setting_id = "specials_flash",
			type = "checkbox",
			default_value = true,
			tooltip = "specials_flash_tooltip",
		},
		{
			setting_id = "special_attack_pulse_speed",
			type = "numeric",
			default_value = 0.2,
			range = {
				0.05,
				0.5,
			},
			decimals_number = 2,
			step_size_value = 0.05,
			tooltip = "special_attack_pulse_speed_tooltip",
		},
		{
			setting_id = "outline_specials_colour",
			type = "group",
			sub_widgets = {
				{
					setting_id = "outline_specials_colour_A",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "outline_specials_colour_tooltip",
				},
				{
					setting_id = "outline_specials_colour_R",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "outline_specials_colour_tooltip",
				},
				{
					setting_id = "outline_specials_colour_G",
					type = "numeric",
					default_value = 100,
					range = {
						0,
						255,
					},
					tooltip = "outline_specials_colour_tooltip",
				},
				{
					setting_id = "outline_specials_colour_B",
					type = "numeric",
					default_value = 0,
					range = {
						0,
						255,
					},
					tooltip = "outline_specials_colour_tooltip",
				},
			},
		},
	},
})

-- STAGGER
table.insert(mod.settings_widgets, {
	setting_id = "stagger_settings",
	type = "group",
	tab = "Stagger",
	sub_widgets = {
		{
			setting_id = "debuff_stagger_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "debuff_stagger_enable_tooltip",
		},
		{
			setting_id = "outline_stagger_enable",
			type = "checkbox",
			default_value = false,
			tooltip = "outline_stagger_enable_tooltip",
		},
		{
			setting_id = "outline_stagger_horde_enable",
			type = "checkbox",
			default_value = false,
			tooltip = "outline_stagger_horde_enable_tooltip",
		},
		{
			setting_id = "stagger_flash",
			type = "checkbox",
			default_value = false,
			tooltip = "stagger_flash_tooltip",
		},
		{
			setting_id = "stagger_pulse_speed",
			type = "numeric",
			default_value = 0.1,
			range = {
				0.05,
				0.5,
			},
			decimals_number = 2,
			step_size_value = 0.05,
			tooltip = "stagger_pulse_speed_tooltip",
		},
		{
			setting_id = "outline_stagger_colour",
			type = "group",
			sub_widgets = {
				{
					setting_id = "outline_stagger_colour_A",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "outline_stagger_colour_tooltip",
				},
				{
					setting_id = "outline_stagger_colour_R",
					type = "numeric",
					default_value = 100,
					range = {
						0,
						255,
					},
					tooltip = "outline_stagger_colour_tooltip",
				},
				{
					setting_id = "outline_stagger_colour_G",
					type = "numeric",
					default_value = 200,
					range = {
						0,
						255,
					},
					tooltip = "outline_stagger_colour_tooltip",
				},
				{
					setting_id = "outline_stagger_colour_B",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "outline_stagger_colour_tooltip",
				},
			},
		},
	},
})

table.insert(mod.settings_widgets, {
	setting_id = "outline_settings",
	type = "group",
	tab = "Outlines",
	tooltip = "outlines_enable_tooltip",
	sub_widgets = {
		{
			setting_id = "outlines_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "outlines_enable_tooltip",
		},
		--[[{
			setting_id = "outline_weakspot_enable",
			type = "checkbox",
			default_value = false,
			tooltip = "outline_weakspot_enable_tooltip",
		},
		{
			setting_id = "outline_weakspot_colour",
			type = "group",
			tooltip = "outline_weakspot_colour_tooltip",
			sub_widgets = {
				{
					setting_id = "outline_weakspot_colour_A",
					type = "numeric",
					default_value = 255,
					range = { 0, 255 },
					tooltip = "outline_weakspot_colour_tooltip",
				},
				{
					setting_id = "outline_weakspot_colour_R",
					type = "numeric",
					default_value = 255,
					range = { 0, 255 },
					tooltip = "outline_weakspot_colour_tooltip",
				},
				{
					setting_id = "outline_weakspot_colour_G",
					type = "numeric",
					default_value = 80,
					range = { 0, 255 },
					tooltip = "outline_weakspot_colour_tooltip",
				},
				{
					setting_id = "outline_weakspot_colour_B",
					type = "numeric",
					default_value = 220,
					range = { 0, 255 },
					tooltip = "outline_weakspot_colour_tooltip",
				},
			},
		},]]
		{
			setting_id = "outline_tagged_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "outline_tagged_enable_tooltip",
		},
		{
			setting_id = "outline_tagged_colour",
			type = "group",
			tooltip = "outline_tagged_colour_tooltip",
			sub_widgets = {
				{
					setting_id = "outline_tagged_colour_A",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "outline_tagged_colour_tooltip",
				},
				{
					setting_id = "outline_tagged_colour_R",
					type = "numeric",
					default_value = 255,
					range = { 0, 255 },
					tooltip = "outline_tagged_colour_tooltip",
				},
				{
					setting_id = "outline_tagged_colour_G",
					type = "numeric",
					default_value = 1,
					range = { 0, 255 },
					tooltip = "outline_tagged_colour_tooltip",
				},
				{
					setting_id = "outline_tagged_colour_B",
					type = "numeric",
					default_value = 0,
					range = { 0, 255 },
					tooltip = "outline_tagged_colour_tooltip",
				},
			},
		},
		{
			setting_id = "outline_tagged_passive_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "outline_tagged_passive_enable_tooltip",
		},
		{
			setting_id = "outline_tagged_passive_colour",
			type = "group",
			sub_widgets = {
				{
					setting_id = "outline_tagged_passive_colour_A",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "outline_tagged_passive_colour_tooltip",
				},
				{
					setting_id = "outline_tagged_passive_colour_R",
					type = "numeric",
					default_value = 204,
					range = { 0, 255 },
					tooltip = "outline_tagged_passive_colour_tooltip",
				},
				{
					setting_id = "outline_tagged_passive_colour_G",
					type = "numeric",
					default_value = 191,
					range = { 0, 255 },
					tooltip = "outline_tagged_passive_colour_tooltip",
				},
				{
					setting_id = "outline_tagged_passive_colour_B",
					type = "numeric",
					default_value = 0,
					range = { 0, 255 },
					tooltip = "outline_tagged_passive_colour_tooltip",
				},
			},
		},
		{
			setting_id = "outline_companion_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "outline_companion_enable_tooltip",
		},
		{
			setting_id = "outline_companion_colour",
			type = "group",
			sub_widgets = {
				{
					setting_id = "outline_companion_colour_A",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "outline_companion_colour_tooltip",
				},
				{
					setting_id = "outline_companion_colour_R",
					type = "numeric",
					default_value = 255,
					range = { 0, 255 },
					tooltip = "outline_companion_colour_tooltip",
				},
				{
					setting_id = "outline_companion_colour_G",
					type = "numeric",
					default_value = 60,
					range = { 0, 255 },
					tooltip = "outline_companion_colour_tooltip",
				},
				{
					setting_id = "outline_companion_colour_B",
					type = "numeric",
					default_value = 60,
					range = { 0, 255 },
					tooltip = "outline_companion_colour_tooltip",
				},
			},
		},
		{
			setting_id = "outline_veteran_tagged_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "outline_veteran_tagged_enable_tooltip",
		},
		{
			setting_id = "outline_veteran_tagged_colour",
			type = "group",
			sub_widgets = {
				{
					setting_id = "outline_veteran_tagged_colour_A",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "outline_veteran_tagged_colour_tooltip",
				},
				{
					setting_id = "outline_veteran_tagged_colour_R",
					type = "numeric",
					default_value = 255,
					range = { 0, 255 },
					tooltip = "outline_veteran_tagged_colour_tooltip",
				},
				{
					setting_id = "outline_veteran_tagged_colour_G",
					type = "numeric",
					default_value = 255,
					range = { 0, 255 },
					tooltip = "outline_veteran_tagged_colour_tooltip",
				},
				{
					setting_id = "outline_veteran_tagged_colour_B",
					type = "numeric",
					default_value = 100,
					range = { 0, 255 },
					tooltip = "outline_veteran_tagged_colour_tooltip",
				},
			},
		},
		{
			setting_id = "outline_special_target_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "outline_special_target_enable_tooltip",
		},
		{
			setting_id = "outline_special_target_colour",
			type = "group",
			tooltip = "outline_special_target_colour_tooltip",
			sub_widgets = {
				{
					setting_id = "outline_special_target_colour_A",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "outline_special_target_colour_tooltip",
				},
				{
					setting_id = "outline_special_target_colour_R",
					type = "numeric",
					default_value = 255,
					range = { 0, 255 },
					tooltip = "outline_special_target_colour_tooltip",
				},
				{
					setting_id = "outline_special_target_colour_G",
					type = "numeric",
					default_value = 160,
					range = { 0, 255 },
					tooltip = "outline_special_target_colour_tooltip",
				},
				{
					setting_id = "outline_special_target_colour_B",
					type = "numeric",
					default_value = 0,
					range = { 0, 255 },
					tooltip = "outline_special_target_colour_tooltip",
				},
			},
		},
		{
			setting_id = "outline_psyker_marked_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "outline_psyker_marked_enable_tooltip",
		},
		{
			setting_id = "outline_psyker_marked_colour",
			type = "group",
			tooltip = "outline_psyker_marked_colour_tooltip",
			sub_widgets = {
				{
					setting_id = "outline_psyker_marked_colour_A",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "outline_psyker_marked_colour_tooltip",
				},
				{
					setting_id = "outline_psyker_marked_colour_R",
					type = "numeric",
					default_value = 120,
					range = { 0, 255 },
					tooltip = "outline_psyker_marked_colour_tooltip",
				},
				{
					setting_id = "outline_psyker_marked_colour_G",
					type = "numeric",
					default_value = 80,
					range = { 0, 255 },
					tooltip = "outline_psyker_marked_colour_tooltip",
				},
				{
					setting_id = "outline_psyker_marked_colour_B",
					type = "numeric",
					default_value = 255,
					range = { 0, 255 },
					tooltip = "outline_psyker_marked_colour_tooltip",
				},
			},
		},
		{
			setting_id = "outline_adamant_mark_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "outline_adamant_mark_enable_tooltip",
		},
		{
			setting_id = "outline_adamant_mark_colour",
			type = "group",
			tooltip = "outline_adamant_mark_colour_tooltip",
			sub_widgets = {
				{
					setting_id = "outline_adamant_mark_colour_A",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "outline_adamant_mark_colour_tooltip",
				},
				{
					setting_id = "outline_adamant_mark_colour_R",
					type = "numeric",
					default_value = 128,
					range = { 0, 255 },
					tooltip = "outline_adamant_mark_colour_tooltip",
				},
				{
					setting_id = "outline_adamant_mark_colour_G",
					type = "numeric",
					default_value = 102,
					range = { 0, 255 },
					tooltip = "outline_adamant_mark_colour_tooltip",
				},
				{
					setting_id = "outline_adamant_mark_colour_B",
					type = "numeric",
					default_value = 255,
					range = { 0, 255 },
					tooltip = "outline_adamant_mark_colour_tooltip",
				},
			},
		},
		{
			setting_id = "outline_hordes_tagged_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "outline_hordes_tagged_enable_tooltip",
		},
		{
			setting_id = "outline_hordes_tagged_colour",
			type = "group",
			tooltip = "outline_hordes_tagged_colour_tooltip",
			sub_widgets = {
				{
					setting_id = "outline_hordes_tagged_colour_A",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "outline_hordes_tagged_colour_tooltip",
				},
				{
					setting_id = "outline_hordes_tagged_colour_R",
					type = "numeric",
					default_value = 0,
					range = { 0, 255 },
					tooltip = "outline_hordes_tagged_colour_tooltip",
				},
				{
					setting_id = "outline_hordes_tagged_colour_G",
					type = "numeric",
					default_value = 186,
					range = { 0, 255 },
					tooltip = "outline_hordes_tagged_colour_tooltip",
				},
				{
					setting_id = "outline_hordes_tagged_colour_B",
					type = "numeric",
					default_value = 255,
					range = { 0, 255 },
					tooltip = "outline_hordes_tagged_colour_tooltip",
				},
			},
		},
		{
			setting_id = "outline_broker_proximity_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "outline_broker_proximity_enable_tooltip",
		},
		{
			setting_id = "outline_broker_proximity_colour",
			type = "group",
			tooltip = "outline_broker_proximity_colour_tooltip",
			sub_widgets = {
				{
					setting_id = "outline_broker_proximity_colour_A",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "outline_broker_proximity_colour_tooltip",
				},
				{
					setting_id = "outline_broker_proximity_colour_R",
					type = "numeric",
					default_value = 122,
					range = { 0, 255 },
					tooltip = "outline_broker_proximity_colour_tooltip",
				},
				{
					setting_id = "outline_broker_proximity_colour_G",
					type = "numeric",
					default_value = 204,
					range = { 0, 255 },
					tooltip = "outline_broker_proximity_colour_tooltip",
				},
				{
					setting_id = "outline_broker_proximity_colour_B",
					type = "numeric",
					default_value = 245,
					range = { 0, 255 },
					tooltip = "outline_broker_proximity_colour_tooltip",
				},
			},
		},
		{
			setting_id = "outline_spillway_void_shield_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "outline_spillway_void_shield_enable_tooltip",
		},
		{
			setting_id = "outline_spillway_void_shield_colour",
			type = "group",
			tooltip = "outline_spillway_void_shield_colour_tooltip",
			sub_widgets = {
				{
					setting_id = "outline_spillway_void_shield_colour_A",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "outline_spillway_void_shield_colour_tooltip",
				},
				{
					setting_id = "outline_spillway_void_shield_colour_R",
					type = "numeric",
					default_value = 119,
					range = { 0, 255 },
					tooltip = "outline_spillway_void_shield_colour_tooltip",
				},
				{
					setting_id = "outline_spillway_void_shield_colour_G",
					type = "numeric",
					default_value = 97,
					range = { 0, 255 },
					tooltip = "outline_spillway_void_shield_colour_tooltip",
				},
				{
					setting_id = "outline_spillway_void_shield_colour_B",
					type = "numeric",
					default_value = 171,
					range = { 0, 255 },
					tooltip = "outline_spillway_void_shield_colour_tooltip",
				},
			},
		},
		--[[{
			setting_id = "outlines_style",
			type = "dropdown",
			options = mod.outline_types,
			default_value = "minion_outline",
			tooltip = "outlines_style_tooltip",
		},]]
	},
})

-- MARKERS
table.insert(mod.settings_widgets, {
	setting_id = "markers_settings",
	type = "group",
	tab = "Markers",
	sub_widgets = {

		{
			setting_id = "markers_enable",
			type = "checkbox",
			default_value = false,
			tooltip = "markers_enable_tooltip",
		},
	},
})

table.insert(mod.settings_widgets, {
	setting_id = "marker_toggles",
	type = "group",
	tab = "Markers",
	sub_widgets = {

		{
			setting_id = "markers_horde_enable",
			type = "checkbox",
			default_value = false,
			tooltip = "markers_horde_enable_tooltip",
		},
		{
			setting_id = "markers_non_horde_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "markers_non_horde_enable_tooltip",
		},
	},
})

table.insert(mod.settings_widgets, {
	setting_id = "marker_customisation_settings",
	type = "group",
	tab = "Markers",
	sub_widgets = {
		{
			setting_id = "marker_display_option",
			type = "dropdown",
			options = {
				{ text = "always_show", value = "always_show" },
				{ text = "hide_unless_damaged", value = "hide_unless_damaged" },
				{ text = "hide_when_damaged", value = "hide_when_damaged" },
			},
			default_value = "always_show",
			tooltip = "marker_display_option_tooltip",
		},
		{
			setting_id = "marker_size",
			type = "numeric",
			default_value = 1.5,
			decimals_number = 1,
			step_size_value = 0.1,
			range = {
				1,
				6,
			},
			tooltip = "marker_size_tooltip",
		},
		{
			setting_id = "marker_y_offset",
			type = "numeric",
			default_value = 0,
			range = {
				-1,
				1,
			},
			decimals_number = 1,
			step_size_value = 0.01,
			tooltip = "marker_y_offset_tooltip",
		},
		{
			setting_id = "marker_visual_style",
			type = "dropdown",
			options = {
				{ text = "marker_style_diamond", value = "diamond" },
				{ text = "marker_style_simple_health", value = "simple_health" },
				{ text = "marker_style_type_icon", value = "type_icon" },
			},
			default_value = "diamond",
			tooltip = "marker_visual_style_tooltip",
		},
		{
			setting_id = "overhead_marker_uses_healthbar_colour",
			type = "checkbox",
			default_value = true,
			tooltip = "overhead_marker_uses_healthbar_colour_tooltip",
		},

		{
			setting_id = "marker_bg_colour",
			type = "group",
			sub_widgets = {
				{
					setting_id = "marker_bg_colour_A",
					type = "numeric",
					default_value = 200,
					range = {
						0,
						255,
					},
					tooltip = "marker_bg_colour_tooltip",
				},
				{
					setting_id = "marker_bg_colour_R",
					type = "numeric",
					default_value = 200,
					range = {
						0,
						255,
					},
					tooltip = "marker_bg_colour_tooltip",
				},
				{
					setting_id = "marker_bg_colour_G",
					type = "numeric",
					default_value = 200,
					range = {
						0,
						255,
					},
					tooltip = "marker_bg_colour_tooltip",
				},
				{
					setting_id = "marker_bg_colour_B",
					type = "numeric",
					default_value = 200,
					range = {
						0,
						255,
					},
					tooltip = "marker_bg_colour_tooltip",
				},
			},
		},
	},
})

-- HEALTHBAR
table.insert(mod.settings_widgets, {
	setting_id = "healthbar_settings",
	type = "group",
	tab = "Healthbar",
	sub_widgets = {

		{
			setting_id = "healthbar_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "healthbar_enable_tooltip",
		},
		{
			setting_id = "hb_toggle_base_boss_healthbar",
			type = "checkbox",
			default_value = true,
			tooltip = "hb_toggle_base_boss_healthbar_tooltip",
		},
		{
			setting_id = "hb_boss_use_ei_colours",
			type = "checkbox",
			default_value = false,
			tooltip = "hb_boss_use_ei_colours_tooltip",
		},
		{
			setting_id = "healthbar_only_in_meatgrinder",
			type = "checkbox",
			default_value = false,
			tooltip = "healthbar_only_in_meatgrinder_tooltip",
		},
	},
})

table.insert(mod.settings_widgets, {
	setting_id = "healthbar_visibility_settings",
	type = "group",
	tab = "Healthbar",
	sub_widgets = {
		{
			setting_id = "hb_hide_after_no_damage",
			type = "checkbox",
			default_value = false,
			tooltip = "hb_hide_after_no_damage_tooltip",
		},
		{
			setting_id = "hb_show_when_debuffed",
			type = "checkbox",
			default_value = false,
			tooltip = "hb_show_when_debuffed_tooltip",
		},
		{
			setting_id = "hb_damage_show_only_latest",
			type = "checkbox",
			default_value = false,
			tooltip = "hb_damage_show_only_latest_tooltip",
		},
		{
			setting_id = "hb_damage_show_only_latest_value",
			type = "numeric",
			default_value = 3,
			range = {
				1,
				10,
			},
			decimals_number = 0,
			step_size_value = 1,
			tooltip = "hb_damage_show_only_latest_value_tooltip",
		},
	},
})

table.insert(mod.settings_widgets, {
	setting_id = "healthbar_text_settings",
	type = "group",
	tab = "Healthbar",
	sub_widgets = {
		{
			setting_id = "hb_enable_text",
			type = "checkbox",
			default_value = true,
			tooltip = "hb_enable_text_tooltip",
		},
		{
			setting_id = "hb_text_inside_bar",
			type = "checkbox",
			default_value = true,
			tooltip = "hb_text_inside_bar_tooltip",
		},
		{
			setting_id = "hb_text_show_damage",
			type = "checkbox",
			default_value = false,
			tooltip = "hb_text_show_damage_tooltip",
		},
		{
			setting_id = "hb_text_alignment",
			type = "dropdown",
			options = hb_text_alignment_options,
			default_value = "left",
			tooltip = "hb_text_alignment_tooltip",
		},
		{
			setting_id = "hb_text_show_max_health",
			type = "checkbox",
			default_value = true,
			tooltip = "hb_text_show_max_health_tooltip",
		},
		{
			setting_id = "hb_text_top_left_01",
			type = "dropdown",
			options = table.clone(enemy_type_options),
			default_value = "enemy_name",
			tooltip = "hb_text_top_left_01_tooltip",
		},
		{
			setting_id = "hb_text_top_left_01_only_meatgrinder",
			type = "checkbox",
			default_value = false,
			tooltip = "hb_text_only_meatgrinder_tooltip",
		},
		{
			setting_id = "hb_text_bottom_left_01",
			type = "dropdown",
			options = table.clone(enemy_type_options),
			default_value = "nothing",
			tooltip = "hb_text_bottom_left_01_tooltip",
		},
		{
			setting_id = "hb_text_bottom_left_01_only_meatgrinder",
			type = "checkbox",
			default_value = false,
			tooltip = "hb_text_only_meatgrinder_tooltip",
		},
		{
			setting_id = "hb_text_bottom_left_02",
			type = "dropdown",
			options = table.clone(enemy_type_options),
			default_value = "health",
			tooltip = "hb_text_bottom_left_02_tooltip",
		},
		{
			setting_id = "hb_text_bottom_left_02_only_meatgrinder",
			type = "checkbox",
			default_value = false,
			tooltip = "hb_text_only_meatgrinder_tooltip",
		},
	},
})

table.insert(mod.settings_widgets, {
	setting_id = "healthbar_customisation_settings",
	type = "group",
	tab = "Healthbar",
	sub_widgets = {
		{
			setting_id = "hb_enable_bar",
			type = "checkbox",
			default_value = true,
			tooltip = "hb_enable_bar_tooltip",
		},

		{
			setting_id = "healthbar_colour_preset",
			type = "dropdown",
			options = healthbar_colour_presets,
			default_value = "colourful",
			tooltip = "healthbar_colour_preset_tooltip",
		},
		{
			setting_id = "hb_endcaps_enabled",
			type = "checkbox",
			default_value = true,
			tooltip = "hb_endcaps_enabled_tooltip",
		},
		{
			setting_id = "healthbar_segments_enable",
			type = "checkbox",
			default_value = false,
			tooltip = "healthbar_segments_enable_tooltip",
		},
		{
			setting_id = "hb_gap_padding_scale",
			type = "numeric",
			default_value = 1,
			range = {
				0.9,
				1.2,
			},
			decimals_number = 2,
			step_size_value = 0.1,
			tooltip = "hb_gap_padding_scale_tooltip",
		},
		{
			setting_id = "hb_frame",
			type = "dropdown",
			options = hb_frames,
			default_value = "content/ui/materials/bars/simple/frame",
			tooltip = "hb_frame_tooltip",
		},
		{
			setting_id = "hb_padding_scale",
			type = "numeric",
			default_value = 1.25,
			range = {
				0.5,
				10,
			},
			decimals_number = 2,
			step_size_value = 0.1,
			tooltip = "hb_padding_scale_tooltip",
		},
		{
			setting_id = "hb_y_offset",
			type = "numeric",
			default_value = 0,
			range = {
				-1,
				2,
			},
			decimals_number = 1,
			step_size_value = 0.01,
			tooltip = "hb_y_offset_tooltip",
		},
		{
			setting_id = "hb_size_width",
			type = "numeric",
			default_value = 140,
			range = {
				100,
				400,
			},
			tooltip = "hb_size_width_tooltip",
		},
		{
			setting_id = "hb_size_height",
			type = "numeric",
			default_value = 12,
			range = {
				4,
				25,
			},
			tooltip = "hb_size_height_tooltip",
		},
	},
})

table.insert(mod.settings_widgets, {
	setting_id = "healthbar_weakened_settings",
	type = "group",
	tab = "Healthbar",
	sub_widgets = {

		{
			setting_id = "healthbar_weakened_enable",
			type = "checkbox",
			default_value = false,
			tooltip = "healthbar_weakened_enable_tooltip",
		},
		{
			setting_id = "healthbar_weakened_colour",
			type = "group",
			sub_widgets = {
				{
					setting_id = "healthbar_weakened_colour_R",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "healthbar_weakened_colour_tooltip",
				},
				{
					setting_id = "healthbar_weakened_colour_G",
					type = "numeric",
					default_value = 122,
					range = {
						0,
						255,
					},
					tooltip = "healthbar_weakened_colour_tooltip",
				},
				{
					setting_id = "healthbar_weakened_colour_B",
					type = "numeric",
					default_value = 0,
					range = {
						0,
						255,
					},
					tooltip = "healthbar_weakened_colour_tooltip",
				},
			},
		},
	},
})

table.insert(mod.settings_widgets, {
	setting_id = "healthbar_ghostbar_customisation_settings",
	type = "group",
	tab = "Healthbar",
	sub_widgets = {
		{
			setting_id = "hb_toggle_ghostbar",
			type = "checkbox",
			default_value = true,
			tooltip = "hb_toggle_ghostbar_tooltip",
		},
		{
			setting_id = "hb_ghostbar_opacity",
			type = "numeric",
			default_value = 0.7,
			range = {
				0.1,
				1,
			},
			decimals_number = 1,
			step_size_value = 0.1,
			tooltip = "hb_ghostbar_opacity_tooltip",
		},
		{
			setting_id = "hb_toggle_ghostbar_colour",
			type = "checkbox",
			default_value = false,
			tooltip = "hb_toggle_ghostbar_colour_tooltip",
		},
		{
			setting_id = "hb_ghostbar_colour",
			type = "group",
			sub_widgets = {
				{
					setting_id = "hb_ghostbar_colour_R",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "hb_ghostbar_colour_tooltip",
				},
				{
					setting_id = "hb_ghostbar_colour_G",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "hb_ghostbar_colour_tooltip",
				},
				{
					setting_id = "hb_ghostbar_colour_B",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "hb_ghostbar_colour_tooltip",
				},
			},
		},
		{
			setting_id = "hb_ghostbar_speed",
			type = "numeric",
			default_value = 1.4,
			range = {
				0.25,
				5,
			},
			decimals_number = 2,
			step_size_value = 0.05,
			tooltip = "hb_ghostbar_speed_tooltip",
		},
	},
})

table.insert(mod.settings_widgets, {
	setting_id = "healthbar_icon_customisation_settings",
	type = "group",
	tab = "Healthbar",
	sub_widgets = {
		{
			setting_id = "healthbar_type_icon_enable",
			type = "checkbox",
			default_value = false,
			tooltip = "healthbar_type_icon_enable_tooltip",
		},
		{
			setting_id = "healthbar_type_icon_scale",
			type = "numeric",
			default_value = 1.05,
			range = {
				1,
				3,
			},
			decimals_number = 1,
			step_size_value = 0.1,
			tooltip = "healthbar_type_icon_scale_tooltip",
		},
		{
			setting_id = "healthbar_type_icon_background_shape",
			type = "dropdown",
			default_value = "hexagon",
			options = {
				{ text = "healthbar_icon_shape_hexagon", value = "hexagon" },
				{ text = "healthbar_icon_shape_square", value = "square" },
				{ text = "healthbar_icon_shape_diamond", value = "diamond" },
				{ text = "healthbar_icon_shape_shield", value = "shield" },
				{ text = "healthbar_icon_shape_circle", value = "circle" },
			},
			tooltip = "healthbar_type_icon_background_shape_tooltip",
		},
		{
			setting_id = "healthbar_type_icon_background_colour_R",
			type = "numeric",
			default_value = 15,
			range = { 0, 255 },
			tooltip = "healthbar_type_icon_background_colour_tooltip",
		},
		{
			setting_id = "healthbar_type_icon_background_colour_G",
			type = "numeric",
			default_value = 15,
			range = { 0, 255 },
			tooltip = "healthbar_type_icon_background_colour_tooltip",
		},
		{
			setting_id = "healthbar_type_icon_background_colour_B",
			type = "numeric",
			default_value = 15,
			range = { 0, 255 },
			tooltip = "healthbar_type_icon_background_colour_tooltip",
		},
		{
			setting_id = "healthbar_type_icon_background_colour_A",
			type = "numeric",
			default_value = 255,
			range = { 0, 255 },
			tooltip = "healthbar_type_icon_background_colour_tooltip",
		},
	},
})

table.insert(mod.settings_widgets, {
	setting_id = "healthbar_horde_customisation_settings",
	type = "group",
	tab = "Healthbar",
	sub_widgets = {
		{
			setting_id = "hb_horde_enable",
			type = "checkbox",
			default_value = false,
			tooltip = "hb_horde_enable_tooltip",
		},
		{
			setting_id = "hb_horde_clusters_enable",
			type = "checkbox",
			default_value = false,
			tooltip = "hb_horde_clusters_enable_tooltip",
		},
		{
			setting_id = "hb_horde_clusters_size",
			type = "numeric",
			default_value = 10,
			range = {
				3,
				20,
			},
			decimals_number = 0,
			step_size_value = 1,
			tooltip = "hb_horde_clusters_size_tooltip",
		},
		{
			setting_id = "hb_horde_hide_after_no_damage",
			type = "checkbox",
			default_value = false,
			tooltip = "hb_horde_hide_after_no_damage_tooltip",
		},
	},
})

-- TOUGHNESS
table.insert(mod.settings_widgets, {
	setting_id = "toughness_colour",
	type = "group",
	tab = "Healthbar",
	sub_widgets = {
		{
			setting_id = "toughness_enabled",
			type = "checkbox",
			default_value = true,
			tooltip = "toughness_enabled_tooltip",
		},
		{
			setting_id = "toughness_electric",
			type = "checkbox",
			default_value = false,
			tooltip = "toughness_electric_tooltip",
		},
		{
			setting_id = "toughness_text_enabled",
			type = "checkbox",
			default_value = true,
			tooltip = "toughness_text_enabled_tooltip",
		},
		{
			setting_id = "toughness_text_colour_enabled",
			type = "checkbox",
			default_value = false,
			tooltip = "toughness_text_colour_enabled_tooltip",
		},
		{
			setting_id = "toughness_colour_R",
			type = "numeric",
			default_value = 50,
			range = {
				0,
				255,
			},
			tooltip = "toughness_colour_tooltip",
		},
		{
			setting_id = "toughness_colour_G",
			type = "numeric",
			default_value = 225,
			range = {
				0,
				255,
			},
			tooltip = "toughness_colour_tooltip",
		},
		{
			setting_id = "toughness_colour_B",
			type = "numeric",
			default_value = 255,
			range = {
				0,
				255,
			},
			tooltip = "toughness_colour_tooltip",
		},
	},
})

table.insert(mod.settings_widgets, {
	setting_id = "vanguard_shield_bar_settings",
	type = "group",
	tab = "Healthbar",
	sub_widgets = {
		{
			setting_id = "vanguard_shield_bar_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "vanguard_shield_bar_enable_tooltip",
		},
		{
			setting_id = "vanguard_shield_bar_colour_A",
			type = "numeric",
			default_value = 255,
			range = {
				0,
				255,
			},
			tooltip = "vanguard_shield_bar_colour_tooltip",
		},
		{
			setting_id = "vanguard_shield_bar_colour_R",
			type = "numeric",
			default_value = 120,
			range = {
				0,
				255,
			},
			tooltip = "vanguard_shield_bar_colour_tooltip",
		},
		{
			setting_id = "vanguard_shield_bar_colour_G",
			type = "numeric",
			default_value = 200,
			range = {
				0,
				255,
			},
			tooltip = "vanguard_shield_bar_colour_tooltip",
		},
		{
			setting_id = "vanguard_shield_bar_colour_B",
			type = "numeric",
			default_value = 255,
			range = {
				0,
				255,
			},
			tooltip = "vanguard_shield_bar_colour_tooltip",
		},
	},
})

-- DAMAGE NUMBERS
table.insert(mod.settings_widgets, {
	setting_id = "damage_number_settings",
	type = "group",
	tab = "Damage Numbers",
	sub_widgets = {
		{
			setting_id = "hb_show_damage_numbers",
			type = "checkbox",
			default_value = true,
			tooltip = "hb_show_damage_numbers_tooltip",
		},
		{
			setting_id = "show_dn_in_range_only",
			type = "checkbox",
			default_value = false,
			tooltip = "show_dn_in_range_only_tooltip",
		},
		--[[{
			setting_id = "hb_damage_numbers_track_friendly",
			type = "checkbox",
			default_value = true,
			tooltip = "hb_damage_numbers_track_friendly_tooltip",
		},]]
		{
			setting_id = "hb_show_dps",
			type = "checkbox",
			default_value = false,
			tooltip = "hb_show_dps_tooltip",
		},
		{
			setting_id = "widget_removal_delay",
			type = "numeric",
			default_value = 0,
			decimals_number = 2,
			step_size_value = 0.05,
			range = {
				0,
				5,
			},
			tooltip = "widget_removal_delay_tooltip",
		},
		{
			setting_id = "hb_damage_numbers_add_total",
			type = "checkbox",
			default_value = false,
			tooltip = "hb_damage_numbers_add_total_tooltip",
		},
		{
			setting_id = "hb_damage_number_types",
			type = "dropdown",
			options = damage_number_types,
			default_value = "floating",
			tooltip = "hb_damage_number_types_tooltip",
		},
		{
			setting_id = "damage_number_scale",
			type = "numeric",
			default_value = 1,
			decimals_number = 2,
			step_size_value = 0.25,
			range = {
				0.5,
				3,
			},
			tooltip = "damage_number_scale_tooltip",
		},
		{
			setting_id = "damage_number_y_offset",
			type = "numeric",
			default_value = 0,
			decimals_number = 2,
			step_size_value = 0.01,
			range = {
				-2,
				2,
			},
			tooltip = "damage_number_y_offset_tooltip",
		},
		{
			setting_id = "damage_number_duration",
			type = "numeric",
			default_value = 2,
			decimals_number = 2,
			step_size_value = 0.25,
			range = {
				1,
				5,
			},
			tooltip = "damage_number_duration_tooltip",
		},
		{
			setting_id = "readable_max_damage_numbers",
			type = "numeric",
			default_value = 6,
			decimals_number = 0,
			step_size_value = 1,
			range = {
				1,
				10,
			},
			tooltip = "readable_max_damage_numbers_tooltip",
		},
		{
			setting_id = "readable_damage_number_gap",
			type = "numeric",
			default_value = 1,
			decimals_number = 2,
			step_size_value = 0.1,
			range = {
				0.5,
				3,
			},
			tooltip = "readable_damage_number_gap_tooltip",
		},
		{
			setting_id = "readable_damage_number_x_offset",
			type = "numeric",
			default_value = 0,
			decimals_number = 2,
			step_size_value = 0.05,
			range = {
				-2,
				2,
			},
			tooltip = "readable_damage_number_x_offset_tooltip",
		},
		{
			setting_id = "damage_number_flashy_speed",
			type = "numeric",
			default_value = 0.5,
			decimals_number = 2,
			step_size_value = 0.1,
			range = {
				0.2,
				1.5,
			},
			tooltip = "damage_number_flashy_speed_tooltip",
		},
		{
			setting_id = "damage_number_crit_colour",
			type = "group",
			sub_widgets = {
				{
					setting_id = "damage_number_crit_colour_R",
					type = "numeric",
					default_value = 247,
					range = {
						0,
						255,
					},
					tooltip = "damage_number_crit_colour_tooltip",
				},
				{
					setting_id = "damage_number_crit_colour_G",
					type = "numeric",
					default_value = 158,
					range = {
						0,
						255,
					},
					tooltip = "damage_number_crit_colour_tooltip",
				},
				{
					setting_id = "damage_number_crit_colour_B",
					type = "numeric",
					default_value = 13,
					range = {
						0,
						255,
					},
					tooltip = "damage_number_crit_colour_tooltip",
				},
			},
		},
		{
			setting_id = "damage_number_weakspot_colour",
			type = "group",
			sub_widgets = {
				{
					setting_id = "damage_number_weakspot_colour_R",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "damage_number_weakspot_colour_tooltip",
				},
				{
					setting_id = "damage_number_weakspot_colour_G",
					type = "numeric",
					default_value = 245,
					range = {
						0,
						255,
					},
					tooltip = "damage_number_weakspot_colour_tooltip",
				},
				{
					setting_id = "damage_number_weakspot_colour_B",
					type = "numeric",
					default_value = 107,
					range = {
						0,
						255,
					},
					tooltip = "damage_number_weakspot_colour_tooltip",
				},
			},
		},
	},
})

-- DEBUFFS
table.insert(mod.settings_widgets, {
	setting_id = "debuff_settings",
	type = "group",
	tab = "Debuffs",
	sub_widgets = {
		{
			setting_id = "debuff_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "debuff_enable_tooltip",
		},
		{
			setting_id = "debuff_dot_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "debuff_dot_enable_tooltip",
		},
		{
			setting_id = "debuff_utility_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "debuff_utility_enable_tooltip",
		},
		{
			setting_id = "debuff_buffs_enable",
			type = "checkbox",
			default_value = false,
			tooltip = "debuff_buffs_enable_tooltip",
		},
		{
			setting_id = "debuff_keyword_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "debuff_keyword_enable_tooltip",
		},

		{
			setting_id = "debuff_horde_global_enable",
			type = "checkbox",
			default_value = false,
			tooltip = "debuff_horde_global_enable_tooltip",
		},
	},
})

table.insert(mod.settings_widgets, {
	setting_id = "debuff_customisation_settings",
	type = "group",
	tab = "Debuffs",
	sub_widgets = {
		{
			setting_id = "debuff_horizontal",
			type = "checkbox",
			default_value = true,
			tooltip = "debuff_horizontal_tooltip",
		},
		{
			setting_id = "split_debuff_types",
			type = "checkbox",
			default_value = true,
			tooltip = "split_debuff_types_tooltip",
		},
		{
			setting_id = "debuffs_combine",
			type = "checkbox",
			default_value = true,
			tooltip = "debuffs_combine_tooltip",
		},
		{
			setting_id = "debuff_show_on_body",
			type = "checkbox",
			default_value = false,
			tooltip = "debuff_show_on_body_tooltip",
		},
	},
})
table.insert(mod.settings_widgets, {
	setting_id = "boss_debuff_settings",
	type = "group",
	tab = "Debuffs",
	sub_widgets = {
		{
			setting_id = "debuff_boss_healthbar_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "debuff_boss_healthbar_enable_tooltip",
		},
		{
			setting_id = "boss_debuff_icon_size",
			type = "numeric",
			default_value = 1,
			range = {
				0.5,
				2,
			},
			decimals_number = 2,
			step_size_value = 0.1,
			tooltip = "boss_debuff_icon_size_tooltip",
		},
		{
			setting_id = "boss_debuff_stack_font_size",
			type = "numeric",
			default_value = 14,
			range = {
				8,
				48,
			},
			tooltip = "boss_debuff_stack_font_size_tooltip",
		},
	},
})
table.insert(mod.settings_widgets, {
	setting_id = "debuff_toggle_settings",
	type = "group",
	tab = "Debuffs",
	sub_widgets = {
		{
			setting_id = "debuff_toggles",
			type = "dropdown",
			options = mod.debuff_list,
			default_value = "bleed",
			tooltip = "debuff_toggles_tooltip",
		},
		{
			setting_id = "debuff_selected_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "debuff_selected_enable_tooltip",
		},

		{
			setting_id = "debuff_group_colour",
			type = "group",
			sub_widgets = {
				{
					setting_id = "debuff_group_selected",
					type = "dropdown",
					options = mod.debuff_groups_list,
					default_value = "generic",
					tooltip = "debuff_group_selected_tooltip",
				},
				{
					setting_id = "debuff_group_colour_R",
					type = "numeric",
					default_value = 50,
					range = {
						0,
						255,
					},
					tooltip = "debuff_group_colour_tooltip",
				},
				{
					setting_id = "debuff_group_colour_G",
					type = "numeric",
					default_value = 10,
					range = {
						0,
						255,
					},
					tooltip = "debuff_group_colour_tooltip",
				},
				{
					setting_id = "debuff_group_colour_B",
					type = "numeric",
					default_value = 0,
					range = {
						0,
						255,
					},
					tooltip = "debuff_group_colour_tooltip",
				},
			},
		},
	},
})
table.insert(mod.settings_widgets, {
	setting_id = "debuff_name_customisation_settings",
	type = "group",
	tab = "Debuffs",
	sub_widgets = {
		{
			setting_id = "debuff_names",
			type = "checkbox",
			default_value = true,
			tooltip = "debuff_names_tooltip",
		},
		{
			setting_id = "debuff_group_by",
			type = "dropdown",
			default_value = "type",
			tooltip = "debuff_group_by_tooltip",
			options = {
				{ text = "debuff_group_by_type", value = "type" },
				{ text = "debuff_group_by_applied_stats", value = "applied_stats" },
			},
		},
		{
			setting_id = "debuffs_abrv",
			type = "dropdown",
			default_value = "off",
			tooltip = "debuffs_abrv_tooltip",
			options = {
				{ text = "debuffs_abrv_off", value = "off" },
				{ text = "debuffs_abrv_text", value = "text_abrv" },
				{ text = "debuffs_abrv_stats", value = "stats_only" },
			},
		},
		{
			setting_id = "debuff_names_list",
			type = "checkbox",
			default_value = false,
			tooltip = "debuff_names_list_tooltip",
		},
		{
			setting_id = "debuff_names_fade",
			type = "checkbox",
			default_value = false,
			tooltip = "debuff_names_fade_tooltip",
		},
		{
			setting_id = "debuff_names_font_size",
			type = "numeric",
			default_value = 16,
			range = {
				8,
				48,
			},
			tooltip = "debuff_names_font_size_tooltip",
		},
	},
})
table.insert(mod.settings_widgets, {
	setting_id = "debuff_stacks_customisation_settings",
	type = "group",
	tab = "Debuffs",
	sub_widgets = {
		{
			setting_id = "debuff_stacks_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "debuff_stacks_enable_tooltip",
		},
		{
			setting_id = "debuff_stacks_percentage_enable",
			type = "checkbox",
			default_value = true,
			tooltip = "debuff_stacks_percentage_enable_tooltip",
		},
		{
			setting_id = "debuff_stacks_show_x",
			type = "checkbox",
			default_value = true,
			tooltip = "debuff_stacks_show_x_tooltip",
		},
		{
			setting_id = "debuff_stacks_show_x_space",
			type = "checkbox",
			default_value = false,
			tooltip = "debuff_stacks_show_x_space_tooltip",
		},
		{
			setting_id = "debuff_stack_on_icon",
			type = "checkbox",
			default_value = true,
			tooltip = "debuff_stack_on_icon_tooltip",
		},
		{
			setting_id = "debuff_stacks_icon_colour",
			type = "checkbox",
			default_value = false,
			tooltip = "debuff_stacks_icon_colour_tooltip",
		},
		{
			setting_id = "debuff_stacks_font_size",
			type = "numeric",
			default_value = 20,
			range = {
				8,
				48,
			},
			tooltip = "debuff_stacks_font_size_tooltip",
		},

		{
			setting_id = "debuff_max_stacks_colour",
			type = "group",
			sub_widgets = {
				{
					setting_id = "debuff_max_stacks_scale",
					type = "checkbox",
					default_value = true,
					tooltip = "debuff_max_stacks_scale_tooltip",
				},
				{
					setting_id = "debuff_max_stacks_colour_toggle",
					type = "checkbox",
					default_value = true,
					tooltip = "debuff_max_stacks_colour_toggle_tooltip",
				},
				{
					setting_id = "debuff_max_stacks_colour_R",
					type = "numeric",
					default_value = 255,
					range = {
						0,
						255,
					},
					tooltip = "debuff_max_stacks_colour_tooltip",
				},
				{
					setting_id = "debuff_max_stacks_colour_G",
					type = "numeric",
					default_value = 200,
					range = {
						0,
						255,
					},
					tooltip = "debuff_max_stacks_colour_tooltip",
				},
				{
					setting_id = "debuff_max_stacks_colour_B",
					type = "numeric",
					default_value = 0,
					range = {
						0,
						255,
					},
					tooltip = "debuff_max_stacks_colour_tooltip",
				},
			},
		},
	},
})
table.insert(mod.settings_widgets, {
	setting_id = "debuff_icon_customisation_settings",
	type = "group",
	tab = "Debuffs",
	sub_widgets = {
		{
			setting_id = "debuff_icons",
			type = "checkbox",
			default_value = true,
			tooltip = "debuff_icons_tooltip",
		},
		{
			setting_id = "debuff_duration_ring",
			type = "checkbox",
			default_value = true,
			tooltip = "debuff_duration_ring_tooltip",
		},
		{
			setting_id = "debuff_duration_ring_thickness",
			type = "numeric",
			default_value = 1,
			range = {
				0.02,
				1,
			},
			decimals_number = 2,
			step_size_value = 0.01,
			tooltip = "debuff_duration_ring_thickness_tooltip",
		},
		{
			setting_id = "debuff_duration_ring_size",
			type = "numeric",
			default_value = 1,
			range = {
				0.5,
				3,
			},
			decimals_number = 2,
			step_size_value = 0.05,
			tooltip = "debuff_duration_ring_size_tooltip",
		},
		{
			setting_id = "debuff_duration_ring_colour_mode",
			type = "dropdown",
			options = {
				{ text = "ring_colour_mode_icon", value = "icon" },
				{ text = "ring_colour_mode_custom", value = "custom" },
			},
			default_value = "custom",
			tooltip = "debuff_duration_ring_colour_mode_tooltip",
		},
		{
			setting_id = "debuff_duration_ring_colour_A",
			type = "numeric",
			default_value = 65,
			range = { 0, 255 },
			tooltip = "debuff_duration_ring_colour_tooltip",
		},
		{
			setting_id = "debuff_duration_ring_colour_R",
			type = "numeric",
			default_value = 255,
			range = { 0, 255 },
			tooltip = "debuff_duration_ring_colour_tooltip",
		},
		{
			setting_id = "debuff_duration_ring_colour_G",
			type = "numeric",
			default_value = 255,
			range = { 0, 255 },
			tooltip = "debuff_duration_ring_colour_tooltip",
		},
		{
			setting_id = "debuff_duration_ring_colour_B",
			type = "numeric",
			default_value = 220,
			range = { 0, 255 },
			tooltip = "debuff_duration_ring_colour_tooltip",
		},
		{
			setting_id = "debuff_icon_scale",
			type = "numeric",
			default_value = 1,
			range = {
				0.8,
				2,
			},
			decimals_number = 2,
			step_size_value = 0.1,
			tooltip = "debuff_icon_scale_tooltip",
		},
	},
})
table.insert(mod.settings_widgets, {
	setting_id = "debuff_positioning_settings",
	type = "group",
	tab = "Debuffs",
	sub_widgets = {
		{
			setting_id = "debuff_gap_name_icon_offset",
			type = "numeric",
			default_value = 0,
			range = {
				-1.5,
				1.5,
			},
			decimals_number = 2,
			step_size_value = 0.1,
			tooltip = "debuff_gap_name_icon_offset_tooltip",
		},
		{
			setting_id = "debuff_gap_icon_stack_offset",
			type = "numeric",
			default_value = 1.3,
			range = {
				-1.5,
				1.5,
			},
			decimals_number = 2,
			step_size_value = 0.1,
			tooltip = "debuff_gap_icon_stack_offset_tooltip",
		},
		{
			setting_id = "debuff_gap_padding_scale",
			type = "numeric",
			default_value = 1,
			range = {
				0.5,
				2,
			},
			decimals_number = 2,
			step_size_value = 0.1,
			tooltip = "debuff_gap_padding_scale_tooltip",
		},
		{
			setting_id = "debuff_x_offset",
			type = "numeric",
			default_value = 0.51,
			range = {
				0.1,
				2,
			},
			decimals_number = 2,
			step_size_value = 0.01,
			tooltip = "debuff_x_offset_tooltip",
		},
		{
			setting_id = "debuff_y_offset",
			type = "numeric",
			default_value = 0.84,
			range = {
				0.1,
				2,
			},
			decimals_number = 2,
			step_size_value = 0.01,
			tooltip = "debuff_y_offset_tooltip",
		},
	},
})

-- PER-ENEMY TYPE SELECTOR LOGIC
mod.breed_types = {
	{ text = "SELECT AN ENEMY TYPE", value = "select" },
	{ text = "melee_horde", value = "melee_horde" },
	{ text = "ranged_horde", value = "ranged_horde" },
	{ text = "monster", value = "monster" },
	{ text = "captain", value = "captain" },
	{ text = "disabler", value = "disabler" },
	{ text = "witch", value = "witch" },
	{ text = "sniper", value = "sniper" },
	{ text = "far", value = "far" },
	{ text = "elite", value = "elite" },
	{ text = "special", value = "special" },
	{ text = "shield", value = "shield" },
	{ text = "enemy", value = "enemy" },
}

mod.group_settings_widgets = {
	{
		setting_id = "enemy_group",
		type = "dropdown",
		options = mod.breed_types,
		default_value = "select",
		tooltip = "enemy_group_tooltip",
	},

	{
		setting_id = "reset_type_to_default",
		type = "checkbox",
		default_value = false,
		tooltip = "reset_type_to_default_tooltip",
	},

	-- outline

	{
		setting_id = "outline_group_overrides",
		type = "group",
		sub_widgets = {

			{
				setting_id = "outline_type_enable",
				type = "dropdown",
				options = table.clone(override_options),
				default_value = "dont_override",
				tooltip = "outline_type_enable_tooltip",
			},

			{
				setting_id = "outline_type_colour",
				type = "group",
				sub_widgets = {
					{
						setting_id = "outline_type_colour_A",
						type = "numeric",
						default_value = 255,
						range = {
							0,
							255,
						},
						tooltip = "outline_type_colour_tooltip",
					},
					{
						setting_id = "outline_type_colour_R",
						type = "numeric",
						default_value = 50,
						range = {
							0,
							255,
						},
						tooltip = "outline_type_colour_tooltip",
					},
					{
						setting_id = "outline_type_colour_G",
						type = "numeric",
						default_value = 10,
						range = {
							0,
							255,
						},
						tooltip = "outline_type_colour_tooltip",
					},
					{
						setting_id = "outline_type_colour_B",
						type = "numeric",
						default_value = 0,
						range = {
							0,
							255,
						},
						tooltip = "outline_type_colour_tooltip",
					},
				},
			},
		},
	},

	-- healthbar
	{
		setting_id = "healthbar_group_overrides",
		type = "group",
		sub_widgets = {

			{
				setting_id = "healthbar_type_enable",
				type = "dropdown",
				options = table.clone(override_options),
				default_value = "dont_override",
				tooltip = "healthbar_type_enable_tooltip",
			},
			{
				setting_id = "healthbar_type_custom_name",
				type = "text",
				default_value = "",
				placeholder_text = "healthbar_custom_name_placeholder",
				max_length = 48,
				show_length_limit = true,
				tooltip = "healthbar_type_custom_name_tooltip",
			},
			{
				setting_id = "healthbar_type_always_show",
				type = "checkbox",
				default_value = false,
				tooltip = "healthbar_type_always_show_tooltip",
			},
			{
				setting_id = "healthbar_type_y_offset_enabled",
				type = "checkbox",
				default_value = false,
				tooltip = "healthbar_type_y_offset_enabled_tooltip",
			},
			{
				setting_id = "healthbar_type_y_offset",
				type = "numeric",
				default_value = 0,
				range = {
					-1,
					2,
				},
				decimals_number = 1,
				step_size_value = 0.01,
				tooltip = "healthbar_type_y_offset_tooltip",
			},
			{
				setting_id = "healthbar_type_colour",
				type = "group",
				sub_widgets = {
					{
						setting_id = "healthbar_type_colour_R",
						type = "numeric",
						default_value = 150,
						range = {
							0,
							255,
						},
						tooltip = "healthbar_type_colour_tooltip",
					},
					{
						setting_id = "healthbar_type_colour_G",
						type = "numeric",
						default_value = 75,
						range = {
							0,
							255,
						},
						tooltip = "healthbar_type_colour_tooltip",
					},
					{
						setting_id = "healthbar_type_colour_B",
						type = "numeric",
						default_value = 0,
						range = {
							0,
							255,
						},
						tooltip = "healthbar_type_colour_tooltip",
					},
				},
			},
		},
	},

	-- healthbar icon
	{
		setting_id = "healthbar_icon_group_overrides",
		type = "group",
		sub_widgets = {

			{
				setting_id = "healthbar_icon_type_enable",
				type = "checkbox",
				default_value = true,
				tooltip = "healthbar_icon_type_enable_tooltip",
			},
			{
				setting_id = "healthbar_icon_type_scale",
				type = "numeric",
				default_value = 1,
				range = {
					0.6,
					2,
				},
				decimals_number = 2,
				step_size_value = 0.1,
				tooltip = "healthbar_icon_type_scale_tooltip",
			},
			{
				setting_id = "healthbar_icon_type_glow_intensity",
				type = "numeric",
				default_value = 0,
				range = {
					0,
					100,
				},
				tooltip = "healthbar_icon_type_glow_intensity_tooltip",
			},
			{
				setting_id = "healthbar_icon_type_colour",
				type = "group",
				sub_widgets = {
					{
						setting_id = "healthbar_icon_type_colour_R",
						type = "numeric",
						default_value = 200,
						range = {
							0,
							255,
						},
						tooltip = "healthbar_icon_type_colour_tooltip",
					},
					{
						setting_id = "healthbar_icon_type_colour_G",
						type = "numeric",
						default_value = 150,
						range = {
							0,
							255,
						},
						tooltip = "healthbar_icon_type_colour_tooltip",
					},
					{
						setting_id = "healthbar_icon_type_colour_B",
						type = "numeric",
						default_value = 0,
						range = {
							0,
							255,
						},
						tooltip = "healthbar_icon_type_colour_tooltip",
					},
				},
			},
		},
	},

	{
		setting_id = "debuff_group_overrides",
		type = "group",
		sub_widgets = {

			{
				setting_id = "debuff_type_enable",
				type = "dropdown",
				options = table.clone(override_options),
				default_value = "dont_override",
				tooltip = "debuff_type_enable_tooltip",
			},
			{
				setting_id = "debuff_type_show_on_body_override",
				type = "checkbox",
				default_value = false,
				tooltip = "debuff_show_on_body_tooltip",
			},
		},
	},

	{
		setting_id = "marker_group_overrides",
		type = "group",
		sub_widgets = {

			{
				setting_id = "marker_type_enable",
				type = "dropdown",
				options = table.clone(override_options),
				default_value = "dont_override",
				tooltip = "marker_type_enable_tooltip",
			},
		},
	},
}

mod.individual_override_settings = {
	{
		setting_id = "individual_overrides",
		type = "dropdown",
		options = mod.breed_names,
		default_value = "select",
		tooltip = "individual_overrides_tooltip",
	},

	-- outlines
	{
		setting_id = "outline_individual_overrides",
		type = "group",
		sub_widgets = {
			{
				setting_id = "outline_individual_colour",
				type = "group",
				sub_widgets = {
					{
						setting_id = "outline_individual_enable",
						type = "dropdown",
						options = table.clone(override_options),
						default_value = "dont_override",
						tooltip = "outline_individual_enable_tooltip",
					},
					{
						setting_id = "outline_individual_colour_A",
						type = "numeric",
						default_value = 255,
						range = {
							0,
							255,
						},
						tooltip = "outline_individual_colour_tooltip",
					},
					{
						setting_id = "outline_individual_colour_R",
						type = "numeric",
						default_value = 50,
						range = {
							0,
							255,
						},
						tooltip = "outline_individual_colour_tooltip",
					},
					{
						setting_id = "outline_individual_colour_G",
						type = "numeric",
						default_value = 10,
						range = {
							0,
							255,
						},
						tooltip = "outline_individual_colour_tooltip",
					},
					{
						setting_id = "outline_individual_colour_B",
						type = "numeric",
						default_value = 0,
						range = {
							0,
							255,
						},
						tooltip = "outline_individual_colour_tooltip",
					},
				},
			},
		},
	},
	-- healthbar
	{
		setting_id = "healthbar_individual_overrides",
		type = "group",
		sub_widgets = {
			{
				setting_id = "healthbar_individual_force",
				type = "dropdown",
				options = table.clone(override_options),
				default_value = "dont_override",
				tooltip = "healthbar_individual_force_tooltip",
			},
			{
				setting_id = "healthbar_individual_custom_name",
				type = "text",
				default_value = "",
				placeholder_text = "healthbar_custom_name_placeholder",
				max_length = 48,
				show_length_limit = true,
				tooltip = "healthbar_individual_custom_name_tooltip",
			},
			{
				setting_id = "healthbar_individual_always_show",
				type = "checkbox",
				default_value = false,
				tooltip = "healthbar_individual_always_show_tooltip",
			},
			{
				setting_id = "healthbar_individual_y_offset_enabled",
				type = "checkbox",
				default_value = false,
				tooltip = "healthbar_individual_y_offset_enabled_tooltip",
			},
			{
				setting_id = "healthbar_individual_y_offset",
				type = "numeric",
				default_value = 0,
				range = {
					-1,
					2,
				},
				decimals_number = 1,
				step_size_value = 0.01,
				tooltip = "healthbar_individual_y_offset_tooltip",
			},
			{
				setting_id = "healthbar_individual_colour",
				type = "group",
				sub_widgets = {
					{
						setting_id = "healthbar_individual_enable",
						type = "checkbox",
						default_value = false,
						tooltip = "healthbar_individual_enable_tooltip",
					},
					{
						setting_id = "healthbar_individual_colour_R",
						type = "numeric",
						default_value = 150,
						range = {
							0,
							255,
						},
						tooltip = "healthbar_individual_colour_tooltip",
					},
					{
						setting_id = "healthbar_individual_colour_G",
						type = "numeric",
						default_value = 75,
						range = {
							0,
							255,
						},
						tooltip = "healthbar_individual_colour_tooltip",
					},
					{
						setting_id = "healthbar_individual_colour_B",
						type = "numeric",
						default_value = 0,
						range = {
							0,
							255,
						},
						tooltip = "healthbar_individual_colour_tooltip",
					},
				},
			},
		},
	},

	-- markers
	{
		setting_id = "markers_individual_overrides",
		type = "group",
		sub_widgets = {
			{
				setting_id = "markers_individual_toggle",
				type = "dropdown",
				options = table.clone(override_options),
				default_value = "dont_override",
				tooltip = "markers_individual_toggle_tooltip",
			},
		},
	},

	-- debuffs
	{
		setting_id = "debuffs_individual_overrides",
		type = "group",
		sub_widgets = {
			{
				setting_id = "debuff_individual_enable",
				type = "dropdown",
				options = table.clone(override_options),
				default_value = "dont_override",
				tooltip = "debuff_individual_enable_tooltip",
			},
			{
				setting_id = "debuff_individual_show_on_body_override",
				type = "checkbox",
				default_value = false,
				tooltip = "debuff_show_on_body_tooltip",
			},
		},
	},

	-- distance
	{
		setting_id = "distance_individual_overrides",
		type = "group",
		sub_widgets = {
			{
				setting_id = "distance_individual_enable",
				type = "checkbox",
				default_value = false,
				tooltip = "distance_individual_enable_tooltip",
			},
			{
				setting_id = "distance_individual_value",
				type = "numeric",
				default_value = 30,
				step_size_value = 5,
				range = {
					5,
					100,
				},
				tooltip = "distance_individual_value_tooltip",
			},
			{
				setting_id = "outline_distance_individual_enable",
				type = "checkbox",
				default_value = false,
				tooltip = "outline_distance_individual_enable_tooltip",
			},
			{
				setting_id = "outline_distance_individual_value",
				type = "numeric",
				default_value = 30,
				step_size_value = 5,
				range = {
					5,
					100,
				},
				tooltip = "outline_distance_individual_value_tooltip",
			},
		},
	},
}

table.insert(mod.settings_widgets, {
	setting_id = "group_settings",
	type = "group",
	tab = "Group Overrides",
	sub_widgets = mod.group_settings_widgets,
})

table.insert(mod.settings_widgets, {
	setting_id = "individual_override_settings",
	type = "group",
	tab = "Individual Overrides",
	sub_widgets = mod.individual_override_settings,
})

-- THROTTLE TIMINGS
table.insert(mod.settings_widgets, {
	setting_id = "throttle_timings",
	type = "group",
	tab = "Throttle Timings",
	sub_widgets = {
		{
			setting_id = "general_throttle_rate",
			type = "numeric",
			default_value = 10,
			range = {
				5,
				100,
			},
			decimals_number = 0,
			step_size_value = 1,
			tooltip = "general_throttle_rate_tooltip",
		},
		{
			setting_id = "off_screen_throttle_rate",
			type = "numeric",
			default_value = 50,
			range = {
				10,
				300,
			},
			decimals_number = 0,
			step_size_value = 1,
			tooltip = "off_screen_throttle_rate_tooltip",
		},
	},
})

mod.setting_schema = {}
mod.setting_defaults = {}

local function index_widgets(widgets)
	for i = 1, #widgets do
		local widget = widgets[i]

		if widget.type == "group" and widget.sub_widgets then
			index_widgets(widget.sub_widgets)
		elseif widget.setting_id then
			local default_value = widget.default_value

			mod.setting_schema[widget.setting_id] = widget
			mod.setting_defaults[widget.setting_id] = type(default_value) == "table" and table.clone(default_value)
				or default_value
		end
	end
end

index_widgets(mod.settings_widgets)

local colour_bases = {}

for id in next, mod.setting_schema do
	local base = string.match(id, "^(.+)_R$")

	if base and mod.setting_schema[base .. "_G"] and mod.setting_schema[base .. "_B"] then
		colour_bases[#colour_bases + 1] = base
	end
end

table.sort(colour_bases)

for i = 1, #colour_bases do
	local base = colour_bases[i]
	local id = base .. "_rgb"

	if not mod.setting_schema[id] then
		local alpha = mod.setting_schema[base .. "_A"]
		local default_value = {
			alpha and alpha.default_value or 255,
			mod.setting_defaults[base .. "_R"],
			mod.setting_defaults[base .. "_G"],
			mod.setting_defaults[base .. "_B"],
		}

		mod.setting_schema[id] = {
			setting_id = id,
			type = "color",
			has_alpha = alpha ~= nil,
			default_value = default_value,
		}
		mod.setting_defaults[id] = table.clone(default_value)
	end
end

return {
	name = mod:localize("mod_name"),
	description = mod:localize("mod_description"),
	is_togglable = true,
	options = {
		widgets = mod.settings_widgets,
	},
}
