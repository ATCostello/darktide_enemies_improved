local mod = get_mod("enemies_improved")
local gradient_text = mod:io_dofile("enemies_improved/scripts/mods/enemies_improved/utils/gradient_text")

local next = next

local colours = {
	title = "200,140,20",
	subtitle = "226,199,126",
	text = "169,191,153",
}

local title_colour = colours.title

mod.gradientText = function(text, start_colour, end_colour, colour_spaces)
	if type(gradient_text) ~= "function" then
		return text
	end

	local gradient = gradient_text(text, start_colour, end_colour, colour_spaces) or ""

	return "{#color(" .. title_colour .. ")} " .. gradient .. "{#reset()}"
end

-- Always use an updated font list.
-- Thanks to GideonAriphael on Nexusmods for recommendation
mod._get_font_options = function()
	local FontDefinitions = require("scripts/managers/ui/ui_fonts_definitions")
	local fonts = FontDefinitions.fonts or {}
	local options = {}
	local i = 1

	for font_name, _ in next, fonts do
		options[i] = { text = font_name, value = font_name }
		i = i + 1
	end

	-- Sort alphabetically by the underlying font name for consistency
	table.sort(options, function(a, b)
		return a.value < b.value
	end)

	return options
end

-- function to apply font face to localisation text
local apply_font_to_text = function(text, font_name)
	return string.format("{#font(%s)}%s{#reset()}", font_name, text)
end

local insert_fonts = function(localisation_table)
	local fonts_data = mod._get_font_options()

	for _, data in next, fonts_data do
		-- Convert snake_case to Title Case for display (e.g. proxima_nova_bold -> Proxima Nova Bold)
		local readable = data.text:gsub("_", " "):gsub("(%a)([%w]*)", function(first, rest)
			return first:upper() .. rest
		end)

		local text = string.format("%s", readable)

		local new_localised_readable_text = {
			en = apply_font_to_text(text, data.value),
			ru = apply_font_to_text(text, data.value),
			["zh-cn"] = apply_font_to_text(text, data.value),
		}
		localisation_table[data.value] = new_localised_readable_text
	end
end

local Breeds = require("scripts/settings/breed/breeds")
local BreedQueries = require("scripts/utilities/breed_queries")
local minion_breeds = BreedQueries.minion_breeds_by_name()
local ScriptUnit_has_extension = ScriptUnit.has_extension

mod.is_vanguard = function(unit)
	if not unit then
		return false
	end
	local unit_data_extension = ScriptUnit_has_extension(unit, "unit_data_system")
	if unit_data_extension then
		local breed = unit_data_extension:breed()
		if breed and (breed.name == "cultist_vanguard" or breed.name == "renegade_vanguard") then
			return true
		end
	end
	return false
end

mod.find_breed_category_by_tags = function(tags, breed_name)
	if tags then
		if breed_name == "cultist_vanguard" or breed_name == "renegade_vanguard" then
			return "shield"
		end

		if tags.horde or tags.roamer then
			if tags.far or tags.close or breed_name == "renegade_assault" then
				return "ranged_horde"
			end
			return "melee_horde"
		elseif tags.captain or tags.cultist_captain then
			return "captain"
		elseif tags.witch then
			return "witch"
		elseif tags.monster then
			return "monster"
		elseif tags.disabler then
			return "disabler"
		elseif tags.special and tags.sniper then
			return "sniper"
		elseif tags.elite and tags.far or tags.special and tags.far or tags.elite and tags.close then
			return "far"
		elseif tags.elite then
			return "elite"
		elseif tags.special then
			return "special"
		else
			return "enemy"
		end
	end
end

mod.is_horde_group = function(breed_type)
	return breed_type == "melee_horde" or breed_type == "ranged_horde"
end

mod.gather_enemy_names_by_breed_types = function()
	local enemies = {}
	enemies[1] = { text = "SELECT ENEMY", value = "select" }

	local i = 2

	for name, options in next, minion_breeds do
		-- skip things that shouldn't be here
		if name ~= "attack_valkyrie" then
			local tags = options.tags
			local breed_type = mod.find_breed_category_by_tags(tags, name)
			--if name == "renegade_vanguard" or name == "cultist_vanguard" then
			--	breed_type = "elite"
			--end

			if breed_type then
				enemies[i] =
					{ text = options.display_name, value = options.name, sort = Localize(options.display_name) }
				i = i + 1
			end
		end
	end

	table.sort(enemies, function(a, b)
		if a.value == "select" and b.value ~= "select" then
			return true
		elseif b.value == "select" and a.value ~= "select" then
			return false
		end

		return a.sort < b.sort
	end)

	return enemies
end

local insert_enemy_names = function(localisation_table)
	local enemies_data = mod.gather_enemy_names_by_breed_types()

	for _, data in next, enemies_data do
		if data.value ~= "select" then
			local new_localised_readable_text = {
				en = Localize(data.text),
				ru = Localize(data.text),
				["zh-cn"] = Localize(data.text),
			}

			if not localisation_table[data.text] then
				localisation_table[data.text] = new_localised_readable_text
			end
		end
	end
end

local mod_name = {
	en = "Enemies Improved",
	ru = "Улучшенные враги",
	["zh-cn"] = "敌人增强",
}

-- base localisations
mod.localisation = {
	mod_name = {
		en = mod_name["en"],
		ru = mod_name["ru"],
		["zh-cn"] = mod_name["zh-cn"],
	},
	mod_name_pizazz = {
		en = mod.gradientText(mod_name["en"], { 255, 0, 0 }, { 150, 0, 200 }, true),
		ru = mod.gradientText(mod_name["ru"], { 255, 0, 0 }, { 150, 0, 200 }, true),
		["zh-cn"] = mod.gradientText(mod_name["zh-cn"], { 255, 0, 0 }, { 150, 0, 200 }, true),
	},
	mod_name_boring = {
		en = mod_name["en"],
		ru = mod_name["ru"],
		["zh-cn"] = mod_name["zh-cn"],
	},

	mod_description = {
		en = "{#color("
			.. colours.text
			.. ")}"
			.. "Healthbars, debuffs, outlines, markers, special attack alerts and more, to improve the enemies throughout Darktide."
			.. "{#reset()}\n\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}Author: "
			.. "{#color("
			.. colours.text
			.. ")}Alfthebigheaded\n"
			.. "{#color("
			.. "{#reset()}",

		ru = "{#color("
			.. colours.text
			.. ")}"
			.. "Enemies Improved - Полоски здоровья, ослабления, контуры, маркеры, предупреждения о специальных атаках и многое другое для улучшения восприятия врагов в Darktide."
			.. "{#reset()}\n\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}Автор: "
			.. "{#color("
			.. colours.text
			.. ")}Alfthebigheaded\n"
			.. "{#color("
			.. "{#reset()}",

		["zh-cn"] = "{#color("
			.. colours.text
			.. ")}"
			.. "血条、减益、轮廓、标记、特殊攻击预警等功能，全面优化暗潮敌人显示体验。"
			.. "{#reset()}\n\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}作者: "
			.. "{#color("
			.. colours.text
			.. ")}Alfthebigheaded\n"
			.. "{#color("
			.. "{#reset()}",
	},
	mod_name_pizazz_toggle = {
		en = "Enable Name Pizazz",
		ru = "Включить яркое название",
		["zh-cn"] = "启用彩色标题",
	},
	mod_name_pizazz_tooltip = {
		en = "Toggles the rainbow colours effect on the mod name text. Requires a reload.\nIf enabled, you will get a small euphoric experience everytime you scroll through the mod menu, \nIf disabled - you will be a John Darktide and have no rainbow sprinkles (but I'll love you anyway).",
		ru = "Включает радужный эффект для названия мода. Требует перезагрузки.\nПри включении вы будете испытывать маленькую эйфорию каждый раз, когда листаете меню модов.\nПри отключении — вы станете Джоном Дарктайдом без радужных блёсток (но я всё равно буду вас любить).",
		["zh-cn"] = "切换模组名称的彩虹彩色效果，需要重新加载。\n启用后在模组菜单中会更美观，关闭则显示普通文本。",
	},
}

-- Group localisations so they can be managed easier.
local localisations_to_add = {}

-- debuff names and groups localisations
table.insert(localisations_to_add, {
	-- Debuff Groups
	generic = {
		en = "Generic",
		ru = "Общее",
		["zh-cn"] = "通用",
	},

	bleed = {
		en = "Bleed",
		ru = "Кровотечение",
		["zh-cn"] = "流血",
	},

	fire = {
		en = "Fire",
		ru = "Огонь",
		["zh-cn"] = "火焰",
	},

	phosphor_burn = {
		en = "Phosphor Burn",
		ru = "Фосфорный ожог",
		["zh-cn"] = "磷火",
	},

	warp = {
		en = "Warp",
		ru = "Варп",
		["zh-cn"] = "亚空间",
	},

	shock = {
		en = "Shock/Lightning",
		ru = "Шок/Молния",
		["zh-cn"] = "电击/闪电",
	},

	toxin = {
		en = "Toxin/Poison",
		ru = "Токсин/Яд",
		["zh-cn"] = "毒素/剧毒",
	},

	holy = {
		en = "Sanctification",
		["zh-cn"] = "圣化",
	},

	rending = {
		en = "Rending",
		ru = "Пробивание",
		["zh-cn"] = "脆弱",
	},

	damage_taken = {
		en = "+ Damage",
		ru = "+ Урон",
		["zh-cn"] = "+伤害",
	},

	dauntless_ability_banner_vs_monsters_damage_taken_multiplier = {
		en = "+ Damage",
		ru = "+ Урон",
		["zh-cn"] = "+伤害",
	},

	melee_damage_taken = {
		en = "+ Melee Damage",
		ru = "+ Ближний урон",
		["zh-cn"] = "+近战伤害",
	},

	hit_mass_multiplier = {
		en = "Hit Mass Multiplier",
		ru = "Множитель ударной массы",
		["zh-cn"] = "打击质量倍率",
	},

	stagger_damage = {
		en = "+ Stagger Damage",
		ru = "+ Урон от ошеломления",
		["zh-cn"] = "+硬直伤害",
	},

	bleed_damage = {
		en = "+ Bleeding Damage",
		ru = "+ Урон от кровотечения",
		["zh-cn"] = "+流血伤害",
	},

	toxin_damage = {
		en = "+ Toxin Damage",
		ru = "+ Урон от токсина",
		["zh-cn"] = "+毒素伤害",
	},

	arbites = {
		en = "Arbites",
		ru = "Арбитрес",
		["zh-cn"] = "法务官",
	},

	rage = {
		en = "Hive Scum",
		ru = "Отребье Улья",
		["zh-cn"] = "巢都渣滓",
	},

	stagger = {
		en = "Staggered",
		ru = "Ошеломлён",
		["zh-cn"] = "踉跄",
	},
	staggered = {
		en = "Staggered",
		ru = "Ошеломлён",
		["zh-cn"] = "踉跄",
	},
	blind = {
		en = "Blind",
		ru = "Ослеплён",
		["zh-cn"] = "致盲",
	},
	taunt = {
		en = "Taunted",
		ru = "Спровоцирован",
		["zh-cn"] = "嘲讽",
	},

	-- Enemy Buffs Localisation
	empowered_poxwalker = { en = "Empowered (Pox Gas)" },
	empowered_by_pox_gas = { en = "Empowered by Pox Gas" },
	empowered_poxwalker_with_duration = { en = "Empowered (Pox Gas)" },
	empowered_twin = { en = "Empowered (Twin)" },

	mutator_stimmed_minion_blue = { en = "Stimmed (Blue)" },
	mutator_stimmed_minion_green = { en = "Stimmed (Green)" },
	mutator_stimmed_minion_red = { en = "Stimmed (Red)" },
	mutator_stimmed_minion_yellow = { en = "Stimmed (Yellow)" },
	mutator_stimmed_minion_purple = { en = "Stimmed (Purple)" },
	mutator_minion_nurgle_blessing_tougher = { en = "Nurgle Blessing" },
	mutator_rotten_armor = { en = "Rotten Armor" },

	ogryn_mutator_stimmed_minion_blue = { en = "Stimmed Ogryn (Blue)" },
	ogryn_mutator_stimmed_minion_green = { en = "Stimmed Ogryn (Green)" },
	ogryn_mutator_stimmed_minion_red = { en = "Stimmed Ogryn (Red)" },
	ogryn_mutator_stimmed_minion_yellow = { en = "Stimmed Ogryn (Yellow)" },

	grudge_mark_captain_stimmed = { en = "Captain Stimmed" },
	grudge_mark_separation_anxiety_enraged = { en = "Enraged (Separation Anxiety)" },
	grudge_mark_houndmaster_pack_alpha_enraged = { en = "Enraged (Pack Alpha)" },

	havoc_bolstering = { en = "Bolstered" },
	havoc_corrupted_enemies = { en = "Corrupted" },
	havoc_toughened_skin = { en = "Toughened Skin" },
	havoc_enraged_enemies = { en = "Enraged" },
	havoc_encroaching_garden = { en = "Encroaching Garden" },
	havoc_nurgle_elite_moral_improve = { en = "Nurgle Parasite Aura" },

	blessed_by_the_garden = { en = "Blessed by the Garden" },
	blessed_by_the_garden_immunity = { en = "Garden Immunity" },
	blessed_by_nurgle_parasite = { en = "Nurgle Parasite" },

	expedition_nurgle_flies = { en = "Nurgle Flies" },

	-- Debuffs Localisation
	bleed = {
		en = "Bleed",
		ru = "Кровотечение",
		["zh-cn"] = "流血",
	},
	bleed_long = {
		en = "Bleed (Long)",
		ru = "Кровотечение (долгое)",
		["zh-cn"] = "流血（持续）",
	},
	bleeding = {
		en = "Bleeding",
		ru = "Кровотечение",
		["zh-cn"] = "流血",
	},
	burning = {
		en = "Burning",
		ru = "Горение",
		["zh-cn"] = "燃烧",
	},
	electrocuted = {
		en = "Electrocuted",
		ru = "Электрошок",
		["zh-cn"] = "触电",
	},
	flamer_assault = {
		en = "Burning(Flamer)",
		ru = "Горение (Огнемёт)",
		["zh-cn"] = "燃烧（喷火器）",
	},
	flame_grenade_liquid_area = {
		en = "Burning (Fire Grenade)",
		ru = "Горение (Зажигательная граната)",
		["zh-cn"] = "燃烧（燃烧雷）",
	},
	in_smoke_fog = {
		en = "Blinded (Smoke Grenade)",
		ru = "Ослеплён (Дымовая граната)",
		["zh-cn"] = "致盲（烟雾雷）",
	},
	dauntless_taunted = {
		en = "Taunted",
		ru = "Спровоцирован",
		["zh-cn"] = "嘲讽",
	},
	warp_fire = {
		en = "Warpfire",
		ru = "Варп-огонь",
		["zh-cn"] = "亚空间火焰",
	},
	neurotoxin_interval_buff = {
		en = "Neurotoxin",
		ru = "Нейротоксин",
		["zh-cn"] = "神经毒素",
	},
	neurotoxin_interval_buff2 = {
		en = "Neurotoxin II",
		ru = "Нейротоксин II",
		["zh-cn"] = "神经毒素 II",
	},
	neurotoxin_interval_buff3 = {
		en = "Neurotoxin III",
		ru = "Нейротоксин III",
		["zh-cn"] = "神经毒素 III",
	},
	exploding_toxin_interval_buff = {
		en = "Exploding Toxin",
		ru = "Взрывающийся токсин",
		["zh-cn"] = "爆炸毒素",
	},

	psyker_discharge_damage_debuff = {
		en = "Increased Damage (Warp Rupture)",
		ru = "Увеличенный урон (Разрыв варпа)",
		["zh-cn"] = "增伤（亚空间破裂）",
	},
	psyker_discharge_damage_debuff_abrv = {
		en = "+ Damage",
		ru = "+ Урон",
		["zh-cn"] = "+伤害",
	},
	psyker_force_staff_quick_attack_debuff = {
		en = "Increased Warp Damage (Empyric Shock)",
		ru = "Увеличенный варп-урон (Эмпирический шок)",
		["zh-cn"] = "亚空间增伤（帝皇冲击）",
	},
	psyker_force_staff_quick_attack_debuff_abrv = {
		en = "+ Warp Damage",
		ru = "+ Варп-урон",
		["zh-cn"] = "+亚空间伤害",
	},

	toxin_damage_debuff = {
		en = "Weakened (Targeted Toxin)",
		ru = "Ослаблен (Точечный токсин)",
		["zh-cn"] = "虚弱（定向毒素）",
	},
	toxin_damage_debuff_monster = {
		en = "Weakened Monster (Targeted Toxin)",
		ru = "Ослабленное чудовище (Точечный токсин)",
		["zh-cn"] = "虚弱（定向毒素）",
	},

	broker_passive_toxin_infected_enemies_take_increased_damage_debuff = {
		en = "Increased Damage (Virulent Strain)",
		ru = "Увеличенный урон (Вирулентный штамм)",
		["zh-cn"] = "增伤（剧毒菌株）",
	},
	broker_passive_toxin_infected_enemies_take_increased_damage_debuff_abrv = {
		en = "+ Damage (Toxin)",
		ru = "+ Урон (Токсин)",
		["zh-cn"] = "+伤害（毒素）",
	},

	shock_effect = {
		en = "Electrocuted (Shocked)",
		ru = "Электрошок (Шокирован)",
		["zh-cn"] = "触电",
	},

	-- Rending / “take more damage”, tags, etc.
	rending_debuff = {
		en = "Brittleness",
		ru = "Хрупкость",
		["zh-cn"] = "脆弱",
	},
	rending_debuff_medium = {
		en = "Brittleness (Medium)",
		ru = "Хрупкость (средняя)",
		["zh-cn"] = "脆弱",
	},
	rending_burn_debuff = {
		en = "Brittleness (Burn)",
		ru = "Хрупкость (ожог)",
		["zh-cn"] = "脆弱",
	},
	saw_rending_debuff = {
		en = "Brittleness (Saw Blade)",
		ru = "Хрупкость (пила)",
		["zh-cn"] = "脆弱",
	},
	shotgun_special_rending_debuff = {
		en = "Brittleness (Shotgun)",
		ru = "Хрупкость (дробовик)",
		["zh-cn"] = "脆弱",
	},

	increase_impact_received_while_staggered = {
		en = "Increased Impact Taken",
		ru = "Увеличенное получаемое выведение из равновесия",
		["zh-cn"] = "受到冲击提升",
	},
	increase_impact_received_while_staggered_abrv = {
		en = "+ Impact",
		ru = "+ Выведение из равновесия",
		["zh-cn"] = "+冲击",
	},
	increase_damage_received_while_staggered = {
		en = "Increased Damage Taken (Staggered)",
		ru = "Увеличенный получаемый урон (ошеломлён)",
		["zh-cn"] = "受到伤害提升（硬直）",
	},
	increase_damage_received_while_staggered_abrv = {
		en = "+ Damage (Staggered)",
		ru = "+ Урон (ошеломлён)",
		["zh-cn"] = "+伤害（踉跄）",
	},
	power_maul_sticky_tick = {
		en = "Power Maul Impact",
		ru = "Выведение из равновесия силовой булавой",
		["zh-cn"] = "动力锤冲击",
	},
	increase_damage_taken = {
		en = "Increased Damage Taken",
		ru = "Увеличенный получаемый урон",
		["zh-cn"] = "受到伤害提升",
	},
	increase_damage_taken_abrv = {
		en = "+ Damage",
		ru = "+ Урон",
		["zh-cn"] = "+伤害",
	},

	-- Psyker utility / chain lightning etc.
	psyker_protectorate_spread_chain_lightning_interval_improved = {
		en = "Chain Lightning (Improved)",
		ru = "Цепная молния (улучшенная)",
		["zh-cn"] = "连锁闪电",
	},
	psyker_protectorate_spread_charged_chain_lightning_interval_improved = {
		en = "Charged Chain Lightning (Improved)",
		ru = "Заряженная цепная молния (улучшенная)",
		["zh-cn"] = "蓄力连锁闪电",
	},
	psyker_protectorate_spread_chain_lightning_interval = {
		en = "Chain Lightning",
		ru = "Цепная молния",
		["zh-cn"] = "连锁闪电",
	},
	psyker_protectorate_spread_charged_chain_lightning_interval = {
		en = "Charged Chain Lightning",
		ru = "Заряженная цепная молния",
		["zh-cn"] = "蓄力连锁闪电",
	},
	psyker_heavy_swings_shock = {
		en = "Charged Strike",
		ru = "Заряженный удар",
		["zh-cn"] = "蓄力打击",
	},
	psyker_heavy_swings_shock_improved = {
		en = "Charged Strike (Improved)",
		ru = "Заряженный удар (улучшенный)",
		["zh-cn"] = "蓄力打击",
	},

	-- Ogryn
	ogryn_recieve_damage_taken_increase_debuff = {
		en = "Increased Damage Taken (Soften Them Up)",
		ru = "Увеличенный получаемый урон (Ослабить их)",
		["zh-cn"] = "受到伤害提升（削弱敌人）",
	},
	ogryn_recieve_damage_taken_increase_debuff_abrv = {
		en = "+ Damage",
		ru = "+ Урон",
		["zh-cn"] = "+伤害",
	},
	ogryn_taunt_increased_damage_taken_buff = {
		en = "Increased Damage Taken (Valuable Distraction)",
		ru = "Увеличенный получаемый урон (Ценное отвлечение)",
		["zh-cn"] = "受到伤害提升（宝贵牵制）",
	},
	ogryn_taunt_increased_damage_taken_buff_abrv = {
		en = "+ Damage",
		ru = "+ Урон",
		["zh-cn"] = "+伤害",
	},
	ogryn_staggering_damage_taken_increase = {
		en = "Increased Melee Damage Taken (Hard Knocks)",
		ru = "Увеличенный получаемый ближний урон (Тяжёлые удары)",
		["zh-cn"] = "近战伤害提升（沉重打击）",
	},
	ogryn_staggering_damage_taken_increase_abrv = {
		en = "+ Melee Damage",
		ru = "+ Урон ближнего боя",
		["zh-cn"] = "+近战伤害",
	},

	-- Veteran
	veteran_improved_tag_debuff = {
		en = "Increased Damage Taken (Tagged Target)",
		ru = "Увеличенный получаемый урон (Отмеченная цель)",
		["zh-cn"] = "受到伤害提升（标记目标）",
	},
	veteran_improved_tag_debuff_abrv = {
		en = "+ Damage",
		ru = "+ Урон",
		["zh-cn"] = "+伤害",
	},

	-- Zealot
	zealot_bled_enemies_take_more_damage_effect = {
		en = "Increased Damage Taken (Bleeding)",
		ru = "Увеличенный получаемый урон (Кровотечение)",
		["zh-cn"] = "受到伤害提升（流血）",
	},
	zealot_bled_enemies_take_more_damage_effect_abrv = {
		en = "+ Damage (Bleeding)",
		ru = "+ Урон (кровотечение)",
		["zh-cn"] = "+伤害（流血）",
	},

	-- Arbite
	adamant_drone_enemy_debuff = {
		en = "Increased Damage Taken (Drone Marked)",
		ru = "Увеличенный получаемый урон (Отмечен дроном)",
		["zh-cn"] = "无人机标记·增伤",
	},
	adamant_drone_enemy_debuff_abrv = {
		en = "+ Damage",
		ru = "+ Урон",
		["zh-cn"] = "+ 受到伤害",
	},
	adamant_drone_talent_debuff = {
		en = "Drone Suppressed",
		ru = "Дрон подавлен",
		["zh-cn"] = "无人机压制",
	},
	adamant_melee_weakspot_hits_count_as_stagger_debuff = {
		en = "Weakspot Stagger",
		ru = "Ошеломление в уязвимое место",
		["zh-cn"] = "弱点硬直",
	},
	adamant_staggered_enemies_deal_less_damage_debuff = {
		en = "Weak (Suppression Force)",
		ru = "Ослаблен (Сила подавления)",
		["zh-cn"] = "虚弱（压制力）",
	},
	adamant_staggering_increases_damage_taken = {
		en = "Increased Damage (Break Dissent)",
		ru = "Увеличенный урон (Подавление инакомыслия)",
		["zh-cn"] = "增伤（粉碎异心）",
	},
	adamant_staggering_increases_damage_taken_abrv = {
		en = "+ Damage (Staggered)",
		ru = "+ Урон (ошеломлён)",
		["zh-cn"] = "+伤害（踉跄）",
	},
	adamant_staggering_enemies_take_more_damage = {
		en = "Increased Damage Taken (Staggered)",
		ru = "Увеличенный получаемый урон (ошеломлён)",
		["zh-cn"] = "受到伤害提升（硬直）",
	},
	adamant_staggering_enemies_take_more_damage_abrv = {
		en = "+ Damage (Staggered)",
		ru = "+ Урон (ошеломлён)",
		["zh-cn"] = "+伤害（踉跄）",
	},

	-- Broker
	broker_punk_rage_improved_shout_debuff = {
		en = "Forge's Bellow",
		ru = "Рёв горна",
		["zh-cn"] = "熔炉咆哮",
	},

	shock_grenade_interval = {
		en = "Shock Grenade Stagger",
		ru = "Ошеломление шоковой гранатой",
		["zh-cn"] = "震撼手雷硬直",
	},

	weapon_malfunction = {
		en = "Malfunction",
		ru = "Сбой",
		["zh-cn"] = "故障",
	},

	-- Skitarii
	phosphor_rending_debuff = {
		en = "Brittleness (Phosphor)",
		ru = "Хрупкость (Фосфор)",
		["zh-cn"] = "脆弱（磷火）",
	},
	cryptic_servo_skull_debuff = {
		en = "Increased Damage (Servo Skull)",
		ru = "Увеличенный урон (Сервочереп)",
		["zh-cn"] = "伺服头骨增伤",
	},
	cryptic_servo_skull_debuff_abrv = {
		en = "+ Damage (Servo Skull)",
		ru = "+ Урон (Сервочереп)",
		["zh-cn"] = "+增伤（伺服头骨）",
	},
	cryptic_overload_keystone_increase_damage_taken_debuff = {
		en = "Increased Damage (Overload)",
		ru = "Увеличенный урон (Перегрузка)",
		["zh-cn"] = "过载增伤",
	},
	cryptic_overload_keystone_increase_damage_taken_debuff_abrv = {
		en = "+ Damage (Overload)",
		ru = "+ Урон (Перегрузка)",
		["zh-cn"] = "+增伤（过载）",
	},
	concealed = {
		en = "Concealed",
	},
})

-- enemy type localisations
table.insert(localisations_to_add, {
	["SELECT AN ENEMY TYPE"] = {
		en = "SELECT AN ENEMY TYPE",
		ru = "ВЫБЕРИТЕ ТИП ВРАГА",
		["zh-cn"] = "选择敌人类型",
	},
	select = {
		en = "SELECT AN ENEMY TYPE",
		ru = "ВЫБЕРИТЕ ТИП ВРАГА",
		["zh-cn"] = "选择敌人类型",
	},
	loc_breed_display_name_cultist_vanguard = {
		en = "Cultist Vanguard",
		ru = "Авангард культа",
		["zh-cn"] = "渣滓盾卫",
	},
	loc_breed_display_name_renegade_vanguard = {
		en = "Renegade Vanguard",
		ru = "Авангард ренегатов",
		["zh-cn"] = "血痂盾卫",
	},
	monster = {
		en = "miniboss",
		ru = "мини-босс",
		["zh-cn"] = "小BOSS",
	},
	captain = {
		en = "boss",
		ru = "босс",
		["zh-cn"] = "BOSS",
	},
	disabler = {
		en = "disabler",
		ru = "обездвиживатель",
		["zh-cn"] = "控制专家",
	},
	witch = {
		en = "daemonhost",
		ru = "демонхост",
		["zh-cn"] = "恶魔宿主",
	},
	sniper = {
		en = "sniper",
		ru = "снайпер",
		["zh-cn"] = "狙击手",
	},
	far = {
		en = "ranged elite",
		ru = "стрелок элитный",
		["zh-cn"] = "远程精英",
	},
	elite = {
		en = "melee elite",
		ru = "боец элитный",
		["zh-cn"] = "近战精英",
	},
	special = {
		en = "special",
		ru = "специалист",
		["zh-cn"] = "输出专家",
	},
	horde = {
		en = "horde",
		ru = "орда",
		["zh-cn"] = "尸潮怪",
	},
	melee_horde = {
		en = "melee horde",
		ru = "ближняя орда",
		["zh-cn"] = "近战尸潮",
	},
	ranged_horde = {
		en = "ranged horde",
		ru = "дальняя орда",
		["zh-cn"] = "远程尸潮",
	},
	enemy = {
		en = "ritualist",
		ru = "ритуалист",
		["zh-cn"] = "仪式者",
	},
	shield = {
		en = "vanguard (shields)",
		ru = "авангард (щиты)",
		["zh-cn"] = "盾卫",
	},
})

