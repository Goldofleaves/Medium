-- checl lovely/penrose.toml for more implementation details
SMODS.Joker({
	key = "penrose_triangle",
	rarity = 3,
	pos = {x=0,y=4},
	config = {
		extra = {
            multval = 4
		},
	},
	loc_vars = function(self, info_queue, card)
		local hpt = card.ability.extra
		local vars = {
            hpt.multval,
		}
		return { vars = vars }
	end,
	atlas = "medium_jokers",
	calculate = function(self, card, context)
		local hpt = card.ability.extra
        if context.joker_main then
            local chips = hand_chips
            for k, v in ipairs(G.GAME.penrose) do
                if v.type == "m" then
                    chips = chips * v.value
                end
                if v.type == "a" then
                    chips = chips + v.value
                end
            end
            G.GAME.penrose = {}
            chips = chips/hpt.multval
            local modify = math.ceil(chips - hand_chips)
            return {
                chips = modify,
                message = localize("k_prf_applied")
            }
        end
	end
})