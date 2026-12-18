local mod = get_mod("enemies_improved")

local ScriptUnit_has_extension = ScriptUnit.has_extension
local math_abs = math.abs

local GREEN_BUFFS = {
	mutator_stimmed_minion_green = true,
	ogryn_mutator_stimmed_minion_green = true,
}

local CACHE_TTL = 0.1

local function clear(unit)
	if not unit then
		return
	end

	local entry = mod.enemy_cache and mod.enemy_cache[unit]

	if not entry then
		return
	end

	entry._ei_stimm_pool = nil
	entry._ei_stimm_pool_t = nil
end

local function get_pool(unit, t)
	if not unit or not Unit.alive(unit) then
		return 0
	end

	local entry = mod.enemy_cache and mod.enemy_cache[unit]
	local now = t or (mod.get_time and mod.get_time()) or 0
	local cached = entry and entry._ei_stimm_pool

	if cached ~= nil and entry._ei_stimm_pool_t then
		if math_abs(now - entry._ei_stimm_pool_t) < CACHE_TTL then
			return cached
		end
	end

	local pool = 0
	local buff_extension = ScriptUnit_has_extension(unit, "buff_system")

	if buff_extension then
		local buffs = buff_extension:buffs()

		if buffs then
			for i = 1, #buffs do
				local buff = buffs[i]

				if buff then
					local name = buff.template_name

					if type(name) == "function" then
						name = name(buff)
					end

					if GREEN_BUFFS[name] then
						local get_template_data = buff.template_data
						local template_data = type(get_template_data) == "function" and get_template_data(buff) or nil
						local health_pool = template_data and template_data.health_pool

						if type(health_pool) == "number" and health_pool > 0 then
							pool = pool + health_pool
						end
					end
				end
			end
		end
	end

	if entry then
		entry._ei_stimm_pool = pool
		entry._ei_stimm_pool_t = now
	end

	return pool
end

return {
	clear = clear,
	get_pool = get_pool,
}