-- damage  number type localisations
table.insert(localisations_to_add, {
	readable = {
		en = "Readable",
		ru = "Читаемый",
		["zh-cn"] = "清晰",
	},
	floating = {
		en = "floating",
		ru = "Плавающий",
		["zh-cn"] = "浮动",
	},
	flashy = {
		en = "flashy",
		ru = "Мерцающий",
		["zh-cn"] = "炫丽",
	},
})

-- frame options localisations
table.insert(localisations_to_add, {
	panel_main_lower_frame = {
		en = "Gritty texture",
		ru = "Грубая текстура",
		["zh-cn"] = "粗糙纹理",
	},
	heavy_frame_back = {
		en = "No Frame",
		ru = "Без рамки",
		["zh-cn"] = "无框",
	},
	heavy_frame_top = {
		en = "Riveted panel",
		ru = "Клёпаная панель",
		["zh-cn"] = "铆钉面板",
	},
	simple = {
		en = "Simple black box",
		ru = "Простая чёрная рамка",
		["zh-cn"] = "简约黑框",
	},
	contracts_progress_overall_fill = {
		en = "Colourful box",
		ru = "Цветная рамка",
		["zh-cn"] = "彩色框体",
	},
})

table.insert(localisations_to_add, {
	dont_override = {
		en = "Follow global toggle",
		ru = "Следовать глобальному переключателю",
		["zh-cn"] = "跟随全局开关",
	},
	true_override = {
		en = "Force on",
		ru = "Принудительно включить",
		["zh-cn"] = "强制开启",
	},
	false_override = {
		en = "Force off",
		ru = "Принудительно выключить",
		["zh-cn"] = "强制关闭",
	},
})

-- enemy type options localisations
table.insert(localisations_to_add, {
	enemy_type = {
		en = "Enemy Type",
		ru = "Тип врага",
		["zh-cn"] = "敌人类型",
	},
	enemy_name = {
		en = "Name",
		ru = "Название",
		["zh-cn"] = "名称",
	},
	armour_type = {
		en = "Armour Type",
		ru = "Тип брони",
		["zh-cn"] = "护甲类型",
	},
	health = {
		en = "Current Health",
		ru = "Текущее здоровье",
		["zh-cn"] = "当前血量",
	},
	nothing = {
		en = "Don't Show",
		ru = "Не показывать",
		["zh-cn"] = "不显示",
	},
})

-- general settings localisations
table.insert(localisations_to_add, {
	general_settings = {
		en = "{#color(" .. colours.title .. ")}General Settings{#reset()}",
		ru = "{#color(" .. colours.title .. ")}Основные настройки{#reset()}",
		["zh-cn"] = "{#color(" .. colours.title .. ")}通用设置{#reset()}",
	},
	draw_distance = {
		en = "Draw Distance (Global)",
		ru = "Дистанция отрисовки (глобальная)",
		["zh-cn"] = "显示距离（全局）",
	},
	draw_distance_tooltip = {
		en = "The distance (in Metres) from the player to draw enemy information.\nThis setting is global and will effect all enemy types.",
		ru = "Расстояние (в метрах) от игрока, на котором отображается информация о врагах.\nЭто глобальная настройка, влияющая на все типы врагов.",
		["zh-cn"] = "显示敌人信息的最大距离（米）。\n此为全局设置，影响所有敌人类型。",
	},
	global_opacity = {
		en = "Global Opacity",
		ru = "Глобальная прозрачность",
		["zh-cn"] = "全局透明度",
	},
	global_opacity_tooltip = {
		en = "Set a global opacity slider for Enemies Improved UI elements. This will scale the opacity of all elements from their max (1) to their minimal value (0.1).",
		ru = "Установите глобальную прозрачность для элементов интерфейса Улучшенных врагов. Все элементы будут масштабироваться от максимума (1) до минимума (0.1).",
		["zh-cn"] = "设置模组UI全局透明度。所有元素透明度将按此比例缩放（0.1~1）。",
	},
	enable_depth_fading = {
		en = "Enable Distance Fading?",
		ru = "Включить затухание по расстоянию?",
		["zh-cn"] = "距离渐隐",
	},
	enable_depth_fading_tooltip = {
		en = "Toggle distance fading for all Enemies Improved UI elements, so that enemies far away will be more transparent than closer ones. Also includes 'stack fading' which fades out UI elements for enemies that are behind other enemies, so that the closer enemy is easier to see.",
		ru = "Включает затухание по расстоянию для всех элементов Улучшенных врагов: дальнобойные враги становятся более прозрачными. Также включает «затухание стака» — элементы интерфейса врагов, находящихся за другими врагами, становятся прозрачнее, чтобы ближние враги были лучше видны.",
		["zh-cn"] = "开启后远处敌人UI会更透明，同时后方敌人UI会渐隐，优先显示近处敌人。",
	},
	depth_fading_amount = {
		en = "Depth Fading Amount",
		["zh-cn"] = "深度淡化强度",
	},
	depth_fading_amount_tooltip = {
		en = "The amount the enemies improved widgets will be dimmed with distance and/or enemies infront of them. A lower value means more fading, higher means less fading. Good values are generally around 0.6-0.9.",
		["zh-cn"] = "敌人增强UI组件随距离、或是被前方敌人遮挡时变暗的程度。数值越低淡化效果越强，越高则淡化越弱。推荐取值一般在0.6–0.9之间。",
	},
	spatial_culling = {
		en = "Enable Spatial Culling?",
		ru = "Включить пространственное отсечение?",
		["zh-cn"] = "启用空间筛选",
	},
	spatial_culling_tooltip = {
		en = "Toggle spatial culling for Enemies Improved UI elements.\n\nThe culling essentially gives each enemy a priority based on their distance to the player, their class, and if you're looking close to them… and then hides ones that are further/less priority. So in a dense cluster, you'll see all the front running enemies, and important elites like disablers, snipers, daemonhosts etc. But the others at the back/in the middle of the group won't even get counted/included until they become at the front.\n\nHelps FPS in dense elite hordes.\n\n\nSTRONGLY SUGGEST KEEPING THIS ENABLED",
		ru = "Включает пространственное отсечение для элементов интерфейса Улучшенных врагов. Каждому врагу присваивается приоритет на основе расстояния до игрока, его класса и того, смотрите ли вы на него. Враги с более низким приоритетом скрываются. Это позволяет видеть передних врагов и важных элитных (обездвиживателей, снайперов, демонхостов) в плотной группе, а задние/средние не отображаются, пока не окажутся спереди. Помогает сохранить FPS в плотных скоплениях элитной орды.",
		["zh-cn"] = "开关敌人增强UI元素的空间剔除功能。\n\n该剔除机制会根据敌人与玩家的距离、敌人种类、是否在你的视野附近，为每个敌人分配优先级，隐藏距离更远、优先级更低的敌人。在敌人扎堆时，你能看到前排敌人以及瘫痪者、狙击手、恶魔宿主这类关键精英；而队伍中间、后排的敌人不会被纳入统计，直到它们移动到前排。\n\n精英怪密集时可以提升帧率。\n\n\n强烈建议保持开启",
	},
	max_active_enemies = {
		en = "Max Active Enemies",
		["zh-cn"] = "最大激活敌人数量",
	},
	max_active_enemies_tooltip = {
		en = "Set a limit on the number of enemies active at once. This is the largest gain for performance, and should be used alongside the spatial culling setting for best results. Darktide struggles rendering more than around 40-50 widgets at once, so using this setting at a lower value (i.e. 25) will massively help performance in dense enemy situations.",
		["zh-cn"] = "限制同时激活UI的敌人数量。该选项对性能提升效果最明显，建议配合空间剔除一起使用以获得最佳效果。暗潮同时渲染超过40–50个UI组件时压力较大，调低该数值（例如25）能在敌人密集场景大幅改善性能。",
	},
	check_line_of_sight = {
		en = "Check for line of sight?",
		ru = "Проверять прямую видимость?",
		["zh-cn"] = "检查视线",
	},
	check_line_of_sight_tooltip = {
		en = "Require line of sight checks for enemies?",
		ru = "Требовать прямую видимость для отображения информации о врагах?",
		["zh-cn"] = "仅在能直接看到敌人时显示UI。",
	},
	outlines_enable = {
		en = "Enable Outlines (Global)",
		ru = "Включить контуры (глобально)",
		["zh-cn"] = "启用轮廓（全局）",
	},
	outlines_enable_tooltip = {
		en = "Global toggle for outlines of enemies. Head to the group/individual override sections to adjust outlines per enemy.",
		ru = "Глобальное включение контуров врагов. Перейдите в разделы групповых/индивидуальных переопределений для настройки контуров для каждого врага.",
		["zh-cn"] = "全局开关敌人轮廓，可在下方单独配置各类型敌人。",
	},
	remove_tag_skull = {
		en = "Remove tagged skull",
		ru = "Убрать череп у метки",
		["zh-cn"] = "移除标记骷髅",
	},
	remove_tag_skull_tooltip = {
		en = "Toggles the 'skull' icon which appears above enemies heads when they are tagged.",
		ru = "Переключает значок «череп», который появляется над головами врагов с меткой.",
		["zh-cn"] = "切换标记敌人头顶显示的“骷髅”图标。",
	},
	adjust_ads_opacity = {
		en = "Adjust opacity with ADS",
		ru = "Изменять прозрачность при прицеливании",
		["zh-cn"] = "瞄准时调整不透明度",
	},
	adjust_ads_opacity_tooltip = {
		en = "Allows you to apply an opacity multiplier when you are aiming down sight. Useful if you would like differing widget opacities depending on if you are aiming or not.",
		ru = "Позволяет применять множитель прозрачности, когда вы целитесь. Полезно, если прозрачность элементов должна отличаться при прицеливании и без него.",
		["zh-cn"] = "允许在瞄准时应用不透明度倍率。如果希望界面元素在瞄准与不瞄准时显示不同的不透明度，请使用此选项。",
	},
	ads_opacity_mult = {
		en = "ADS Opacity Multiplier",
		ru = "Множитель прозрачности при прицеливании",
		["zh-cn"] = "瞄准不透明度倍率",
	},
	ads_opacity_mult_tooltip = {
		en = "Set the opacity multiplier for when you are aiming down sight. Reduces or increases your set opacity by this multiplier. ",
		ru = "Множитель прозрачности, применяемый при прицеливании. Уменьшает или увеличивает заданную прозрачность в это число раз.",
		["zh-cn"] = "瞄准时应用的不透明度倍率。按此倍率降低或提高设定的不透明度。",
	},
	outline_tagged_enable = {
		en = "Enable tagged enemy outline override",
		ru = "Включить переопределение контура для отмеченного врага",
		["zh-cn"] = "启用标记敌人轮廓覆盖",
	},
	outline_tagged_enable_tooltip = {
		en = "Enable the custom outline colour for enemies you actively tag.",
		ru = "Включает пользовательский цвет контура для врагов, которых вы активно отмечаете.",
		["zh-cn"] = "启用你手动标记敌人时使用的自定义轮廓颜色。",
	},
	outline_tagged_colour = {
		en = "Tagged enemy outline colour",
		ru = "Цвет контура отмеченного врага",
		["zh-cn"] = "自身标记敌人轮廓颜色",
	},
	outline_tagged_colour_R = {
		en = "Tagged Outline Colour: Red",
		ru = "Контур отмеченного врага: Красный",
		["zh-cn"] = "标记轮廓：红色",
	},
	outline_tagged_colour_G = {
		en = "Tagged Outline Colour: Green",
		ru = "Контур отмеченного врага: Зелёный",
		["zh-cn"] = "标记轮廓：绿色",
	},
	outline_tagged_colour_B = {
		en = "Tagged Outline Colour: Blue",
		ru = "Контур отмеченного врага: Синий",
		["zh-cn"] = "标记轮廓：蓝色",
	},
	outline_tagged_colour_tooltip = {
		en = "Colour of the outline when you actively tag an enemy.",
		ru = "Цвет контура, когда вы активно отмечаете врага.",
		["zh-cn"] = "你手动标记敌人时显示的轮廓颜色。",
	},

	outline_veteran_tagged_enable = {
		en = "Enable Veteran focus target outline override",
		ru = "Включить переопределение контура для цели фокуса Ветерана",
		["zh-cn"] = "启用老兵专注目标轮廓覆盖",
	},
	outline_veteran_tagged_enable_tooltip = {
		en = "Enable the custom outline colour for Veteran's Focus Target tag.",
		ru = "Включает пользовательский цвет контура для метки «Цель фокуса» Ветерана.",
		["zh-cn"] = "启用老兵「专注目标」标记使用的自定义轮廓颜色。",
	},
	outline_veteran_tagged_colour = {
		en = "Veteran's Focus Target tag outline colour",
		ru = "Цвет контура метки «Цель фокуса» Ветерана",
		["zh-cn"] = "老兵专注标记轮廓颜色",
	},
	outline_veteran_tagged_colour_R = {
		en = "Tagged Outline Colour: Red",
		ru = "Контур отмеченного врага: Красный",
		["zh-cn"] = "标记轮廓：红色",
	},
	outline_veteran_tagged_colour_G = {
		en = "Tagged Outline Colour: Green",
		ru = "Контур отмеченного врага: Зелёный",
		["zh-cn"] = "标记轮廓：绿色",
	},
	outline_veteran_tagged_colour_B = {
		en = "Tagged Outline Colour: Blue",
		ru = "Контур отмеченного врага: Синий",
		["zh-cn"] = "标记轮廓：蓝色",
	},
	outline_veteran_tagged_colour_tooltip = {
		en = "Colour for Veteran's Focus Target tag.",
		ru = "Цвет для метки «Важная цель» Ветерана.",
		["zh-cn"] = "老兵天赋「专注目标」标记对应的高亮轮廓颜色。",
	},

	outline_special_target_enable = {
		en = "Enable Special target outline override",
		ru = "Enable Special target outline override",
		["zh-cn"] = "Enable Special target outline override",
	},
	outline_special_target_enable_tooltip = {
		en = "Enable custom colour for special targets.",
		ru = "Enable custom colour for special targets.",
		["zh-cn"] = "Enable custom colour for special targets.",
	},
	outline_special_target_colour = {
		en = "Special target outline override colour",
		ru = "Special target outline override colour",
		["zh-cn"] = "Special target outline override colour",
	},
	outline_special_target_colour_R = {
		en = "Special target outline override: Red",
		ru = "Special target outline override: Red",
		["zh-cn"] = "Special target outline override: Red",
	},
	outline_special_target_colour_G = {
		en = "Special target outline override: Green",
		ru = "Special target outline override: Green",
		["zh-cn"] = "Special target outline override: Green",
	},
	outline_special_target_colour_B = {
		en = "Special target outline override: Blue",
		ru = "Special target outline override: Blue",
		["zh-cn"] = "Special target outline override: Blue",
	},
	outline_special_target_colour_tooltip = {
		en = "Colour for special target outlines.",
		ru = "Colour for special target outlines.",
		["zh-cn"] = "Colour for special target outlines.",
	},

	outline_weakspot_enable = {
		en = "Outline enemy weakspots",
		ru = "Контур уязвимых мест врагов",
		["zh-cn"] = "勾勒敌人弱点轮廓",
	},
	outline_weakspot_enable_tooltip = {
		en = "Highlights only the weakspot area (usually the head) in a separate colour, on top of any other outline. Enemies whose weakspot geometry is part of the body mesh are marked with a wire sphere instead.\n\nThis is independent of the global outline toggle.",
		ru = "Подсвечивает только уязвимое место (обычно голову) отдельным цветом поверх любого другого контура. Если геометрия уязвимого места входит в состав тела, вместо контура отображается каркасная сфера.\n\nНе зависит от глобального переключателя контуров.",
		["zh-cn"] = "以独立颜色仅高亮弱点区域（通常是头部），并显示在其他轮廓之上。若弱点与身体模型一体，则显示线框球体。\n\n此选项独立于全局轮廓开关。",
	},
	outline_weakspot_colour = {
		en = "Weakspot outline colour",
		ru = "Цвет контура уязвимых мест",
		["zh-cn"] = "弱点轮廓颜色",
	},
	outline_weakspot_colour_tooltip = {
		en = "Colour used for the weakspot outline or marker.",
		ru = "Цвет контура или метки уязвимого места.",
		["zh-cn"] = "弱点轮廓或标记的颜色。",
	},
	outline_weakspot_colour_A = {
		en = "Weakspot outline: Alpha",
		ru = "Контур уязвимых мест: прозрачность",
		["zh-cn"] = "弱点轮廓：透明度",
	},
	outline_weakspot_colour_R = {
		en = "Weakspot outline: Red",
		ru = "Контур уязвимых мест: красный",
		["zh-cn"] = "弱点轮廓：红色",
	},
	outline_weakspot_colour_G = {
		en = "Weakspot outline: Green",
		ru = "Контур уязвимых мест: зелёный",
		["zh-cn"] = "弱点轮廓：绿色",
	},
	outline_weakspot_colour_B = {
		en = "Weakspot outline: Blue",
		ru = "Контур уязвимых мест: синий",
		["zh-cn"] = "弱点轮廓：蓝色",
	},

	outline_psyker_marked_enable = {
		en = "Enable Psyker marked outline override",
		ru = "Enable Psyker marked outline override",
		["zh-cn"] = "Enable Psyker marked outline override",
	},
	outline_psyker_marked_enable_tooltip = {
		en = "Enable custom colour for enemies marked by Psyker.",
		ru = "Enable custom colour for enemies marked by Psyker.",
		["zh-cn"] = "Enable custom colour for enemies marked by Psyker.",
	},
	outline_psyker_marked_colour = {
		en = "Psyker marked outline override colour",
		ru = "Psyker marked outline override colour",
		["zh-cn"] = "Psyker marked outline override colour",
	},
	outline_psyker_marked_colour_R = {
		en = "Psyker marked outline override: Red",
		ru = "Psyker marked outline override: Red",
		["zh-cn"] = "Psyker marked outline override: Red",
	},
	outline_psyker_marked_colour_G = {
		en = "Psyker marked outline override: Green",
		ru = "Psyker marked outline override: Green",
		["zh-cn"] = "Psyker marked outline override: Green",
	},
	outline_psyker_marked_colour_B = {
		en = "Psyker marked outline override: Blue",
		ru = "Psyker marked outline override: Blue",
		["zh-cn"] = "Psyker marked outline override: Blue",
	},
	outline_psyker_marked_colour_tooltip = {
		en = "Colour for psyker marked outlines.",
		ru = "Colour for psyker marked outlines.",
		["zh-cn"] = "Colour for psyker marked outlines.",
	},

	outline_adamant_mark_enable = {
		en = "Enable Adamant mark target outline override",
		ru = "Enable Adamant mark target outline override",
		["zh-cn"] = "Enable Adamant mark target outline override",
	},
	outline_adamant_mark_enable_tooltip = {
		en = "Enable custom colour for Adamant mark targets.",
		ru = "Enable custom colour for Adamant mark targets.",
		["zh-cn"] = "Enable custom colour for Adamant mark targets.",
	},
	outline_adamant_mark_colour = {
		en = "Adamant mark target outline override colour",
		ru = "Adamant mark target outline override colour",
		["zh-cn"] = "Adamant mark target outline override colour",
	},
	outline_adamant_mark_colour_R = {
		en = "Adamant mark target outline override: Red",
		ru = "Adamant mark target outline override: Red",
		["zh-cn"] = "Adamant mark target outline override: Red",
	},
	outline_adamant_mark_colour_G = {
		en = "Adamant mark target outline override: Green",
		ru = "Adamant mark target outline override: Green",
		["zh-cn"] = "Adamant mark target outline override: Green",
	},
	outline_adamant_mark_colour_B = {
		en = "Adamant mark target outline override: Blue",
		ru = "Adamant mark target outline override: Blue",
		["zh-cn"] = "Adamant mark target outline override: Blue",
	},
	outline_adamant_mark_colour_tooltip = {
		en = "Colour for Adamant mark outlines.",
		ru = "Colour for Adamant mark outlines.",
		["zh-cn"] = "Colour for Adamant mark outlines.",
	},

	outline_hordes_tagged_enable = {
		en = "Enable Hordes tagged outline override",
		ru = "Enable Hordes tagged outline override",
		["zh-cn"] = "Enable Hordes tagged outline override",
	},
	outline_hordes_tagged_enable_tooltip = {
		en = "Enable custom colour for hordes tagged targets.",
		ru = "Enable custom colour for hordes tagged targets.",
		["zh-cn"] = "Enable custom colour for hordes tagged targets.",
	},
	outline_hordes_tagged_colour = {
		en = "Hordes tagged outline override colour",
		ru = "Hordes tagged outline override colour",
		["zh-cn"] = "Hordes tagged outline override colour",
	},
	outline_hordes_tagged_colour_R = {
		en = "Hordes tagged outline override: Red",
		ru = "Hordes tagged outline override: Red",
		["zh-cn"] = "Hordes tagged outline override: Red",
	},
	outline_hordes_tagged_colour_G = {
		en = "Hordes tagged outline override: Green",
		ru = "Hordes tagged outline override: Green",
		["zh-cn"] = "Hordes tagged outline override: Green",
	},
	outline_hordes_tagged_colour_B = {
		en = "Hordes tagged outline override: Blue",
		ru = "Hordes tagged outline override: Blue",
		["zh-cn"] = "Hordes tagged outline override: Blue",
	},
	outline_hordes_tagged_colour_tooltip = {
		en = "Colour for hordes tagged outlines.",
		ru = "Colour for hordes tagged outlines.",
		["zh-cn"] = "Colour for hordes tagged outlines.",
	},

	outline_broker_proximity_enable = {
		en = "Enable Broker proximity outline override",
		ru = "Enable Broker proximity outline override",
		["zh-cn"] = "Enable Broker proximity outline override",
	},
	outline_broker_proximity_enable_tooltip = {
		en = "Enable custom colour for broker proximity targets.",
		ru = "Enable custom colour for broker proximity targets.",
		["zh-cn"] = "Enable custom colour for broker proximity targets.",
	},
	outline_broker_proximity_colour = {
		en = "Broker proximity outline override colour",
		ru = "Broker proximity outline override colour",
		["zh-cn"] = "Broker proximity outline override colour",
	},
	outline_broker_proximity_colour_R = {
		en = "Broker proximity outline override: Red",
		ru = "Broker proximity outline override: Red",
		["zh-cn"] = "Broker proximity outline override: Red",
	},
	outline_broker_proximity_colour_G = {
		en = "Broker proximity outline override: Green",
		ru = "Broker proximity outline override: Green",
		["zh-cn"] = "Broker proximity outline override: Green",
	},
	outline_broker_proximity_colour_B = {
		en = "Broker proximity outline override: Blue",
		ru = "Broker proximity outline override: Blue",
		["zh-cn"] = "Broker proximity outline override: Blue",
	},
	outline_broker_proximity_colour_tooltip = {
		en = "Colour for broker proximity outlines.",
		ru = "Colour for broker proximity outlines.",
		["zh-cn"] = "Colour for broker proximity outlines.",
	},

	outline_spillway_void_shield_enable = {
		en = "Enable Spillway void shield outline override",
		ru = "Enable Spillway void shield outline override",
		["zh-cn"] = "Enable Spillway void shield outline override",
	},
	outline_spillway_void_shield_enable_tooltip = {
		en = "Enable custom colour for live story spillway void shield outlines.",
		ru = "Enable custom colour for live story spillway void shield outlines.",
		["zh-cn"] = "Enable custom colour for live story spillway void shield outlines.",
	},
	outline_spillway_void_shield_colour = {
		en = "Spillway void shield outline override colour",
		ru = "Spillway void shield outline override colour",
		["zh-cn"] = "Spillway void shield outline override colour",
	},
	outline_spillway_void_shield_colour_R = {
		en = "Spillway void shield outline override: Red",
		ru = "Spillway void shield outline override: Red",
		["zh-cn"] = "Spillway void shield outline override: Red",
	},
	outline_spillway_void_shield_colour_G = {
		en = "Spillway void shield outline override: Green",
		ru = "Spillway void shield outline override: Green",
		["zh-cn"] = "Spillway void shield outline override: Green",
	},
	outline_spillway_void_shield_colour_B = {
		en = "Spillway void shield outline override: Blue",
		ru = "Spillway void shield outline override: Blue",
		["zh-cn"] = "Spillway void shield outline override: Blue",
	},
	outline_spillway_void_shield_colour_tooltip = {
		en = "Colour for spillway void shield outlines.",
		ru = "Colour for spillway void shield outlines.",
		["zh-cn"] = "Colour for spillway void shield outlines.",
	},

	outline_tagged_passive_enable = {
		en = "Enable passive tagged enemy outline override",
		ru = "Включить переопределение контура для пассивно отмеченного врага",
		["zh-cn"] = "启用队友标记敌人轮廓覆盖",
	},
	outline_tagged_passive_enable_tooltip = {
		en = "Enable the custom outline colour for enemies tagged by your teammates.",
		ru = "Включает пользовательский цвет контура для врагов, отмеченных вашими союзниками.",
		["zh-cn"] = "启用队友标记敌人时使用的自定义轮廓颜色。",
	},
	outline_tagged_passive_colour = {
		en = "Tagged enemy (Passive) outline colour",
		ru = "Цвет контура отмеченного врага (пассивно)",
		["zh-cn"] = "队友标记敌人轮廓颜色",
	},
	outline_tagged_passive_colour_R = {
		en = "Tagged Outline Colour: Red",
		ru = "Контур отмеченного врага: Красный",
		["zh-cn"] = "标记轮廓：红色",
	},
	outline_tagged_passive_colour_G = {
		en = "Tagged Outline Colour: Green",
		ru = "Контур отмеченного врага: Зелёный",
		["zh-cn"] = "标记轮廓：绿色",
	},
	outline_tagged_passive_colour_B = {
		en = "Tagged Outline Colour: Blue",
		ru = "Контур отмеченного врага: Синий",
		["zh-cn"] = "标记轮廓：蓝色",
	},
	outline_tagged_passive_colour_tooltip = {
		en = "Colour of the outline when a teammate tags an enemy (passive/focus).",
		ru = "Цвет контура, когда союзник отмечает врага (пассивно или фокус).",
		["zh-cn"] = "队友标记敌人时显示的轮廓颜色。",
	},
	outline_owned_companion_colour = {
		en = "Owned companion outline colour",
		ru = "Цвет контура собственного спутника",
		["zh-cn"] = "自身召唤物轮廓颜色",
	},
	outline_owned_companion_colour_R = {
		en = "Tagged Outline Colour: Red",
		ru = "Контур отмеченного врага: Красный",
		["zh-cn"] = "标记轮廓：红色",
	},
	outline_owned_companion_colour_G = {
		en = "Tagged Outline Colour: Green",
		ru = "Контур отмеченного врага: Зелёный",
		["zh-cn"] = "标记轮廓：绿色",
	},
	outline_owned_companion_colour_B = {
		en = "Tagged Outline Colour: Blue",
		ru = "Контур отмеченного врага: Синий",
		["zh-cn"] = "标记轮廓：蓝色",
	},

	outline_allied_companion_colour = {
		en = "Allied companion outline colour",
		ru = "Цвет контура союзного спутника",
		["zh-cn"] = "队友召唤物轮廓颜色",
	},
	outline_allied_companion_colour_R = {
		en = "Tagged Outline Colour: Red",
		ru = "Контур отмеченного врага: Красный",
		["zh-cn"] = "标记轮廓：红色",
	},
	outline_allied_companion_colour_G = {
		en = "Tagged Outline Colour: Green",
		ru = "Контур отмеченного врага: Зелёный",
		["zh-cn"] = "标记轮廓：绿色",
	},
	outline_allied_companion_colour_B = {
		en = "Tagged Outline Colour: Blue",
		ru = "Контур отмеченного врага: Синий",
		["zh-cn"] = "标记轮廓：蓝色",
	},

	outline_companion_enable = {
		en = "Enable companion outline override",
		ru = "Включить переопределение контура для спутников",
		["zh-cn"] = "启用随从单位轮廓覆盖",
	},
	outline_companion_enable_tooltip = {
		en = "Enable the custom outline colour for companion units.",
		ru = "Включает пользовательский цвет контура для спутниковых юнитов.",
		["zh-cn"] = "启用所有召唤随从单位使用的自定义轮廓颜色。",
	},
	outline_companion_colour = {
		en = "Companion tagged enemy outline colour",
		ru = "Цвет контура отмеченного врага для спутников",
		["zh-cn"] = "随从单位轮廓颜色",
	},
	outline_companion_colour_tooltip = {
		en = "Colour of the outline for companion units.",
		ru = "Цвет контура для спутников.",
		["zh-cn"] = "所有召唤随从单位的高亮轮廓颜色。",
	},
	outline_companion_colour_R = {
		en = "Tagged Outline Colour: Red",
		ru = "Контур отмеченного врага: Красный",
		["zh-cn"] = "标记轮廓：红色",
	},
	outline_companion_colour_G = {
		en = "Tagged Outline Colour: Green",
		ru = "Контур отмеченного врага: Зелёный",
		["zh-cn"] = "标记轮廓：绿色",
	},
	outline_companion_colour_B = {
		en = "Tagged Outline Colour: Blue",
		ru = "Контур отмеченного врага: Синий",
		["zh-cn"] = "标记轮廓：蓝色",
	},

	outline_settings = {
		en = "Outline Settings",
		ru = "Настройки контуров",
		["zh-cn"] = "轮廓高亮设置",
	},
	font_type = {
		en = "Choose a font style (Global)",
		ru = "Выберите стиль шрифта (глобально)",
		["zh-cn"] = "字体样式（全局）",
	},
	font_type_tooltip = {
		en = "The global font style to use. This will apply to all text elements from Enemies Improved.",
		ru = "Глобальный стиль шрифта, применяемый ко всем текстовым элементам Улучшенных врагов.",
		["zh-cn"] = "模组所有文本使用的统一字体。",
	},
	font_no_longer_available = {
		en = "Selected font type is no longer available, resetting to a default option.",
		ru = "Выбранный шрифт больше недоступен, сброс к значению по умолчанию.",
		["zh-cn"] = "选中的字体不可用，已重置为默认选项。",
	},
	text_scale = {
		en = "Scale the text sizes (Global)",
		ru = "Масштаб размера текста (глобально)",
		["zh-cn"] = "文本缩放（全局）",
	},
	text_scale_tooltip = {
		en = "A global scale that applies to ALL text used in Enemies Improved. Think of this is an 'x' scaler. E.g. a value of 1.2 is 1.2x the font sizes. ",
		ru = "Глобальный масштаб для ВСЕГО текста в Улучшенных врагах. Это коэффициент увеличения. Например, 1.2 означает увеличение размера шрифта в 1.2 раза.",
		["zh-cn"] = "所有文本大小的全局倍率，例如1.2=1.2倍大小。",
	},
	main_font_colour = {
		en = "Colour for main text font (Global)",
		ru = "Цвет шрифта основного текста (глобально)",
		["zh-cn"] = "主文本颜色（全局）",
	},
	main_font_colour_tooltip = {
		en = "Pick a colour to apply as the 'main' font colour throughout enemies improved elements.",
		ru = "Выберите цвет для основного текста в элементах Улучшенных врагов.",
		["zh-cn"] = "设置主文本的全局颜色。",
	},
	main_font_colour_R = {
		en = "Main Font: Red",
		ru = "Основной шрифт: Красный",
		["zh-cn"] = "主文本：红",
	},
	main_font_colour_G = {
		en = "Main Font: Green",
		ru = "Основной шрифт: Зелёный",
		["zh-cn"] = "主文本：绿",
	},
	main_font_colour_B = {
		en = "Main Font: Blue",
		ru = "Основной шрифт: Синий",
		["zh-cn"] = "主文本：蓝",
	},
	secondary_font_colour_tooltip = {
		en = "Pick a colour to apply as the 'secondary' font colour throughout enemies improved elements.",
		ru = "Выберите цвет для второстепенного текста в элементах Улучшенных врагов.",
		["zh-cn"] = "设置次要文本的全局颜色。",
	},
	secondary_font_colour = {
		en = "Colour for secondary text font (Global)",
		ru = "Цвет второстепенного текста (глобально)",
		["zh-cn"] = "次要文本颜色（全局）",
	},
	secondary_font_colour_R = {
		en = "Secondary Font: Red",
		ru = "Вторичный шрифт: Красный",
		["zh-cn"] = "次要文本：红",
	},
	secondary_font_colour_G = {
		en = "Secondary Font: Green",
		ru = "Вторичный шрифт: Зелёный",
		["zh-cn"] = "次要文本：绿",
	},
	secondary_font_colour_B = {
		en = "Secondary Font: Blue",
		ru = "Вторичный шрифт: Синий",
		["zh-cn"] = "次要文本：蓝",
	},
	secondary_font_colour_tooltip = {
		en = "Pick a colour to apply as the 'secondary' font colour throughout enemies improved elements.",
		ru = "Выберите цвет для второстепенного текста в элементах Улучшенных врагов.",
		["zh-cn"] = "选择用于敌人增强模组所有元素的次要字体颜色。",
	},
	only_in_meatgrinder = {
		en = "Only show in Meat Grinder?",
		ru = "Показывать только в Мясорубке?",
		["zh-cn"] = "仅在灵能室显示？",
	},
	only_in_meatgrinder_tooltip = {
		en = "Toggle to show Enemies Improved widgets in the meat grinder ONLY. This means that in live matches, or anywhere outside the meat grinder - you will not see any enemies improved changes.",
		ru = "Включает отображение элементов Улучшенных врагов ТОЛЬКО в Мясорубке. В обычных матчах или где-либо ещё изменения не будут видны.",
		["zh-cn"] = "开启后，仅在灵能室内显示敌人增强模组的UI组件。在正式对局或灵能室以外的区域，将不会生效任何敌人增强相关改动。",
	},
	always_show_in_meatgrinder = {
		en = "Force On in Meat Grinder?",
		ru = "Принудительно включать в Мясорубке?",
		["zh-cn"] = "在灵能室内强制开启？",
	},
	always_show_in_meatgrinder_tooltip = {
		en = "While inside the Meat Grinder (training grounds), force healthbars, markers and debuffs to stay ON for every enemy. This bypasses per-type and per-enemy overrides, but still respects the global healthbar / marker / debuff toggles. Does nothing outside the Meat Grinder.",
		ru = "В Мясорубке (тренировочной зоне) принудительно включает полоски здоровья, метки и дебаффы для всех врагов. Игнорирует переопределения по типу и отдельным врагам, но уважает глобальные переключатели полосок здоровья / меток / дебаффов. За пределами Мясорубки не действует.",
		["zh-cn"] = "在灵能室（训练场）内，强制为所有敌人开启血条、标记和减益。会忽略按类型与按个体的覆盖设置，但仍遵循血条/标记/减益的全局开关。对灵能室以外的区域无效。",
	},
})

