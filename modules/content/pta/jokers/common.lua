SMODS.Joker {
    key = "pta_across_the_world",
    atlas = "ptaJokers2",
    pos = { x = 0, y = 8 },
    rarity = 1,
    cost = 3,
    config = {
        extras = {
            numer = 1,
            denomi = 3,
        }
    },
    loc_vars = function (self, info_queue, card)
        local n,d = SMODS.get_probability_vars(card, card.ability.extras.numer, card.ability.extras.denomi, 'akyrs_pta_across_the_world' )
        return {
            set = "PTAJoker",
            vars = {
                n,d,
            }
        }
    end,
    in_pool = function (self, args)
        return false
    end,
}

SMODS.Joker {
    key = "pta_documentation",
    atlas = "ptaJokers2",
    pos = { x = 9, y = 1 },
    rarity = 1,
    cost = 3,
    config = {
        extras = {
            xmult = 1.75,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            set = "PTAJoker",
            vars = {
                card.ability.extras.xmult
            }
        }
    end,
    calculate = function (self, card, context)
        if context.joker_main then
            return {
                xmult = card.ability.extras.xmult,
            }
        end
    end,
    attributes = {
        'xmult'
    },
}

SMODS.Joker {
    key = "pta_flint_and_steel_2",
    atlas = "ptaJokers1",
    pos = { x = 5, y = 2 },
    rarity = 1,
    cost = 3,
    config = {
        extras = {
            mult = 0,
            mult_inc = 3,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            set = "PTAJoker",
            vars = {
                SMODS.signed(card.ability.extras.mult),
                SMODS.signed(card.ability.extras.mult_inc),
            }
        }
    end,
    calculate = function (self, card, context)
        if context.before then
            local dk = AKYRS.filter_table( context.scoring_hand, function (item, index)
                return item:is_suit_shade("light")
            end, true, true)
            local lg = AKYRS.filter_table( context.scoring_hand, function (item, index)
                return item:is_suit_shade("dark")
            end, true, true)
            local pair_of = math.min(#dk, #lg)
            if pair_of > 0 then
                -- upgrades the joker by 3 for each 
                return {
                    func = function ()
                        SMODS.scale_card(card,{
                            ref_table = card.ability.extras,
                            ref_value = 'mult',
                            scalar_value = 'mult_inc',
                            scalar_factor = pair_of,
                        })
                    end
                }
            end
        end
        if context.joker_main then
            return {
                mult = card.ability.extras.mult,
            }
        end
    end,
    attributes = {
        'mult', 'suit'
    },
}

SMODS.Joker {
    key = "pta_flush_tuah",
    atlas = "ptaJokers2",
    pos = { x = 0, y = 6 },
    rarity = 1,
    cost = 2,
    config = {
        extras = {
            xmult = 1.2,
        }
    },
    akyrs_display_rarity = 'akyrs_dud',
    loc_vars = function (self, info_queue, card)
        return {
            set = "PTAJoker",
            vars = {
                (card.ability.extras.xmult),
            }
        }
    end,
    calculate = function (self, card, context)
        if context.joker_main and next(context.poker_hands.Pair) then
            local matches = 0
            for _, c1 in ipairs(context.full_hand) do
                matches = math.max(matches, #AKYRS.get_cards_with_matching_rank_and_suits(c1, context.full_hand))
            end
            if matches >= 1 then
                return {
                    xmult = card.ability.extras.xmult
                }
            end
        end
    end,
    attributes = {
        'xmult', 'pair', 'suit'
    },
}