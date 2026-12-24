SMODS.ConsumableType{
    key = "Reward",
	secondary_colour = HEX('dc86c2'),
	primary_colour = HEX('9dccf2'),
    collection_rows = { 5, 5 },
    shop_rate = 0,
    default = "c_akyrs_reward_conform"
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
        return amnt > 0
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
                    SMODS.add_card({ set = 'Risk', no_edition = true, 'akyrs_reward_parlay' })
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
                    if AKYRS.is_in_table(voucher_to_check.requires, vouki) and not G.GAME.used_vouchers[vouki] then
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
                        if AKYRS.is_in_table(voucher_to_check.requires, vouki) and not G.GAME.used_vouchers[vouki] then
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
            SMODS.add_card({ set = 'Joker', edition = 'e_negative', seed = 'akyrs_reward_dream' })
            return true
        end)
    end
}

AKYRS.PTA.Reward {
    key = 'reward_sprint',
    atlas = "ptaReward",
    pos = { x = 3, y = 1 },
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
        SMODS.create_tag({ key = SMODS.poll_object{ type = 'Tag', 'akyrs_reward_sprint_tag' } })
        AKYRS.simple_event_add(function ()
            if AKYRS.has_room(G.consumeables) then
                SMODS.add_card({ set = 'Scenario', no_edition = true, seed = 'akyrs_reward_sprint_scenario', area = G.consumeables })
            end
            return true
        end)
    end
}

AKYRS.PTA.Reward {
    key = 'reward_sulfur',
    atlas = "ptaReward",
    pos = { x = 4, y = 1 },
    config = {
        extras = {
        },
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
        SMODS.destroy_cards(G.hand.highlighted)
    end
}

AKYRS.PTA.Reward {
    key = 'reward_enlighten',
    atlas = "ptaReward",
    pos = { x = 5, y = 1 },
    config = {
        extras = {
            copies = 3,
        },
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
                SMODS.add_card({ set = 'Consumeables', seed = 'akyrs_reward_enlighten_consumeable', area = G.consumeables, edition = 'e_negative' })
                return true
            end)
        end
    end
}

AKYRS.PTA.Reward {
    key = 'reward_legacy',
    atlas = "ptaReward",
    pos = { x = 0, y = 2 },
    config = {
        extras = {
            hz = 1,
        },
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                SMODS.signed(card.ability.extras.hz),
            }
        }
    end,
    can_use = function (self, card)
        return #AKYRS.filter_table(G.jokers.cards, function (_card, index)
            return not SMODS.is_eternal(_card)
        end, true, true) > 0
    end,
    use = function (self, card, area, copier)
        AKYRS.juice_like_tarot(card)
        AKYRS.simple_event_add(function ()
            local pick_joker = pseudorandom_element(AKYRS.filter_table(G.jokers.cards, function (_card, index)
                return not SMODS.is_eternal(_card)
            end, true,true),'akyrs_reward_legacy_destroy')
            if pick_joker then
                SMODS.destroy_cards({pick_joker})
                G.hand:change_size(card.ability.extras.hz)
            end
            return true
        end)
    end
}

AKYRS.PTA.Reward {
    key = 'reward_rebirth',
    atlas = "ptaReward",
    pos = { x = 1, y = 2 },
    config = {
        extras = {
            destroy = 1,
        },
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                (card.ability.extras.destroy),
            }
        }
    end,
    can_use = function (self, card)
        return #AKYRS.filter_table(G.jokers.highlighted, function (_card, index)
            return not SMODS.is_eternal(_card) and _card.ability.set == "Joker"
        end, true, true) == card.ability.extras.destroy
    end,
    use = function (self, card, area, copier)
        AKYRS.juice_like_tarot(card)
        AKYRS.map(
            AKYRS.filter_table(G.jokers.highlighted, function (_card, index)
                return not SMODS.is_eternal(_card) and _card.ability.set == "Joker"
            end, true, true), function (_d_c, index)
                AKYRS.simple_event_add(function ()
                    SMODS.add_card({ set = 'Joker', rarity = (AKYRS.mod_rarity(_d_c.config.center.rarity, 1)[1])})
                    SMODS.destroy_cards({_d_c})
                    return true
                end)
            end
        , true)
    end
}