-- special attacks settings localisations
table.insert(localisations_to_add, {
	special_attack_settings = {
		en = "{#color(" .. colours.title .. ")}Special Attacks{#reset()}",
		ru = "{#color(" .. colours.title .. ")}Специальные атаки{#reset()}",
		["zh-cn"] = "{#color(" .. colours.title .. ")}特殊攻击{#reset()}",
	},
	marker_specials_enable = {
		en = "Toggle overhead markers special attack indicators (Global)",
		ru = "Включить индикаторы специальных атак на маркерах над головой (глобально)",
		["zh-cn"] = "启用头顶标记预警（全局）",
	},
	marker_specials_enable_tooltip = {
		en = "Affects only 'Enemy Overhead Markers'. \nApplies a pulsating effect when a special attack is detected, to help you get out of the way!",
		ru = "Влияет только на «Маркеры над головами врагов». При обнаружении специальной атаки добавляет пульсирующий эффект, помогая вам увернуться!",
		["zh-cn"] = "仅作用于头顶标记。\n敌人释放特殊攻击时标记闪烁，提醒躲避。",
	},
	outline_specials_enable = {
		en = "Toggle enemy outline special attack indicators (Global)",
		ru = "Включить индикаторы специальных атак на контурах врагов (глобально)",
		["zh-cn"] = "启用轮廓预警（全局）",
	},
	outline_specials_enable_tooltip = {
		en = "Applies an outline effect when a special attack is detected, to help distinguish a 'special attack' enemy from a crowd.",
		ru = "При обнаружении специальной атаки добавляет эффект контура, чтобы выделить врага, готовящего специальную атаку, среди толпы.",
		["zh-cn"] = "敌人释放特殊攻击时高亮轮廓，便于在人群中识别。",
	},
	healthbar_specials_enable = {
		en = "Toggle healthbar special attack indicators (Global)",
		ru = "Включить индикаторы специальных атак на полоске здоровья (глобально)",
		["zh-cn"] = "启用血条预警（全局）",
	},
	healthbar_specials_enable_tooltip = {
		en = "Toggle special attack indicators on the healthbar. \nApplies a pulsating effect when a special attack is detected, to help you get out of the way!",
		ru = "Включает индикаторы специальных атак на полоске здоровья. При обнаружении специальной атаки добавляет пульсирующий эффект, помогая вам увернуться!",
		["zh-cn"] = "敌人释放特殊攻击时血条闪烁提醒。",
	},
	specials_flash = {
		en = "Enable flashing for special attacks (Global)",
		ru = "Включить мигание для специальных атак (глобально)",
		["zh-cn"] = "启用闪烁效果（全局）",
	},
	specials_flash_tooltip = {
		en = "Applies a flashing effect to the special attack indicators. \n\nDisable for a solid colour instead.",
		ru = "Добавляет эффект мигания индикаторам специальных атак. Отключите для постоянного цвета.",
		["zh-cn"] = "开启预警闪烁，关闭则为纯色显示。",
	},
	special_attack_pulse_speed = {
		en = "Special Attack Pulse Speed",
		ru = "Скорость пульсации специальных атак",
		["zh-cn"] = "预警闪烁速度",
	},
	special_attack_pulse_speed_tooltip = {
		en = "Set a speed for the flashing of the special attack warnings. With a lower value being faster flashing.",
		ru = "Установите скорость мигания предупреждений о специальных атаках. Мень����ее значение = более б������������������������строе мигание.",
		["zh-cn"] = "数值越低，闪烁速度越快。",
	},
	outline_specials_colour = {
		en = "Colour for special attacks (Global)",
		ru = "Цвет для специальных атак (глобально)",
		["zh-cn"] = "特殊攻击颜色（全局）",
	},
	outline_specials_colour_tooltip = {
		en = "Adjust the colour to apply to all indicators for special attacks.\n\nValues go between 0 and 255, with 255 being the most intense and 0 being none at all.",
		ru = "Настройте цвет для всех индикаторов специальных атак. Значения от 0 до 255, где 255 — максимальная интенсивность, 0 — отсутствие цвета.",
		["zh-cn"] = "设置所有特殊攻击预警的颜色，数值0~255。",
	},
	outline_specials_colour_R = {
		en = "Special Attack Colour: Red",
		ru = "Цвет спец атак: Красный",
		["zh-cn"] = "预警颜色：红",
	},
	outline_specials_colour_G = {
		en = "Special Attack Colour: Green",
		ru = "Цвет спец атак: Зелёный",
		["zh-cn"] = "预警颜色：绿",
	},
	outline_specials_colour_B = {
		en = "Special Attack Colour: Blue",
		ru = "Цвет спец атак: Синий",
		["zh-cn"] = "预警颜色：蓝",
	},
})

-- Overhead Enemy Markers settings
table.insert(localisations_to_add, {
	markers_settings = {
		en = "{#color(" .. colours.title .. ")}Enemy Overhead Markers{#reset()}",
		ru = "{#color(" .. colours.title .. ")}Маркеры над головами врагов{#reset()}",
		["zh-cn"] = "{#color(" .. colours.title .. ")}敌人头顶标记{#reset()}",
	},
	markers_enable = {
		en = "Enable Overhead Markers?",
		ru = "Включить маркеры над головами?",
		["zh-cn"] = "启用头顶标记",
	},
	markers_enable_tooltip = {
		en = "Toggles a diamond shape overhead marker for enemies, which can be used to help pin-point specific enemy locations from afar or in a group.",
		ru = "Включает ромбовидные маркеры над головами врагов, помогающие точно определить местоположение конкретного врага на расстоянии или в толпе.",
		["zh-cn"] = "在敌人头顶显示菱形标记，便于远距离或人群中定位目标。",
	},
	markers_horde_enable = {
		en = "Enable Overhead Markers for horde enemies?",
		ru = "Включить маркеры над головами для орды врагов?",
		["zh-cn"] = "尸潮怪显示头顶标记",
	},
	markers_horde_enable_tooltip = {
		en = "Enables the overhead marker for horde enemies, such as poxwalkers.",
		ru = "Включает маркеры над головами для орды врагов, например, чумных ходоков.",
		["zh-cn"] = "为疫变步行者等尸潮怪显示头顶标记。",
	},
	markers_non_horde_enable = {
		en = "Enable Overhead Markers for non-horde enemies?",
		ru = "Включить маркеры над головами для не-орды?",
		["zh-cn"] = "非尸潮怪启用头顶标记",
	},
	markers_non_horde_enable_tooltip = {
		en = "Enables the overhead marker for non-horde enemies, such as elites, specials, and monsters.",
		ru = "Включает маркеры над головами для не-орды: элитных, специалистов и чудовищ.",
		["zh-cn"] = "为精英、特感和巨兽等非尸潮怪显示头顶标记。",
	},
	overhead_marker_uses_healthbar_colour = {
		en = "Use healthbar colours for overhead markers?",
		ru = "Использовать цвета полосок здоровья для маркеров над головами?",
		["zh-cn"] = "头顶标记使用血条颜色？",
	},
	overhead_marker_uses_healthbar_colour_tooltip = {
		en = "Toggles the overhead markers to use the enemies' healthbar colour instead of the default colour.",
		ru = "Включает использование цвета полоски здоровья врага д����я маркера вместо цвета по умолчанию.",
		["zh-cn"] = "开启后头顶标记使用敌人血条颜色，而非默认颜色。",
	},
	marker_visual_style = {
		en = "Overhead Marker Style",
		ru = "Стиль маркера над головой",
		["zh-cn"] = "头顶标记样式",
	},
	marker_visual_style_tooltip = {
		en = "Selects which visual is used as the overhead marker.\n\nDiamond: The default diamond marker.\nSimple health tracker: Shows a quadrant-based (25, 50, 75, 100) health tracker using the healthbar colours.\nEnemy type icon: Replaces the marker with the enemy type icon (elite, special, sniper, etc.). Uses the healthbar icon colours and per-type icon toggles.",
		ru = "Выбирает визуальный стиль маркера над головой.\nРомб: стандартный ромбовидный маркер.\nПростой трекер здоровья: показывает здоровье по квадрантам (25, 50, 75, 100) с использованием цветов полоски здоровья.\nИконка типа врага: заменяет маркер иконкой типа врага (элитный, специалист, снайпер и т.д.). Использует цвета иконок полосы здоровья и переключатели типов.",
		["zh-cn"] = "选择头顶标记使用的样式。\n菱形：默认的菱形标记。\n简易血量：显示四段式（25/50/75/100）血量指示，使用血条颜色。\n敌人类型图标：用敌人类型图标（精英、特感、狙击手等）替换标记。使用血条的图标颜色与各类别的图标开关。",
	},
	marker_style_diamond = {
		en = "Diamond",
		ru = "Ромб",
		["zh-cn"] = "菱形",
	},
	marker_style_simple_health = {
		en = "Simple health tracker",
		ru = "Простой трекер здоровья",
		["zh-cn"] = "简易血量",
	},
	marker_style_type_icon = {
		en = "Enemy type icon",
		ru = "Иконка типа врага",
		["zh-cn"] = "敌人类型图标",
	},
	marker_size = {
		en = "Marker Scale",
		ru = "Масштаб маркера",
		["zh-cn"] = "标记大小",
	},
	marker_size_tooltip = {
		en = "Adjust the scale of the overhead marker.",
		ru = "Настройте масштаб маркера над головой.",
		["zh-cn"] = "调整头顶标记的缩放比例。",
	},
	marker_y_offset = {
		en = "Adjust Y offset for overhead markers",
		ru = "Смещение Y для маркеров над головами",
		["zh-cn"] = "标记垂直偏移",
	},
	marker_y_offset_tooltip = {
		en = "Sets the Y offset or height from the ground for the overhead markers.",
		ru = "Устанавливает вертикальное смещение (высоту от земли) для маркеров над головами.",
		["zh-cn"] = "设置头顶标记的高度偏移。",
	},
	marker_bg_colour = {
		en = "Colour for marker background",
		ru = "Цвет фона маркера",
		["zh-cn"] = "标记背景颜色",
	},
	marker_bg_colour_A = {
		en = "Alpha",
		ru = "Альфа",
		["zh-cn"] = "透明度",
	},
	marker_bg_colour_R = {
		en = "Red",
		ru = "Красный",
		["zh-cn"] = "红",
	},
	marker_bg_colour_G = {
		en = "Green",
		ru = "Зелёный",
		["zh-cn"] = "绿",
	},
	marker_bg_colour_B = {
		en = "Blue",
		ru = "Синий",
		["zh-cn"] = "蓝",
	},
	marker_bg_colour_tooltip = {
		en = "Select a colour for the background of the overhead markers.",
		ru = "Выберите цвет фона маркеров над головами.",
		["zh-cn"] = "设置头顶标记的背景颜色。",
	},
	marker_display_option = {
		en = "Overhead Marker Display Option",
		ru = "Режим отображения маркеров над головами",
		["zh-cn"] = "头顶标记显示方式",
	},
	marker_display_option_tooltip = {
		en = "Controls when overhead markers are shown.\n\nAlways show: Markers are always visible.\nHide unless damaged: Markers hide after 5 seconds of no damage taken, reappear on damage.\nHide when damaged: Markers hide after 5 seconds if damage has been taken, show otherwise.",
		ru = "Управляет отображением маркеров над головами.\nВсегда показывать: маркеры видны постоянно.\nСкрывать, если не повреждён: маркеры скрываются через 5 секунд после последнего урона, появляются при получении урона.\nСкрывать при получении урона: маркеры скрываются через 5 секунд после получения урона, в остальное время видны.",
		["zh-cn"] = "控制头顶标记的显示时机。\n永久显示：标记一直可见。\n仅受伤时显示：敌人5秒未受到伤害就隐藏标记，受到伤害后重新显示。\n受伤后隐藏：敌人受到伤害5秒后隐藏标记，未受伤时正常显示。",
	},
	always_show = {
		en = "Always show",
		ru = "Всегда показывать",
		["zh-cn"] = "永久显示",
	},
	hide_unless_damaged = {
		en = "Show only when damaged",
		ru = "Показывать только при повреждении",
		["zh-cn"] = "仅敌人受伤时显示",
	},
	hide_when_damaged = {
		en = "Hide when damaged",
		ru = "Скрывать при повреждении",
		["zh-cn"] = "敌人受伤后隐藏",
	},
	markers_show_only_aimed = {
		en = "Only show markers when aiming at enemy?",
		ru = "Показывать маркеры только при наведении на врага?",
		["zh-cn"] = "仅准星对准敌人才显示标记？",
	},
	markers_show_only_aimed_tooltip = {
		en = "Only show overhead markers and healthbars for the enemy you are currently aiming at with your crosshair.",
		ru = "Показывать маркеры над головами и полоски здоровья только для врага, на которого вы в данный момент наведены прицелом.",
		["zh-cn"] = "只对当前准星瞄准的敌人显示头顶标记和血条。",
	},
	aim_cone_angle = {
		en = "Aim detection cone angle (degrees)",
		ru = "Угол конуса обнаружения наведения (градусы)",
		["zh-cn"] = "准星瞄准判定角度（度）",
	},
	aim_cone_angle_tooltip = {
		en = "Sets the width of the cone used to decide which enemies count as 'aimed at'. Higher values make the aim filter more forgiving.",
		ru = "Устанавливает ширину конуса, используемого для определения, на какого врага «наведены». Более высокие значения делают фильтр более снисходительным.",
		["zh-cn"] = "设置判定“被瞄准”的锥形角度，数值越大越容易判定为正在瞄准。",
	},
	only_tagged_enemies = {
		en = "Only show for tagged enemies?",
		ru = "Показывать только для отмеченных врагов?",
		["zh-cn"] = "仅被标记的敌人才显示？",
	},
	only_tagged_enemies_tooltip = {
		en = "Only show overhead markers, healthbars, and debuffs for enemies that have been tagged by a teammate.",
		ru = "Показывать маркеры над головами, полоски здоровья и ослабления только для врагов, отмеченных союзником.",
		["zh-cn"] = "只有被队友标记的敌人，才会显示头顶标记、血条以及减益效果。",
	},
	only_tagged_enemies_mode = {
		en = "Tag visibility mode",
		ru = "Режим отображения по метке",
		["zh-cn"] = "标记显示模式",
	},
	only_tagged_enemies_mode_tooltip = {
		en = "Off: no tag filtering. Only tagged: show units only while tagged. Force enable tagged: tagged units ignore visibility limits such as hide-after-no-damage and per-enemy type off switches.",
		ru = "Выключено: фильтрация по метке не используется. Только отмеченные: показывать юнитов только пока они отмечены. Принудительно включать отмеченных: отмеченные юниты игнорируют ограничения видимости, такие как скрытие после получения урона и выключенные переключатели типов врагов.",
		["zh-cn"] = "关闭：不按标记过滤。仅标记：仅在敌人被标记时显示。强制启用标记单位：被标记的敌人会忽略“受伤后隐藏”和敌人类型关闭开关等可见性限制。",
	},
	only_tagged_enemies_mode_off = {
		en = "Off",
		ru = "Выключено",
		["zh-cn"] = "关闭",
	},
	only_tagged_enemies_mode_only_tagged = {
		en = "Only tagged",
		ru = "Только отмеченные",
		["zh-cn"] = "仅标记敌人",
	},
	only_tagged_enemies_mode_force_enable_tagged = {
		en = "Force enable tagged",
		ru = "Принудительно включать отмеченных",
		["zh-cn"] = "强制启用标记敌人",
	},
})

-- stagger settings localisations
table.insert(localisations_to_add, {
	stagger_settings = {
		en = "{#color(" .. colours.title .. ")}Stagger Detection{#reset()}",
		ru = "{#color(" .. colours.title .. ")}Обнаружение ошеломления{#reset()}",
		["zh-cn"] = "{#color(" .. colours.title .. ")}硬直检测{#reset()}",
	},
	debuff_stagger_enable = {
		en = "Enable custom stagger debuff?",
		ru = "Включить пользовательское ослабление ошеломления?",
		["zh-cn"] = "启用自定义硬直减益？",
	},
	debuff_stagger_enable_tooltip = {
		en = "Adds a new custom debuff to the debuff widgets to show 'staggered'.",
		ru = "Добавляет новое пользовательское ослабление в виджеты ослаблений для отображения состояния «ошеломлён».",
		["zh-cn"] = "在减益组件中添加硬直状态显示。",
	},
	outline_stagger_enable = {
		en = "Enable stagger outlines for non-horde enemies?",
		ru = "Включить контуры ошеломления для не-орды?",
		["zh-cn"] = "非尸潮怪启用硬直轮廓？",
	},
	outline_stagger_enable_tooltip = {
		en = "Adds an outline to all non-horde enemies that are staggered.",
		ru = "Добавляет контур всем не-орды врагам, находящимся в состоянии ошеломления.",
		["zh-cn"] = "为处于硬直状态的非尸潮敌人显示轮廓。",
	},
	outline_stagger_horde_enable = {
		en = "Enable stagger outlines for horde enemies?",
		ru = "Включить кон��уры ошеломления для орды?",
		["zh-cn"] = "尸潮怪启用硬直轮廓？",
	},
	outline_stagger_horde_enable_tooltip = {
		en = "Adds an outline to all horde enemies that are staggered",
		ru = "Добавляет контур всем врагам орды, находящимся в состоянии ошеломления.",
		["zh-cn"] = "为处于硬直状态的尸潮敌人显示轮廓。",
	},
	stagger_flash = {
		en = "Enable flashing for stagger outlines (Global)",
		ru = "Включить мигание для контуров ошеломления (глобально)",
		["zh-cn"] = "硬直轮廓闪烁（全局）",
	},
	stagger_flash_tooltip = {
		en = "Applies a flashing effect to stagger outline. \n\nDisable for a solid colour instead.",
		ru = "Добавляет эффект мигания контурам ошеломления. Отключите для постоянного цвета.",
		["zh-cn"] = "硬直轮廓启用闪烁效果，关闭则为纯色。",
	},
	stagger_pulse_speed = {
		en = "Stagger Pulse Speed",
		ru = "Скорость пульсации ошеломления",
		["zh-cn"] = "硬直闪烁速度",
	},
	stagger_pulse_speed_tooltip = {
		en = "Set a speed for the flashing of the stagger flash. With a lower value being faster flashing.",
		ru = "Установите скорость мигания индикатора ошеломления. Меньшее значение = более быстрое мигание.",
		["zh-cn"] = "设置硬直闪烁速度，数值越低越快。",
	},
	outline_stagger_colour = {
		en = "Stagger Colour",
		ru = "Цвет ошеломления",
		["zh-cn"] = "硬直颜色",
	},
	outline_stagger_colour_tooltip = {
		en = "Adjust the colour to apply to all indicators for staggers.\n\nValues go between 0 and 255, with 255 being the most intense and 0 being none at all.",
		ru = "Настройте цвет для всех индикаторов ошеломления. Значения от 0 до 255, где 255 — максимальная интенсивность, 0 — отсутствие цвета.",
		["zh-cn"] = "设置硬直提示颜色，数值0~255。",
	},
	outline_stagger_colour_R = {
		en = "Stagger Colour: Red",
		ru = "Цвет ошеломления: Красный",
		["zh-cn"] = "硬直颜色：红",
	},
	outline_stagger_colour_G = {
		en = "Stagger Colour: Green",
		ru = "Цвет ошеломления: Зелёный",
		["zh-cn"] = "硬直颜色：绿",
	},
	outline_stagger_colour_B = {
		en = "Stagger Colour: Blue",
		ru = "Цвет ошеломления: Синий",
		["zh-cn"] = "硬直颜色：蓝",
	},
})

