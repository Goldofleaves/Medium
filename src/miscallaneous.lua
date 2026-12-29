SMODS.Atlas {
    key = "medium_fusionsuits",
    path = "fusionsuits.png",
    px = 71,
    py = 95
}
SMODS.Atlas {
    key = "medium_fusionsuits_hc",
    path = "fusionsuits_hc.png",
    px = 71,
    py = 95
}
SMODS.Atlas {
    key = "medium_fusionsuitsui_hc",
    path = "fusionsuitsui_hc.png",
    px = 18,
    py = 18
}
SMODS.Atlas {
    key = "medium_fusionsuitsui",
    path = "fusionsuitsui.png",
    px = 18,
    py = 18
}
SMODS.Suit { -- diamonds + spades
    key = "spears",
    card_key = "SPEARS",
    lc_atlas = "medium_fusionsuits",
    hc_atlas = "medium_fusionsuits_hc",
    hc_ui_atlas = 'medium_fusionsuitsui',
    lc_ui_atlas = 'medium_fusionsuitsui_hc',
    lc_colour = HEX("6b4c2d"),
    hc_colour = HEX("6b4c2d"),
    pos = {
        y = 0
    },
    ui_pos = {
        x = 0,
        y = 0
    },
    in_pool = function(self, args)
        if G.GAME.modifiers.fusion_suits_spawn then
            return true
        end
        return false
    end
}
SMODS.Suit { -- diamonds + hearts
    key = "angzarrs",
    card_key = "ANGZARRS",
    lc_atlas = "medium_fusionsuits",
    hc_atlas = "medium_fusionsuits_hc",
    hc_ui_atlas = 'medium_fusionsuitsui',
    lc_ui_atlas = 'medium_fusionsuitsui_hc',
    lc_colour = HEX("ff3083"),
    hc_colour = HEX("ff3083"),
    pos = {
        y = 1
    },
    ui_pos = {
        x = 1,
        y = 0
    },
    in_pool = function(self, args)
        if G.GAME.modifiers.fusion_suits_spawn then
            return true
        end
        return false
    end
}
local old = Game.init_game_object
function Game:init_game_object(...)
    local ret = old(self, ...)
    ret.jankvalue = 0
    ret.jankop = "med_jank"
    ret.injogged_cards = 0
    ret.max_injogged_cards = 0
    ret.sajevents = { 'Shop', 'Shop', 'Shop' }
    ret.joker_get_order = 1
    ret.LAB = {
        merge_cost = 5,
        merge_cost_increase = 2,
        merge_cost_reset = 5,
        in_lab = false,

        old_pos = {},
    }
    ret.penrose = {}
    return ret
end

local old = Game.update
function Game:update(dt, ...)
local fuck = MEDIUM.animated_sprites or {}
    for _, value in pairs(fuck) do
        value.current_time = value.current_time + dt
        if value.current_time > value.timeperframe then
            value.current_frame = value.current_frame + 1
            if value.current_frame > value.max_frames then
                value.current_frame = 1
            end
            value.current_time = 0
        end
    end
    -- animated jokers
    for k, v in pairs(fuck) do
        if MEDIUM.config.animjokers then
            G.P_CENTERS[k].pos.x = v.current_frame - 1
            G.P_CENTERS[k].pos.y = v.yvalue
        else
            G.P_CENTERS[k].pos.x = v.originalpos.x
            G.P_CENTERS[k].pos.y = v.originalpos.y
        end
    end
    return old(self, dt, ...)
end
local card_is_suit_ref = Card.is_suit
function Card:is_suit(suit, bypass_debuff, flush_calc)
    local ret = card_is_suit_ref(self, suit, bypass_debuff, flush_calc)
    if self.base.suit == "med_spears" and not flush_calc then
        if suit == "Diamonds" or suit == "Spades" then
            return true
        end
    end
    if self.base.suit == "med_angzarrs" and not flush_calc then
        if suit == "Diamonds" or suit == "Hearts" then
            return true
        end
    end
    return ret
end

local highlight_old = Card.highlight
function Card:highlight(highlighted)
    highlight_old(self, highlighted)
    if not self.highlighted then
        if self.children.med_merge_button then
            self.children.med_merge_button:remove()
            self.children.med_merge_button = nil
        end
    end

    if self.highlighted and G.GAME.LAB.in_lab and (self.ability.set == 'Joker' or self:is_playing_card()) then
        self.children.med_merge_button = UIBox {
            definition = MEDIUM.merge_emplace(self),
            config = {
                align = "bmi",
                offset = {
                    x = 0,
                    y = 0.5
                },
                parent = self
            }
        }
    end
end

function Card:is_playing_card()
    if self.ability.set == "Default" or self.ability.set == "Enhanced" then
        return true
    end
    return false
end

local click_old = Card.click
function Card:click()
    local ret = click_old(self)

    if self and self.ability.set == "med_not_for_public" then
       G.FUNCS.med_deck_info()
    end
    return ret
end

