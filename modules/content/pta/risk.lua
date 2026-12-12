SMODS.ConsumableType{
    key = "Risk",
    primary_colour = HEX("ffa661"),
    secondary_colour = HEX("7b194e"),
    collection_rows = { 5, 5 },
    shop_rate = 0,
    default = "c_akyrs_risk_hinder"
}

SMODS.UndiscoveredSprite{
    key = "Risk",
    atlas = "ptaRisk",
    pos = { x=8, y=2 }
}

---@class AKYRS.PTA.Risk: SMODS.Consumable
---@field loc_vars? fun(self: SMODS.Center|table, info_queue: table, risk: table): table? Provides simple control over displaying descriptions and tooltips of the card. See [`loc_vars`](https://docs.smods.dev/API%20Documentation/Localization#loc_vars) documentation for return value details. 
---@field risk_calculate? fun(self: SMODS.Center|table, risk: table, context: CalcContext|table): table?, boolean?  Calculates effects based on parameters in `context`. See [SMODS calculation](https://docs.smods.dev/API%20Documentation/Calculate-Functions) docs for details. 
---@field risk_give_rewards? fun(self: SMODS.Center|table, risk: table) Rewards to give, override it in the definitions for non-reward tag rewards
---@overload fun(self: AKYRS.PTA.Risk): AKYRS.PTA.Risk
AKYRS.PTA.Risk = SMODS.Consumable:extend {
    set = 'Risk',
    atlas = "ptaRisk",
    inject = function (self, i)
        local olduse = self.use
        self.use = function (self, card, area, copier)
            AKYRS.PTA.risk_card_use(self, card, area, copier)
            if olduse then
                olduse(self, card, area, copier)
            end
        end
        local old_can_use = self.can_use
        self.can_use = function (self, card)
            if G.GAME.blind.in_blind and G.GAME.blind.boss then
                return false
            end
            if old_can_use then
                return old_can_use(self, card)
            end
            return true
        end,
        SMODS.Consumable.inject(self, i)
    end,
    risk_difficulty = 1,
    risk_give_rewards = function (self, risk)
        if self.risk_difficulty then
            add_tag(Tag('tag_akyrs_reward_tag_tier_'..math.max(math.min(math.floor(self.risk_difficulty), 4),1)))
        end

    end,
}

---@type fun(self: SMODS.Consumable|table, card: Card|table, area: CardArea|table, copier?: table)
AKYRS.PTA.risk_card_use = function (self, card, area, copier)
    -- makes a risk "object"
    G.GAME.akyrs_risk_used[#G.GAME.akyrs_risk_used+1] = {
        key = self.key,
        ability = copy_table(card.ability), -- mostly for value manip reasons
    }
end

-- reminder that these only get calculate on boss blinds

AKYRS.PTA.Risk{
    key = "risk_hinder",
    atlas = "ptaRisk",
    pos = {x=0,y=0},
    config = {
        extras = {
            cards_x = 10,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.cards_x
            }
        }
    end,
    risk_calculate = function (self, risk, context)
        if context.setting_blind then
            return {
                func = function ()
                    local cards_target = AKYRS.pseudorandom_elements(
                    AKYRS.filter_table(G.playing_cards, function (item, index)
                        return not item.ability.akyrs_debuffed_by_risk_hinder and not item.debuff
                    end, true, true), risk.ability.extras.cards_x, 'akyrs_risk_hinder_pick')
                    AKYRS.map(cards_target, function (item, index)
                        item.ability.akyrs_debuffed_by_risk_hinder = true
                        item:set_debuff(true)
                    end, true)
                end
            }
        end
        if context.debuff_card and context.debuff_card.ability.akyrs_debuffed_by_risk_hinder then
            return {
                debuff = true
            }
        end
    end,
}

AKYRS.PTA.Risk{
    key = "risk_hinder",
    atlas = "ptaRisk",
    pos = {x=0,y=0},
    config = {
        extras = {
            cards_x = 10,
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
                card.ability.extras.cards_x
            }
        }
    end,
    risk_calculate = function (self, risk, context)
        if context.setting_blind then
            return {
                func = function ()
                    local cards_target = AKYRS.pseudorandom_elements(
                    AKYRS.filter_table(G.playing_cards, function (item, index)
                        return not item.ability.akyrs_debuffed_by_risk_hinder and not item.debuff
                    end, true, true), risk.ability.extras.cards_x, 'akyrs_risk_hinder_pick')
                    AKYRS.map(cards_target, function (item, index)
                        item.ability.akyrs_debuffed_by_risk_hinder = true
                        item:set_debuff(true)
                    end, true)
                end
            }
        end
        if context.debuff_card and context.debuff_card.ability.akyrs_debuffed_by_risk_hinder then
            return {
                debuff = true
            }
        end
    end,
}

AKYRS.PTA.Risk{
    key = "risk_hollow",
    atlas = "ptaRisk",
    pos = {x=1,y=0},
    config = {
        extras = {
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
            }
        }
    end,
    risk_calculate = function (self, risk, context)
        if context.setting_blind then
            return {
                func = function ()
                    local cards_target = (G.consumeables.cards or {})
                    AKYRS.map(cards_target, function (item, index)
                        item:set_debuff(true)
                    end, true)
                end
            }
        end
    end,
}

AKYRS.PTA.Risk{
    key = "risk_leak",
    atlas = "ptaRisk",
    pos = {x=2,y=0},
    config = {
        extras = {
            lose = 1
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
                SMODS.signed_dollars(risk.ability.extras.lose),
            }
        }
    end,
    risk_calculate = function (self, risk, context)
        if context.individual and context.cardarea == G.play then
            return {
                dollars = -risk.ability.extras.lose
            }
        end
    end,
}

AKYRS.PTA.Risk{
    key = "risk_shrink",
    atlas = "ptaRisk",
    pos = {x=3,y=0},
    config = {
        extras = {
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
            }
        }
    end,
}

AKYRS.PTA.Risk{
    key = "risk_synthesis",
    atlas = "ptaRisk",
    pos = {x=4,y=0},
    config = {
        extras = {
            create = 7,
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
                risk.ability.extras.create
            }
        }
    end,
    risk_calculate = function (self, risk, context)
        if context.setting_blind then
            return {
                func = function ()
                    for i = 1, risk.ability.extras.create do
                        AKYRS.simple_event_add(function ()
                            local c = SMODS.add_card { area = G.play, set = 'Base' }
                            AKYRS.simple_event_add(function ()
                                draw_card(G.play, G.deck)
                                return true
                            end)
                            return true
                        end)
                    end
                end
            }
        end
    end
}

AKYRS.PTA.Risk{
    key = "risk_burden",
    atlas = "ptaRisk",
    pos = {x=5,y=0},
    config = {
        extras = {
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
            }
        }
    end,
    risk_calculate = function (self, risk, context)
        if context.setting_blind then
            return {
                func = function ()
                    AKYRS.simple_event_add(function ()
                        local cd = pseudorandom_element(AKYRS.filter_table(G.jokers.cards, function (item, index)
                            return not item.ability.eternal
                        end, true, true), 'akyrs_risk_burden_pick')
                        if cd then
                            AKYRS.do_things_to_card({cd}, function (_card, index)
                                SMODS.Stickers.eternal:apply(_card, true)
                            end)
                        end
                        return true
                    end)
                end
            }
        end
    end
}
AKYRS.PTA.Risk{
    key = "risk_ethereal",
    atlas = "ptaRisk",
    pos = {x=6,y=0},
    config = {
        extras = {
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
            }
        }
    end,
    risk_calculate = function (self, risk, context)
        if context.setting_blind then
            return {
                func = function ()
                    AKYRS.simple_event_add(function ()
                        local cd = pseudorandom_element(AKYRS.filter_table(G.jokers.cards, function (item, index)
                            return not item.ability.perishable
                        end, true, true), 'akyrs_risk_ethereal_pick')
                        if cd then
                            AKYRS.do_things_to_card({cd}, function (_card, index)
                                SMODS.Stickers.perishable:apply(_card, true)
                            end)
                        end
                        return true
                    end)
                end
            }
        end
    end
}

AKYRS.PTA.Risk{
    key = "risk_cyclone",
    atlas = "ptaRisk",
    pos = {x=7,y=0},
    config = {
        extras = {
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
            }
        }
    end,
    risk_calculate = function (self, risk, context)
        if context.akyrs_pre_play then
            return {
                func = function ()
                    local hcard = #G.hand.cards
                    if hcard > 0 then
                        for i = hcard, 1, -1 do
                            AKYRS.simple_event_add(function ()
                                local drawn_c = G.hand:remove_card()
                                if not drawn_c or drawn_c.highlighted then return true end
                                G.deck:emplace(drawn_c)
                                play_sound('card1')
                                return true
                            end, 0.1)
                        end
                        local dcard = #G.discard.cards
                        for i = dcard, 1, -1 do
                            AKYRS.simple_event_add(function ()
                                local drawn_c = G.discard:remove_card()
                                if not drawn_c then return true end
                                G.deck:emplace(drawn_c)
                                play_sound('card1')
                                return true
                            end, 0.1)
                        end
                        AKYRS.simple_event_add(function ()
                            G.deck:shuffle("akyrs_risk_cyclone_shuffle")
                            return true
                        end, 1)
                    end
                end
            }
        end
    end
}

AKYRS.PTA.Risk{
    key = "risk_perpetuate",
    atlas = "ptaRisk",
    pos = {x=8,y=0},
    config = {
        extras = {
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
            }
        }
    end,
    risk_calculate = function (self, risk, context)
        if context.hand_drawn then
            return {
                func = function ()
                    local hcard = #G.discard.cards
                    if hcard > 0 then
                        for i = hcard, 1, -1 do
                            AKYRS.simple_event_add(function ()
                                local drawn_c = G.discard:remove_card()
                                if not drawn_c or drawn_c.highlighted then return true end
                                G.deck:emplace(drawn_c, #G.deck.cards)
                                play_sound('card1')
                                return true
                            end, 0.1)
                        end
                    end
                end
            }
        end
    end
}

AKYRS.PTA.Risk{
    key = "risk_crime",
    atlas = "ptaRisk",
    pos = {x=0,y=1},
    config = {
        extras = {
            hz = 1
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
                -risk.ability.extras.hz
            }
        }
    end,
    risk_difficulty = 2,
    risk_calculate = function (self, risk, context)
        if context.setting_blind then
            return {
                func = function ()
                    G.hand:change_size(-risk.ability.extras.hz)
                end
            }
        end
        if context.end_of_round and context.main_eval then
            return {
                func = function ()
                    G.hand:change_size(risk.ability.extras.hz)
                end
            }
        end
    end
}

AKYRS.PTA.Risk{
    key = "risk_double_down",
    atlas = "ptaRisk",
    pos = {x=1,y=1},
    config = {
        extras = {
            blsz = 2
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
                risk.ability.extras.blsz
            }
        }
    end,
    risk_difficulty = 2,
    risk_calculate = function (self, risk, context)
        if context.setting_blind then
            return {
                xblindsize = risk.ability.extras.blsz
            }
        end
    end
}

AKYRS.PTA.Risk{
    key = "risk_shadowing",
    atlas = "ptaRisk",
    pos = {x=2,y=1},
    config = {
        extras = {
            lvl = 1
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
                -risk.ability.extras.lvl
            }
        }
    end,
    risk_difficulty = 2,
    risk_calculate = function (self, risk, context)
        if context.debuff_hand then
            table.sort( G.hand.highlighted, AKYRS.hand_sort_function )
            if G.GAME.hands[context.scoring_name].level > 1 then
                if not context.check then
                    return {
                        level_up = -risk.ability.extras.lvl,
                    }
                end
            end
        end
    end
}

AKYRS.PTA.Risk{
    key = "risk_stunted",
    atlas = "ptaRisk",
    pos = {x=3,y=1},
    config = {
        extras = {
            n = 1,
            d = 2
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        local n, d = SMODS.get_probability_vars(risk, risk.ability.extras.n, risk.ability.extras.d, 'akyrs_risk_stunted_odds')
        return {
            vars = {
                n , d
            }
        }
    end,
    risk_difficulty = 2,
    risk_calculate = function (self, risk, context)
    end
}

AKYRS.PTA.Risk{
    key = "risk_backfire",
    atlas = "ptaRisk",
    pos = {x=4,y=1},
    config = {
        extras = {
            n = 1,
            d = 2
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        local n, d = SMODS.get_probability_vars(risk, risk.ability.extras.n, risk.ability.extras.d, 'akyrs_risk_backfire_odds')
        return {
            vars = {
                n , d
            }
        }
    end,
    risk_difficulty = 2,
    risk_calculate = function (self, risk, context)
    end
}

AKYRS.PTA.Risk{
    key = "risk_elusive",
    atlas = "ptaRisk",
    pos = {x=5,y=1},
    config = {
        extras = {
            triggered = 0,
            facedown = 1,
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
                
            }
        }
    end,
    risk_difficulty = 2,
    risk_calculate = function (self, risk, context)
        if context.stay_flipped then
            if context.other_card and context.from_area == G.deck and context.to_area == G.hand then
                risk.ability.extras.triggered = (risk.ability.extras.triggered or 0) + 1
                if (risk.ability.extras.triggered <= risk.ability.extras.facedown) then
                    return {
                        stay_flipped = true
                    }
                end
            end
        end
        if context.hand_drawn then
            risk.ability.extras.triggered = 0
        end
        if context.after then
            return {
                func = function ()
                    AKYRS.map(G.hand.cards, function (car, index)
                        AKYRS.simple_event_add(function ()
                            car:flip()
                            return true
                        end)
                    end, true)
                end
            }
        end
    end
}

AKYRS.PTA.Risk{
    key = "risk_cast",
    atlas = "ptaRisk",
    pos = {x=0,y=2},
    config = {
        extras = {
            triggered = 0,
            facedown = 1,
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
                
            }
        }
    end,
    risk_difficulty = 3,
    use = function (self, card, area, copier)
        G.GAME.akyrs_pta_cast_blinds = G.GAME.akyrs_pta_cast_blinds or {}
        local pick_blind = function()
            return SMODS.poll_object { type = 'Blind', seed = "akyrs_pta_cast", filter = function (pool)
                return AKYRS.filter_table(pool, function (item, index)
                    return not AKYRS.is_in_table(G.GAME.akyrs_pta_cast_blinds, item.key) and not G.P_BLINDS[item.key].akyrs_cast_blinds and not ((G.P_BLINDS[item.key].debuff or {}).akyrs_is_puzzle_blind)
                end, true, true)
            end}
        end
        local blct = (G.P_BLINDS[G.GAME.round_resets.blind_choices.Boss] or { boss = {}})
        if not blct.akyrs_cast_blinds then
            local boss_center = G.P_BLINDS[G.GAME.round_resets.blind_choices.Boss]
            if ((boss_center or {}).debuff or {}).akyrs_is_puzzle_blind then
                boss_center = G.P_BLINDS[pick_blind()]
            end
            G.GAME.akyrs_pta_cast_blinds[#G.GAME.akyrs_pta_cast_blinds+1] = boss_center.key
        end
        local showdown = blct.boss.showdown
        G.GAME.akyrs_pta_cast_blinds[#G.GAME.akyrs_pta_cast_blinds+1] = pick_blind()
        G.GAME.round_resets.blind_choices.Boss = showdown and 'bl_akyrs_pta_final_catastrophic_cast' or 'bl_akyrs_pta_the_cast'
        G.AKYRS_REFRESH_BOSS_BLIND_UI = true
    end,
    risk_calculate = function (self, risk, context)
        if context.end_of_round and context.main_eval then
            G.GAME.akyrs_pta_cast_blinds = nil
        end
    end
}


AKYRS.PTA.Risk{
    key = "risk_elysium",
    atlas = "ptaRisk",
    pos = {x=1,y=2},
    config = {
        extras = {
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
                
            }
        }
    end,
    risk_difficulty = 3,
    risk_calculate = function (self, risk, context)
        if context.debuff_card and context.debuff_card.area == G.jokers then
            local i = AKYRS.find_index(context.debuff_card.area.cards, context.debuff_card)
            local amnt = AKYRS.count(G.GAME.akyrs_risk_used, function (item, index)
                return item.key == self.key
            end, true)
            if i <= amnt then
                return {
                    debuff = true
                }
            end
            if i >= #context.debuff_card.area.cards - amnt + 1 then
                return {
                    debuff = true
                }
            end
        end
    end
}

AKYRS.PTA.Risk{
    key = "risk_prelude",
    atlas = "ptaRisk",
    pos = {x=2,y=2},
    config = {
        extras = {
            h_xt = 1
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
                SMODS.signed(risk.ability.extras.h_xt)
            }
        }
    end,
    risk_difficulty = 3,
    use = function (self, card, area, copier)
        G.GAME.akyrs_risk_prelude_steps = G.GAME.akyrs_risk_prelude_steps + 1
        AKYRS.simple_event_add(function ()
            AKYRS.simple_event_add(function ()
                AKYRS.simple_event_add(function ()
                    AKYRS.update_blind_select_column('boss')
                    return true
                end)
                return true
            end)
            return true
        end)
    end,
}
AKYRS.PTA.Risk{
    key = "risk_flow",
    atlas = "ptaRisk",
    pos = {x=3,y=2},
    config = {
        extras = {
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        return {
            vars = {
            }
        }
    end,
    risk_difficulty = 3,
    risk_calculate = function (self, risk, context)
        if context.debuff_card and context.debuff_card.ability.akyrs_held_in_hand then
            return {
                debuff = true,
            }
        end
        if context.after then
            return {
                func = function ()
                    AKYRS.simple_event_add(function ()
                        AKYRS.map(G.hand.cards, function (item, index)
                            SMODS.recalc_debuff(item)
                            item:juice_up(0.5, 0.5)
                        end, true)
                        return true
                    end, 0)
                end
            }
        end
        if context.end_of_round and context.main_eval then
            return {
                func = function ()
                    AKYRS.simple_event_add(function ()
                        AKYRS.map(G.playing_cards, function (item, index)
                            SMODS.recalc_debuff(item)
                            item:juice_up(0.5, 0.5)
                        end, true)
                        return true
                    end, 0)
                end
            }
        end
    end
}

AKYRS.PTA.Risk{
    key = "risk_showdown",
    set = 'Spectral',
    soul_set = 'Risk',
    soul_rate = 0.005,
    atlas = "ptaRisk",
    pos = {x=4,y=2}, -- for now the art is spectral i might add a replicant variant
    config = {
        extras = {
        }
    },
    akyrs_originally_from_pta = true,
    loc_vars = function (self, info_queue, risk)
        info_queue[#info_queue+1] = G.P_CENTERS.c_akyrs_reward_mind
        return {
            vars = {
            }
        }
    end,
    risk_give_rewards = function (self, risk)
        SMODS.add_card({ key = 'c_akyrs_reward_mind', edition = 'e_negative'})
    end,
    risk_difficulty = 4,
    use = function (self, card, area, copier)
        G.AKYRS_POOL_EXPERT_PLUS_ONLY = true
        local blind_to_start = SMODS.poll_object { type = 'Blind', seed = 'akyrs_expert_showdown'}
        if AKYRS.is_mp() then
            AKYRS.start_blind_arbitrarily(blind_to_start)
        else
            if #(G.GAME.akyrs_pta_cast_blinds or {}) > 0 then
                G.GAME.akyrs_pta_cast_blinds[1] = blind_to_start
            else
                G.GAME.round_resets.blind_choices.Boss = blind_to_start
            end
            G.AKYRS_REFRESH_BOSS_BLIND_UI = true
        end
        G.AKYRS_POOL_EXPERT_PLUS_ONLY = false
    end,
    risk_calculate = function (self, risk, context)
    end
}