-- Healthbar settings
table.insert(localisations_to_add, {
	healthbar_settings = {
		en = "{#color(" .. colours.title .. ")}Healthbars{#reset()}",
		ru = "{#color(" .. colours.title .. ")}Полоски здоровья{#reset()}",
		["zh-cn"] = "{#color(" .. colours.title .. ")}血条{#reset()}",
	},
	healthbar_text_settings = {
		en = "{#color(" .. colours.title .. ")}Healthbar Text Options{#reset()}",
		ru = "{#color("
			.. colours.title
			.. ")}Настройки текста полосок здоровья{#reset()}",
		["zh-cn"] = "{#color(" .. colours.title .. ")}血条文本设置{#reset()}",
	},
	healthbar_enable = {
		en = "Enable Healthbars? (Global)",
		ru = "Включить полоски з��оровья? (глобально)",
		["zh-cn"] = "启用血条（全局）",
	},
	healthbar_enable_tooltip = {
		en = "Globally toggles healthbars for enemies. Specific enemy types can be enabled/disabled further below.",
		ru = "Глобальное включение/отключение полосок здоровья для врагов. Конкретные типы врагов можно включать/отключать ниже.",
		["zh-cn"] = "全局开关敌人血条，可在下方单独配置各类型。",
	},
	healthbar_only_in_meatgrinder = {
		en = "Only show healthbars in Meat Grinder?",
		ru = "Показывать полоски здоровья только в Мясорубке?",
		["zh-cn"] = "仅在灵能室显示血条？",
	},
	healthbar_only_in_meatgrinder_tooltip = {
		en = "Toggle to only show healthbars in the Meat Grinder. Other features like debuffs, markers, and outlines will still work normally in live matches.",
		ru = "Включите, чтобы показывать полоски здоровья только в Мясорубке. Другие функции, такие как ослабления, маркеры и контуры, будут работать в обычных матчах.",
		["zh-cn"] = "开启后仅在灵能室内显示血条。在正式对局中，减益、标记和轮廓等其他功能仍正常工作。",
	},
	hb_enable_bar = {
		en = "Show healthbar bar?",
		ru = "Показывать полосу здоровья?",
		["zh-cn"] = "显示血量进度条？",
	},
	hb_enable_bar_tooltip = {
		en = "Toggle the healthbar visual bar itself. If disabled, the bar will be hidden but text/numbers can still show.",
		ru = "Включает визуальную полоску здоровья. Если отключено, полоска скрыта, но текст/числа могут отображаться.",
		["zh-cn"] = "开关可视化血量条。关闭进度条后，文字和数值仍然可以正常显示。",
	},
	hb_enable_text = {
		en = "Show healthbar text?",
		ru = "Показывать текст на полоске здоровья?",
		["zh-cn"] = "显示血条文字内容？",
	},
	hb_enable_text_tooltip = {
		en = "Toggle the healthbar text (name, health numbers, armour type). If disabled, text will be hidden but the bar can still show.",
		ru = "Включает текст на полоске здоровья (имя, цифры здоровья, тип брони). Если отключено, текст скрыт, но полоса может отображаться.",
		["zh-cn"] = "开关血条上的文字（敌人名称、血量数值、护甲类型），关闭文字后血量条依旧正常显示。",
	},
	hb_text_inside_bar = {
		en = "Show health text inside the bar?",
		ru = "Показывать текст здоровья внутри полоски?",
		["zh-cn"] = "在血条内部显示血量文字？",
	},
	hb_text_inside_bar_tooltip = {
		en = "Moves any health text slots (the ones set to 'health') inside the healthbar, centred vertically. The text scales down to fit the bar height and grows back up to your text size setting.",
		ru = "Перемещает слоты с текстом здоровья (установленные на «health») внутрь полоски здоровья по центру по вертикали. Текст уменьшается, чтобы поместиться по высоте полоски, и увеличивается до вашего размера текста.",
		["zh-cn"] = "将设置为“health”的血量文字槽位移到血条内部并垂直居中。文字会自动缩小以适应血条高度，并在空间允许时放大到你的文字大小设置。",
	},
	hb_y_offset = {
		en = "Adjust Y offset for healthbars",
		ru = "Смещение Y для полосок здоровья",
		["zh-cn"] = "血条垂直偏移",
	},
	hb_y_offset_tooltip = {
		en = "Sets the Y offset or height from the ground for the healthbars.",
		ru = "Устанавливает вертикальное смещение (высоту от земли) для полосок здоровья.",
		["zh-cn"] = "设置血条的高度偏移。",
	},
	hb_text_show_max_health = {
		en = "Show Max Health?",
		ru = "Показывать максимальное здоровье?",
		["zh-cn"] = "显示最大血量？",
	},
	hb_text_show_max_health_tooltip = {
		en = "Toggles displaying the max health on the current health text elements.",
		ru = "Включает отображение максимального здоровья в текущих текстовых элементах здоровья.",
		["zh-cn"] = "在当前血量旁显示最大血量。",
	},
	hb_text_top_left_01_only_meatgrinder = {
		en = "Only show above healthbar text in Meat Grinder?",
		["zh-cn"] = "仅在训练场显示血条上方文字？",
	},
	hb_text_bottom_left_01_only_meatgrinder = {
		en = "Only show below healthbar text 1 in Meat Grinder?",
		["zh-cn"] = "仅在训练场显示血条下方文字1？",
	},
	hb_text_bottom_left_02_only_meatgrinder = {
		en = "Only show below healthbar text 2 in Meat Grinder?",
		["zh-cn"] = "仅在训练场显示血条下方文字2？",
	},
	hb_text_only_meatgrinder_tooltip = {
		en = "When enabled, this specific healthbar text slot is only shown while in the Meat Grinder (shooting range). Useful for testing layouts without cluttering normal gameplay.",
		["zh-cn"] = "开启后，该血条文字位仅在训练场（射击靶场）显示。适合调试排版，避免在正式对局里界面杂乱。",
	},
	hb_gap_padding_scale = {
		en = "Healthbar widget gap scale",
		ru = "Масштаб промежутка между элементами полоски здоровья",
		["zh-cn"] = "血条组件间距缩放",
	},
	hb_gap_padding_scale_tooltip = {
		en = "Adjust the scale of the gap between the healthbar widgets. A lower number will make the text elements closer and 'tighter'.",
		ru = "Настройте масштаб промежутка между виджетами полоски здоровья. Меньшее значение сближает текстовые элементы, делая их более «компактными».",
		["zh-cn"] = "调整血条组件之间的间距，数值越小越紧凑。",
	},
	healthbar_type_icon_enable = {
		en = "Enable healthbar enemy type icon?",
		ru = "Включить иконку типа врага на полоске здоровья?",
		["zh-cn"] = "显示敌人类型图标",
	},
	healthbar_type_icon_enable_tooltip = {
		en = "Toggles a class-based icon next to the healthbar as an option to track enemy types from afar.",
		ru = "Включает иконку класса рядом с полоской здоровья, чтобы можно было определять типы врагов на расстоянии.",
		["zh-cn"] = "在血条旁显示敌人类型图标，便于远距离识别。",
	},
	hb_toggle_ghostbar = {
		en = "Enable Ghost Healthbar?",
		ru = "Включить «призрачную» полоску здоровья?",
		["zh-cn"] = "启用伤害延迟血条",
	},
	hb_toggle_ghostbar_tooltip = {
		en = "Toggles a dark 'ghost' bar next to the current health bar, when you deal large amounts of damage to an enemy.",
		ru = "Включает тёмную «призрачную» полоску рядом с текущей полоской здоровья, когда вы наносите большой урон врагу.",
		["zh-cn"] = "造成大额伤害时，显示灰色延迟伤害条。",
	},
	hb_padding_scale = {
		en = "Scale for the decorative frame around the healthbar (Global)",
		ru = "Масштаб декоративной рамки вокруг полоски здоровья (глобально)",
		["zh-cn"] = "血条外框缩放（全局）",
	},
	hb_padding_scale_tooltip = {
		en = "A global scale for the decorative frame element around the enemies current health.\n\n1 = Default\n2 = 2x size ",
		ru = "Глобальный масштаб декоративной рамки вокруг текущего здоровья врага.\n1 = по умолчанию, 2 = двойной размер.",
		["zh-cn"] = "血条装饰外框的全局大小，1=默认，2=双倍。",
	},
	hb_text_alignment = {
		en = "Healthbar Text Alignment",
		ru = "Выравнивание текста полоски здоровья",
		["zh-cn"] = "血条文本对齐",
	},
	hb_text_alignment_tooltip = {
		en = "Choose how the healthbar text lines align: left, center or right. Text snaps to the matching edge of the healthbar.",
		ru = "Выберите выравнивание текста полоски здоровья: слева, по центру или справа. Текст привязывается к соответствующему краю полоски.",
		["zh-cn"] = "选择血条文本的对齐方式：左对齐、居中或右对齐。文本会对齐到血条的相应边缘。",
	},
	hb_text_top_left_01 = {
		en = "Above Healthbar Text option",
		ru = "Текст над полоской здоровья",
		["zh-cn"] = "血条上方文本",
	},
	hb_text_top_left_01_tooltip = {
		en = "Pick a text option to display in the text slot above the healthbar.\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}"
			.. "Enemy Type: {#reset()}Displays the class/category of this enemy. e.g. Elite, Specialist etc.\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}"
			.. "Enemy Name: {#reset()}Displays the name of the enemy. e.g. Crusher, Poxwalker etc.\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}"
			.. "Armour Type: {#reset()}Display the previously hit armour zone type e.g. Carapace, Flak etc.",
		ru = "Выберите текст для отображения в слоте над полоской здоровья.\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}Тип врага:{#reset()} Показывает класс/категорию врага (элитный, специалист и т.д.)\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}Имя врага:{#reset()} Показывает имя врага (крушитель, ходок и т.д.)\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}Тип брони:{#reset()} Показывает тип зоны брони, по которой был нанесён удар (панцирная, противоосколочная и т.д.)",
		["zh-cn"] = "选择血条上方显示内容：\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}敌人类型：{#reset()}精英、特殊怪等\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}敌人名称：{#reset()}碾碎者、疫变者等\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}护甲类型：{#reset()}甲壳、防弹甲、无甲等",
	},
	hb_text_bottom_left_01 = {
		en = "Below Healthbar Text option 1",
		ru = "Текст под полоской здоровья (опция 1)",
		["zh-cn"] = "血条下方文本1",
	},
	hb_text_bottom_left_01_tooltip = {
		en = "Pick a text option to display in the text slot below the healthbar.\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}"
			.. "Enemy Type: {#reset()}Displays the class/category of this enemy. e.g. Elite, Specialist etc.\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}"
			.. "Enemy Name: {#reset()}Displays the name of the enemy. e.g. Crusher, Poxwalker etc.\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}"
			.. "Armour Type: {#reset()}Display the previously hit armour zone type e.g. Carapace, Flak etc.",
		ru = "Выберите текст для отображения в слоте под полоской здоровья (первая строка).\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}Тип врага:{#reset()} Показывает класс/категорию врага (элитный, специалист и т.д.)\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}Имя врага:{#reset()} Показывает имя врага (крушитель, ходок и т.д.)\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}Тип брони:{#reset()} Показывает тип зоны брони, по которой был нанесён удар (панцирная, противоосколочная и т.д.)",
		["zh-cn"] = "选择血条下方第一行显示内容。",
	},
	hb_text_bottom_left_02 = {
		en = "Below Healthbar Text option 2",
		ru = "Текст под полоской здоровья (опция 2)",
		["zh-cn"] = "血条下方文本2",
	},
	hb_text_bottom_left_02_tooltip = {
		en = "Pick a text option to display in the second text slot below the healthbar.\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}"
			.. "Enemy Type: {#reset()}Displays the class/category of this enemy. e.g. Elite, Specialist etc.\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}"
			.. "Enemy Name: {#reset()}Displays the name of the enemy. e.g. Crusher, Poxwalker etc.\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}"
			.. "Armour Type: {#reset()}Display the previously hit armour zone type e.g. Carapace, Flak etc.",
		ru = "Выберите текст для отображения во втором слоте под полоской здоровья.\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}Тип врага:{#reset()} Показывает класс/категорию врага (элитный, специалист и т.д.)\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}Имя врага:{#reset()} Показывает имя врага (крушитель, ходок и т.д.)\n"
			.. "{#color("
			.. colours.subtitle
			.. ")}Тип брони:{#reset()} Показывает тип зоны брони, по которой был нанесён удар (панцирная, противоосколочная и т.д.)",
		["zh-cn"] = "选择血条下方第二行显示内容。",
	},

	healthbar_segments_enable = {
		en = "Toggle Healthbar Segments",
		ru = "Включить сегменты полоски здоровья",
		["zh-cn"] = "启用血条分段",
	},
	healthbar_segments_enable_tooltip = {
		en = "Adds small lines to the healthbar to indicate percentages of 25, 50 and 75.",
		ru = "Добавляет маленькие линии на полоску здоровья для обозначения процентов 25, 50 и 75.",
		["zh-cn"] = "在血条上添加刻度线，标记25%%/50%%/75%%血量。",
	},
	hb_horde_enable = {
		en = "Enable individual horde healthbars?",
		ru = "Включить индивидуальные полоски здоровья для орды?",
		["zh-cn"] = "尸潮怪显示独立血条",
	},
	hb_horde_enable_tooltip = {
		en = "Toggles individual healthbars for horde enemies.\nWarning: This can have a hit to performance if staring directly at a large group of horde enemies, without the clustering enabled.",
		ru = "Включает индивидуальные полоски здоровья для орды врагов. Внимание: может снизить производительность при взгляде на большую орду врагов без включённой кластеризации.",
		["zh-cn"] = "为每个尸潮小怪显示独立血条。",
	},
	hb_horde_clusters_enable = {
		en = "Enable clustered horde healthbars?",
		ru = "Включить кластеризованные полоски здоровья для орды?",
		["zh-cn"] = "尸潮血条聚合",
	},
	hb_horde_clusters_enable_tooltip = {
		en = "Toggles clustered healthbars for horde enemies.\nThis works when there is a large gathering of 'horde' type enemies in close proximity.\n\nTheir healthbar will combine into one large healthbar and follow around the horde.",
		ru = "Включает кластеризованные полоски здоровья для орды врагов. Это работает, когда большое количество врагов типа «орда» находится близко друг к другу. Их полоски здоровья объединяются в одну большую полосу, которая следует за ордой.",
		["zh-cn"] = "大量尸潮怪聚集时，合并为一个聚合血条。",
	},
	hb_horde_clusters_size = {
		en = "Cluster Size",
		ru = "Размер кластера",
		["zh-cn"] = "聚合规模",
	},
	hb_horde_clusters_size_tooltip = {
		en = "Adjust the number of the same enemies in close proximity to be considered as a 'cluster' for the clustered healthbars.",
		ru = "Настройте количество одинаковых врагов в непосредственной близости, чтобы они считались «кластером» для кластеризованных полосок здоровья.",
		["zh-cn"] = "设定触发聚合血条的同类敌人数量阈值。",
	},
	hb_hide_after_no_damage = {
		en = "Hide healthbars after no damage received?",
		ru = "Скрывать полоски здоровья при отсутствии урона?",
		["zh-cn"] = "无伤害后隐藏血条",
	},
	hb_hide_after_no_damage_tooltip = {
		en = "Toggle hiding of healthbars for non-horde enemies after a short delay of no damage taken. Can be used to reduce visual clutter.\n\nIf disabled, healthbars will always be visible.",
		ru = "Включает скрытие полосок здоровья для не-орды после короткой задержки без получения урона. Помогает уменьшить визуальный шум. Если отключено, полоски здоровья всегда видны.",
		["zh-cn"] = "停止攻击后短暂延迟自动隐藏血条，减少画面杂乱。关闭则永久显示。",
	},
	hb_show_when_debuffed = {
		en = "Show healthbars for debuffed enemies?",
		ru = "Показывать полоски здоровья для врагов с ослаблениями?",
		["zh-cn"] = "受减益效果的敌人显示血条？",
	},
	hb_show_when_debuffed_tooltip = {
		en = "Keeps healthbars visible (and shows them for horde enemies) while the enemy has an active debuff such as bleeding, burning, or being stunned. Useful for tracking damage-over-time effects.",
		ru = "Оставляет полоски здоровья видимыми (и показывает их для орды врагов), пока на враге действует ослабление, например, кровотечение, горение или ошеломление. Полезно для отслеживания эффектов длительного урона.",
		["zh-cn"] = "敌人身上存在流血、燃烧、硬控等减益效果时，保持血条显示（尸潮怪也会显示），方便追踪持续伤害。",
	},
	hb_horde_hide_after_no_damage = {
		en = "Hide horde healthbars after no damage received?",
		ru = "Скрывать полоски здоровья орды при отсутствии урона?",
		["zh-cn"] = "尸潮怪无伤害后隐藏血条",
	},
	hb_horde_hide_after_no_damage_tooltip = {
		en = "Toggle hiding of healthbars for horde enemies after a short delay of no damage taken. Can be used to reduce visual clutter.\n\nIf disabled, healthbars will always be visible.",
		ru = "Включает скрытие полосок здоровья для орды врагов после короткой задержки без получения урона. Помогает уменьшить визуальный шум. Если отключено, полоски здоровья всегда видны.",
		["zh-cn"] = "尸潮怪在无伤害后自动隐藏血条。",
	},
	damage_number_settings = {
		en = "{#color(" .. colours.title .. ")}Damage Numbers{#reset()}",
		ru = "{#color(" .. colours.title .. ")}Цифры урона{#reset()}",
		["zh-cn"] = "{#color(" .. colours.title .. ")}伤害数字{#reset()}",
	},
	hb_show_damage_numbers = {
		en = "Show damage numbers?",
		ru = "Показывать цифры урона?",
		["zh-cn"] = "显示浮动伤害数字",
	},
	hb_show_damage_numbers_tooltip = {
		en = "Toggles damage numbers when attacking enemies showing how much damage you are dealing.\n\nSee 'Damage type' for more options.",
		ru = "Включает отображение цифр урона при атаке врагов, показывая, сколько урона вы наносите. См. «Тип урона» для дополнительных опций.",
		["zh-cn"] = "攻击敌人时显示伤害数值，可在下方选择样式。",
	},
	hb_damage_numbers_track_friendly = {
		en = "Show Friendly Damage?",
		ru = "Показывать урон союзников?",
		["zh-cn"] = "显示队友伤害",
	},
	hb_damage_numbers_track_friendly_tooltip = {
		en = "Whether damage on enemies will be shown if friendly players harm them, or if damage should only show if you are the one to damage the enemy.",
		ru = "Показывать ли урон по врагам, если его наносят союзники, или только ваш собственный урон.",
		["zh-cn"] = "是否显示队友对敌人造成的伤害。",
	},
	hb_damage_numbers_add_total = {
		en = "Add together damage numbers",
		ru = "Суммировать цифры урона",
		["zh-cn"] = "伤害数字合并",
	},
	hb_damage_numbers_add_total_tooltip = {
		en = "Whether the damage numbers in a small timeframe should be added together into one larger number, or if each damage should be shown individually.",
		ru = "Суммировать ли цифры урона за короткий промежуток времени в одно большее число, или показывать каждое значение отдельно.",
		["zh-cn"] = "短时间内的伤害合并为一个总数值显示。",
	},
	damage_number_flashy_speed = {
		en = "Flashy numbers move speed",
		ru = "Скорость движения мерцающих цифр",
		["zh-cn"] = "醒目伤害数字移动速度",
	},
	damage_number_flashy_speed_tooltip = {
		en = "The speed at which the flashy damage numbers move.",
		ru = "Скорость, с которой движутся мерцающие цифры урона.",
		["zh-cn"] = "控制醒目样式伤害数字上浮移动的速度。",
	},
	hb_damage_show_only_latest = {
		en = "Only show last damaged enemies?",
		ru = "Показывать только последних врагов?",
		["zh-cn"] = "仅显示最近攻击的敌人",
	},
	hb_damage_show_only_latest_tooltip = {
		en = "Toggle showing the healthbars of only the last damaged enemies. See below for a slider to control how many last damaged enemies to track.",
		ru = "Показывать полоски здоровья только последних врагов, которым был нанесён урон. См. ниже ползунок для настройки количества отслеживаемых врагов.",
		["zh-cn"] = "仅显示最近受到伤害的敌人血条。",
	},
	hb_damage_show_only_latest_value = {
		en = "Number of last damaged enemies to track",
		ru = "Количество отслеживаемых последних врагов",
		["zh-cn"] = "最近攻击敌人追踪数量",
	},
	hb_damage_show_only_latest_value_tooltip = {
		en = "Set the amount of last damaged enemies to track for the 'Only show last damaged enemies' setting.\n\nSetting this too low may cause a flickering effect, as damage-over-time effects still count as player damage.",
		ru = "Установите количество последних врагов, которым был нанесён урон, для отслеживания в настройке «Показывать только последних врагов». Слишком низкое значение может вызвать мерцание, так как эффекты длительного урона всё ещё считаются уроном игрока.",
		["zh-cn"] = "设置追踪的最近伤害敌人数量，过低可能导致闪烁。",
	},
	hb_text_show_health = {
		en = "Show current health on healthbar?",
		ru = "Показывать текущее здоровье на полоске?",
		["zh-cn"] = "显示当前血量数值",
	},
	hb_text_show_damage_tooltip = {
		en = "Toggles a text-based indicator near the healthbar showing the current health and max health.",
		ru = "Включает текстовый индикатор рядом с полоской здоровья, показывающий текущее и максимальное здоровье.",
		["zh-cn"] = "在血条旁显示当前/最大血量。",
	},
	hb_text_show_damage = {
		en = "Show current damage next to health?",
		ru = "Показывать текущий урон рядом со здоровьем?",
		["zh-cn"] = "显示伤害数值",
	},
	hb_text_show_damage_tooltip = {
		en = "Toggles a text-based indicator alongside the current/max health displaying current damage received.",
		ru = "Включает текстовый индикатор рядом с текущим/максимальным здоровьем, показывающий полученный урон.",
		["zh-cn"] = "在血量旁显示已承受伤害。",
	},
	hb_damage_number_types = {
		en = "Damage type",
		ru = "Тип урона",
		["zh-cn"] = "伤害数字样式",
	},
	hb_damage_number_types_tooltip = {
		en = "Options for the varying forms of damage numbers.\n\nTry them out in the range to see which one suits you best!",
		ru = "Варианты отображения цифр урона. Попробуйте их в Мясорубке, чтобы выбрать подходящий!",
		["zh-cn"] = "选择伤害数字显示样式，可在靶场测试效果。",
	},
	hb_show_armour_types = {
		en = "Show armour type",
		ru = "Показывать тип брони",
		["zh-cn"] = "显示护甲类型",
	},
	hb_show_armour_types_tooltip = {
		en = "Toggles a text-based indicator near the healthbar showing the type of armour you hit when damaging enemies.\n\nCan be useful to see what weapons to use.",
		ru = "Включает текстовый индикатор рядом с полоской здоровья, показывающий тип брони, по которой вы нанесли урон. Полезно для выбора оружия.",
		["zh-cn"] = "显示攻击命中的护甲类型，便于选择对应武器。",
	},
	hb_frame = {
		en = "Healthbar background frame",
		ru = "Фоновая рамка полоски здоровья",
		["zh-cn"] = "血条背景框",
	},
	hb_frame_tooltip = {
		en = "A section of frames that are used as a background for the healthbars.\n\nTry them out to see the difference.",
		ru = "Набор рамок, используемых в качестве фона для полосок здоровья. Попробуйте их, чтобы увидеть разницу.",
		["zh-cn"] = "选择血条背景框样式，可切换查看效果。",
	},
	hb_size_width = {
		en = "Healthbar width",
		ru = "Ширина полоски здоровья",
		["zh-cn"] = "血条宽度",
	},
	hb_size_width_tooltip = {
		en = "The max width of the healthbar.\n\nThe information scales with this too, so try different sizes to see what suits you best.",
		ru = "Максимальная ширина полоски здоровья. Информация также масштабируется, поэтому попробуйте разные размеры.",
		["zh-cn"] = "血条最大宽度，文本会随宽度自动适配。",
	},
	hb_size_height = {
		en = "Healthbar height",
		ru = "Высота полоски здоровья",
		["zh-cn"] = "血条高度",
	},
	hb_size_height_tooltip = {
		en = "The max height of the healthbar.\n\nThe information scales with this too, so try different sizes to see what suits you best.",
		ru = "Максимальная высота полоски здоровья. Информация также масштабируется, поэтому попробуйте разные размеры.",
		["zh-cn"] = "血条最大高度，文本会随高度自动适配。",
	},
	damage_number_duration = {
		en = "Duration to show numbers",
		ru = "Длительность отображения цифр",
		["zh-cn"] = "伤害数字显示时长",
	},
	damage_number_duration_tooltip = {
		en = "Set a duration for damage numbers to show for.\n\nThe numbers will fade out after this amount of time.",
		ru = "Установите длительность отображения цифр урона. Цифры будут исчезать по истечении этого времени.",
		["zh-cn"] = "设置伤害数字的显示时长，超时后淡出。",
	},
	hb_ghostbar_opacity = {
		en = "Ghostbar opacity",
		ru = "Прозрачность призрачной полосы",
		["zh-cn"] = "延迟血条透明度",
	},
	hb_ghostbar_opacity_tooltip = {
		en = "Adjust the opacity of the ghostbar. 0 = transparent, 1 = opaque.",
		ru = "Настройте прозрачность призрачной полосы. 0 = прозрачная, 1 = непрозрачная.",
		["zh-cn"] = "调整延迟伤害条的透明度，0=全透明，1=不透明。",
	},
	hb_toggle_ghostbar_colour = {
		en = "Ghostbar uses colour?",
		ru = "Призрачная полоса использует цвет?",
		["zh-cn"] = "延迟血条使用彩色？",
	},
	hb_toggle_ghostbar_colour_tooltip = {
		en = "Should the ghostbar use the colour of the healthbar of the enemy?\n\nIf disabled, the ghostbar will use the custom colour below.",
		ru = "Должна ли призрачная полоса использовать цвет полоски здоровья врага? Если отключено, используется настроенный цвет ниже.",
		["zh-cn"] = "延迟血条使用敌人血条颜色，关闭则使用下方自定义颜色。",
	},
	hb_ghostbar_colour = {
		en = "Ghostbar colour",
		ru = "Цвет призрачной полосы",
		["zh-cn"] = "延迟血条颜色",
	},
	hb_ghostbar_colour_R = {
		en = "Ghostbar Colour: Red",
		ru = "Цвет призрачной полосы: Красный",
		["zh-cn"] = "延迟血条颜色：红",
	},
	hb_ghostbar_colour_G = {
		en = "Ghostbar Colour: Green",
		ru = "Цвет призрачной полосы: Зелёный",
		["zh-cn"] = "延迟血条颜色：绿",
	},
	hb_ghostbar_colour_B = {
		en = "Ghostbar Colour: Blue",
		ru = "Цвет призрачной полосы: Синий",
		["zh-cn"] = "延迟血条颜色：蓝",
	},
	hb_ghostbar_colour_tooltip = {
		en = "The colour of the ghostbar when it is not using the enemy healthbar colour.\n\nValues go between 0 and 255, with 255 being the most intense and 0 being none at all.",
		ru = "Цвет призрачной полосы, когда она не использует цвет полоски здоровья врага.\n\nЗначения от 0 до 255, где 255 — максимальная интенсивность, 0 — отсутствие цвета.",
		["zh-cn"] = "延迟血条不使用敌人血条颜色时的自定义颜色，数值0~255。",
	},
	hb_ghostbar_speed = {
		en = "Ghostbar speed",
		ru = "Скорость призрачной полосы",
		["zh-cn"] = "延迟血条速度",
	},
	hb_ghostbar_speed_tooltip = {
		en = "How fast the ghostbar moves/shrinks after taking damage.\n\nHigher = faster, 1 = default.",
		ru = "Как быстро призрачная полоса движется/сжимается после получения урона.\n\nБольше = быстрее, 1 = по умолчанию.",
		["zh-cn"] = "延迟血条收缩的速度。数值越高越快，1为默认。",
	},
	damage_number_crit_colour = {
		en = "Crit damage colour",
		ru = "Цвет критического урона",
		["zh-cn"] = "暴击伤害颜色",
	},
	damage_number_crit_colour_R = {
		en = "Crit Colour: Red",
		ru = "Цвет критического урона: Красный",
		["zh-cn"] = "暴击颜色：红",
	},
	damage_number_crit_colour_G = {
		en = "Crit Colour: Green",
		ru = "Цвет критического урона: Зелёный",
		["zh-cn"] = "暴击颜色：绿",
	},
	damage_number_crit_colour_B = {
		en = "Crit Colour: Blue",
		ru = "Цвет критического урона: Синий",
		["zh-cn"] = "暴击颜色：蓝",
	},
	damage_number_crit_colour_tooltip = {
		en = "Adjust the colour for critical hit damage numbers.\n\nValues go between 0 and 255, with 255 being the most intense and 0 being none at all.",
		ru = "Настройте цвет цифр критического урона. Значения от 0 до 255, где 255 — максимальная интенсивность, 0 — отсутствие цвета.",
		["zh-cn"] = "设置暴击伤害数字的颜色，数值0~255。",
	},
	damage_number_weakspot_colour = {
		en = "Weakspot damage colour",
		ru = "Цвет урона по уязвимому месту",
		["zh-cn"] = "弱点伤害颜色",
	},
	damage_number_weakspot_colour_R = {
		en = "Weakspot Colour: Red",
		ru = "Цвет уязвимого места: Красный",
		["zh-cn"] = "弱点颜色：红",
	},
	damage_number_weakspot_colour_G = {
		en = "Weakspot Colour: Green",
		ru = "Цвет уязвимого места: Зелёный",
		["zh-cn"] = "弱点颜色：绿",
	},
	damage_number_weakspot_colour_B = {
		en = "Weakspot Colour: Blue",
		ru = "Цвет уязвимого места: Синий",
		["zh-cn"] = "弱点颜色：蓝",
	},
	damage_number_weakspot_colour_tooltip = {
		en = "Adjust the colour for weakspot hit damage numbers.\n\nValues go between 0 and 255, with 255 being the most intense and 0 being none at all.",
		ru = "Настройте цвет цифр урона по слабой точке. Значения от 0 до 255, где 255 — максимальная интенсивность, 0 — отсутствие цвета.",
		["zh-cn"] = "设置弱点伤害数字的颜色，数值0~255。",
	},
	readable_max_damage_numbers = {
		en = "Max numbers to show",
		ru = "Максимальное количество отображаемых цифр",
		["zh-cn"] = "最大显示数字",
	},
	readable_max_damage_numbers_tooltip = {
		en = "Set a cap for the max damage numbers to show for the Readable damage number type.",
		ru = "Установите ограничение на максимальное количество отображаемых цифр для типа «Читаемый».",
		["zh-cn"] = "设置清晰样式伤害数字的最大显示值。",
	},
	readable_damage_number_gap = {
		en = "Readable damage number gap",
		ru = "Промежуток между читаемыми цифрами урона",
		["zh-cn"] = "清晰伤害数字间距",
	},
	readable_damage_number_gap_tooltip = {
		en = "Adjusts the horizontal spacing between each Readable damage number. Higher values spread the numbers further apart.",
		ru = "Настраивает горизонтальный промежуток между каждой читаемой цифрой урона. Более высокие значения увеличивают расстояние между цифрами.",
		["zh-cn"] = "调整清晰样式伤害数字之间的水平间距。",
	},
	readable_damage_number_x_offset = {
		en = "Readable damage number X offset",
		ru = "Смещение читаемых цифр урона по горизонтали",
		["zh-cn"] = "清晰伤害数字水平偏移",
	},
	readable_damage_number_x_offset_tooltip = {
		en = "Shifts the Readable damage numbers horizontally. Positive values move them right, negative values move them left.",
		ru = "Смещает читаемые цифры урона по горизонтали. Положительные значения сдвигают вправо, отрицательные — влево.",
		["zh-cn"] = "水平移动清晰样式伤害数字。正值向右，负值向左。",
	},
	toughness_colour = {
		en = "Toughness Bar Settings",
		ru = "Настройки полоски стойкости",
		["zh-cn"] = "坚韧条设置",
	},
	toughness_enabled = {
		en = "Toggle Toughness Features",
		ru = "Включить поддержку стойкости",
		["zh-cn"] = "启用坚韧条功能",
	},
	toughness_enabled_tooltip = {
		en = "Overlays a toughness bar over the healthbar if the enemy has toughness.",
		ru = "Накладывает полоску стойкости поверх полоски здоровья, если у врага есть стойкость.",
		["zh-cn"] = "为拥有坚韧值的敌人显示坚韧条。",
	},
	toughness_colour_tooltip = {
		en = "Select a colour for the toughness bar.",
		ru = "Выберите цвет для полоски стойкости.",
		["zh-cn"] = "设置坚韧条颜色。",
	},
	vanguard_shield_bar_enable = {
		en = "Vanguard Shield Bar",
		ru = "Полоска щита авангарда",
		["zh-cn"] = "先锋盾条",
	},
	vanguard_shield_bar_enable_tooltip = {
		en = "Shows a small shield health bar directly under the healthbar of vanguard enemies.",
		ru = "Показывает маленькую полоску здоровья щита прямо под полоской здоровья авангарда.",
		["zh-cn"] = "在先锋敌人血条正下方显示小型护盾条。",
	},
	vanguard_shield_bar_colour_A = {
		en = "Shield Bar: Alpha",
		ru = "Полоска щита: Альфа",
		["zh-cn"] = "盾条：透明度",
	},
	vanguard_shield_bar_colour_R = {
		en = "Shield Bar: Red",
		ru = "Полоска щита: Красный",
		["zh-cn"] = "盾条：红",
	},
	vanguard_shield_bar_colour_G = {
		en = "Shield Bar: Green",
		ru = "Полоска щита: Зелёный",
		["zh-cn"] = "盾条：绿",
	},
	vanguard_shield_bar_colour_B = {
		en = "Shield Bar: Blue",
		ru = "Полоска щита: Синий",
		["zh-cn"] = "盾条：蓝",
	},
	vanguard_shield_bar_colour_tooltip = {
		en = "Select the ARGB colour for the vanguard shield bar.",
		ru = "Выберите цвет ARGB для полоски щита авангарда.",
		["zh-cn"] = "设置先锋盾条的ARGB颜色。",
	},
	toughness_colour_R = {
		en = "Toughness Bar: Red",
		ru = "Полоска стойкости: Красный",
		["zh-cn"] = "坚韧条：红",
	},
	toughness_colour_G = {
		en = "Toughness Bar: Green",
		ru = "Полоска стойкости: Зелёный",
		["zh-cn"] = "坚韧条：绿",
	},
	toughness_colour_B = {
		en = "Toughness Bar: Blue",
		ru = "Полоска стойкости: Синий",
		["zh-cn"] = "坚韧条：蓝",
	},
	toughness_text_enabled = {
		en = "Adjust health text to show the toughness values?",
		ru = "Настроить текст здоровья для отображения значений стойкости?",
		["zh-cn"] = "血量文本显示坚韧值",
	},
	toughness_text_enabled_tooltip = {
		en = "Swaps out the healtbar text 'health' options to their toughness, if the enemy has toughness.",
		ru = "Заменяет текст здоровья на значения стойкости, если у врага есть стойкость.",
		["zh-cn"] = "敌人拥有坚韧值时，文本显示坚韧而非血量。",
	},
	toughness_text_colour_enabled = {
		en = "Change health text to use toughness colour?",
		ru = "Изменить цвет текста здоровья на цвет стойкости?",
		["zh-cn"] = "血量文本使用坚韧颜色",
	},
	toughness_text_colour_enabled_tooltip = {
		en = "Swaps out the healtbar text 'health' colour to the toughness colour, if the enemy has toughness.",
		ru = "Заменяет цвет текста здоровья на цвет стойкости, если у врага есть стойкость.",
		["zh-cn"] = "敌人拥有坚韧值时，文本使用坚韧条颜色。",
	},
	hb_show_dps = {
		en = "Show DPS",
		ru = "Показывать УВС",
		["zh-cn"] = "显示每秒伤害",
	},
	hb_show_dps_tooltip = {
		en = "Displays a brief damage-per-second text element after you kill an enemy.\n\nUses the damage number duration as a timer for how long to display.",
		ru = "Отображает краткий текстовый элемент урона в секунду (УВС) после убийства врага. Использует длительность отображения цифр урона как таймер.",
		["zh-cn"] = "击杀敌人后短暂显示DPS，显示时长同伤害数字。",
	},
	widget_removal_delay = {
		en = "Widget removal delay",
		ru = "Задержка удаления виджета",
		["zh-cn"] = "界面移除延迟",
	},
	widget_removal_delay_tooltip = {
		en = "Keeps the full enemies improved widget (healthbar, markers and debuffs) on screen for a short time after an enemy dies, instead of removing it instantly.\n\nSet to 0 to disable. When Show DPS is enabled the widget already lingers for the damage number duration; this adds a minimum linger time on top of that.",
		ru = "Оставляет полный виджет Enemies Improved (полоса здоровья, маркеры и ослабления) на экране на короткое время после смерти врага, вместо мгновенного удаления.\n\nУстановите 0, чтобы отключить. При включённом Показывать УВС виджет и так задерживается на время отображения цифр урона; это добавляет минимальное время задержки сверх него.",
		["zh-cn"] = "敌人死亡后，让完整界面（血条、标记和减益）短暂保留，而不是立即消失。设为0即禁用。开启每秒伤害时界面本就会延长显示，此项在此基础上再叠加最短保留时间。",
	},
	damage_number_scale = {
		en = "Damage number scale",
		ru = "Масштаб цифр урона",
		["zh-cn"] = "伤害数字大小",
	},
	damage_number_scale_tooltip = {
		en = "Adjust the scale of the damage numbers. Multiplies with the global text scale too...",
		ru = "Настройте масштаб цифр урона. Также умножается на глобальный масштаб текста.",
		["zh-cn"] = "调整伤害数字缩放，会与全局文本缩放相乘。",
	},
	damage_number_y_offset = {
		en = "Damage number y offset",
		ru = "Смещение Y для цифр урона",
		["zh-cn"] = "伤害数字垂直偏移",
	},
	damage_number_y_offset_tooltip = {
		en = "Adjust the up/down position of the damage numbers. \n\nA value of 0 will be close to the top of the enemy, the higher the value, the lower the position. Only effects the floating or flashy damage numbers.",
		ru = "Настройте вертикальное положение цифр урона. Значение 0 — близко к вершине врага, чем выше значение, тем ниже положение. Влияет только на плавающие или эффектные цифры.",
		["zh-cn"] = "调整伤害数字的上下位置，仅影响浮动/炫丽样式。",
	},
	healthbar_type_icon_scale = {
		en = "Healthbar Type icon scale",
		ru = "Масштаб иконки типа на полоске здоровья",
		["zh-cn"] = "血条图标大小",
	},
	healthbar_type_icon_scale_tooltip = {
		en = "Adjust the scale of the type icon.",
		ru = "Настройте масштаб иконки типа.",
		["zh-cn"] = "调整敌人类型图标的缩放。",
	},
	healthbar_type_icon_background_shape = {
		en = "Icon background shape",
		ru = "Форма фона иконки",
		["zh-cn"] = "图标背景形状",
	},
	healthbar_type_icon_background_shape_tooltip = {
		en = "Choose the shape drawn behind the enemy type icon.",
		ru = "Выберите форму, рисуемую позади иконки типа врага.",
		["zh-cn"] = "选择敌人类型图标背后绘制的形状。",
	},
	healthbar_type_icon_offset_tooltip = {
		en = "X/Y offset of the healthbar type icon",
		ru = "Смещение по X/Y для иконки типа на полоске здоровья",
		["zh-cn"] = "类型图标的X/Y偏移",
	},
	healthbar_icon_shape_hexagon = {
		en = "Hexagon (default)",
		ru = "Шестиугольник (по умолчанию)",
		["zh-cn"] = "六边形（默认）",
	},
	healthbar_icon_shape_square = {
		en = "Square",
		ru = "Квадрат",
		["zh-cn"] = "方形",
	},
	healthbar_icon_shape_diamond = {
		en = "Diamond",
		ru = "Ромб",
		["zh-cn"] = "菱形",
	},
	healthbar_icon_shape_shield = {
		en = "Shield",
		ru = "Щит",
		["zh-cn"] = "盾形",
	},
	healthbar_icon_shape_circle = {
		en = "Circle",
		ru = "Круг",
		["zh-cn"] = "圆形",
	},
	healthbar_type_icon_background_colour_tooltip = {
		en = "Background colour of the healthbar type icon",
		ru = "Цвет фона иконки типа на полоске здоровья",
		["zh-cn"] = "血条类型图标背景颜色",
	},
	show_dn_in_range_only = {
		en = "Only show damage numbers in Meat Grinder?",
		ru = "Показывать цифры урона только в Мясорубке?",
		["zh-cn"] = "仅在靶场显示伤害数字",
	},
	show_dn_in_range_only_tooltip = {
		en = "Toggle to only show damage numbers in the Meat Grinder. Requires damage numbers to be enabled.",
		ru = "Включает отображение цифр урона только в Мясорубке. Требуется включение цифр урона.",
		["zh-cn"] = "仅在练靶场显示伤害数字，需要先启用伤害数字。",
	},
	hb_toggle_base_boss_healthbar = {
		en = "Show default boss healthbars?",
		ru = "Показывать стандартные полоски здоровья боссов?",
		["zh-cn"] = "显示原版头目血条？",
	},
	hb_toggle_base_boss_healthbar_tooltip = {
		en = "Toggles the base-game boss healthbars at the top of the screen. If disabled, the boss healthbars will be hidden.",
		ru = "Включает/отключает стандартные полоски здоровья боссов в верхней части экрана. При отключении они скрываются.",
		["zh-cn"] = "开启或关闭游戏原生屏幕顶部的头目血条，关闭后原版头目血条会隐藏。",
	},
	hb_boss_use_ei_colours = {
		en = "Colour boss healthbars with EI colours?",
		ru = "Окрашивать полоски здоровья боссов цветами EI?",
		["zh-cn"] = "用 EI 颜色显示头目血条？",
	},
	hb_boss_use_ei_colours_tooltip = {
		en = "Uses the same enemy-type healthbar colours as Enemies Improved for the base-game boss healthbars at the top of the screen.",
		ru = "Использует те же цвета полосок здоровья по типам врагов, что и Enemies Improved, для стандартных полосок здоровья боссов в верхней части экрана.",
		["zh-cn"] = "屏幕顶部的原版头目血条使用与 Enemies Improved 相同的敌人类型颜色。",
	},
	hb_endcaps_enabled = {
		en = "Toggle endcaps on healthbars?",
		ru = "Включить концевые заглушки на полосках здоровья?",
		["zh-cn"] = "启用血条末端标记？",
	},
	hb_endcaps_enabled_tooltip = {
		en = "Toggles a small white rectangle at the end of the current health/toughness to help distinguish current health against the background.",
		ru = "Включает небольшой белый прямоугольник в конце текущего здоровья/стойкости, чтобы помочь отличить текущее значение на фоне.",
		["zh-cn"] = "在当前血量和坚韧条末端添加白色短标记，便于在复杂背景下看清剩余数值边界。",
	},
	toughness_electric = {
		en = "Toggle 'lightning' effect on toughness bar?",
		ru = "Включить эффект «молнии» на полоске стойкости?",
		["zh-cn"] = "开启坚韧条闪电特效？",
	},
	toughness_electric_tooltip = {
		en = "Toggles a lightning effect that is overlayed on the current toughness bar.",
		ru = "Включает эффект молнии, накладываемый на текущую полоску стойкости.",
		["zh-cn"] = "给坚韧进度条添加一层闪电动态特效。",
	},
	healthbar_colour_preset = {
		en = "Healthbar Colour Preset",
		ru = "Пресет цветов полоски здоровья",
		["zh-cn"] = "血条配色预设",
	},
	healthbar_colour_preset_tooltip = {
		en = "Pick a preset to apply to all enemy healthbars. Note that the individual overrides will override this.\n\nWARNING: This WILL reset your group overrides to these colours.",
		ru = "Выберите пресет для применения ко всем поло��к��м здоровья врагов. Индивидуальные пе��ео��ре��ел��ни�� имеют п��иоритет. ВНИМАНИЕ: это сбросит ваши групповые настройки на эти цвета.",
		["zh-cn"] = "选择一套配色应用到全部敌人血条，单独敌人的自定义设置优先级高于该预设。\n警告：执行后会重置所有敌人分组的自定义颜色。",
	},
	red = {
		en = "Full Red",
		ru = "Полностью красный",
		["zh-cn"] = "全红色",
	},
	colourful = {
		en = "Colourful (Enemy Type Dependent)",
		ru = "Цветной (зависит от типа врага)",
		["zh-cn"] = "彩色模式（按敌人类型区分）",
	},
})