function MEDIUM.merge_emplace(card)
    return {
        n = G.UIT.R,
        config = {
            ref_table = card,
            r = 0.08,
            padding = 0.1,
            align = "bm",
            minh = 0.2 * card.T.h,
            hover = true,
            shadow = true,
            colour = G.C.RED,
            one_press = true,
            button = 'merge_emplace',
            func = 'merge_retrieve_emplace'
        },
        nodes = {{
            n = G.UIT.R,
            config = {
                align = 'cm'
            },
            nodes = {{
                n = G.UIT.T,
                config = {
                    text = localize("ui_lab_button_merge"),
                    colour = G.C.UI.TEXT_LIGHT,
                    scale = 0.4,
                    shadow = true
                }
            }}
        }}
    }
end

function MEDIUM.nxt_st(card)
    return {
        n = G.UIT.R,
        config = {
            ref_table = card,
            r = 0.08,
            padding = 0.1,
            align = "bm",
            minh = 0.2 * card.T.h,
            hover = true,
            shadow = true,
            colour = G.C.RED,
            one_press = true,
            button = 'next_suiting',
            func = 'suit_my_next'
        },
        nodes = {{
            n = G.UIT.R,
            config = {
                align = 'cm'
            },
            nodes = {{
                n = G.UIT.T,
                config = {
                    text = localize("ui_lab_button_next"),
                    colour = G.C.UI.TEXT_LIGHT,
                    scale = 0.4,
                    shadow = true
                }
            }}
        }}
    }
end

