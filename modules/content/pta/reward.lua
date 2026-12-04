SMODS.ConsumableType{
    key = "Reward",
    primary_colour = HEX("57d5ff"),
    secondary_colour = HEX("ff9ee3"),
    collection_rows = { 5, 5 },
    shop_rate = 0,
    default = "c_akyrs_umbral_break_up"
}

SMODS.UndiscoveredSprite{
    key = "Reward",
    atlas = "ptaReward",
    pos = { x=5, y=5 }
}

---@class AKYRS.PTA.Reward: SMODS.Consumable
---@overload fun(self: AKYRS.PTA.Reward): AKYRS.PTA.Reward
AKYRS.PTA.Reward = SMODS.Consumable:extend {
    set = 'Reward',
    atlas = "akyrs_ptaReward",
    pos = { x = 0, y = 0 },
}
AKYRS.PTA.Reward {
    key = 'reward_conform',
    atlas = "ptaReward",
    pos = { x = 0, y = 0 },
    config = {
        min_highlighted = 2,
        max_highlighted = 4,
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.max_highlighted
            }
        }
    end,
    use = function (self, card, area, copier)
        AKYRS.juice_like_tarot(card)
        table.sort(G.hand.highlighted, function (a, b)
            return a.T.x < b.T.x
        end)
        local suit = ((G.hand.highlighted[#G.hand.highlighted] or {}).base or {}).suit
        if suit then
            AKYRS.do_things_to_card(G.hand.highlighted, function (_card, index)
                SMODS.change_base(_card, suit)
            end)
        end
    end
}
AKYRS.PTA.Reward {
    key = 'reward_chance',
    atlas = "ptaReward",
    pos = { x = 1, y = 0 },
    config = {
        extras = {
            chance = 1,
        },
        min_highlighted = 1,
        max_highlighted = 3,
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.chance,
                card.ability.max_highlighted,
            }
        }
    end,
    can_use = function (self, card)
        local cs = AKYRS.combine_cards_in_area(nil, card)
        return #cs <= card.ability.max_highlighted and #cs >= 1
    end,
    use = function (self, card, area, copier)
        AKYRS.juice_like_tarot(card)
        table.sort(G.hand.highlighted, function (a, b)
            return a.T.x < b.T.x
        end)
        AKYRS.do_things_to_card(AKYRS.combine_cards_in_area(nil, card), function (_card, index)
            _card.ability.akyrs_prob_mod = _card.ability.akyrs_prob_mod or {}
            table.insert(_card.ability.akyrs_prob_mod, {n_add = card.ability.extras.chance, id = "reward_chance"})
        end)
    end
}

AKYRS.PTA.Reward {
    key = 'reward_align',
    atlas = "ptaReward",
    pos = { x = 2, y = 0 },
    config = {
        extras = {
            level = 1,
            picks = 2,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.picks,
                card.ability.extras.level,
            }
        }
    end,
    can_use = function (self, card)
        return true
    end,
    use = function (self, card, area, copier)
        AKYRS.juice_like_tarot(card)
        SMODS.upgrade_poker_hands{
            hands = AKYRS.filter_table(SMODS.merge_lists(AKYRS.get_most_played_hand_ranking()), function (item, index)
                return index <= card.ability.extras.picks
            end, true, true),
            level_up = card.ability.extras.level,
        }
    end
}

AKYRS.PTA.Reward {
    key = 'reward_bloom',
    atlas = "ptaReward",
    pos = { x = 3, y = 0 },
    config = {
        extras = {
            copies = 2,
        },
        max_highlighted = 1
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.max_highlighted,
                card.ability.extras.copies,
            }
        }
    end,
    use = function (self, card, area, copier)
        AKYRS.juice_like_tarot(card)
        AKYRS.map(G.hand.highlighted, function (item, index)
            for i = 1, card.ability.extras.copies do
                local copy = SMODS.copy_card(item)
                copy:set_ability(G.P_CENTERS[SMODS.poll_object{type = 'Enhanced', guaranteed = true, seed = "akyrs_reward_bloom_pick_ench"}])
            end
        end)
    end
}

AKYRS.PTA.Reward {
    key = 'reward_metalicize',
    atlas = "ptaReward",
    pos = { x = 4, y = 0 },
    config = {
        extras = {
            copies = 2,
        },
        max_highlighted = 1
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.max_highlighted,
                card.ability.extras.copies,
            }
        }
    end,
    can_use = function (self, card)
        local amnt = #AKYRS.filter_table(G.jokers.cards or {}, function (_joker, index)
            return not _joker.edition
        end, true, true)
        return amnt < card.ability.max_highlighted and amnt > 0
    end,
    use = function (self, card, area, copier)
        AKYRS.juice_like_tarot(card)
        local list_of_eligible_jokers = AKYRS.filter_table(G.jokers.cards or {}, function (_joker, index)
            return not _joker.edition
        end, true, true)
        if #list_of_eligible_jokers > 0 then
            ---@type Card
            local joker_to_give = pseudorandom_element(list_of_eligible_jokers, "akyrs_reward_metalicize_pick_joker")
            if joker_to_give then
                local edition_to_give = SMODS.poll_edition({ guaranteed = true, options = { 'e_foil', 'e_holo', 'e_polychrome'} })
                joker_to_give:set_edition(edition_to_give)
            end
        end
    end
}