-- Debuff settings
table.insert(localisations_to_add, {
	debuff_settings = {
		en = "{#color(" .. colours.title .. ")}Debuffs{#reset()}",
		ru = "{#color(" .. colours.title .. ")}Ослабления{#reset()}",
		["zh-cn"] = "{#color(" .. colours.title .. ")}减益效果{#reset()}",
	},
	debuff_enable = {
		en = "Enable debuffs (Global)",
		ru = "Включить ослабления (глобально)",
		["zh-cn"] = "启用减益（全局）",
	},
	debuff_enable_tooltip = {
		en = "Global toggle for debuff display.\n\nDebuffs are grouped into two categories, Damage over Time (DoT) and Utility. DoT debuffs are displayed upwards, whereas utility debuffs display downwards.\n\nDoT debuffs include things like bleeding, fire, electricity. Whereas utility includes rending, talent debuffs etc.",
		ru = "Глобальное включение отображения ослаблений. Ослабления делятся на две категории: урон с течением времени (УСТВ) и полезные. УСТВ отображаются вверх, а полезные — вниз. УСТВ включают кровотечение, огонь, электричество. Полезные — пробивание, ослабления от талантов и т.д.",
		["zh-cn"] = "全局开关减益显示。\n减益分为持续伤害（向上显示）和功能减益（向下显示）。\n持续伤害：流血、燃烧、触电；功能减益：脆弱、增伤、虚弱等。",
	},
	debuff_dot_enable = {
		en = "Enable Damage-Over-Time debuffs",
		ru = "Включить ослабления с уроном с течением времени",
		["zh-cn"] = "显示持续伤害减益",
	},
	debuff_dot_enable_tooltip = {
		en = "DoT debuffs are displayed upwards and include things like bleeding, fire, electricity.",
		ru = "Ослабления урона с течением времени (УСТВ) отображаются вверх и включают кровотечение, огонь, электричество.",
		["zh-cn"] = "流血、燃烧、触电等持续伤害效果向上显示。",
	},
	debuff_utility_enable = {
		en = "Enable Utility debuffs",
		ru = "Включить полезные ослабления",
		["zh-cn"] = "显示功能减益",
	},
	debuff_utility_enable_tooltip = {
		en = "Utility debuffs are displayed downwards and include things like rending, damage increases, weakening.",
		ru = "Полезные ослабления отображаются вниз и включают пробивание, увеличение урона, ослабление.",
		["zh-cn"] = "脆弱、增伤、虚弱等功能效果向下显示。",
	},
	debuff_buffs_enable = {
		en = "Enable enemy buffs",
		ru = "Включить положительные эффекты врагов",
		["zh-cn"] = "显示敌人增益",
	},
	debuff_buffs_enable_tooltip = {
		en = "Shows active positive enemy buffs, such as empowered, stimmed, bolstered, corrupted and enraged effects.",
		ru = "Показывает активные положительные эффекты врагов, такие как усиление, стимуляция, поддержка, порча и ярость.",
		["zh-cn"] = "显示敌人身上的正面增益，例如强化、兴奋剂、鼓舞、腐化和狂暴效果。",
	},
	debuff_keyword_enable = {
		en = "Enable keyword state debuffs",
		ru = "Включить ослабления состояний по ключевым словам",
		["zh-cn"] = "显示状态减益",
	},
	debuff_keyword_enable_tooltip = {
		en = "State debuffs detected from buff keywords, such as bleeding, electrocuted and burning.",
		ru = "Ослабления состояний, определяемые по ключевым словам баффов, например, кровотечение, электрошок и горение.",
		["zh-cn"] = "通过关键字检测的状态减益，如流血、触电和燃烧。",
	},
	split_debuff_types = {
		en = "Split DoT and Utility debuffs?",
		ru = "Разделять УСТВ и полезные ослабления?",
		["zh-cn"] = "分离持续伤害与功能型减益？",
	},
	split_debuff_types_tooltip = {
		en = "Choose to split the damage-over-time and utility debuffs into two different groups, or to keep them together as one group.",
		ru = "Выберите, разделять ли ослабления урона с течением времени (УСТВ) и полезные на две разные группы, или объединить их в одну.",
		["zh-cn"] = "选择将持续伤害减益与功能型减益分为两组，或合并为一组显示。",
	},
	debuff_names = {
		en = "Show Debuff Names",
		ru = "Показывать названия ослаблений",
		["zh-cn"] = "显示减益名称",
	},
	debuff_names_tooltip = {
		en = "Toggles a text display of different debuffs applied to enemies.",
		ru = "Включает текстовое отображение различных ослаблений, наложенных на врагов.",
		["zh-cn"] = "显示敌人身上的减益效果文本。",
	},
	debuff_group_by = {
		en = "Group debuffs by",
		ru = "Группировать ослабления по",
		["zh-cn"] = "减益分组依据",
	},
	debuff_group_by_tooltip = {
		en = "Type groups debuffs by their existing debuff type and icon. Applied Stats groups debuffs that modify the same stats together.",
		ru = "Тип группирует ослабления по их типу и иконке. Применённые статы объединяет ослабления, которые изменяют одинаковые характеристики.",
		["zh-cn"] = "类型：按现有减益类型和图标分组。应用属性：将修改相同属性的减益合并分组。",
	},
	debuff_group_by_type = {
		en = "Type",
		ru = "Тип",
		["zh-cn"] = "类型",
	},
	debuff_group_by_applied_stats = {
		en = "Applied Stats",
		ru = "Применённые статы",
		["zh-cn"] = "应用属性",
	},
	debuffs_abrv = {
		en = "Debuff name display",
		ru = "Отображение названий ослаблений",
		["zh-cn"] = "减益名称显示",
	},
	debuffs_abrv_tooltip = {
		en = "Full names: Show the full localized name. \nText abbreviation: Use a short effect name when available. \nStats only: Show the applied stat modifiers (e.g. 'D+10%%' or 'A+10%%, D+15%%')",
		ru = "Полные названия показывают полное локализованное имя. Сокращённый текст использует короткое название эффекта, если оно есть. Только статы показывают применённые изменения характеристик, например «D+10%%» или «A+10%%, D+15%%». У ослаблений без статов показывается короткий код вместо полного названия.",
		["zh-cn"] = "完整名称：显示完整本地化名称。文本缩写：可用时显示简短效果名。仅属性：显示应用的具体属性变化，例如“D+10%%”或“A+10%%, D+15%%”。无属性的减益会显示短代码而不是完整名称。",
	},
	debuffs_abrv_off = {
		en = "Full names",
		ru = "Полные названия",
		["zh-cn"] = "完整名称",
	},
	debuffs_abrv_text = {
		en = "Text abbreviation",
		ru = "Сокращённый текст",
		["zh-cn"] = "文本缩写",
	},
	debuffs_abrv_stats = {
		en = "Stats only",
		ru = "Только статы",
		["zh-cn"] = "仅属性",
	},
	debuffs_combine = {
		en = "Combine similar debuffs?",
		ru = "Объединять похожие ослабления?",
		["zh-cn"] = "合并同类减益",
	},
	debuffs_combine_tooltip = {
		en = "Should multiple debuffs that apply a similar effect be combined into one entry?\nFor example, if enabled, multiple '+ Damage Taken' debuffs applied via different sources would combine into one value.",
		ru = "Объединять ли несколько ослаблений с одинаковым эффектом в одну запись? Например, при включении несколько ослаблений «+ Урон» от разных источников объединятся в одно значение.",
		["zh-cn"] = "多个同类增伤/减益合并显示为一个数值。",
	},
	debuff_names_fade = {
		en = "Fade out debuffs",
		ru = "Затухание ослаблений",
		["zh-cn"] = "减益自动��出",
	},
	debuff_names_fade_tooltip = {
		en = "Toggles fading out of the text-based debuff names after a short delay.\n\nIf this is disabled, debuff names will always show when applied.",
		ru = "Включает затухание текстовых ��а��ваний ослаблений после короткой задержки. При отключении названия всегда видны.",
		["zh-cn"] = "减益效果短暂显示后自动消失，关闭则持续显示。",
	},
	debuff_names_list = {
		en = "Combine names into one list",
		ru = "Объединить названия в один список",
		["zh-cn"] = "合并名称为一个列表",
	},
	debuff_names_list_tooltip = {
		en = "Shows all debuff names together in a single comma-separated list instead of separate rows.\nRequires text abbreviation or stats-only names, with stacks, icons and the duration ring disabled.",
		ru = "Показывает все названия ослаблений в одном списке через запятую вместо отдельных строк.\nТребует сокращённых названий или только статов, а также отключённых стаков, иконок и кольца длительности.",
		["zh-cn"] = "将所有减益名称合并为一个逗号分隔的列表，而不是逐行显示。\n需要启用文本缩写或仅属性模式，并关闭层数、图标和持续时间圆环。",
	},
	debuff_show_on_body = {
		en = "Show debuffs on body of enemy?",
		ru = "Показывать ослабления на теле врага?",
		["zh-cn"] = "减益显示在敌人身上",
	},
	debuff_type_show_on_body_override = {
		en = "Override show debuffs on body of enemy?",
		ru = "Переопределить показ ослаблений на теле врага?",
		["zh-cn"] = "减益显示在敌人身上",
	},
	debuff_individual_show_on_body_override = {
		en = "Override show debuffs on body of enemy?",
		ru = "Переопределить показ ослаблений на теле врага?",
		["zh-cn"] = "减益显示在敌人身上",
	},
	debuff_show_on_body_tooltip = {
		en = "Toggles positioning of the debuff tracker.\n\nIf enabled, the debuffs will be displays in the middle of the enemy model, allowing for easier tracking - but may get in the way.\n\nIf disabled, the debuffs will be placed alongside the healthbar above the head of the enemy.\n\nThe overrides in group/individual overrides tab will force enable this setting for your specific enemies. So disable the global option for those to work.",
		ru = "Включает позиционирование метки ослаблений. При включении ослабления отображаются в центре модели врага, что облегчает отслеживание, но может мешать. При отключении ослабления отображаются рядом с полоской здоровья над головой врага. Переопределения на вкладке групповых/индивидуальных настроек принудительно включают эту опцию для конкретных врагов, поэтому отключите глобальную опцию, чтобы они работали.",
		["zh-cn"] = "开启：减益显示在敌人身体中央；关闭：显示在头顶血条旁。",
	},
	debuff_horde_global_enable = {
		en = "Enable debuffs for horde enemies?",
		ru = "Включить ослабления для орды врагов?",
		["zh-cn"] = "尸潮怪显示减益",
	},
	debuff_horde_global_enable_tooltip = {
		en = "Toggle to show debuffs for horde enemies.\nWarning: This can have a hit to performance if staring directly at a large group of horde enemies.",
		ru = "Включает отображение ослаблений для орды врагов. Внимание: может снизить производительность при взгляде на большую группу орды врагов.",
		["zh-cn"] = "为尸潮小怪显示减益效果。",
	},
	debuff_toggles = {
		en = "Choose a debuff to toggle",
		ru = "Выберите ослабление для переключения",
		["zh-cn"] = "选择要开关的减益",
	},
	debuff_toggles_tooltip = {
		en = "Pick a debuff here to be able to toggle it on or off in the option below.",
		ru = "Выберите ослабление здесь, чтобы иметь возможность включить или отключить его в опции ниже.",
		["zh-cn"] = "选择一个减益，在下方选项中开启或关闭。",
	},
	debuff_selected_enable = {
		en = "Selected debuff toggle",
		ru = "Переключение выбранного ослабления",
		["zh-cn"] = "选中减益开关",
	},
	debuff_selected_enable_tooltip = {
		en = "Toggle the selected debuff on or off.",
		ru = "Включите или отключите выбранное ослабление.",
		["zh-cn"] = "开启或关闭选中的减益效果。",
	},
	debuff_icons = {
		en = "Toggle Debuff Icons",
		ru = "Включить иконки ослаблений",
		["zh-cn"] = "显示减益图标",
	},
	debuff_icons_tooltip = {
		en = "Decide whether to show the debuff icons or not.",
		ru = "Решите, показывать ли иконки ослаблений.",
		["zh-cn"] = "选择是否显示减益效果图标。",
	},
	debuff_duration_ring = {
		en = "Toggle Debuff Duration Ring",
		ru = "Включить кольцо длительности ослаблений",
		["zh-cn"] = "显示减益持续时间环",
	},
	debuff_duration_ring_tooltip = {
		en = "Draw a ring that empties anti-clockwise as the debuff runs out. Debuffs with a known timer count down; persistent debuffs keep a full ring. When debuff icons are disabled, the ring is drawn around the stack number instead.",
		ru = "Рисует кольцо, которое опустошается против часовой стрелки по мере окончания эффекта. Ослабления с известным таймером отсчитываются; постоянные ослабления сохраняют полное кольцо. Если иконки ослаблений отключены, кольцо рисуется вокруг числа слоёв.",
		["zh-cn"] = "绘制一个随时间逆时针减少的圆环。有已知计时的减益会倒计时；持续减益保持完整圆环。关闭减益图标时，圆环会绘制在层数周围。",
	},
	debuff_duration_ring_thickness = {
		en = "Duration Ring Thickness",
		ru = "Толщина кольца длительности",
		["zh-cn"] = "持续时间环厚度",
	},
	debuff_duration_ring_thickness_tooltip = {
		en = "Controls the thickness of the duration ring. The outer edge stays in place while the inner edge grows; at 1.00 it becomes a full pie.",
		ru = "Управляет толщиной кольца длительности. Внешний край остаётся на месте, а внутренний растёт; при 1.00 кольцо становится полным сектором.",
		["zh-cn"] = "控制持续时间环的厚度。外缘保持不动，内缘向内扩展；设为 1.00 时变为完整的扇形。",
	},
	debuff_duration_ring_size = {
		en = "Duration Ring Size",
		ru = "Размер кольца длительности",
		["zh-cn"] = "持续时间环大小",
	},
	debuff_duration_ring_size_tooltip = {
		en = "Increases the radius of the duration ring around the icon or stack number.",
		ru = "Увеличивает радиус кольца длительности вокруг иконки или числа слоёв.",
		["zh-cn"] = "增大图标或层数周围持续时间环的半径。",
	},
	debuff_duration_ring_colour_mode = {
		en = "Duration Ring Colour Mode",
		ru = "Цвет кольца длительности",
		["zh-cn"] = "持续时间环颜色",
	},
	debuff_duration_ring_colour_rgb = {
		en = "Duration Ring Colour",
		ru = "Цвет кольца длительности",
		["zh-cn"] = "持续时间环颜色",
	},
	debuff_duration_ring_colour_mode_tooltip = {
		en = "Choose whether the duration ring follows the debuff icon colour or uses your own custom colour.",
		ru = "Выберите, будет ли кольцо ��лит��льности следовать цвету иконки ослабления или использовать ваш собственный цвет.",
		["zh-cn"] = "选择持续时间环跟随减益图标颜色，或使用自定义颜色。",
	},
	ring_colour_mode_icon = {
		en = "Follow icon colour",
		ru = "Как у иконки",
		["zh-cn"] = "跟随图标颜色",
	},
	ring_colour_mode_custom = {
		en = "Specify colour",
		ru = "Указать цвет",
		["zh-cn"] = "指定颜色",
	},
	debuff_duration_ring_colour_A = {
		en = "Duration Ring Alpha",
		ru = "Прозрачность кольца длительности",
		["zh-cn"] = "持续时间环透明度",
	},
	debuff_duration_ring_colour_R = {
		en = "Duration Ring Red",
		ru = "Красный канал кольца длительности",
		["zh-cn"] = "持续时间环红色",
	},
	debuff_duration_ring_colour_G = {
		en = "Duration Ring Green",
		ru = "Зелёный канал кольца длительности",
		["zh-cn"] = "持续时间环绿色",
	},
	debuff_duration_ring_colour_B = {
		en = "Duration Ring Blue",
		ru = "Синий канал кольца длительности",
		["zh-cn"] = "持续时间环蓝色",
	},
	debuff_duration_ring_colour_tooltip = {
		en = "Used when the duration ring colour is set to 'Specify colour'. Alpha controls opacity.",
		ru = "Используется, когда цвет кольца длительности установлен на «Указать цвет». Альфа управляет прозрачностью.",
		["zh-cn"] = "当持续时间环颜色设置为“指定颜色”时使用，Alpha 控制透明度。",
	},
	debuff_stacks_icon_colour = {
		en = "Debuff Stacks use Icon Colour?",
		ru = "Количество ослаблений использует цвет иконки?",
		["zh-cn"] = "层数使用图标颜色",
	},
	debuff_stacks_icon_colour_tooltip = {
		en = "Decide whether to use the debuff icon category colour on the stack/percentage display?",
		ru = "Использовать ли цвет категории иконки ослабления для отображения количества/процента?",
		["zh-cn"] = "减益层数/百分比使用图标分类颜色。",
	},

	debuff_group_colour = {
		en = "Debuff Overrides",
		ru = "Переопределения ослаблений",
		["zh-cn"] = "减益分组颜色覆盖",
	},
	debuff_group_selected = {
		en = "Debuff",
		ru = "Ослабление",
		["zh-cn"] = "减益分组",
	},
	debuff_group_selected_tooltip = {
		en = "Select a debuff group to adjust settings for.",
		ru = "Выберите группу ослаблений для настройки.",
		["zh-cn"] = "选择一个减益分组进行设置。",
	},
	debuff_group_colour_R = {
		en = "Debuff Icon Colour: Red",
		ru = "Цвет иконки ослаблений: Красный",
		["zh-cn"] = "减益图标：红",
	},
	debuff_group_colour_G = {
		en = "Debuff Icon Colour: Green",
		ru = "Цвет иконки ослаблений: Зелёный",
		["zh-cn"] = "减益图标：绿",
	},
	debuff_group_colour_B = {
		en = "Debuff Icon Colour: Blue",
		ru = "Цвет иконки ослаблений: Синий",
		["zh-cn"] = "减益图标：蓝",
	},
	debuff_group_colour_tooltip = {
		en = "Adjust the colour of the chosen debuff group above.\n\nValues go between 0 and 255, with 255 being the most intense and 0 being none at all.",
		ru = "Настройте цвет выбранной группы ослаблений выше. Значения от 0 до 255, где 255 — максимальная интенсивность, 0 — отсутствие цвета.",
		["zh-cn"] = "调整所选减益分组的图标颜色，数值0~255。",
	},
	debuff_max_stacks_colour = {
		en = "Debuff Max Stacks Settings",
		ru = "Настройки максимального количества ослаблений",
		["zh-cn"] = "减益最大层数设置",
	},
	debuff_max_stacks_colour_tooltip = {
		en = "Adjust the colour of the stack text when at max stacks.\n\nValues go between 0 and 255, with 255 being the most intense and 0 being none at all.",
		ru = "Настройте цвет текста количества при достижении максимума. Значения от 0 до 255.",
		["zh-cn"] = "设置减益达到最大层数时的文字颜色。",
	},
	debuff_max_stacks_scale = {
		en = "Increase text scale?",
		ru = "Увеличить масштаб текста?",
		["zh-cn"] = "放大层数文本",
	},
	debuff_max_stacks_scale_tooltip = {
		en = "Increases the scale of the text for stacks that are at their max stacks value.",
		ru = "Увеличивает масштаб текста для количества, достигшего максимального значения.",
		["zh-cn"] = "最大层数时放大文本显示。",
	},
	debuff_max_stacks_colour_toggle = {
		en = "Toggle max stacks colour?",
		ru = "Включить цвет максимального количества?",
		["zh-cn"] = "启用最大层数颜色",
	},
	debuff_max_stacks_colour_toggle_tooltip = {
		en = "Toggle to adjust the colour of the stacks when at max stacks.",
		ru = "Включите, чтобы настроить цвет количества при достижении максимума.",
		["zh-cn"] = "开启后最大层数使用自定义颜色。",
	},
	debuff_max_stacks_colour_R = {
		en = "Debuff Max Stacks Colour: Red",
		ru = "Цвет стака ослаблений: Красный",
		["zh-cn"] = "最大层数：红",
	},
	debuff_max_stacks_colour_G = {
		en = "Debuff Max Stacks Colour: Green",
		ru = "Цвет стака ослаблений: Зелёный",
		["zh-cn"] = "最大层数：绿",
	},
	debuff_max_stacks_colour_B = {
		en = "Debuff Max Stacks Colour: Blue",
		ru = "Цвет стака ослаблений: Синий",
		["zh-cn"] = "最大层数：蓝",
	},
	debuff_x_offset = {
		en = "Debuffs X offset scale",
		ru = "Смещение по X для ослаблений",
		["zh-cn"] = "减益水平偏移",
	},
	debuff_x_offset_tooltip = {
		en = "Adjust the left + right position of the debuffs. A lower value moves right, a higher value moves left. Adjust to your liking, or to fit to your widget config.",
		ru = "Настройте горизонтальное положение ослаблений. Меньшее значение смещает вправо, большее — влево.",
		["zh-cn"] = "调整减益的左右位置，数值小右移，大左移。",
	},
	debuff_y_offset = {
		en = "Debuffs Y offset scale",
		ru = "Смещение по Y для ослаблений",
		["zh-cn"] = "减益垂直偏移",
	},
	debuff_y_offset_tooltip = {
		en = "Adjust the up + down position of the debuffs.\n\nAdjust to your liking, or to fit to your widget config. Can have a different effect depending on your other settings, so just play around a bit :)",
		ru = "Настройте вертикальное положение ослаблений. Может по-разному влиять �� зависимости от других настроек, так что просто поэкспериментируйте :)",
		["zh-cn"] = "调整减益的上下位置，仅在显示在身体上时生效。",
	},
	debuff_gap_name_icon_offset = {
		en = "Adjust the gap between the Name and Icon",
		ru = "Настройте промежуток между названием и иконкой",
		["zh-cn"] = "名称与图标间距",
	},
	debuff_gap_name_icon_offset_tooltip = {
		en = "Adjust the size of the gap between the debuff names and debuff icons. A lower value will be tighter together, a higher value will be further away. Adjust to your liking, or to fit to your widget config.",
		ru = "Настройте размер промежутка между названиями и иконками ослаблений.",
		["zh-cn"] = "调整减益名称与图标之间的距离。",
	},
	debuff_gap_icon_stack_offset = {
		en = "Adjust the gap between the Icon and Stacks",
		ru = "Настройте промежуток между иконкой и количеством",
		["zh-cn"] = "图标与层数间距",
	},
	debuff_gap_icon_stack_offset_tooltip = {
		en = "Adjust the size of the gap between the debuff icon and debuff stacks. A lower value will be tighter together, a higher value will be further away. Adjust to your liking, or to fit to your widget config.",
		ru = "Настройте размер промежутка между иконкой ослабления и его количеством.",
		["zh-cn"] = "调整减益图标与层数之间的距离。",
	},
	debuff_stacks_show_x = {
		en = "Show 'X' on stacks?",
		ru = "Показывать 'X' перед количеством?",
		["zh-cn"] = "层数显示X",
	},
	debuff_stacks_enable = {
		en = "Show debuff stack count?",
		ru = "Показывать количество слоёв ослабления?",
		["zh-cn"] = "显示减益层数？",
	},
	debuff_stacks_enable_tooltip = {
		en = "Toggle the debuff stack count display (for example 'x 4'). Disabling this hides stack count text, but the duration ring keeps showing.",
		ru = "Переключает отображение количества слоёв ослабления (например, «x 4»). При отключении текст количества скрывается, но кольцо длительности продолжает отображаться.",
		["zh-cn"] = "开关减益层数显示（例如“x 4”）。关闭后会隐藏层数文字，但持续时间环仍然显示。",
	},
	debuff_stacks_percentage_enable = {
		en = "Show debuff percentage?",
		ru = "Показывать процент ослабления?",
		["zh-cn"] = "显示减益百分比？",
	},
	debuff_stacks_percentage_enable_tooltip = {
		en = "Toggle the debuff percentage display. Disabling this hides percentage text, but the duration ring keeps showing.",
		ru = "Переключает отображение процентов ослабления. При отключении текст процентов скрывается, но кольцо длительности продолжает отображаться.",
		["zh-cn"] = "开关减益百分比显示。关闭后会隐藏百分比文字，但持续时间环仍然显示。",
	},
	debuff_stacks_show_x_tooltip = {
		en = "Toggle to show the 'X' on the debuff stacks, meaning the multiplier. If disabled, will just show the number.",
		ru = "Показывать 'X' перед количеством ослаблений, обозначая множитель. При отключении показывается только число.",
		["zh-cn"] = "层数前显示X（如X3），关闭则只显示数字。",
	},
	debuff_stacks_show_x_space = {
		en = "Add a space after 'X' on stacks?",
		ru = "Добавить пробел после 'X'?",
		["zh-cn"] = "X后添加空格",
	},
	debuff_stacks_show_x_space_tooltip = {
		en = "Toggle to add a space between the 'X' and the stack counter on the debuff stacks, meaning the multiplier. If disabled, there will be no space.",
		ru = "Добавляет пробел между 'X' и числом. При отключении пробела нет.",
		["zh-cn"] = "在X和数字之间添加空格。",
	},
	debuff_icon_scale = {
		en = "Debuff Icon Scale",
		ru = "Масштаб иконок ослаблений",
		["zh-cn"] = "减益图标大小",
	},
	debuff_icon_scale_tooltip = {
		en = "Adjust the scale of the debuff icons. A lower value will be smaller, a higher value will be bigger. Adjust to your liking, or to fit to your widget config.",
		ru = "Настройте масштаб иконок ослаблений.",
		["zh-cn"] = "调整减益图标的缩放大小。",
	},
	debuff_stack_on_icon = {
		en = "Show stacks on icon?",
		ru = "Показывать количество на иконке?",
		["zh-cn"] = "层数显示在图标上",
	},
	debuff_stack_on_icon_tooltip = {
		en = "Toggle to move the stacks on top of the debuff icon.",
		ru = "Пе��емещает количество поверх иконки ослабления.",
		["zh-cn"] = "将层数数字显��在减益图标上方。",
	},
	debuff_gap_padding_scale = {
		en = "Row padding scale",
		ru = "Масштаб отступов между рядами",
		["zh-cn"] = "行间距缩放",
	},
	debuff_gap_padding_scale_tooltip = {
		en = "Adjust the padding gap between the rows of debuffs. A lower value will make the rows tighter together, a higher number will make them move apart.",
		ru = "Настройте промежуток между рядами ослаблений. Меньшее значение делает ряды более плотными, большее — раздвигает их.",
		["zh-cn"] = "调整减益行之间的间距，数值越小越紧凑。",
	},
	debuff_boss_healthbar_enable = {
		en = "Show boss debuffs on base-game boss healthbar?",
		ru = "Показывать ослабления боссов на стандартной полоске здоровья босса?",
		["zh-cn"] = "在Boss原始血条上显示减益效果？",
	},
	debuff_boss_healthbar_enable_tooltip = {
		en = "Shows active debuffs (bleed, burn, rending, etc.) on the boss healthbar at the top of the screen. Uses the same debuff detection system.",
		ru = "Показыв��ет активные ослабления (кровотечение, ожог, пробивание и т.д.) на полоске здоровья босса в верхней части экрана. Использует ту же систему обнаружения ослаблений.",
		["zh-cn"] = "在屏幕顶部的Boss原始血条上显示当前减益效果（流血、燃烧、脆弱等）。",
	},
	debuff_horizontal = {
		en = "Toggle Horizontal Debuff Mode?",
		ru = "Включить горизонтальный режим ослаблений?",
		["zh-cn"] = "开启横向减益排列？",
	},
	debuff_horizontal_tooltip = {
		en = "Toggles a horizontal mode, instead of the default vertical list. Force hides names, but shows icons and stacks in a horizontal layout instead.",
		ru = "Включает горизонтальный режим вместо вертикального списка. Принудительно скрывает названия, но показывает иконки и количество в горизонтальном макете.",
		["zh-cn"] = "切换为横向布局，替代默认的纵向列表。会强制隐藏名称，仅以横向排列展示减益图标与层数。",
	},
	debuff_stacks_font_size = {
		en = "Debuff Stacks Font Size",
		ru = "Размер шрифта количества ослаблений",
		["zh-cn"] = "减益层数字体大小",
	},
	debuff_stacks_font_size_tooltip = {
		en = "Adjust the font size of the debuff stack/percentage counters.",
		ru = "Настройте размер шрифта для счётчиков количества/процентов ослаблений.",
		["zh-cn"] = "调整减益层数与百分比数字的字体尺寸。",
	},
	debuff_names_font_size = {
		en = "Debuff Name Font Size",
		ru = "Размер шрифта названий ослаблений",
		["zh-cn"] = "减益名称字体大小",
	},
	debuff_names_font_size_tooltip = {
		en = "Adjust the font size of the debuff names (if debuff names are enabled).",
		ru = "Настройте размер шрифта названий ослаблений (если они включены).",
		["zh-cn"] = "调整减益名称文字的字体大小（前提是开启减益名称显示）。",
	},
	boss_debuff_stack_font_size = {
		en = "Boss Healthbar Debuff Stack Font Size",
		ru = "Размер шрифта количества ослаблений на полоске босса",
		["zh-cn"] = "头目血条减益层数字号",
	},
	boss_debuff_stack_font_size_tooltip = {
		en = "Adjust the font size of the stack/percentage counters on the boss healthbar debuff display.",
		ru = "Настройте размер шрифта для счётчиков количества/процентов на полоске босса.",
		["zh-cn"] = "调整显示在原版头目血条上的减益层数数字大小。",
	},
	boss_debuff_icon_size = {
		en = "Boss Debuff Icon Scale",
		ru = "Масштаб иконок ослаблений босса",
		["zh-cn"] = "Boss减益图标缩放",
	},
	boss_debuff_icon_size_tooltip = {
		en = "Adjust the size of debuff icons displayed on the boss healthbar. This only affects boss debuffs, not regular enemy debuffs.",
		ru = "Настройте размер иконок ослаблений на полоске босса. Влияет только на ослабления боссов, а не обычных врагов.",
		["zh-cn"] = "调整Boss血条上减益图标的大小。仅影响Boss减益，不影响普通敌人减益。",
	},
	boss_debuff_settings = {
		en = "Boss Debuff Settings",
		ru = "Настройки ослаблений боссов",
		["zh-cn"] = "Boss减益设置",
	},
})