function G.FUNCS.merge_retrieve_emplace(e)
    if e.config.ref_table.area == G.jokers or e.config.ref_table.area == G.SUITS_AREA then
        e.children[1].children[1].config.text = localize("ui_lab_button_merge")
        if G.merge_1 and G.merge_1.cards and(#G.merge_1.cards > 0 and #G.merge_2.cards > 0) then
            e.config.colour = G.C.UI.BACKGROUND_INACTIVE
            e.config.button = nil
        else
            e.config.colour = G.C.RED
            e.config.button = 'merge_emplace'
        end
    else
        e.children[1].children[1].config.text = localize("ui_lab_button_take")
            e.config.colour = G.C.RED
            e.config.button = 'merge_retireve'
    end
end


-- animated sprites support
MEDIUM.animated_sprites = {
    j_med_achts = {
        current_frame = 1,
        max_frames = 6,
        --current_cycle = 1,
        --cycle_time = 10,
        timeperframe = 1/20,
        current_time = 0,
        yvalue = 1,
        originalpos = {x=2,y=0},
    },
    j_med_nofdix = {
        current_frame = 1,
        max_frames = 6,
        --current_cycle = 1,
        --cycle_time = 25,
        timeperframe = 1/6,
        current_time = 0,
        yvalue = 3,
        originalpos = {x=5,y=2},
    }
}

MEDIUM.merge_table = {}
MEDIUM.playing_card_merge_table = {
    suits = {},
    enhancements = {},
    seals = {}
}


MEDIUM.lab_create_playing_card_merge_pattern = function(key1, key2, resultkey, type)
    table.insert(MEDIUM.playing_card_merge_table[type], {key1, key2, resultkey})
end

MEDIUM.lab_create_merge_pattern = function(key1, key2, resultkey)
    local tab = {
        key1,
        key2,
        resultkey
    }
    if not MEDIUM.merge_table[key1] then
        MEDIUM.merge_table[key1] = {
            [key2] = resultkey
        }
    else
        MEDIUM.merge_table[key1][key2] = resultkey
    end
    -- making this a function so we can probably also do ui jank here when recipes comes out

    if not MEDIUM.MERGE_LIST then MEDIUM.MERGE_LIST = {} end

    MEDIUM.MERGE_LIST[#MEDIUM.MERGE_LIST+1] = G.P_CENTERS[key1]

    MEDIUM.MERGE_LIST[#MEDIUM.MERGE_LIST+1] = G.P_CENTERS[key2]

    MEDIUM.MERGE_LIST[#MEDIUM.MERGE_LIST+1] = G.P_CENTERS[resultkey]
end


SMODS.current_mod.reset_game_globals = function(run_start)
	if run_start then
    create_merge_list()
	end
end

function MEDIUM.merge(result_area, area1, area2, check)
    if not area1 then
        area1 = G.merge_1
    end
    if not area2 then
        area2 = G.merge_2
    end
    local card1, card2 = area1.cards[1], area2.cards[1]
    if card1 and card2 and next(SMODS.find_card("j_med_poison")) then
        if check then
            return true
        end
        SMODS.destroy_cards({area1.cards[1], area2.cards[1]}, true, true, true)
        for _, poison in pairs(SMODS.find_card("j_med_poison")) do
            poison.ability.extra.xmult = poison.ability.extra.xmult + poison.ability.extra.gmult
            card_eval_status_text(poison, "extra", nil, nil, nil, {message = "+X"..poison.ability.extra.gmult, colour = G.C.RED})
        end
        return nil
    end
    if card1 and card1.config.center.key == "j_med_elixir" then
        if check then
            return card2 and not card2.edition or false
        end
        local crad = copy_card(card2)
        crad:add_to_deck()
        crad:set_edition(poll_edition("elixir", nil, false, true))
        G.result:emplace(crad)
        if crad:is_playing_card() then
            G.playing_card = (G.playing_card and G.playing_card + 1) or 1
            table.insert(G.playing_cards, crad)
        end
        SMODS.destroy_cards({area1.cards[1], area2.cards[1]}, true, true, true)
        return nil
    end
    if card2 and card2.config.center.key == "j_med_elixir" then
        if check then
            return card1 and not card1.edition or false
        end
        local crad = copy_card(card1)
        crad:add_to_deck()
        crad:set_edition(poll_edition("elixir", nil, false, true))
        G.result:emplace(crad)
        SMODS.destroy_cards({area1.cards[1], area2.cards[1]}, true, true, true)
        if crad:is_playing_card() then
            G.playing_card = (G.playing_card and G.playing_card + 1) or 1
            table.insert(G.playing_cards, crad)
        end
        return nil
    end
    local function average_rank(rank1, rank2)
        return math.ceil(rank1/2 + rank2/2)
    end
    if card1 and card2 and card1:is_playing_card() and card2:is_playing_card() then
        local resultrank = average_rank(card1:get_id(), card2:get_id())
        for k, v in pairs(MEDIUM.playing_card_merge_table) do
            for kk, vv in ipairs(v) do
                if k == "suits" and card1.base.suit == vv[1] and card2.base.suit == vv[2] then
                    if check then return true end
                    local resultsuit = vv[3]
                    local crrd
                    if not check then
                    if not result_area.cards[1] then crrd = SMODS.create_card { set = "Base", suit = resultsuit, rank = resultrank, area = result_area }
                    G.playing_card = (G.playing_card and G.playing_card + 1) or 1
                    table.insert(G.playing_cards, crrd)
                    G.result:emplace(crrd) else
                        crrd = result_area.cards[1]
                        assert(SMODS.change_base(crrd, resultsuit))
                    end
                    end
                elseif k == "suits" and card1.base.suit == vv[2] and card2.base.suit == vv[1] then
                    if check then return true end
                    local resultsuit = vv[3]
                    local crrd
                    if not check then
                    if not result_area.cards[1] then crrd = SMODS.create_card { set = "Base", suit = resultsuit, rank = resultrank, area = result_area }
                    G.playing_card = (G.playing_card and G.playing_card + 1) or 1
                    table.insert(G.playing_cards, crrd)
                    G.result:emplace(crrd) else
                        crrd = result_area.cards[1]
                        assert(SMODS.change_base(crrd, resultsuit))
                    end
                    end
                end

                if k == "seals" and card1.seal == vv[1] and card2.seal == vv[2] then
                    if check then return true end
                    local resultseal = vv[3]
                    local crrd
                    if not check then
                    if not result_area.cards[1] then crrd = SMODS.create_card { set = "Base", seal = resultseal, rank = resultrank, area = result_area }
                    G.playing_card = (G.playing_card and G.playing_card + 1) or 1
                    table.insert(G.playing_cards, crrd)
                    G.result:emplace(crrd) else
                        crrd = result_area.cards[1]
                        crrd:set_seal(resultseal, nil, true)
                    end
                    end
                elseif k == "seals" and card1.seal == vv[2] and card2.seal == vv[1] then
                    if check then return true end
                    local resultseal = vv[3]
                    local crrd
                    if not check then
                    if not result_area.cards[1] then crrd = SMODS.create_card { set = "Base", seal = resultseal, rank = resultrank, area = result_area }
                    G.playing_card = (G.playing_card and G.playing_card + 1) or 1
                    table.insert(G.playing_cards, crrd)
                    G.result:emplace(crrd) else
                        crrd = result_area.cards[1]
                        crrd:set_seal(resultseal, nil, true)
                    end
                    end
                end

                if k == "enhancements" and SMODS.get_enhancements(card1)[vv[1]] and SMODS.get_enhancements(card2)[vv[2]] then
                    if check then return true end
                    local resultenhancement = vv[3]
                    local crrd
                    if not check then
                    if not result_area.cards[1] then crrd = SMODS.create_card { set = "Base", enhancement = resultenhancement, rank = resultrank, area = result_area }
                    G.playing_card = (G.playing_card and G.playing_card + 1) or 1
                    table.insert(G.playing_cards, crrd)
                    G.result:emplace(crrd) else
                        crrd = result_area.cards[1]
                        crrd:set_ability(G.P_CENTERS[resultenhancement])
                    end
                    end
                elseif k == "enhancements" and SMODS.get_enhancements(card1)[vv[2]] and SMODS.get_enhancements(card2)[vv[1]] then
                    if check then return true end
                    local resultenhancement = vv[3]
                    local crrd
                    if not check then
                    if not result_area.cards[1] then crrd = SMODS.create_card { set = "Base", enhancement = resultenhancement, rank = resultrank, area = result_area }
                    G.playing_card = (G.playing_card and G.playing_card + 1) or 1
                    table.insert(G.playing_cards, crrd)
                    G.result:emplace(crrd) else
                        crrd = result_area.cards[1]
                        crrd:set_ability(G.P_CENTERS[resultenhancement])
                    end
                    end
                end
            end
        end
        if not check then
            local crad
        if not G.result.cards[1] then
            crad = SMODS.create_card { set = "Base", rank = resultrank, area = result_area }
            G.result:emplace(crad)
        else
            crad = result_area.cards[1]
        end
        if card1.base.suit == card2.base.suit then
            assert(SMODS.change_base(crad, card2.base.suit))
        end
        if card1.seal == card2.seal then
            crad:set_seal(card2.seal, nil, true)
        end
        SMODS.destroy_cards({area1.cards[1], area2.cards[1]}, true, true, true)
        else
            return (card1.base.suit == card2.base.suit) or (card1.seal == card2.seal)
        end
    end

    local destroy_cards = {area1.cards[1], area2.cards[1]}
    for k, v in pairs(MEDIUM.merge_table) do
        if card1 and k == card1.config.center.key then
            for kk, vv in pairs(v) do
                if card2 and kk == card2.config.center.key then
                    if not check then
                    SMODS.destroy_cards(destroy_cards)
                    SMODS.add_card({
                        key = vv,
                        area = result_area
                    })
                else
                    return true
                end
                end
            end
        elseif card2 and k == card2.config.center.key then
            for kk, vv in pairs(v) do
                if card1 and kk == card1.config.center.key then
                if not check then
                    SMODS.destroy_cards(destroy_cards)
                    SMODS.add_card({
                        key = vv,
                        area = result_area
                    })
                else
                    return true
                end

                end
            end
        end
    end
    G.result:save()
    save_run()
    return nil
end

function MEDIUM.move_card(card, _area)
    if _area and _area.cards then
G.E_MANAGER:add_event(Event({
    trigger = "after",
    delay = 0.1,
    func = function()
    local area = card.area
    card:remove_from_deck()

    if not card.getting_sliced then
        if _area.cards then
        area:remove_card(card)
        card:add_to_deck()
        play_sound("card1")

        _area:emplace(card)
        end
    end
        return true
    end
}))
end
end


    G.FUNCS.suit_my_next = function(e)
        if G.GAME.LAB.suit_lock then
            e.config.colour = G.C.UI.BACKGROUND_INACTIVE
            e.config.button = nil
        else
            e.config.colour = G.C.GREEN
            e.config.button = 'next_suiting'
        end
    end

    G.FUNCS.next_suiting = function(e)
       next_suit()
    end

    G.FUNCS.med_can_merge = function(e)
        if ((G.GAME.dollars - G.GAME.bankrupt_at) - G.GAME.LAB.merge_cost < 0) or not MEDIUM.merge(G.result, nil, nil, true) or
            (#G.merge_1.cards == 0 or #G.merge_2.cards == 0) then
            e.config.colour = G.C.UI.BACKGROUND_INACTIVE
            e.config.button = nil
        else
            e.config.colour = G.C.GREEN
            e.config.button = 'med_lab_merge'
        end
    end

    G.FUNCS.med_lab_merge = function(e)
        ease_dollars(-G.GAME.LAB.merge_cost)
        G.GAME.LAB.merge_cost = G.GAME.LAB.merge_cost + G.GAME.LAB.merge_cost_increase
        MEDIUM.merge(G.result)

        if not next(SMODS.find_card("j_med_poison")) then G.result.cards[1].old_area = G.merge_1.cards[1].old_area or G.jokers end

        G.E_MANAGER:add_event(Event({ trigger = "after", delay = 1, func = function() save_run(); print("saved") return true end}))

    end

    G.FUNCS.merge_emplace = function(e)
        local card = e.config.ref_table
        if #G.merge_1.cards == 0 then
            card.old_area = card.area
            MEDIUM.move_card(card, G.merge_1)
        else
            card.old_area = card.area
            MEDIUM.move_card(card, G.merge_2)
        end
    end

    G.FUNCS.merge_can_emplace = function(e)
        if G.merge_1 and G.merge_2 and (#G.merge_1.cards > 0 and #G.merge_2.cards > 0) then
            e.config.colour = G.C.UI.BACKGROUND_INACTIVE
            e.config.button = nil
        else
            e.config.colour = G.C.GREEN
            e.config.button = 'merge_emplace'
        end
    end

    G.FUNCS.merge_retireve = function(e)
        local card = e.config.ref_table
        local carda = card.area
        if card:is_playing_card() then
            MEDIUM.move_card(card, G.SUITS_AREA)
            merge_save_nil(carda)
        else
        if card.old_area and card.old_area.config.card_limit > #card.old_area.cards then
            MEDIUM.move_card(card, card.old_area or G.jokers)
            merge_save_nil(carda)
            card.old_area = nil

        else
            MEDIUM.move_card(card, card.old_area or G.jokers)
            merge_save_nil(carda)
            card.old_area = nil

        end
        end

        G.E_MANAGER:add_event(Event({ func = function() save_run(); return true end}))
    end

    G.FUNCS.merge_can_retireve = function(e)
        local card = e.config.ref_table
        if card.old_area.cards.card_limit > #card.old_area.cards then
            e.config.colour = G.C.GREEN
            e.config.button = 'merge_retireve'
        else
            e.config.colour = G.C.UI.BACKGROUND_INACTIVE
            e.config.button = nil
        end
    end


function ez_move(card, reverse, area)
    if not area then area = G.deck end
    if not reverse then
        draw_card(area, G.SUITS_AREA, 100, 'up', true, card)
    else
        if G.SUITS_AREA and G.SUITS_AREA.cards and #G.SUITS_AREA.cards>0 then
            draw_card(G.SUITS_AREA, area, 100, 'up', true, card)
        end
    end
end



function next_suit()

    G.GAME.LAB.suit_lock = true

    for k, v in pairs(G.SUITS_AREA.cards) do
        if v and v.children.switch_suits then
            v.children.switch_suits = nil
        end
    end

    suit_check_merge()

    if not G.GAME.LAB.current_suit then
        G.GAME.LAB.current_suit = 0
    end

    if G.GAME.LAB.current_suit >= #G.GAME.LAB.SUITS then
        G.GAME.LAB.current_suit = 1
    else
        G.GAME.LAB.current_suit = G.GAME.LAB.current_suit + 1
    end

    if G.SUITS_AREA and G.SUITS_AREA.cards and #G.SUITS_AREA.cards > 0 then
        for k, v in pairs(G.SUITS_AREA.cards) do
            MEDIUM.move_card(v, G.deck)
        end
    end

    for k, v in pairs(G.deck.cards) do
        if v.base.suit == G.GAME.LAB.SUITS[G.GAME.LAB.current_suit] then
            MEDIUM.move_card(v, G.SUITS_AREA)
            v.children.switch_suits = UIBox {
                definition = MEDIUM.nxt_st(v),
                config = {
                    align = "bmi",
                    offset = {
                        x = 0,
                        y = 0.5
                    },
                    parent = G.SUITS_AREA
                }
            }
        end
    end

    G.E_MANAGER:add_event(Event({
        trigger = "after",
        func = function()
            save_run();
            G.GAME.LAB.suit_lock = false;
            return true
        end
    }))

end



function reset_merge()
    if G.merge_1.cards[1] then
        if G.merge_1.cards[1]:is_playing_card() then
            MEDIUM.move_card(G.merge_1.cards[1], G.deck)
        else
            MEDIUM.move_card(G.merge_1.cards[1], G.jokers)
        end
    end
    if G.merge_2.cards[1] then
        if G.merge_2.cards[1]:is_playing_card() then
            MEDIUM.move_card(G.merge_2.cards[1], G.deck)
        else
            MEDIUM.move_card(G.merge_2.cards[1], G.jokers)
        end
    end

    if G.result.cards[1] then
        if G.result.cards[1]:is_playing_card() then
            MEDIUM.move_card(G.result.cards[1], G.deck)
        else
            MEDIUM.move_card(G.result.cards[1], G.jokers)
        end
    end

    for k, v in pairs(G.SUITS_AREA.cards) do
        MEDIUM.move_card(v, G.deck)
    end

    G.load_merge_1 = nil
    G.load_merge_2 = nil
    G.load_SUITS_AREA = nil
    G.load_result = nil

end

function suit_check_merge()
    G.GAME.LAB.SUITS = {}
        for k, v in pairs(SMODS.Suits) do
          for kk, vv in pairs(G.deck.cards) do
            if vv.base.suit == k then
                G.GAME.LAB.SUITS[#G.GAME.LAB.SUITS+1] = k
                break
            end
        end
      end
end

function merge_save_nil(args) --??
    if args == G.merge_1 then
        G.load_merge_1 = nil
    else
        G.load_merge_2 = nil
    end
end

function create_merge_list()
        if not MEDIUM.MERGE_LIST then
        MEDIUM.MERGE_LIST = {}

        MEDIUM.lab_create_merge_pattern("j_dusk", "j_burnt", "j_med_sunrise")
        MEDIUM.lab_create_merge_pattern("j_scholar", "j_loyalty_card", "j_med_rigor")
        MEDIUM.lab_create_merge_pattern("j_scholar", "j_dna", "j_med_chemicalequation")
        MEDIUM.lab_create_merge_pattern("j_splash", "j_erosion", "j_med_muddywater")
        MEDIUM.lab_create_playing_card_merge_pattern("m_wild", "m_wild", "m_med_plus_four", "enhancements")
        MEDIUM.lab_create_playing_card_merge_pattern("Diamonds", "Spades", "med_spears", "suits")
        MEDIUM.lab_create_playing_card_merge_pattern("Diamonds", "Hearts", "med_angzarrs", "suits")
        MEDIUM.lab_create_playing_card_merge_pattern("Purple", "Gold", "med_taupe", "seals")
        MEDIUM.lab_create_playing_card_merge_pattern("Red", "Gold", "med_orange", "seals")
    end
end

function MEDIUM.INIT_COLLECTION_CARD_ALERTS()
  for j = 1, #G.merge_list do
    for _, v in ipairs(G.merge_list[j].cards) do
      v:update_alert()
    end
  end
end

G.FUNCS.aeaeae = function(e)
create_merge_list()
  G.SETTINGS.paused = true
  G.FUNCS.overlay_menu{
    definition = create_UI_merge_list(),
  }
end

G.FUNCS.your_collecion_merge_list = function(args)
  if not args or not args.cycle_config then return end
  for j = 1, #G.merge_list do
    for i = #G.merge_list[j].cards,1, -1 do
      local c = G.merge_list[j]:remove_card(G.merge_list[j].cards[i])
      c:remove()
      c = nil
    end
  end
  for i = 1, 3 do
    for j = 1, #G.merge_list do
      local center = MEDIUM.MERGE_LIST[i+(j-1)*3 + (3*#G.merge_list*(args.cycle_config.current_option - 1))]
      if not center then break end
      local card = Card(G.merge_list[j].T.x + G.merge_list[j].T.w/2, G.merge_list[j].T.y, G.CARD_W, G.CARD_H, G.P_CARDS.empty, center)

      G.merge_list[j]:emplace(card)
    end
  end
  MEDIUM.INIT_COLLECTION_CARD_ALERTS()
end

function create_UI_merge_list()
  local deck_tables = {}

  table.insert(deck_tables,
    {n=G.UIT.R, config={align = "cm", padding = 0.07, no_fill = true}, nodes={
      {n=G.UIT.T, config = { text = " ENTRY", colour = G.C.UI.TEXT_DARK, scale = 0.55}},
      {n=G.UIT.T, config = { text = "     ENTRY    ", colour = G.C.UI.TEXT_DARK, scale = 0.55, padding =0.95}},  -- this is so stupid please change this im begging
      {n=G.UIT.T, config = { text = "RESULT", colour = G.C.UI.TEXT_DARK, scale = 0.55}}
    }}
  )

table.insert(deck_tables,
    {n=G.UIT.R, config={align = "cm", padding = 0.15, no_fill = true}, nodes={}}
  )

  G.merge_list = {}
  for j = 1, 3 do
    G.merge_list[j] = CardArea(
      G.ROOM.T.x + 0.2*G.ROOM.T.w/2,G.ROOM.T.h,
      3*G.CARD_W,
      0.95*G.CARD_H,
      {card_limit = 3, type = 'title', highlight_limit = 0, collection = true})
    table.insert(deck_tables,
    {n=G.UIT.R, config={align = "cm", padding = 0.07, no_fill = true}, nodes={
      {n=G.UIT.O, config={object = G.merge_list[j]}}
    }}
    )
  end

  local joker_options = {}
  for i = 1, math.ceil(#MEDIUM.MERGE_LIST/(3*#G.merge_list)) do
    table.insert(joker_options, localize('k_page')..' '..tostring(i)..'/'..tostring(math.ceil(#MEDIUM.MERGE_LIST/(3*#G.merge_list))))
  end

  for i = 1, 3 do
    for j = 1, #G.merge_list do
      local center = MEDIUM.MERGE_LIST[i+(j-1)*(3)]
      local card = Card(G.merge_list[j].T.x + G.merge_list[j].T.w/2, G.merge_list[j].T.y, G.CARD_W, G.CARD_H, nil, center)

      G.merge_list[j]:emplace(card)
    end
  end

   MEDIUM.INIT_COLLECTION_CARD_ALERTS()

  local t =  create_UIBox_generic_options({ back_func = 'your_collection', contents = {
        {n=G.UIT.R, config={align = "cm", r = 0.1, colour = G.C.BLACK, emboss = 0.05}, nodes=deck_tables},
        {n=G.UIT.R, config={align = "cm"}, nodes={
          create_option_cycle({options = joker_options, w = 4.5, cycle_shoulders = true, opt_callback = 'your_collecion_merge_list', current_option = 1, colour = G.C.RED, no_pips = true, focus_args = {snap_to = true, nav = 'wide'}})
        }}
    }})
  return t
end
--


jank = jank or 0

function mod_jank(_jank)
  SMODS.calculate_context({ jank_modified = true, jank_value = _jank})
  SMODS.Scoring_Parameters.med_jank:modify(nil, _jank - (_jank or 0))
  return _jank
end

local mod_mult_ref = mod_mult
function mod_mult(_mult, ...)
  SMODS.calculate_context({ mult_modified = true, mult_value = _mult})
  return mod_mult_ref(_mult, ...)
end

local mod_chips_ref = mod_chips
function mod_chips(_chips, ...)
  SMODS.calculate_context({ chips_modified = true, chips_value = _chips})
  return mod_chips_ref(_chips, ...)
end

--- Adds a custom return value to calculate funtions
---@param key_table table|string  The keys/indexes you want to return in a calculates function.
---@param funct fun(x:any) The function you want to execute when this is returned in a calculate function, taking in the passed value for the index as the first and only arguement.
---@param display_message_func fun(x:any) A function that returns a string as its display message, taking in the passed value for the index as the first and only arguement.
---@param color table|Color The color that you want the display message background to be.
---@param eval_card boolean Whether you want to display an message at all. Ignores previous 2 arguements if set to false specifically. Defaults to true.
function add_calc_effect(key_table, funct, display_message_func, color, eval_card, sound)
    eval_card = eval_card == nil and true or eval_card
    if type(key_table) ~= "table" then
        key_table = tostring(key_table)
        key_table = {key_table}
    end
    for k, v in pairs(key_table) do
        table.insert(SMODS.scoring_parameter_keys or SMODS.calculation_keys or {}, v)
    end
    local scie = SMODS.calculate_individual_effect
    function SMODS.calculate_individual_effect(effect, scored_card, key, amount, from_edition)
        local ret
        ret = scie(effect, scored_card, key, amount, from_edition)
        if ret then
            return ret
        end
        local bool = false
        for k, v in pairs(key_table) do
            if key == v then
                bool = true
            end
        end
        if bool then
            funct(amount)
            update_hand_text({delay = 0}, {mult = mult, chips = hand_chips})
    		if eval_card then card_eval_status_text(effect.message_card or effect.juice_card or scored_card or effect.card or effect.focus, 'extra', nil, percent, nil, {message = tostring(display_message_func(amount)), colour = copy_table(color), sound = sound}) end
            return true
        end
    end
end
-- injogging
SMODS.Sound{
    key = "sfx_injog",
    path = "sfx_injog.ogg",
}
local lovepressed = love.mousepressed
love.mousepressed = function (x, y, button, touch) 
    local ret = lovepressed(x, y, button, touch)
    local hoveredcard = G.CONTROLLER.hovering.target
    if button == 2 and hoveredcard and hoveredcard.ability and (hoveredcard.ability.set == "Default" or hoveredcard.ability.set == "Enhanced") then
        if not G.CONTROLLER.hovering.target.injoggen then
            -- print("Attempted to Injog")
            if G.GAME.injogged_cards < G.GAME.max_injogged_cards then
                hoveredcard.injoggen = true
                G.GAME.injogged_cards = G.GAME.injogged_cards + 1
                SMODS.calculate_context({card_injogged = true, injogged_card = hoveredcard, injogged_result = true})
                play_sound("med_sfx_injog", 1.1 + pseudorandom("injog", -0.05, 0.05), 0.5)
            else
                -- print("Cannot injog! Over the injog limit!")
            end
        else
            -- print("Attempted to Un-Injog")
            hoveredcard.injoggen = nil
            G.GAME.injogged_cards = G.GAME.injogged_cards - 1
            SMODS.calculate_context({card_injogged = true, injogged_card = hoveredcard, injogged_result = false})
            play_sound("med_sfx_injog", 0.9 + pseudorandom("injog", -0.05, 0.05), 0.5)
        end
    end
    return ret
end

local gupdate = Game.update
function Game:update(...) -- making sure you never have more injogged cards than the limit
    local ret = gupdate(self, ...)
    local counter_of_injoggen_cards = 0
    local injoggen_cards = {}
    if G.playing_cards then
        for _, v in ipairs(G.playing_cards) do
            if v.injoggen then
                counter_of_injoggen_cards = counter_of_injoggen_cards + 1
                table.insert(injoggen_cards, v)
            end
        end
        if G.GAME and counter_of_injoggen_cards > G.GAME.max_injogged_cards then
            for index, value in ipairs(injoggen_cards) do
                if index > G.GAME.max_injogged_cards then
                    value.injoggen = nil
                end
            end
            G.GAME.injogged_cards = G.GAME.max_injogged_cards
        end
    end
    return ret
end
-- shuffling

-- shuffle hook, taken from aikoyori
local function compareFirstElement(a,b)
    return a[1] < b[1]
end
local shufflingEverydayHook = CardArea.shuffle
function CardArea:shuffle(_seed)
    local r = shufflingEverydayHook(self, _seed)
    if self == G.deck then
        -- local priorQueue = {}
        local cardsPrioritised = {}
        local cardsOther = {}
        local cards = self.cards
        --[[
        for pos, joker in ipairs(G.jokers.cards) do
            local priorOfJoker = #G.jokers.cards - pos + 1
            if not joker.debuff then
				if joker.config.center.key == "j_med_cardshark" then
					priorQueue[#priorQueue+1] = {priorOfJoker, "injog", true}
				end
            end
        end
        table.sort(priorQueue,compareFirstElement)
        ]]
        for i, k in ipairs(cards) do
            local priority = 0
            --[[
            for _, entry in ipairs(priorQueue) do
                if ((entry[2] == "injog" and k.injoggen)) then
                    priority = priority + entry[1]
                end
            end
            ]]
            if k.injoggen then
                priority = priority + 1
            end
            if priority > 0 then
                cardsPrioritised[#cardsPrioritised+1] = {priority,k}
            else
                cardsOther[#cardsOther+1] = k
            end
        end
        table.sort(cardsPrioritised,compareFirstElement)
        for _, card in ipairs(cardsPrioritised) do
            table.insert(cardsOther, card[2])
        end
        self.cards = cardsOther
        self:set_ranks()
    end
    return r
end


local card_save = Card.save
function Card:save()
    local st = card_save(self)
    st.injoggen = self.injoggen
    st.get_order = self.get_order
    return st
end

local card_load = Card.load
function Card:load(cardTable, other_card)
    local st = card_load(self, cardTable, other_card)
    self.get_order = cardTable.get_order
    return st
end

add_calc_effect({"ijank"}, function (num)
	G.GAME.jankvalue = G.GAME.jankvalue + num
	SMODS.Scoring_Parameters.med_jank.default_value = G.GAME.jankvalue
    SMODS.Scoring_Parameters.med_jank:modify(num)
end, function (amt)
    return "+In "..amt
end, G.C.ORANGE, true, "med_sfx_ijank")

add_calc_effect({"sjank"}, function (num)
	G.GAME.jankvalue = num
	SMODS.Scoring_Parameters.med_jank.default_value = G.GAME.jankvalue
end, function (amt)
    return "+Set "..amt
end, G.C.ORANGE, true, "med_sfx_ijank")

local igo = Game.init_game_object
Game.init_game_object = function(self)
	local ret = igo(self)
	ret.med_currency2 = 0
	return ret
end

local function tostr(a)
    if type(a) == "table" then
        local txt = ""
        for k, v in ipairs(a) do
            txt = txt..v.." "
        end
        txt = string.sub(txt, 1, #txt - 1)
        return txt
    end
    return a
end


G.MODUSFUNCS = {
    array = function(a, b) return a.T.x + a.T.w / 2 - 100 * ((a.pinned and not a.ignore_pinned) and a.sort_id or 0) <
        b.T.x + b.T.w / 2 - 100 * ((b.pinned and not b.ignore_pinned) and b.sort_id or 0)
    end,
    miracle = function(a, b) return a.T.x + a.T.w / 2 - 100 * ((a.pinned and not a.ignore_pinned) and a.sort_id or 0) <
        b.T.x + b.T.w / 2 - 100 * ((b.pinned and not b.ignore_pinned) and b.sort_id or 0)
    end,
    tree = function(a, b)
        local na, nb = localize { type = 'name_text', set = "Joker", key = a.config.center_key },
            localize { type = 'name_text', set = "Joker", key = b.config.center_key }
        if na == nb then
            return (a.get_order or 0) < (b.get_order or 0)
        end
        return na < nb
    end,
    stack = function(a, b)
        return (a.get_order or 0) < (b.get_order or 0)
    end,
}
MEDIUM.Modus = SMODS.Center:extend {
	unlocked = true,
	discovered = false,
	pos = { x = 0, y = 0 },
	locked_pos = { x = 2, y = 2 },
	atlas = "med_modus",
	cost = 8,
	set = "med_modus",
	class_prefix = "modus",
	required_params = {
		"key",
	},
	pre_inject_class = function(self)
		G.P_CENTER_POOLS[self.set] = {}
	end,
	set_card_type_badge = function(self, card, badges)
        badges[#badges + 1] = create_badge(localize("k_modus"), HEX("b609f1"), G.C.WHITE, 1.2)
	end,
	inject = function(self)
		self.config = self.config or {}
		SMODS.Center.inject(self)
	end,
}

G.C.SET.med_modus = HEX("b609f1")
G.C.SECONDARY_SET.med_modus = HEX("b609f1")
local MODUS_APPLY_FUNCS = {
    modus_med_array = function()
        G.GAME.modus = "array"
	end,
    modus_med_stack = function()
        G.GAME.modus = "stack"
        G.GAME.starting_params.joker_slots = G.GAME.starting_params.joker_slots + 2
        G.jokers.config.card_limit = G.jokers.config.card_limit + 2
    end,
    modus_med_tree = function()
        G.GAME.modus = "tree"
        G.GAME.starting_params.joker_slots = G.GAME.starting_params.joker_slots + 2
        G.jokers.config.card_limit = G.jokers.config.card_limit + 2
    end
}
MEDIUM.Modus {
	key = "array",
	discovered = true,
}

MEDIUM.Modus {
    key = "stack",
    pos = { x = 1, y = 0 },
    discovered = true,
}
MEDIUM.Modus {
    key = "tree",
    pos = { x = 2, y = 0 },
    discovered = true,
}
local old = Card.can_sell_card
function Card:can_sell_card(...)
    local r = old(self, ...)
    if self.config.center.set == "Joker" and G.GAME and G.GAME.modus == "stack" then
        if G.jokers and G.jokers.cards[#G.jokers.cards] == self then
            return true
        else
            return false
        end
    end
    return r
end
SMODS.RunSelectPage({
    key = 'modus_choice',
    generate_pool = function() return G.P_CENTER_POOLS.med_modus end,
    grid_size = { 2, 2 },
    automatic_preview = true,
    random_select = true,
    quick_start_text = function()
        if not G.PROFILES[G.SETTINGS.profile].last_choices.med_modus_choice then return end
        local choice = G.PROFILES[G.SETTINGS.profile].last_choices.med_modus_choice
        G.PROFILES[G.SETTINGS.profile].last_choices.med_modus_choice = choice
        return localize({
            type = 'name_text',
            set = 'med_modus',
            key = G.PROFILES[G.SETTINGS.profile].last_choices
                .med_modus_choice
        })
    end,
    selected_text = function(self, selection)
        if not selection then return end
        return localize({ set = 'med_modus', key = SMODS.RunSelect.Setup.choices[self.key], type = 'name_text' })
    end,
    start_run = function(self, choice)
        choice = G.P_CENTERS[choice].unlocked and choice or 'modus_med_array'
        MODUS_APPLY_FUNCS[choice]()
    end,
    set_default = function(self, choice)
        return choice and G.P_CENTERS[choice].unlocked and choice or 'modus_med_array'
    end,
})
local old = Card.add_to_deck
function Card:add_to_deck(from_debuff)
    local r = old(self, from_debuff)
    if self.config.center.set == "Joker" then
        self.get_order = G.GAME.joker_get_order
        G.GAME.joker_get_order = G.GAME.joker_get_order + 1
    end
    return r
end

local old = Card.start_dissolve
function Card:start_dissolve(...)
    if self.config.center.set == "Joker" and G.GAME and G.GAME.modus == "tree" then
        if G.jokers and not (G.jokers.cards[#G.jokers.cards] == self) then
            for i = 1, #G.jokers.cards do
                if G.jokers.cards[i] == self then
                    G.jokers.cards[i + 1]:start_dissolve(...)
                end
            end
        end
    end
    return old(self, ...)
end