AKYRS.PTA.Reward {
    key = 'reward_recall',
    atlas = "ptaReward",
    pos = { x = 2, y = 2 },
    config = {
        extras = {
        },
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                G.GAME.akyrs_last_joker_sold and localize({ type = 'name_text', key = G.GAME.akyrs_last_joker_sold.save_fields.center, set = 'Joker' }) or "???",
            }
        }
    end,
    can_use = function (self, card)
        return G.GAME.akyrs_last_joker_sold
    end,
    use = function (self, card, area, copier)
        AKYRS.juice_like_tarot(card)
        local c = Card(card.T.x, card.T.y, G.CARD_H, G.CARD_W, nil, G.P_CENTERS.j_joker)
        c:load(G.GAME.akyrs_last_joker_sold)
        SMODS.add_to_deck(c)
        G.GAME.akyrs_last_joker_sold = nil
    end
}

AKYRS.PTA.Reward {
    key = 'reward_meld',
    atlas = "ptaReward",
    pos = { x = 3, y = 2 },
    config = {
        extras = {
            others = 2
        },
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.others
            }
        }
    end,
    can_use = function (self, card)
        return #G.hand.highlighted == 1
    end,
    use = function (self, card, area, copier)
        AKYRS.juice_like_tarot(card)
        ---@type Card
        local card_selected = G.hand.highlighted[1]
        local candidates = AKYRS.filter_table(G.hand.cards, function (item, index)
            return item ~= card_selected
        end, true, true)
        local cards_to_convert = AKYRS.pseudorandom_elements( candidates , card.ability.extras.others )
        AKYRS.do_things_to_card(cards_to_convert, function (_card, index)
            if SMODS.has_no_rank(card_selected) then
                AKYRS.set_special_card_type(_card, 'suit')
            else
                local rank = card_selected.base.value
                SMODS.change_base(_card, nil, rank)
            end
        end)
    end
}

AKYRS.PTA.Reward {
    key = 'reward_harmony',
    atlas = "ptaReward",
    pos = { x = 4, y = 2 },
    config = {

    },
    can_use = function (self, card)
        return G.hand.cards and #G.hand.cards > 0
    end,
    use = function (self, card, area, copier)
        AKYRS.juice_like_tarot(card)
        local harmory = SMODS.poll_object { type = "Enhanced", seed = 'akyrs_reward_harmony', guaranteed = true }
        AKYRS.do_things_to_card(G.hand.cards, function (_card, index)
            _card:set_ability(G.P_CENTERS[harmory])
        end)
    end
}

AKYRS.PTA.Reward {
    key = 'reward_mind',
    set = 'Spectral',
    atlas = "ptaReward",
    pos = { x = 0, y = 5 },
    soul_pos = { x = 1, y = 5},
    soul_rate = 0.005,
    config = {
        choose = 1,
        extra = 2,
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.choose,
                card.ability.extra,
            }
        }
    end,
    use = function (self, card, area, copier)
        AKYRS.juice_like_tarot(card)
        card.ability.set = "Booster"
        AKYRS.simple_event_add(function ()
            G.STATE = (G.GAME.blind.in_blind and G.STATE ~= G.STATES.ROUND_EVAL) and G.STATES.SELECTING_HAND or AKYRS.STATE_BEFORE_USE
            card.cost = 0
            card:open()
            return true
        end, 0)
    end,
    can_use = function (self, card)
        return true
    end,
    update_pack = SMODS.Booster.update_pack,
    create_UIBox = SMODS.Booster.create_UIBox,
    group_key = "k_akyrs_reward_pack",
    cost = 25,
    weight = 0,
    kind = "reward_pack",
    draw_hand = false,
    create_card = function (self, card, i) 
        return SMODS.create_card { set = 'Joker', rarity = 'Legendary' }
    end,
    ease_background_colour = function(self)
        ease_background_colour({ new_colour = G.C.SET.Reward, special_colour = G.C.SECONDARY_SET.Reward})
    end,
}