-- Group settings
table.insert(localisations_to_add, {
	group_settings = {
		en = "{#color(" .. colours.title .. ")}All below settings apply ONLY to the selected enemy type{#reset()}",
		ru = "{#color("
			.. colours.title
			.. ")}Все настройки ниже применяются ТОЛЬКО к выбранному типу врага{#reset()}",
		["zh-cn"] = "{#color(" .. colours.title .. ")}以下设置仅对选中的敌人类型生效{#reset()}",
	},
	enemy_group = {
		en = "Selected Enemy Type",
		ru = "Выбранный тип врага",
		["zh-cn"] = "选择敌人类型",
	},
	enemy_group_tooltip = {
		en = "Select an enemy type/class here to adjust their specific settings below.\n\nEnemy types can be seen on the healthbar with the 'Display enemy type' toggle enabled.",
		ru = "Выберите тип/класс врага для настройки его параметров ниже. Тип врага отображается на полоске здоровья при включённом отображении типа врага.",
		["zh-cn"] = "选择敌人类型，下方设置仅对该类型生效。\n可开启血��的敌人类型显示查看分类。",
	},
	reset_type_to_default_message = {
		en = "Reset settings for type '_type_' to default.",
		ru = "Сбросить настройки для типа '_type_' к значениям по умолчанию.",
		["zh-cn"] = "重置_type_类型的设置为默认值。",
	},
	reset_all_to_default_message = {
		en = "Successfully reset all of Enemies Improved's settings to their defaults, including all overrides.",
		ru = "Все настройки Enemies Improved успешно сброшены к значениям по умолчанию, включая все переопределения.",
		["zh-cn"] = "已成功将 Enemies Improved 的所有设置（包括全部覆盖设置）重置为默认值。",
	},
	reset_type_to_default = {
		en = "{#color(" .. colours.subtitle .. ")}Warning: {#reset()}Reset to defaults",
		ru = "{#color(" .. colours.subtitle .. ")}Внимание:{#reset()} Сбросить настройки",
		["zh-cn"] = "{#color(" .. colours.subtitle .. ")}警告：{#reset()}恢复默认设置",
	},
	reset_type_to_default_tooltip = {
		en = "Reset all override settings for the enemy type selected above to their default values.\n\nNote: This only affects the enemy type selected above. Use DMF's reset to default to reset everything.",
		ru = "Сбросить все настройки выбранного выше типа врага к значениям по умолчанию.\n\nПримечание: это влияет только на выбранный тип. Для сброса всех настроек используйте «Сбросить настройки» DMF.",
		["zh-cn"] = "将上方选中敌人类型的所有覆盖设置重置为默认值。\n\n注意：仅影响上方选中的敌人类型。若要重置全部，请使用 DMF 的恢复默认设置。",
	},

	-- outlines
	outline_type_enable = {
		en = "Enable outline?",
		ru = "Включить контур?",
		["zh-cn"] = "启用轮廓",
	},
	outline_type_enable_tooltip = {
		en = "Force outlines on/off for your selected enemy type/class, or follow the global outline toggle.",
		ru = "Принудительно включить/выключить контуры для выбранного типа/класса врага или следовать глобальной настройке.",
		["zh-cn"] = "为当前选中敌人类型强制开启/关闭轮廓，或跟随全局轮廓开关。",
	},

	outline_type_colour = {
		en = "Outline colour (Enemy Type Specific)",
		ru = "Цвет контура (для данного типа)",
		["zh-cn"] = "轮廓颜色（类型专属）",
	},
	outline_type_colour_tooltip = {
		en = "Adjust the colour of the enemy type specific outline.\n\nValues go between 0 and 255, with 255 being the most intense and 0 being none at all.",
		ru = "Настройте цвет контура для данного типа врага. Значения от 0 до 255.",
		["zh-cn"] = "设置当前敌人类型的轮廓颜色，数值0~255。",
	},

	outline_type_colour_R = {
		en = "Type Outline Colour: Red",
		ru = "Цвет контура по типу: Красный",
		["zh-cn"] = "轮廓颜色：红",
	},
	outline_type_colour_G = {
		en = "Type Outline Colour: Green",
		ru = "Цвет контура по типу: Зелёный",
		["zh-cn"] = "轮廓颜色：绿",
	},
	outline_type_colour_B = {
		en = "Type Outline Colour: Blue",
		ru = "Цвет контура по типу: Синий",
		["zh-cn"] = "轮廓颜色：蓝",
	},

	-- healthbars
	healthbar_type_enable = {
		en = "Enable healthbars?",
		ru = "Включить полоски здоровья?",
		["zh-cn"] = "启用血条",
	},
	healthbar_type_enable_tooltip = {
		en = "Force healthbars on/off for your selected enemy type/class, or follow the global healthbar toggle.",
		ru = "Принудительно включить/выключить полоски здоровья для выбранного типа/класса врага или следовать глобальной настройке.",
		["zh-cn"] = "为当前选中敌人类型强制开启/关闭血条，或跟随全局血条开关。",
	},
	healthbar_type_always_show = {
		en = "Always show healthbar?",
		ru = "Всегда показывать полоску здоровья?",
		["zh-cn"] = "始终显示血条？",
	},
	healthbar_type_always_show_tooltip = {
		en = "When enabled, the global 'Hide healthbar after no damage' setting will be ignored for this enemy type, so their healthbars never fade out.",
		ru = "При включении для этого типа врага игнорируется глобальная настройка скрытия полоски после отсутствия урона, так что полоски всегда видны.",
		["zh-cn"] = "开启后，该敌人类型将忽略全局“无伤害后隐藏血条”设置，血条不会淡出。",
	},
	healthbar_type_colour = {
		en = "Healthbar colour (Enemy Type Specific)",
		ru = "Цвет полоски здоровья (для данного типа)",
		["zh-cn"] = "血条颜色（类型专属）",
	},
	healthbar_type_colour_tooltip = {
		en = "Adjust the colour of the enemy type specific healthbar's current health value.\n\nValues go between 0 and 255, with 255 being the most intense and 0 being none at all.",
		ru = "Настройте цвет текущего здоровья для полоски данного типа врага. Значения от 0 до 255.",
		["zh-cn"] = "设置当前敌人类型的血条颜色，数值0~255。",
	},
	healthbar_type_colour_R = {
		en = "Type Healthbar Colour: Red",
		ru = "Цвет полоски по типу: Красный",
		["zh-cn"] = "血条颜色：红",
	},
	healthbar_type_colour_G = {
		en = "Type Healthbar Colour: Green",
		ru = "Цвет полоски по типу: Зелёный",
		["zh-cn"] = "血条颜色：绿",
	},
	healthbar_type_colour_B = {
		en = "Type Healthbar Colour: Blue",
		ru = "Цвет полоски по типу: Синий",
		["zh-cn"] = "血条颜色：蓝",
	},

	healthbar_icon_type_enable = {
		en = "Enable enemy type icons?",
		ru = "Включить иконки типа врага?",
		["zh-cn"] = "启用类型图标",
	},
	healthbar_icon_type_enable_tooltip = {
		en = "Toggle icon indicators for your selected enemy type/class.",
		ru = "Включить/выключить иконки для выбранного типа/класса врага.",
		["zh-cn"] = "为当前选中敌人类型开启/关闭类型图标。",
	},
	healthbar_icon_type_scale = {
		en = "Type icon scale",
		ru = "Масштаб иконки типа",
		["zh-cn"] = "图标大小",
	},
	healthbar_icon_type_scale_tooltip = {
		en = "Set the scale of the enemy type icons. 1 being 1x scale.",
		ru = "Установите масштаб иконок типа врага. 1 = стандартный размер.",
		["zh-cn"] = "设置敌人类型图标缩放，1=默认大小。",
	},
	healthbar_icon_type_glow_intensity = {
		en = "Type icon glow intensity",
		ru = "Интенсивность свечения иконки типа",
		["zh-cn"] = "图标发光强度",
	},
	healthbar_icon_type_glow_intensity_tooltip = {
		en = "Set the intensity of the glow.\n\n0 = Off\n100 = Max intensity",
		ru = "Установите интенсивность свечения. 0 = выкл, 100 = макс.",
		["zh-cn"] = "设置图标发光强度，0=关闭，100=最大。",
	},
	healthbar_icon_type_colour = {
		en = "Healthbar Icon Colour",
		ru = "Цвет иконки полоски здоровья",
		["zh-cn"] = "图标颜色",
	},
	healthbar_icon_type_colour_R = {
		en = "Type Icon Colour: Red",
		ru = "Цвет иконки по типу: Красный",
		["zh-cn"] = "图标颜色：红",
	},
	healthbar_icon_type_colour_G = {
		en = "Type Icon Colour: Green",
		ru = "Цвет иконки по типу: Зелёный",
		["zh-cn"] = "图标颜色：绿",
	},
	healthbar_icon_type_colour_B = {
		en = "Type Icon Colour: Blue",
		ru = "Цвет иконки по типу: Синий",
		["zh-cn"] = "图标颜色：蓝",
	},
	healthbar_icon_type_colour_tooltip = {
		en = "Adjust the colour of the enemy type specific icon.\n\nValues go between 0 and 255, with 255 being the most intense and 0 being none at all.",
		ru = "Настройте цвет иконки для данного типа врага. Значения от 0 до 255.",
		["zh-cn"] = "设置当前敌人类型的图标颜色，数值0~255。",
	},

	-- debuffs
	debuff_type_enable = {
		en = "Enable debuffs?",
		ru = "Включить ослабления?",
		["zh-cn"] = "启用减益显示？",
	},
	debuff_type_enable_tooltip = {
		en = "Force debuffs on/off for your selected enemy type/class, or follow the global debuff toggle.",
		ru = "Принудительно включить/выключить ослабления для выбранного типа/класса врага или следовать глобальной настройке.",
		["zh-cn"] = "为当前选中的敌人分类强制开启/关闭减益显示，或跟随全局减益开关。",
	},
	healthbar_type_y_offset = {
		en = "Healthbar Y offset (Enemy Type Specific)",
		ru = "Смещение Y для полосок здоровья (для данного типа)",
		["zh-cn"] = "血条垂直偏移（分类独立设置）",
	},
	healthbar_type_y_offset_tooltip = {
		en = "Adjust the Y offset (height) for healthbars of this enemy type. Overrides the global Y offset for this type.",
		ru = "Настройте вертикальное смещение для полосок здоровья этого типа врага. Переопределяет глобальную настройку.",
		["zh-cn"] = "调整该类型敌人血条的高度，此项优先级高于全局垂直偏移设置。",
	},
	healthbar_type_y_offset_enabled = {
		en = "Enable Y offset override?",
		ru = "Включить переопределение Y?",
		["zh-cn"] = "启用垂直偏移覆盖",
	},
	healthbar_type_y_offset_enabled_tooltip = {
		en = "Toggle the Y offset override for this specific enemy type.",
		ru = "Включает переопределение вертикального смещения для данного типа врага.",
		["zh-cn"] = "为此类型开启垂直偏移覆盖。",
	},
	healthbar_individual_y_offset_enabled = {
		en = "Enable Y offset override?",
		ru = "Включить переопределение Y?",
		["zh-cn"] = "启用垂直偏移覆盖",
	},
	healthbar_individual_y_offset_enabled_tooltip = {
		en = "Toggle the Y offset override for this specific enemy.",
		ru = "Включает переопределение вертикального смещения для данного врага.",
		["zh-cn"] = "为此敌人开启垂直偏移覆盖。",
	},

	marker_group_overrides = {
		en = "Marker Group Overrides",
		ru = "Переопределения маркеров для групп",
		["zh-cn"] = "分组标记覆盖",
	},
	marker_type_enable = {
		en = "Overhead markers override?",
		ru = "Переопределение маркеров над головой?",
		["zh-cn"] = "覆盖头顶标记？",
	},
	marker_type_enable_tooltip = {
		en = "Override overhead markers for your selected enemy type. 'Force on' always shows them, 'Force off' always hides them, 'Follow global toggle' uses the global horde/non-horde marker toggles.",
		ru = 'Переопределите маркеры над головой для выбранного типа врага. "Принудительно включить" всегда показывает их, "Принудительно выключить" всегда скрывает, "Следовать глобальному переключателю" использует глобальные переключатели маркеров.',
		["zh-cn"] = '为选中的敌人类型覆盖头顶标记。"强制开启"始终显示，"强制关闭"始终隐藏，"跟随全局开关"使用全局标记开关。',
	},
	healthbar_type_show_dps = {
		en = "Show DPS override?",
		ru = "Переопределение отображения DPS?",
		["zh-cn"] = "覆盖显示 DPS？",
	},
	healthbar_type_show_dps_tooltip = {
		en = "Override the DPS readout for your selected enemy type. 'Force on' always shows a DPS number after death, 'Force off' always hides it, 'Follow global toggle' uses the global Show DPS setting.",
		ru = 'Переопределите показ DPS для выбранного типа врага. "Принудительно включить" всегда показывает число DPS после смерти, "Принудительно выключить" всегда скрывает, "Следовать глобальному переключателю" использует глобальную настройку DPS.',
		["zh-cn"] = '为选中的敌人类型覆盖 DPS 显示。"强制开启"死亡后始终显示 DPS，"强制关闭"始终隐藏，"跟随全局开关"使用全局显示 DPS 设置。',
	},
	healthbar_type_custom_name = {
		en = "Custom name override",
		ru = "Переопределение имени",
		["zh-cn"] = "自定义名称覆盖",
	},
	healthbar_type_custom_name_tooltip = {
		en = "Type a custom name to show for every enemy in this group when the healthbar text uses 'Enemy name'. Leave empty to use the game's default name.",
		ru = "Введите своё имя, которое будет отображаться для всех врагов этой группы, когда текст полоски использует «Имя врага». Оставьте пустым для имени по умолчанию.",
		["zh-cn"] = "输入自定义名称，当血条文本使用“敌人名称”时对该分组所有敌人生效。留空则使用游戏默认名称。",
	},
	healthbar_custom_name_placeholder = {
		en = "Leave empty for default",
		ru = "Оставьте пустым для значения по умолчанию",
		["zh-cn"] = "留空使用默认",
	},
})