AKYRS.PTA.Reward {
    key = 'reward_shine',
    atlas = "ptaReward",
    pos = { x = 5, y = 0 },
    config = {
        max_highlighted = 4,
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.max_highlighted,
            }
        }
    end,
    use = function (self, card, area, copier)
        AKYRS.juice_like_tarot(card)
        table.sort(G.hand.highlighted, function (a, b)
            return a.T.x < b.T.x
        end)
        AKYRS.do_things_to_card(G.hand.highlighted, function (_card, index)
            local pick_to_give = pseudorandom_element({'Edition', 'Enhanced', 'Seal'}, 'akyrs_reward_shine_pick')
            local thing_to_give = SMODS.poll_object{ type = pick_to_give, guaranteed = true, seed = 'akyrs_reward_shine_'..string.lower(pick_to_give) }
            if pick_to_give == 'Edition' then
                _card:set_edition(thing_to_give)
            elseif pick_to_give == 'Enhanced' then
                _card:set_ability(G.P_CENTERS[thing_to_give])
            else
                _card:set_seal(thing_to_give, nil, true)
            end
        end)
    end
}

AKYRS.PTA.Reward {
    key = 'reward_parlay',
    atlas = "ptaReward",
    pos = { x = 0, y = 1 },
    config = {
        extras = {
            copies = 2,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.copies,
            }
        }
    end,
    can_use = function (self, card)
        return true
    end,
    use = function (self, card, area, copier)
        AKYRS.juice_like_tarot(card)
        for i = 1, card.ability.extras.copies do
            AKYRS.simple_event_add(function ()
                if AKYRS.has_room(G.consumeables) then
                    SMODS.add_card({ set = 'Risk', no_edition = true })
                end
                return true
            end)
        end
    end
}

AKYRS.PTA.Reward {
    key = 'reward_remember',
    atlas = "ptaReward",
    pos = { x = 1, y = 1 },
    config = {
        extras = {
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
            }
        }
    end,
    can_use = function (self, card)
        local voucher_with_upgrades = {}
        for vouki, tf in pairs(G.GAME.used_vouchers) do
            for i, voucher_to_check in ipairs(G.P_CENTER_POOLS.Voucher) do
                if voucher_to_check.requires and next(voucher_to_check.requires) then
                    if AKYRS.is_in_table(voucher_to_check.requires, vouki) then
                        voucher_with_upgrades[#voucher_with_upgrades+1] = vouki
                    end
                end
            end
        end
        AKYRS.remove_dupes(voucher_with_upgrades)
        return #voucher_with_upgrades > 0
    end,
    use = function (self, card, area, copier)
        AKYRS.juice_like_tarot(card)
        AKYRS.simple_event_add(function ()
            -- step 1 pick an existing voucher WITH upgrades
            local voucher_with_upgrades = {}
            for vouki, tf in pairs(G.GAME.used_vouchers) do
                for i, voucher_to_check in ipairs(G.P_CENTER_POOLS.Voucher) do
                    if voucher_to_check.requires and next(voucher_to_check.requires) then
                        if AKYRS.is_in_table(voucher_to_check.requires, vouki) then
                            voucher_with_upgrades[#voucher_with_upgrades+1] = voucher_to_check.key
                        end
                    end
                end
            end
            AKYRS.remove_dupes(voucher_with_upgrades)
            if #voucher_with_upgrades > 0 then
                -- step 2: pick it lol
                local voucher_to_redeem = pseudorandom_element(voucher_with_upgrades, 'akyrs_reward_remember_pick')
                local vou = SMODS.create_card{ key = voucher_to_redeem }
                -- make it free and use it
                vou.cost = 0
                G.play:emplace(vou)
                vou:redeem()
                if G.shop_vouchers and G.shop_vouchers.cards then
                    for _,_cds in ipairs(G.shop_vouchers.cards) do
                        if _cds.config.center_key == voucher_to_redeem then
                            _cds:remove()
                        end
                    end
                end
                AKYRS.simple_event_add(
                    function ()
                        SMODS.destroy_cards({vou})
                        return true
                    end, 1)
            end
            return true
        end, 0)
    end
}

AKYRS.PTA.Reward {
    key = 'reward_dream',
    atlas = "ptaReward",
    pos = { x = 2, y = 1 },
    config = {
        extras = {
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
            }
        }
    end,
    can_use = function (self, card)
        return true
    end,
    use = function (self, card, area, copier)
        AKYRS.juice_like_tarot(card)
        AKYRS.simple_event_add(function ()
            SMODS.add_card({ set = 'Joker', edition = 'e_negative' })
            return true
        end)
    end
}