table.insert(localisations_to_add, {
	["SELECT ENEMY"] = {
		en = "SELECT AN ENEMY",
		ru = "ВЫБЕРИТЕ ВРАГА",
		["zh-cn"] = "选择单个敌人",
	},
	individual_override_settings = {
		en = "OVERRIDE SPECIFIC ENEMIES",
		ru = "ПЕРЕОПРЕДЕЛЕНИЕ ДЛЯ КОНКРЕТНЫХ ВРАГОВ",
		["zh-cn"] = "单独敌人设置覆盖",
	},
	individual_overrides = {
		en = "Selected Enemy",
		ru = "Выбранный враг",
		["zh-cn"] = "选中敌人",
	},
	individual_overrides_tooltip = {
		en = "Selectively override specific enemy settings. These settings override the group settings above.",
		ru = "Выборочно переопределите настройки для конкретных врагов. Эти настройки имеют приоритет над групповыми.",
		["zh-cn"] = "为特定敌人单独覆盖设置，优先级高于分组设置。",
	},
	reset_individual_to_default = {
		en = "{#color(" .. colours.subtitle .. ")}Warning: {#reset()}Reset to defaults",
		ru = "{#color(" .. colours.subtitle .. ")}Внимание:{#reset()} Сбросить настройки",
		["zh-cn"] = "{#color(" .. colours.subtitle .. ")}警告：{#reset()}恢复默认设置",
	},
	reset_individual_to_default_tooltip = {
		en = "Reset settings for individual '_individual_' to default.",
		ru = "Сбросить настройки для отдельного врага '_individual_' к значениям по умолчанию.",
		["zh-cn"] = "重置选中敌人的设置为默认值。",
	},
	healthbar_individual_enable = {
		en = "Healthbar colour override?",
		ru = "Переопределение цвета полоски здоровья?",
		["zh-cn"] = "覆盖血条设置",
	},
	healthbar_individual_enable_tooltip = {
		en = "Toggle healthbar colour overriding for your selected enemy",
		ru = "Включите переопределен��е цвета полоски здоровья для выбранного врага.",
		["zh-cn"] = "为选中敌人覆盖血条颜色。",
	},
	healthbar_individual_force = {
		en = "Force healthbar on/off?",
		ru = "Принудительно включить/выключить полоску?",
		["zh-cn"] = "强制开/关血条？",
	},
	healthbar_individual_force_tooltip = {
		en = "Force this enemy's healthbar on/off, or follow the type/global healthbar toggle. 'Force on' shows it even when the group is disabled; 'Force off' always hides it.",
		ru = "Принудительно включить/выключить полоску здоровья для этого врага или следовать настройкам типа/глобальным. «Включено» показывает её даже при отключённой группе; «выключено» всегда скрывает.",
		["zh-cn"] = "强制开启/关闭该敌人的血条，或跟随分类/全局血条开关。“强制开启”在分组禁用时仍显示；“强制关闭”始终隐藏。",
	},
	healthbar_individual_always_show = {
		en = "Always show healthbar?",
		ru = "Всегда показывать полоску здоровья?",
		["zh-cn"] = "始终显示血条？",
	},
	healthbar_individual_always_show_tooltip = {
		en = "When enabled, the global 'Hide healthbar after no damage' setting will be ignored for this specific enemy, so their healthbar never fades out.",
		ru = "При включении для этого конкретного врага игнорируется глобальная настройка скрытия полоски после отсутствия урона.",
		["zh-cn"] = "开启后，该敌人将忽略全局“无伤害后隐藏血条”设置，血条不会淡出。",
	},
	healthbar_individual_show_dps = {
		en = "Show DPS override?",
		ru = "Переопределение отображения DPS?",
		["zh-cn"] = "覆盖显示 DPS？",
	},
	healthbar_individual_show_dps_tooltip = {
		en = "Force the DPS readout on/off for this specific enemy, or follow the type/global Show DPS toggle. 'Force on' shows a DPS number after death even when disabled elsewhere.",
		ru = "Принудительно включить/выключить показ DPS для этого врага или следовать настройкам типа/глобальным. «Включено» показывает DPS после смерти, даже если он отключён в другом месте.",
		["zh-cn"] = "为该敌人强制开启/关闭 DPS 显示，或跟随分类/全局显示 DPS 开关。“强制开启”即使在其他地方禁用也会在死亡后显示 DPS。",
	},
	healthbar_individual_custom_name = {
		en = "Custom name override",
		ru = "Переопределение имени",
		["zh-cn"] = "自定义名称覆盖",
	},
	healthbar_individual_custom_name_tooltip = {
		en = "Type a custom name to show for this enemy when the healthbar text uses 'Enemy name'. Leave empty to use the type override or the game's default name.",
		ru = "Введите своё имя для этого врага, когда текст полоски использует «Имя врага». Оставьте пустым, чтобы использовать имя группы или значение по умолчанию.",
		["zh-cn"] = "输入该敌人的自定义名称，当血条文本使用“敌人名称”时生效。留空则使用分组覆盖或游戏默认名称。",
	},
	healthbar_individual_colour = {
		en = "Healthbar colour (Enemy Specific)",
		ru = "Цвет полоски здоровья (для конкретного врага)",
		["zh-cn"] = "血条颜色（敌人专属）",
	},
	healthbar_individual_colour_R = {
		en = "Individual Healthbar Colour: Red",
		ru = "Цвет индивидуальной полоски: Красный",
		["zh-cn"] = "独立血条颜色：红",
	},
	healthbar_individual_colour_G = {
		en = "Individual Healthbar Colour: Green",
		ru = "Цвет индивидуальной полоски: Зелёный",
		["zh-cn"] = "独立血条颜色：绿",
	},
	healthbar_individual_colour_B = {
		en = "Individual Healthbar Colour: Blue",
		ru = "Цвет индивидуальной полоски: Синий",
		["zh-cn"] = "独立血条颜色���蓝",
	},
	healthbar_individual_colour_tooltip = {
		en = "Adjust the colour of the overrided enemy healthbar's current health value.\n\nValues go between 0 and 255, with 255 being the most intense and 0 being none at all.",
		ru = "Настройте цвет текущего здоровья для переопределённой полоски данного врага. Значения от 0 до 255.",
		["zh-cn"] = "设置���敌人专属血条颜色，数值0~255。",
	},
	outline_individual_enable = {
		en = "Force outline on/off?",
		ru = "Принудительно включить/выключить контур?",
		["zh-cn"] = "强制开/关轮廓？",
	},
	outline_individual_enable_tooltip = {
		en = "Force this enemy's outline on/off, or follow the category/global outline setting. 'Force on' shows the outline even if the category is disabled, using the enemy's individual colour; 'Force off' always hides it. The global 'Enable enemy outlines' master switch still applies.",
		ru = "Принудительно включить/выключить контур для этого врага или следовать настройкам категории/глобальным. «Включено» показывает контур, даже если категория отключена, используя индивидуальный цвет врага; «выключено» всегда скрывает его. Глобальный переключатель «Включить контуры врагов» всё равно действует.",
		["zh-cn"] = "强制开启/关闭该敌人的轮廓，或跟随分类/全局轮廓设置。“强制开启”会使用该敌人的专属颜色显示轮廓，即使分类已禁用；“强制关闭”始终隐藏。全局“启用敌人轮廓”总开关仍然有效。",
	},
	outline_individual_colour = {
		en = "Outline colour (Enemy Specific)",
		ru = "Цвет контура (для конкретного врага)",
		["zh-cn"] = "轮廓颜色（敌人专属）",
	},
	outline_individual_colour_R = {
		en = "Individual Outline Colour: Red",
		ru = "Цвет индивидуального контура: Красный",
		["zh-cn"] = "独立轮廓颜色：红",
	},
	outline_individual_colour_G = {
		en = "Individual Outline Colour: Green",
		ru = "Цвет индивидуального контура: Зелёный",
		["zh-cn"] = "独立轮廓颜色：绿",
	},
	outline_individual_colour_B = {
		en = "Individual Outline Colour: Blue",
		ru = "Цвет индивидуального контура: Синий",
		["zh-cn"] = "独立轮廓颜色：蓝",
	},
	outline_individual_colour_tooltip = {
		en = "Adjust the colour of the overrided enemy outline.\n\nValues go between 0 and 255, with 255 being the most intense and 0 being none at all.",
		ru = "Настройте цвет переопределения контура для данного врага. Значения от 0 до 255.",
		["zh-cn"] = "设置该敌人专属轮廓颜色，数值0~255。",
	},
	markers_individual_toggle = {
		en = "Overhead markers override?",
		ru = "Переопределение маркеров над головой?",
		["zh-cn"] = "覆盖头顶标记",
	},
	markers_individual_toggle_tooltip = {
		en = "Override the overhead markers for your selected enemy. 'Force on' always shows them, 'Force off' always hides them, 'Follow global toggle' uses the global horde/non-horde marker toggles. This individual override takes priority over the group override above.",
		ru = 'Переопределите маркеры над головой для выбранного врага. "Принудительно включить" всегда показывает их, "Принудительно выключить" всегда скрывает, "Следовать глобальному переключателю" использует глобальные переключатели. Индивидуальная настройка имеет приоритет над групповой.',
		["zh-cn"] = '为选中敌人覆盖头顶标记。"强制开启"始终显示，"强制关闭"始终隐藏，"跟随全局开关"使用全局标记开关。此单独设置优先于上面的分组设置。',
	},
	debuff_individual_enable = {
		en = "Toggle debuffs override?",
		ru = "Переопределение ослаблений?",
		["zh-cn"] = "覆盖减益设置",
	},
	debuff_individual_enable_tooltip = {
		en = "Force debuff icons on/off for your selected enemy, or follow the type/global debuff toggle. Useful for showing debuffs on only specific enemies.",
		ru = "Принудительно включить/выключить иконки ослаблений для выбранного врага или следовать настройкам типа/глобальным. Удобно для показа ослаблений только у определённых врагов.",
		["zh-cn"] = "为选定敌人强制开启/关闭减益图标，或跟随分类/全局减益开关。适合只为特定敌人显示减益。",
	},
	distance_individual_enable = {
		en = "Override draw distance?",
		ru = "Переопределить дистанцию отрисовки?",
		["zh-cn"] = "单独覆盖渲染距离",
	},
	distance_individual_enable_tooltip = {
		en = "Toggle the draw distance override for this enemy. When enabled, the enemy will only be visible within the specified distance below.",
		ru = "Включает переопределение дистанции отрисовки для этого врага. При включении враг будет виден только в пределах указанной дистанции.",
		["zh-cn"] = "为此敌人开启独立渲染距离。开启后，仅在下方设定距离内可见该单位。",
	},
	distance_individual_value = {
		en = "Draw distance (Enemy Specific)",
		ru = "Дистанция отрисовки (для конкретного врага)",
		["zh-cn"] = "渲染距离（敌人专属）",
	},
	distance_individual_value_tooltip = {
		en = "The max distance (in metres) this specific enemy will be visible for markers, healthbars and outlines.",
		ru = "Максимальное расстояние (в метрах), на котором для этого врага будут видны маркеры, полоски и контуры.",
		["zh-cn"] = "单位：米。超出该距离后，此敌人的标记、血条和轮廓都会隐藏。",
	},
	outline_distance_individual_enable = {
		en = "Outline draw distance (Enemy Specific)",
		ru = "Дистанция отрисовки контура (для конкретного врага)",
		["zh-cn"] = "轮廓渲染距离（敌人专属）",
	},
	outline_distance_individual_enable_tooltip = {
		en = "Toggle the outline draw distance override for this enemy. When enabled, the outline will only be visible within the specified distance below.",
		ru = "Включает переопределение дистанции отрисовки контура для этого врага. При включении контур будет виден только в пределах указанной дистанции.",
		["zh-cn"] = "为此敌人开启独立轮廓距离。开启后，仅在下方设定距离内显示轮廓。",
	},
	outline_distance_individual_value = {
		en = "Outline draw distance (Enemy Specific)",
		ru = "Дистанция отрисовки контура (для конкретного врага)",
		["zh-cn"] = "轮廓渲染距离（敌人专属）",
	},
	outline_distance_individual_value_tooltip = {
		en = "The max distance (in metres) this specific enemy's outline will be visible.",
		ru = "Максимальное расстояние (в метрах), на котором будет виден контур этого врага.",
		["zh-cn"] = "单位：米。超出该距离后，此敌人的轮廓将不再显示。",
	},
	healthbar_individual_width = {
		en = "Healthbar Width (Enemy Specific)",
		ru = "Ширина полоски здоровья (для конкретного врага)",
		["zh-cn"] = "血条宽度（敌人专属）",
	},
	healthbar_individual_width_tooltip = {
		en = "Override the width of the healthbar for this specific enemy.",
		ru = "Переопределяет ширину полоски здоровья для этого конкретного врага.",
		["zh-cn"] = "自定义该敌人血条的宽度。",
	},
	healthbar_individual_height = {
		en = "Healthbar Height (Enemy Specific)",
		ru = "Высота полоски здоровья (для конкретного врага)",
		["zh-cn"] = "血条高度（敌人专属）",
	},
	healthbar_individual_height_tooltip = {
		en = "Override the height of the healthbar for this specific enemy.",
		ru = "Переопределяет высоту полоски здоровья для этого конкретного врага.",
		["zh-cn"] = "自定义该敌人血条的高度。",
	},
	healthbar_individual_y_offset = {
		en = "Healthbar Y offset (Enemy Specific)",
		ru = "Смещение Y для полоски здоровья (для конкретного врага)",
		["zh-cn"] = "垂直偏移（独立敌人专用）",
	},
	healthbar_individual_y_offset_tooltip = {
		en = "Adjust the Y offset (height) for the healthbar of this specific enemy. Overrides both the global and type-level Y offset.",
		ru = "Настройте вертикальное смещение для полоски здоровья этого конкретного врага. Переопределяет глобальные и групповые настройки.",
		["zh-cn"] = "自定义该敌人血条的高度偏移，覆盖全局和分类级别的垂直偏移。",
	},
})

table.insert(localisations_to_add, {
	throttle_timings = {
		en = "{#color(" .. colours.title .. ")}WARNING: Throttle Timings{#reset()}",
		ru = "{#color("
			.. colours.title
			.. ")}ПРЕДУПРЕЖДЕНИЕ: Интервалы обновления{#reset()}",
		["zh-cn"] = "{#color(" .. colours.title .. ")}警告：性能节流时序{#reset()}",
	},
	general_throttle_rate = {
		en = "General Throttle Rate",
		ru = "Общая частота обновления",
		["zh-cn"] = "常规更新速率",
	},
	general_throttle_rate_tooltip = {
		en = "Adjust the rate at which all on-screen elements in enemies improved are updated.\n\nShouldn't really need to touch this, I recommend between 20-40 for a smooth experience. \n\nMaking this higher may help gain some fps in dense situations, but may introduce 'stuttering' on the widgets, as they will have a longer delay between updates.\n\nThis slider is shown roughly in milliseconds, so a value of 100 will update roughly 10 times per second, a value of 50 will update roughly 20 times per second etc. ",
		ru = "Настройте частоту обновления всех видимых элементов Улучшенных врагов.\nОбычно не требует изменения, рекомендуемый диапазон 20-40 для плавной работы.\nУвеличение может повысить FPS в плотных сценах, но может вызвать «задержки» виджетов.\nЗначения задаются в миллисекундах: 100 = ~10 обновлений в секунду, 50 = ~20 и т.д.",
		["zh-cn"] = "调整本模组所有屏幕内UI元素的更新速率。\n\n通常无需修改，为保证流畅体验，推荐值为 20-40。\n\n提高该数值可在敌人密集场景提升帧率，但会增加UI更新延迟，可能导致组件卡顿抖动。\n\n单位为毫秒，数值100代表每秒更新10次，数值50代表每秒更新20次。",
	},
	off_screen_throttle_rate = {
		en = "Off Screen Throttle Rate",
		ru = "Частота обновления для невидимых элементов",
		["zh-cn"] = "屏幕外更新速率",
	},
	off_screen_throttle_rate_tooltip = {
		en = "Adjust the rate at which all off-screen elements in enemies improved are updated. This only affects enemies that you cannot currently see in your view.\n\nShouldn't really need to touch this, I recommend between 150-200 for a smooth experience.\n\nMaking this higher may help gain some fps in dense situations, but may introduce a delay to the widgets appearing, as they will have a longer delay between updates.\n\nThis slider is shown roughly in milliseconds, so a value of 100 will update roughly 10 times per second, a value of 50 will update roughly 20 times per second etc. ",
		ru = "Настройте частоту обновления для элементов за пределами экрана. Влияет только на врагов, которых вы сейчас не видите.\nОбычно не требует изменения, рекомендуемый диапазон 150-200.\nУвеличение может повысить FPS, но может задержать появление виджетов.\nЗначения задаются в миллисекундах.",
		["zh-cn"] = "调整本模组所有屏幕外UI元素的更新速率，仅作用于视野外的敌人。\n\n通常无需修改，为保证流畅体验，推荐值为 150-200。\n\n提高该数值可在敌人密集场景提升帧率，但会延长UI显示延迟。\n\n单位为毫秒，数值100代表每秒更新10次，数值50代表每秒更新20次。",
	},
	outline_group_overrides = {
		en = "Outline Group Overrides",
		ru = "Групповые переопределения контуров",
		["zh-cn"] = "敌人分类‑轮廓独立设置",
	},
	healthbar_group_overrides = {
		en = "Healthbar Group Overrides",
		ru = "Групповые переопределения полосок здоровья",
		["zh-cn"] = "敌人分类‑血条独立设置",
	},
	healthbar_icon_group_overrides = {
		en = "Healthbar Icon Group Overrides",
		ru = "Групповые переопределения иконок полосок",
		["zh-cn"] = "敌人分类‑图标独立设置",
	},
	debuff_group_overrides = {
		en = "Debuff Group Overrides",
		ru = "Групповые переопределения ослаблений",
		["zh-cn"] = "敌人分类‑减益独立设置",
	},
	outline_individual_overrides = {
		en = "Outline Overrides",
		ru = "Индивидуальные переопределения контуров",
		["zh-cn"] = "单体敌人‑轮廓独立设置",
	},
	healthbar_individual_overrides = {
		en = "Healthbar Overrides",
		ru = "Индивидуальные переопределения полосок",
		["zh-cn"] = "单体敌人‑血条独立设置",
	},
	healthbar_icon_individual_overrides = {
		en = "Healthbar Icon Overrides",
		ru = "Индивидуальные переопределения иконок",
		["zh-cn"] = "单体敌人‑图标独立设置",
	},
	markers_individual_overrides = {
		en = "Markers Overrides",
		ru = "Индивидуальные переопределения маркеров",
		["zh-cn"] = "单体敌人‑头顶标记独立设置",
	},
	debuffs_individual_overrides = {
		en = "Debuffs Overrides",
		ru = "Индивидуальные переопределения ослаблений",
		["zh-cn"] = "单体敌人‑减益独立设置",
	},
	distance_individual_overrides = {
		en = "Distance Overrides",
		ru = "Индивидуальные переопределения дистанции",
		["zh-cn"] = "单体敌人‑渲染距离独立设置",
	},

	general_visibility_settings = {
		en = "General Visibility Settings",
		ru = "Общие настройки видимости",
		["zh-cn"] = "全局可见性设置",
	},
	general_font_settings = {
		en = "General Font Settings",
		ru = "Общие настройки шрифтов",
		["zh-cn"] = "全局字体设置",
	},
	marker_toggles = {
		en = "Marker Toggles",
		ru = "Переключатели маркеров",
		["zh-cn"] = "标记开关选项",
	},
	marker_customisation_settings = {
		en = "Marker Customisation Settings",
		ru = "Настройки внешнего вида маркеров",
		["zh-cn"] = "标记自定义设置",
	},
	healthbar_visibility_settings = {
		en = "Healthbar Visibility Settings",
		ru = "Настройки видимости полосок здоровья",
		["zh-cn"] = "血条显示控制",
	},
	healthbar_customisation_settings = {
		en = "Healthbar Customisation Settings",
		ru = "Настройки внешнего вида полосок",
		["zh-cn"] = "血条自定义选项",
	},
	healthbar_ghostbar_customisation_settings = {
		en = "Healthbar Ghostbar Customisation Settings",
		ru = "Настройки призрачной полоски",
		["zh-cn"] = "延迟虚影条自定义设置",
	},
	healthbar_icon_customisation_settings = {
		en = "Healthbar Icon Customisation Settings",
		ru = "Настройки иконок полосок",
		["zh-cn"] = "血条图标自定义设置",
	},
	healthbar_horde_customisation_settings = {
		en = "Healthbar Horde Customisation Settings",
		ru = "Настройки полосок для орды",
		["zh-cn"] = "尸潮怪血条自定义设置",
	},
	healthbar_weakened_settings = {
		en = "Weakened Boss Healthbar Settings",
		ru = "Настройки полоски ослабленного босса",
		["zh-cn"] = "被削弱首领血条设置",
	},
	healthbar_weakened_enable = {
		en = "Colour weakened bosses?",
		ru = "Окрашивать ослабленных боссов?",
		["zh-cn"] = "标记被削弱的首领？",
	},
	healthbar_weakened_enable_tooltip = {
		en = 'Overrides the healthbar colour of weakened bosses with the colour set below.\n\nA weakened boss spawns with reduced max health (shown with the game\'s "weakened" name prefix).',
		ru = "Переопределяет цвет полоски здоровья ослабленных боссов на указанный ниже цвет.\n\nОслабленный босс появляется с уменьшенным запасом здоровья (также отображается игровая приставка «ослабленный» к имени).",
		["zh-cn"] = "用下方设置的颜色覆盖被削弱首领的血条颜色。\n\n被削弱的首领以较低最大生命值生成（游戏会为其名字加上「已削弱」前缀）。",
	},
	healthbar_weakened_colour = {
		en = "Weakened colour",
		ru = "Цвет для ослабленных",
		["zh-cn"] = "被削弱颜色",
	},
	healthbar_weakened_colour_R = {
		en = "Weakened Colour: Red",
		ru = "Цвет для ослабленных: Красный",
		["zh-cn"] = "被削弱颜色：红",
	},
	healthbar_weakened_colour_G = {
		en = "Weakened Colour: Green",
		ru = "Цвет для ослабленных: Зелёный",
		["zh-cn"] = "被削弱颜色：绿",
	},
	healthbar_weakened_colour_B = {
		en = "Weakened Colour: Blue",
		ru = "Цвет для ослабленных: Синий",
		["zh-cn"] = "被削弱颜色：蓝",
	},
	healthbar_weakened_colour_tooltip = {
		en = "The colour of the healthbar for weakened bosses.\n\nValues go between 0 and 255, with 255 being the most intense and 0 being none at all.",
		ru = "Цвет полоски здоровья ослабленных боссов.\n\nЗначения от 0 до 255, где 255 — максимальная интенсивность, 0 — отсутствие цвета.",
		["zh-cn"] = "被削弱首领的血条颜色，数值0~255。",
	},
	weakened_name_suffix = {
		en = "(Weakened)",
		ru = "(ослаблен)",
		["zh-cn"] = "（已削弱）",
	},
	debuff_customisation_settings = {
		en = "Debuff Customisation Settings",
		ru = "Настройки внешнего вида ослаблений",
		["zh-cn"] = "减益总体自定义设置",
	},
	debuff_toggle_settings = {
		en = "Debuff Toggle Settings",
		ru = "Настройки переключения ослаблений",
		["zh-cn"] = "单独减益开关设置",
	},
	debuff_name_customisation_settings = {
		en = "Debuff Name Customisation Settings",
		ru = "Настройки названий ослаблений",
		["zh-cn"] = "减益文字自定义设置",
	},
	debuff_stacks_customisation_settings = {
		en = "Debuff Stacks Customisation Settings",
		ru = "Настройки количества ослаблений",
		["zh-cn"] = "减益层数自定义设置",
	},
	debuff_icon_customisation_settings = {
		en = "Debuff Icon Customisation Settings",
		ru = "Настройки иконок ослаблений",
		["zh-cn"] = "减益图标自定义设置",
	},
	debuff_positioning_settings = {
		en = "Debuff Positioning Settings",
		ru = "Настройки позиционирования ослаблений",
		["zh-cn"] = "减益位置偏移设置",
	},
})

table.insert(localisations_to_add, {
	debuff_group_colour_rgb = {
		en = "Debuff Icon Colour",
		ru = "Цвет иконки ослаблений",
		["zh-cn"] = "减益图标颜色",
	},
	debuff_max_stacks_colour_rgb = {
		en = "Debuff Max Stacks Colour",
		ru = "Цвет максимальных стаков ослаблений",
		["zh-cn"] = "减益最大层数颜色",
	},
	hb_ghostbar_colour_rgb = {
		en = "Ghostbar colour",
		ru = "Цвет призрачной полосы",
		["zh-cn"] = "延迟血条颜色",
	},
	healthbar_icon_type_colour_rgb = {
		en = "Healthbar Icon Colour",
		ru = "Цвет иконки полоски здоровья",
		["zh-cn"] = "血条图标颜色",
	},
	healthbar_individual_colour_rgb = {
		en = "Healthbar colour (Enemy Specific)",
		ru = "Цвет полоски здоровья (для конкретного врага)",
		["zh-cn"] = "血条颜色（敌人专属）",
	},
	healthbar_type_colour_rgb = {
		en = "Healthbar colour (Enemy Type Specific)",
		ru = "Цвет полоски здоровья (для данного типа)",
		["zh-cn"] = "血条颜色（类型专属）",
	},
	healthbar_type_icon_background_colour_rgb = {
		en = "Healthbar Icon Background Colour",
		ru = "Цвет фона иконки полоски здоровья",
		["zh-cn"] = "血条图标背景颜色",
	},
	healthbar_weakened_colour_rgb = {
		en = "Weakened colour",
		ru = "Цвет для ослабленных",
		["zh-cn"] = "被削弱颜色",
	},
	main_font_colour_rgb = {
		en = "Colour for main text font (Global)",
		ru = "Цвет шрифта основного текста (глобально)",
		["zh-cn"] = "主文本颜色（全局）",
	},
	marker_bg_colour_rgb = {
		en = "Colour for marker background",
		ru = "Цвет фона маркера",
		["zh-cn"] = "标记背景颜色",
	},
	outline_individual_colour_rgb = {
		en = "Outline colour (Enemy Specific)",
		ru = "Цвет контура (для конкретного врага)",
		["zh-cn"] = "轮廓颜色（敌人专属）",
	},
	outline_type_colour_rgb = {
		en = "Outline colour (Enemy Type Specific)",
		ru = "Цвет контура (для данного типа)",
		["zh-cn"] = "轮廓颜色（类型专属）",
	},
	secondary_font_colour_rgb = {
		en = "Colour for secondary text font (Global)",
		ru = "Цвет второстепенного текста (глобально)",
		["zh-cn"] = "次要文本颜色（全局）",
	},
	toughness_colour_rgb = {
		en = "Toughness Bar Colour",
		ru = "Цвет полоски стойкости",
		["zh-cn"] = "坚韧条颜色",
	},
})

-- text alignment options
table.insert(localisations_to_add, {
	left = {
		en = "Left",
		ru = "По левому краю",
		["zh-cn"] = "左对齐",
	},
	center = {
		en = "Center",
		ru = "По центру",
		["zh-cn"] = "居中",
	},
	right = {
		en = "Right",
		ru = "По правому краю",
		["zh-cn"] = "右对齐",
	},
})

-- add localisations to main map
for i = 1, #localisations_to_add do
	if localisations_to_add[i] then
		for key, value in next, localisations_to_add[i] do
			if key and value then
				mod.localisation[key] = value
			end
		end
	end
end

-- 3d editor localisation
local insert_editor_localisation = function(localisation_table)
	local editor_localisations = {
		-- window title and button
		open_editor_button = {
			en = "Click Me to Open editor",
			ru = "Открыть редактор",
			["zh-cn"] = "打开编辑器",
		},
		ei_editor_title = {
			en = "Enemies Improved - Editor",
			ru = "Enemies Improved — редактор",
			["zh-cn"] = "Enemies Improved - 编辑器",
		},
		-- row controls
		ei_default = {
			en = "Default",
			ru = "По умолчанию",
			["zh-cn"] = "默认",
		},
		ei_done = {
			en = "Done",
			ru = "Готово",
			["zh-cn"] = "完成",
		},
		ei_reset = {
			en = "Reset",
			ru = "Сброс",
			["zh-cn"] = "重置",
		},
		ei_reset_short = {
			en = "Reset",
			ru = "Сброс",
			["zh-cn"] = "重置",
		},
		ei_on = {
			en = "ON",
			ru = "ВКЛ",
			["zh-cn"] = "开",
		},
		ei_off = {
			en = "OFF",
			ru = "ВЫКЛ",
			["zh-cn"] = "关",
		},
		ei_tri_inherit = {
			en = "Inherit",
			ru = "Наследовать",
			["zh-cn"] = "跟随全局",
		},
		ei_tri_force = {
			en = "Force on",
			ru = "Принудительно вкл.",
			["zh-cn"] = "强制开启",
		},
		ei_tri_block = {
			en = "Force off",
			ru = "Запретить",
			["zh-cn"] = "强制关闭",
		},
		ei_type_note = {
			en = "Enemy type",
			ru = "Тип врага",
			["zh-cn"] = "敌人类型",
		},
		-- breed labels
		ei_mutator_suffix = {
			en = "(mutator)",
			ru = "(мутант)",
			["zh-cn"] = "(变异体)",
		},
		ei_type_all = {
			en = "All",
			ru = "Все",
			["zh-cn"] = "全部",
		},
		ei_select_type = {
			en = "Select type",
			ru = "Выбрать тип",
			["zh-cn"] = "选择类型",
		},
		ei_overrides_type = {
			en = "Overrides for this enemy type",
			ru = "Переопределения для этого типа врага",
			["zh-cn"] = "此敌人类型的覆盖项",
		},
		ei_overrides_breed = {
			en = "Overrides for this enemy",
			ru = "Переопределения для этого врага",
			["zh-cn"] = "此敌人的覆盖项",
		},
		ei_scope_type_note = {
			en = "Overrides on an enemy type apply to every enemy of that type, unless the enemy has its own override.",
			ru = "Переопределения ��ипа врага ��риме��яю��ся ко всем ���рагам этого типа, если только у врага нет собственных переопределений.",
			["zh-cn"] = "敌人类型的覆盖项适用于该类型的所有敌人，除非该敌人有自己的覆盖项。",
		},
		ei_scope_breed_note = {
			en = "Overrides on a single enemy win over the settings of its enemy type.",
			ru = "Переопределения отдельного врага важнее настроек его типа врага.",
			["zh-cn"] = "单个敌人的覆盖项优先于其敌人类型的设置。",
		},
		ei_reset_type = {
			en = "Reset this type",
			ru = "Сбросить этот тип",
			["zh-cn"] = "重置此类型",
		},
		ei_reset_enemy = {
			en = "Reset this enemy",
			ru = "Сбросить этого врага",
			["zh-cn"] = "重置此敌人",
		},
		ei_reset_enemy_confirm = {
			en = "Click again to confirm",
			ru = "Нажмите ещё раз для подтверждения",
			["zh-cn"] = "再次点击以确认",
		},
		ei_reset_page = {
			en = "Reset this page",
			ru = "Сбросить эту страницу",
			["zh-cn"] = "重置此页面",
		},
		ei_reset_page_confirm = {
			en = "Click again to reset",
			ru = "Нажмите ещё раз для сброса",
			["zh-cn"] = "再次点击以重置",
		},
		ei_msg_node_reset = {
			en = "Overrides reset to defaults.",
			ru = "Переопределения сброшены к значениям по умолчанию.",
			["zh-cn"] = "覆盖项已重置为默认值。",
		},
		ei_msg_page_reset = {
			en = "This page was reset to defaults.",
			ru = "Эта страница сброшена к значениям по умолчанию.",
			["zh-cn"] = "此页面已重置为默认值。",
		},
		ei_footer_saved = {
			en = "Saved automatically. HUD markers refresh when the editor closes.",
			ru = "Сохраняется автоматически. Метки HUD обновятся после закрытия редактора.",
			["zh-cn"] = "自动保存。关闭编辑器后 HUD 标记会刷新。",
		},
		ei_debuff_toggle_tip = {
			en = "click to show / hide",
			ru = "нажмите, чтобы показать / скрыть",
			["zh-cn"] = "点击以显示 / 隐藏",
		},
		ei_debuff_colour_tip = {
			en = "click to change the colour",
			ru = "нажмите, чтобы изменить цвет",
			["zh-cn"] = "点击以更改颜色",
		},
		ei_lbl_max_stacks_colour = {
			en = "Max stacks colour",
			ru = "Цвет максимальных стаков",
			["zh-cn"] = "最大层数颜色",
		},
		ei_lbl_toughness_colour = {
			en = "Toughness colour",
			ru = "Цвет живучести",
			["zh-cn"] = "坚韧度颜色",
		},
		-- page tabs
		ei_page_general = {
			en = "General",
			ru = "Общие",
			["zh-cn"] = "常规",
		},
		ei_page_healthbars = {
			en = "Healthbars",
			ru = "Полоски здоровья",
			["zh-cn"] = "血条",
		},
		ei_page_damage = {
			en = "Damage numbers",
			ru = "Числа урона",
			["zh-cn"] = "伤害数字",
		},
		ei_page_debuffs = {
			en = "Debuffs",
			ru = "Дебаффы",
			["zh-cn"] = "减益",
		},
		ei_page_markers = {
			en = "Markers",
			ru = "Метки",
			["zh-cn"] = "标记",
		},
		ei_page_outlines = {
			en = "Outlines & alerts",
			ru = "Контуры и предупреждения",
			["zh-cn"] = "轮廓与警告",
		},
		ei_page_enemies = {
			en = "Enemies",
			ru = "Враги",
			["zh-cn"] = "敌人",
		},

		-- page hints
		ei_hint_general = {
			en = "Global switches, ranges, fonts and performance. Hover a setting for details. Gold = changed from default.",
			ru = "Общие переключатели, диапазоны, шрифты и производительность. Наведите курсор на настройку для подробностей. Золотой = отличается от значения по умолчанию.",
			["zh-cn"] = "全局开关、范围、字体和性能。将鼠标悬停在设置上可查看详情。金色 = 与默认值不同。",
		},
		ei_hint_healthbars = {
			en = "Healthbar look, colours, text lines and when bars are shown. Gold = changed from default.",
			ru = "Вид полосок здоровья, цвета, строки текста и условия отображения. Золотой = отличается от значения по умолчанию.",
			["zh-cn"] = "血条外观、颜色、文字行以及显示条件。金色 = 与默认值不同。",
		},
		ei_hint_damage = {
			en = "Floating damage numbers: style, placement and colours.",
			ru = "Всплывающие числа урона: стиль, расположение и цвета.",
			["zh-cn"] = "浮动伤害数字：样式、位置和颜色。",
		},
		ei_hint_debuffs = {
			en = "Debuff rows next to enemies: layout, icons, names, stacks and which debuffs are shown.",
			ru = "Строки дебаффов рядом с врагами: расположение, иконки, названия, стаки и список показываемых дебаффов.",
			["zh-cn"] = "敌人旁的减益行：布局、图标、名称、层数以及显示哪些减益。",
		},
		ei_hint_markers = {
			en = "Overhead markers shown above enemies.",
			ru = "Метки над головами врагов.",
			["zh-cn"] = "敌人头顶的标记。",
		},
		ei_hint_outlines = {
			en = "Enemy outlines per type, tag colours and the special attack / stagger alerts.",
			ru = "Контуры врагов по типам, цвета меток и предупреждения о спецатаках и оглушении.",
			["zh-cn"] = "按类型划分的敌人轮廓、标签颜色以及特殊攻击 / 硬直提示。",
		},
		ei_hint_enemies_tabs = {
			en = "Pick an enemy type with the tabs above, then the type itself or one of its enemies on the left, and override its outline, healthbar, debuffs, marker and distances.",
			ru = "Выберите тип врага на вкладках сверху, затем сам тип или одного из его врагов слева, и переопределите контур, полоску здоровья, дебаффы, метку и дистанции.",
			["zh-cn"] = "用上方标签选择敌人类型，再从左侧选择该类型本身或其中一个敌人，即可覆盖其轮廓、血条、减益、标记和距离。",
		},

		-- page sections
		ei_sec_features = {
			en = "Features",
			ru = "Функции",
			["zh-cn"] = "功能",
		},
		ei_sec_visibility = {
			en = "Visibility & range",
			ru = "Видимость и дистанция",
			["zh-cn"] = "可见性与距离",
		},
		ei_sec_targeting = {
			en = "Targeting & tags",
			ru = "Наведение и метки",
			["zh-cn"] = "瞄准与标记",
		},
		ei_sec_weakened = {
			en = "Weakened",
			ru = "Ослабление",
			["zh-cn"] = "虚弱",
		},
		ei_sec_text = {
			en = "Text",
			ru = "Текст",
			["zh-cn"] = "文本",
		},
		ei_sec_text_lines = {
			en = "Text lines",
			ru = "Строки текста",
			["zh-cn"] = "文字行",
		},
		ei_sec_bar = {
			en = "Bar",
			ru = "Полоска",
			["zh-cn"] = "血条",
		},
		ei_sec_bar_colours = {
			en = "Colours",
			ru = "Цвета",
			["zh-cn"] = "颜色",
		},
		ei_sec_numbers = {
			en = "Numbers",
			ru = "Числа",
			["zh-cn"] = "数字",
		},
		ei_sec_placement = {
			en = "Placement",
			ru = "Расположение",
			["zh-cn"] = "位置",
		},
		ei_sec_dn_colours = {
			en = "Colours",
			ru = "Цвета",
			["zh-cn"] = "颜色",
		},
		ei_sec_dn_extras = {
			en = "Extras",
			ru = "Дополнительно",
			["zh-cn"] = "其他",
		},
		ei_sec_when = {
			en = "When to show",
			ru = "Когда показывать",
			["zh-cn"] = "显示时机",
		},
		ei_sec_boss = {
			en = "Boss healthbar",
			ru = "Полоска босса",
			["zh-cn"] = "Boss 血条",
		},
		ei_sec_ghostbar = {
			en = "Ghost bar",
			ru = "Призрачная полоска",
			["zh-cn"] = "残影条",
		},
		ei_sec_type_icon = {
			en = "Type icon",
			ru = "Иконка типа",
			["zh-cn"] = "类型图标",
		},
		ei_sec_toughness = {
			en = "Toughness",
			ru = "Живучесть",
			["zh-cn"] = "坚韧度",
		},
		ei_sec_vanguard_shield = {
			en = "Vanguard shield",
			ru = "Щит авангарда",
			["zh-cn"] = "先锋护盾",
		},
		ei_sec_hordes = {
			en = "Hordes",
			ru = "Толпы",
			["zh-cn"] = "怪群",
		},
		ei_sec_debuffs = {
			en = "Debuffs",
			ru = "Дебаффы",
			["zh-cn"] = "减益",
		},
		ei_sec_layout = {
			en = "Layout",
			ru = "Расположение",
			["zh-cn"] = "布局",
		},
		ei_sec_icons = {
			en = "Icons",
			ru = "Иконки",
			["zh-cn"] = "图标",
		},
		ei_sec_duration = {
			en = "Duration Ring",
		},
		ei_sec_names = {
			en = "Names",
			ru = "Названия",
			["zh-cn"] = "名称",
		},
		ei_sec_stacks = {
			en = "Stacks",
			ru = "Стаки",
			["zh-cn"] = "层数",
		},
		ei_sec_debuff_toggles = {
			en = "Debuff toggles",
			ru = "Переключатели дебаффов",
			["zh-cn"] = "减益开关",
		},
		ei_sec_debuff_colours = {
			en = "Debuff colours",
			ru = "Цвета дебаффов",
			["zh-cn"] = "减益颜色",
		},
		ei_sec_debuff_bulk = {
			en = "Bulk toggles",
			ru = "Массовые переключатели",
			["zh-cn"] = "批量开关",
		},
		ei_debuff_toggle_all_on = {
			en = "All debuffs",
			ru = "Все дебаффы",
			["zh-cn"] = "所有减益",
		},
		ei_debuff_toggle_all_on_tooltip = {
			en = "Enable every debuff effect at once.",
			ru = "Включить сразу все эффекты дебаффов.",
			["zh-cn"] = "一次开启所有减益效果。",
		},
		ei_debuff_toggle_all_off = {
			en = "All debuffs",
			ru = "Все дебаффы",
			["zh-cn"] = "所有减益",
		},
		ei_debuff_toggle_all_off_tooltip = {
			en = "Disable every debuff effect at once.",
			ru = "Выключить сразу все эффекты дебаффов.",
			["zh-cn"] = "一次关闭所有减益效果。",
		},
		ei_btn_all_on = {
			en = "Toggle all on",
			ru = "Включить все",
			["zh-cn"] = "全部开启",
		},
		ei_btn_all_off = {
			en = "Toggle all off",
			ru = "Выключить все",
			["zh-cn"] = "全部关闭",
		},
		ei_sec_markers = {
			en = "Overhead markers",
			ru = "Метки над головами",
			["zh-cn"] = "头顶标记",
		},
		ei_sec_marker_look = {
			en = "Appearance",
			ru = "Внешний вид",
			["zh-cn"] = "外观",
		},
		ei_sec_outlines = {
			en = "Outlines",
			ru = "Контуры",
			["zh-cn"] = "轮廓",
		},
		ei_sec_tag_colours = {
			en = "Tag colours",
			ru = "Цвета меток",
			["zh-cn"] = "标签颜色",
		},
		ei_sec_specials = {
			en = "Special attacks",
			ru = "Спецатаки",
			["zh-cn"] = "特殊攻击",
		},
		ei_sec_stagger = {
			en = "Stagger",
			ru = "Оглушение",
			["zh-cn"] = "硬直",
		},
		ei_sec_performance = {
			en = "Performance",
			ru = "Производительность",
			["zh-cn"] = "性能",
		},

		-- preview panel
		ei_preview_enemy = {
			en = "Enemy",
			ru = "Враг",
			["zh-cn"] = "敌人",
		},
		ei_preview_debuffs = {
			en = "Debuffs",
			ru = "Дебаффы",
			["zh-cn"] = "减益",
		},
		ei_preview_3d = {
			en = "3D",
			ru = "3D",
			["zh-cn"] = "3D",
		},
		ei_preview_combat = {
			en = "Combat",
			ru = "Бой",
			["zh-cn"] = "战斗",
		},
		ei_preview_alert = {
			en = "Special attack",
			ru = "Спецатака",
			["zh-cn"] = "特殊攻击",
		},
		ei_preview_stagger = {
			en = "Stagger",
			ru = "Оглушение",
			["zh-cn"] = "硬直",
		},
		ei_preview_tagged = {
			en = "Tagged",
			ru = "С меткой",
			["zh-cn"] = "已标记",
		},
		ei_preview_unavailable = {
			en = "Preview unavailable",
			ru = "Предпросмотр недоступен",
			["zh-cn"] = "预览不可用",
		},

		-- enemy type tabs (short labels)
		ei_type_short_horde = {
			en = "Horde",
			ru = "Толпа",
			["zh-cn"] = "怪群",
		},
		ei_type_short_monster = {
			en = "Miniboss",
			ru = "Минибосс",
			["zh-cn"] = "小 Boss",
		},
		ei_type_short_captain = {
			en = "Boss",
			ru = "Босс",
			["zh-cn"] = "Boss",
		},
		ei_type_short_disabler = {
			en = "Disabler",
			ru = "Глушитель",
			["zh-cn"] = "阻断者",
		},
		ei_type_short_witch = {
			en = "Daemonhost",
			ru = "Хозяин демонов",
			["zh-cn"] = "恶魔宿主",
		},
		ei_type_short_sniper = {
			en = "Sniper",
			ru = "Снайпер",
			["zh-cn"] = "狙击手",
		},
		ei_type_short_far = {
			en = "Ranged elite",
			ru = "Элита дальнего боя",
			["zh-cn"] = "远程精英",
		},
		ei_type_short_elite = {
			en = "Melee elite",
			ru = "Элита ближнего боя",
			["zh-cn"] = "近战精英",
		},
		ei_type_short_special = {
			en = "Special",
			ru = "Особый",
			["zh-cn"] = "特殊",
		},
		ei_type_short_shield = {
			en = "Shield",
			ru = "Щитоносец",
			["zh-cn"] = "盾卫",
		},
		ei_type_short_enemy = {
			en = "Ritualist",
			ru = "Культист",
			["zh-cn"] = "邪教徒",
		},

		editor_settings = {
			en = "Live 3D Editor",
			ru = "Живой 3D-редактор",
			["zh-cn"] = "实时3D编辑器",
		},
		open_editor = {
			en = "Open Live Editor",
			ru = "Открыть живой редактор",
			["zh-cn"] = "打开实时编辑器",
		},
		open_editor_tooltip = {
			en = "Click this button to open the live 3d editor for Enemies Improved directly from the settings page.",
			ru = "Нажмите эту кнопку, чтобы открыть живой 3D-редактор Enemies Improved прямо со страницы настроек.",
			["zh-cn"] = "点击此按钮，在设置页面直接打开 Enemies Improved 的实时3D编辑器。",
		},
		open_editor_keybind = {
			en = "Keybind to open Live Editor",
			ru = "Горячая клавиша для открытия редактора",
			["zh-cn"] = "打开实时编辑器的按键绑定",
		},
		open_editor_keybind_tooltip = {
			en = "Set a hotkey to open the live 3d editor for enemies improved from wherever you want.",
			ru = "Установите горячую клавишу для открытия живого 3D-редактора Enemies Improved из любого места.",
			["zh-cn"] = "设置从任意位置打开 Enemies Improved 实时3D编辑器的快捷键。",
		},

		damage_number_crit_colour_rgb = {
			en = "Critical Damage Colour",
			ru = "Цвет критического урона",
			["zh-cn"] = "暴击伤害颜色",
		},
		damage_number_weakspot_colour_rgb = {
			en = "Weakspot Damage Colour",
			ru = "Цвет урона по уязвимому месту",
			["zh-cn"] = "弱点伤害颜色",
		},
		outline_tagged_colour_rgb = {
			en = "Tagged Outline Colour",
			ru = "Цвет контура отмеченного врага",
			["zh-cn"] = "标记轮廓颜色",
		},
		outline_tagged_passive_colour_rgb = {
			en = "Passive Tagged Outline Colour",
			ru = "Цвет контура пассивно отмеченного врага",
			["zh-cn"] = "队友标记轮廓颜色",
		},
		outline_companion_colour_rgb = {
			en = "Companion's Tagged Outline Colour",
			ru = "Цвет контура спутника",
			["zh-cn"] = "随从标记轮廓颜色",
		},
		outlines_style = {
			en = "Outline style",
			ru = "Стиль контура",
			["zh-cn"] = "轮廓样式",
		},
		outline_veteran_tagged_colour_rgb = {
			en = "Veteran's Target Tagged Outline Colour",
			ru = "Цвет контура цели Ветерана",
			["zh-cn"] = "老兵标记轮廓颜色",
		},

		outline_special_target_colour_rgb = {
			en = "Special Target Outline Colour",
			ru = "Special Target Outline Colour",
			["zh-cn"] = "Special Target Outline Colour",
		},
		outline_psyker_marked_colour_rgb = {
			en = "Psyker Marked Outline Colour",
			ru = "Psyker Marked Outline Colour",
			["zh-cn"] = "Psyker Marked Outline Colour",
		},
		outline_adamant_mark_colour_rgb = {
			en = "Adamant Mark Outline Colour",
			ru = "Adamant Mark Outline Colour",
			["zh-cn"] = "Adamant Mark Outline Colour",
		},
		outline_hordes_tagged_colour_rgb = {
			en = "Hordes Tagged Outline Colour",
			ru = "Hordes Tagged Outline Colour",
			["zh-cn"] = "Hordes Tagged Outline Colour",
		},
		outline_broker_proximity_colour_rgb = {
			en = "Broker Proximity Outline Colour",
			ru = "Broker Proximity Outline Colour",
			["zh-cn"] = "Broker Proximity Outline Colour",
		},
		outline_spillway_void_shield_colour_rgb = {
			en = "Spillway Void Shield Outline Colour",
			ru = "Spillway Void Shield Outline Colour",
			["zh-cn"] = "Spillway Void Shield Outline Colour",
		},

		outline_weakspot_colour_rgb = {
			en = "Weakspot Outline Colour",
			ru = "Цвет контура уязвимых мест",
			["zh-cn"] = "弱点轮廓颜色",
		},
		outline_specials_colour_rgb = {
			en = "Special Attack Colour",
			ru = "Цвет специальных атак",
			["zh-cn"] = "特殊攻击颜色",
		},
		outline_stagger_colour_rgb = {
			en = "Staggered Colour",
			ru = "Цвет оглушения",
			["zh-cn"] = "硬直颜色",
		},
	}

	for key, value in next, editor_localisations do
		if key and value then
			localisation_table[key] = value
		end
	end
end

local apply_color_to_text = function(text, r, g, b)
	return "{#color(" .. r .. "," .. g .. "," .. b .. ")}" .. text .. "{#reset()}"
end

local apply_colours = function()
	for key, values in next, mod.localisation do
		if
			string.find(key, "colour")
			and not string.find(key, "colour_R")
			and not string.find(key, "colour_G")
			and not string.find(key, "colour_B")
		then
			local r = mod:get(key .. "_R")
			local g = mod:get(key .. "_G")
			local b = mod:get(key .. "_B")

			if r ~= nil and g ~= nil and b ~= nil then
				for language, text in next, values do
					local clean = string.gsub(text, "{#.-}", "")
					clean = string.gsub(clean, "{#reset%(%)%}", "")
					text = apply_color_to_text(clean, r, g, b)

					mod.localisation[key][language] = text
				end
			end
		end

		if string.find(key, "_tooltip") then
			for language, text in next, values do
				local rgb = { 144, 155, 136 }

				if rgb ~= nil then
					local clean = string.gsub(text, "{#.-}", "")
					local text = apply_color_to_text(clean, rgb[1], rgb[2], rgb[3])

					if mod.localisation[key] == nil then
						mod.localisation[key] = {}
						mod.localisation[key][language] = text
					else
						mod.localisation[key][language] = text
					end
				end
			end
		end
	end

	return mod.localisation
end

mod.toggle_pizazz = function()
	local source = mod.localisation.mod_name_boring

	if mod:get("mod_name_pizazz_toggle") ~= false then
		source = mod.localisation.mod_name_pizazz
	end

	if type(source) ~= "table" then
		return
	end

	for language, name in pairs(source) do
		mod.localisation.mod_name[language] = name
	end
end

mod.toggle_pizazz()

-- Insert font localisation
insert_fonts(mod.localisation)

-- Insert enemy names localisation
insert_enemy_names(mod.localisation)

-- Insert native editor localisation
insert_editor_localisation(mod.localisation)

apply_colours()

mod.apply_colours = function()
	apply_colours()
	return mod.localisation
end

return mod.localisation
