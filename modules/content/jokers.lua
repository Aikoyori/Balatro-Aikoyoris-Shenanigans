local to_number = to_number or function(x) return x end
---@class SMODS.Joker: SMODS.Joker
---@field akyrs_joker_use_btn boolean? should have the button
---@field akyrs_joker_use_btn_text fun(self: SMODS.Joker, card:Card): table | string? button string
---@field akyrs_joker_can_use fun(self: SMODS.Joker, card:Card): boolean? check if can use
---@field akyrs_joker_use fun(self: SMODS.Joker, card:Card) use the card
---@overload fun(self:SMODS.Joker): SMODS.Joker
SMODS.Joker = SMODS.Joker

-- repeater
SMODS.Joker {
    atlas = 'AikoyoriJokers',
    pos = {
        x = 0,
        y = 0
    },
    pools = { ["Minecraft"] = true, ["Redstone"] = true },
    key = "redstone_repeater",
    rarity = 2,
    cost = 5,
    config = {
        extra = {
            mult_stored = 1,
            mult = 2.25,
            starting_mult = 1,
            exp = 1.5
        }
    },

    loc_vars = function(self, info_queue, card)
        local multer = {
            {
                n = G.UIT.R,
                config = { alin = "cm", padding = 0.05},
                nodes = {
                    {
                        n = G.UIT.C,
                        config = { align = "cm" },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = { text = localize("akyrs_start_with"), colour = G.C.UI.TEXT_INACTIVE, scale = 0.3 }
                            }
                        }
                    },
                    {
                        n = G.UIT.C,
                        config = { align = "cm" },
                        nodes = {
                            SMODS.GUI.operator(0.2),
                            {
                                n = G.UIT.C,
                                config = { align = "cm", padding = 0.1 },
                                nodes = {
                                    AKYRS.faux_score_container(card.ability.extra, "starting_mult", { align = 'lc', w = 1, h = 0.5, scale = 0.15 })
                                }
                            },
                        }
                    },
                    
                }
            },
            {
                n = G.UIT.R,
                config = { alin = "cm", padding = 0.05},
                nodes = {
                    {
                        n = G.UIT.C,
                        config = { align = "cm" },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = { text = localize("akyrs_stored_open"), colour = G.C.UI.TEXT_INACTIVE, scale = 0.3 }
                            }
                        }
                    },
                    {
                        n = G.UIT.C,
                        config = { align = "cm" },
                        nodes = {
                            SMODS.GUI.operator(0.2),
                            {
                                n = G.UIT.C,
                                config = { align = "cm", padding = 0.1 },
                                nodes = {
                                    AKYRS.faux_score_container(card.ability.extra, "mult_stored", { align = 'lc', w = 1, h = 0.5, scale = 0.15 })
                                }
                            },
                        }
                    },
                    {
                        n = G.UIT.C,
                        config = { align = "cm" },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = { text = localize("akyrs_stored_close"), colour = G.C.UI.TEXT_INACTIVE, scale = 0.3 }
                            }
                        }
                    },
                    
                }
            },
        }
        return {
            vars = { card.ability.extra.mult_stored, card.ability.extra.mult, card.ability.extra.starting_mult },
            main_end = multer,
        }
    end,
    calculate = function(self, card, context)
        if context.joker_main and card or context.forcetrigger then
            stored = mult
            mult = mod_mult(card.ability.extra.mult_stored)
            card.ability.extra.mult_stored = stored
            update_hand_text({ immediate = true, nopulse = true, delay = 0 }, { mult_stored = stored })
            
            local ind = AKYRS.find_index(card.area.cards, card)
            if ind and ind > 1 and card.area.cards[ind - 1].config.center_key == card.config.center_key then
                check_for_unlock({type = "akyrs_repeater_into_another_one"})
            end
            return {
                message = "Swapped!",
                xmult = card.ability.extra.mult,
            }
        end
    end,
    blueprint_compat = false,
	demicoloncompat = true,
}

local NON_STONE_UPGRADES = {}
for k, v in pairs(G.P_CENTER_POOLS["Enhanced"]) do
    if v.key ~= 'm_stone' then
        NON_STONE_UPGRADES[#NON_STONE_UPGRADES + 1] = v
    end
end


-- observer
SMODS.Joker {
    atlas = 'AikoyoriJokers',
    pos = {
        x = 1,
        y = 0
    },
    key = "observer",
    rarity = 3,
    cost = 8,
    config = {
        extra = {
            mult_stored = 0,
            multinc = 1,
        },
        name = "Observer"
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = { card.ability.extra.mult_stored, card.ability.extra.multinc }
        }
    end,
    calculate = function(self, card, context)
        if context.post_trigger and context.other_card and card.area and card.area.cards then
            local ind = AKYRS.find_index(card.area.cards, card)
            local scales = false
            if ind then
                if ind > 1 then
                    if card.area.cards[ind - 1] == context.other_card then
                        scales = true
                    end
                end
                if ind < #card.area.cards then
                    if card.area.cards[ind + 1] == context.other_card then
                        scales = true
                    end
                end
            end
            if scales then
                return {
                    func = function ()
                        SMODS.scale_card(card, {
                            ref_table = card.ability.extra,
                            ref_value = "mult_stored",
                            scalar_value = "multinc",
                        })
                    end
                }
            end
        end
        if context.joker_main or context.forcetrigger then
            return {
                mult = card.ability.extra.mult_stored
            }
        end
    end,
	demicoloncompat = true,
    blueprint_compat = true
}
-- quasi connectivity
SMODS.Joker {

    pools = { ["Minecraft"] = true, ["Redstone"] = true },
    atlas = 'AikoyoriJokers',
    pos = {
        x = 2,
        y = 0
    },
    key = "quasi_connectivity",
    rarity = 3,
    cost = 6,
    loc_vars = function(self, info_queue, card)
        return {
            vars = { card.ability.extra.xmult }
        }
    end,
    config = {
        name = "Quasi Connectivity",
        extra = {
            xmult = 6,
            first_hand = true
        }
    },
    calculate = function(self, card, context)
        if context.before and not context.blueprint then
            return {
                func = function()
                local quasiCount = 0
                local jokers = {}
                for i = 1, #G.jokers.cards do
                    if G.jokers.cards[i].ability.name == "Quasi Connectivity" then
                        quasiCount = quasiCount + 1
                    end
                    if (G.jokers.cards[i] ~= card or #G.jokers.cards < 2) then
                        jokers[#jokers + 1] = G.jokers.cards[i]
                    end

                    G.jokers.cards[i]:set_debuff(false)
                end
                -- remove the current card from the list
                if not G.GAME.aiko_has_quasi then
                    jokers[card] = nil
                    G.GAME.aiko_has_quasi = true
                end
                for i = 1, quasiCount do
                    if (#jokers > 0) then
                        local re = 1
                        for i = 1, re do
                            local _card = pseudorandom_element(jokers, pseudoseed('akyrs:quasi_connectivity'))
                            local iter = 1
                            while _card and _card.debuff and iter < #jokers do
                                local _card = pseudorandom_element(jokers, pseudoseed('akyrs:quasi_connectivity'))
                                iter = iter + 1
                            end
                            if _card then
                                _card:set_debuff(true)
                                _card:juice_up(1, 1)
                            end
                            jokers[_card] = nil
                        end
                    end
                end
                G.GAME.aiko_has_quasi = false
                card.ability.extra.first_hand = false
            end
            }
        end
        if context.joker_main or context.forcetrigger then
            return  {
                    xmult = card.ability.extra.xmult,
                }
        end
        if context.selling_card then
            for i = 1, #G.jokers.cards do
                if G.jokers.cards[i].debuff then
                    G.jokers.cards[i]:set_debuff(false)
                end
            end
        end
    end,
	demicoloncompat = true,
    blueprint_compat = true
}
-- diamond pick
SMODS.Joker {
    atlas = 'AikoyoriJokers',
    enhancement_gate = "m_stone",
    pools = { ["Minecraft"] = true },
    pos = {
        x = 3,
        y = 0
    },
    key = "diamond_pickaxe",
    rarity = 2,
    cost = 4,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["m_stone"]
        return {
            vars = { card.ability.extra.chips_adequate, card.ability.extra.chips_take }
        }
    end,
    config = {
        name = "Diamond Pickaxe",
        extra = {
            chip_add = 64,
            chips_adequate = 0,
            chips_take = 10,
        }
    },
    add_to_deck = function (self, card, from_debuff)
        if #SMODS.find_card("j_akyrs_netherite_pickaxe") > 0 then
            check_for_unlock({ type = "akyrs_both_pickaxe" })
        end
    end,
    calculate = function(self, card, context)
        if context.before and not context.blueprint then
            for _, _c in ipairs(context.full_hand) do
                SMODS.calculate_effect({
                    func = function ()
                        if (SMODS.has_enhancement(_c,"m_stone")) then
                            AKYRS.simple_event_add(
                                function ()
                                    if AKYRS.compare(_c.ability.bonus - card.ability.extra.chips_take,">",0) then
                                        AKYRS.juice_like_tarot(_c)
                                        _c.ability.bonus = _c.ability.bonus - card.ability.extra.chips_take
                                        card.ability.extra.chips_adequate = card.ability.extra.chips_adequate + card.ability.extra.chips_take
                                    else
                                        AKYRS.juice_like_tarot(_c)
                                        card.ability.extra.chips_adequate = card.ability.extra.chips_adequate + _c.ability.bonus
                                        _c:set_ability(G.P_CENTERS["c_base"])
                                        _c.ability.bonus = 0
                                    end
                                    return true
                                end
                            )
                        end
                    end,
                    message = localize("k_upgrade_ex")
                }, card)
            end
        end
        if context.joker_main then
            return {
                chips = card.ability.extra.chips_adequate
            }
        end

    end,
	demicoloncompat = true,
    blueprint_compat = true
}
-- netherite pick
SMODS.Joker {
    atlas = 'AikoyoriJokers',
    enhancement_gate = "m_stone",
    pools = { ["Minecraft"] = true },
    pos = {
        x = 4,
        y = 0
    },
    key = "netherite_pickaxe",
    rarity = 3,
    cost = 8,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["m_stone"]
        return {
            vars = { card.ability.extra.xchips_adequate, card.ability.extra.xchips_add_when_stone_gone }
        }
    end,
    add_to_deck = function (self, card, from_debuff)
        if #SMODS.find_card("j_akyrs_diamond_pickaxe") > 0 then
            check_for_unlock({ type = "akyrs_both_pickaxe" })
        end
    end,
    config = {
        name = "Netherite Pickaxe",
        extra = {
            xchip_add = 0.64,
            xchip_storage = 1,
            
            xchips_adequate = 1,
            xchips_add_when_stone_gone = 0.1,

            
            chip_add = 64,
        }
    },
    generate_ui = function(self, info_queue, card, desc_nodes, specific_vars, full_UI_table)
        SMODS.Center.generate_ui(self, info_queue, card, desc_nodes, specific_vars, full_UI_table)
        
        if AKYRS.should_show_card_previews() then
            local cards = {}
            for i = 1,5 do
                local carder = AKYRS.create_random_card("netheritepick")
                carder:set_ability(G.P_CENTERS["m_stone"], true)
                table.insert(cards, carder)
            end
            AKYRS.card_area_preview(G.akyrsCardsPrev, desc_nodes, {
                cards = cards,
                override = true,
                w = 2.2,
                h = 0.6,
                ml = 0,
                scale = 0.5,
                func_delay = 1.0,
                func_after = function(ca) 
                    if ca and ca.cards then
                        for i,k in ipairs(ca.cards) do
                            if not k.removed then
                                SMODS.destroy_cards({k})
                            end
                        end
                    end
                end,
            })
        end
    end,
    calculate = function(self, card, context)
        if context.destroy_card and not context.blueprint then
            for _, _c in ipairs(context.full_hand) do
                if SMODS.has_enhancement(_c,"m_stone") and context.destroy_card == _c then
                    AKYRS.simple_event_add(
                        function ()
                            card.ability.extra.xchips_adequate = card.ability.extra.xchips_adequate + card.ability.extra.xchips_add_when_stone_gone
                            return true
                        end
                    )
                    return {
                        message = localize("k_upgrade_ex"),
                        remove = true
                    }
                end
            end
        end
        if context.joker_main then
            return {
                xchips = card.ability.extra.xchips_adequate
            }
        end

    end,
	demicoloncompat = true,
    blueprint_compat = true
}
-- utage charts
SMODS.Joker {
    pools = { ["Rhythm Games"] = true, ["Maimai"] = true, ["Music"] = true, },
    atlas = 'AikoyoriJokers',
    pos = {
        x = 5,
        y = 0
    },
    key = "utage_charts",
    rarity = 3,
    cost = 4,
    loc_vars = function(self, info_queue, card)
        return {
            vars = { card.ability.play_mod }
        }
    end,
    config = {
        name = "Playable Cards",
        play_mod = 3,
    },
    add_to_deck = function(self, card, from_debuff)
        SMODS.change_play_limit(card.ability.play_mod)
        SMODS.change_discard_limit(card.ability.play_mod)
    end,
    remove_from_deck = function(self, card, from_debuff)
        SMODS.change_play_limit(-card.ability.play_mod)
        SMODS.change_discard_limit(-card.ability.play_mod)
    end,
    blueprint_compat = false,
}

local function is_valid_pool(name)
    return G.P_CENTER_POOLS[name] and true or false
end

-- it is forbidden to dog
SMODS.Joker {
    atlas = 'AikoyoriJokers',
    pos = {
        x = 7,
        y = 0
    },
    key = "it_is_forbidden_to_dog",
    rarity = 3,
    cost = 6,
    loc_vars = function(self, info_queue, card)
        return {
            vars = { 
                card.ability.extra.mult,
            }
        }
    end,
    config = {
        extra = {
            mult = 1.5,
        }
    },
    calculate = function(self, card, context)
        if context.hand_drawn and not context.blueprint then
            local to_be_debuffed = {}
            for _, _card in ipairs(G.play.cards) do if not _card.debuff then table.insert(to_be_debuffed, _card) end end
            for _, _card in ipairs(G.hand.cards) do if not _card.debuff then table.insert(to_be_debuffed, _card) end end
            local card_to_debuff = pseudorandom_element(to_be_debuffed, "akyrs_forbiddendog")
            if card_to_debuff then
                return {
                    func = function ()
                        card_to_debuff:set_debuff(true)
                        card_to_debuff.ability.akyrs_debuffed_by_dog = true
                    end
                }
            end
        end
        if context.debuff_card and context.debuff_card.ability.akyrs_debuffed_by_dog then
            return {
                debuff = true
            }
        end
        if context.after then
            for i, cx in ipairs(context.full_hand) do
                cx.ability.akyrs_debuffed_by_dog = nil
            end
        end
        if context.discard and context.other_card then
            context.other_card.ability.akyrs_debuffed_by_dog = nil
        end
        if context.debuffed_individual and context.other_card.debuff and (context.cardarea == G.hand) then
            return { xmult = card.ability.extra.mult }
        end
    end,
	demicoloncompat = true,
    blueprint_compat = true,
}

-- eat pant
SMODS.Joker {
    atlas = 'AikoyoriJokers',
    pos = {
        x = 8,
        y = 0
    },
    pools = { ["Meme"] = true },
    key = "eat_pant",
    rarity = 3,
    cost = 6,
    loc_vars = function(self, info_queue, card)
        return {
            vars = { 
             },
        }
    end,
    config = {
        extra = {
            extra = 16,
            card_target = 4,
            Xmult = 1,
        }
    },
    calculate = function(self, card, context)
        if context.destroy_card then
            if context.scoring_name == 'Two Pair' then
                if context.destroy_card:get_id() == context.full_hand[1]:get_id() then
                    return {
                        remove = true,
                    }
                end
            end
        end
    end,
	demicoloncompat = true,
    blueprint_compat = true,
}



-- yona yona dance
SMODS.Joker {
    atlas = 'AikoyoriJokers',
    pos = {
        x = 0,
        y = 1
    },
    pools = { ["J-POP"] = true },
    key = "yona_yona_dance",
    rarity = 3,
    cost = 8,
    loc_vars = function(self, info_queue, card)
        if AKYRS.config.show_joker_preview then
            info_queue[#info_queue+1] = AKYRS.DescriptionDummies["dd_akyrs_yona_yona_ex"]
        end
        return {
            vars = { 
                card.ability.extra.times,
            }
        }
    end,
    config = {
        extra = {
            times = 2
        },
    },

    calculate = function(self, card, context)
        if context.repetition and (context.other_card:get_id() == 4 or context.other_card:get_id() == 7) then
            return {
                message = localize('k_again_ex'),
                repetitions = card.ability.extra.times,
            }
        end
    end,
    blueprint_compat = true,
	demicoloncompat = true,
}
--[[        if dead then
            info_queue[#info_queue+1] = G.P_CENTERS["j_ceremonial"]
            info_queue[#info_queue+1] = G.P_CENTERS["m_stone"]
            info_queue[#info_queue+1] = G.P_CENTERS["j_akyrs_7wonders"]
            info_queue[#info_queue+1] = {set = "DescriptionDummy", key = "dd_akyrs_tldr_tldr_absurd", vars = {card.ability.extra.xmult}}
        else
            --info_queue[#info_queue+1] = {set = "DescriptionDummy", key = "dd_akyrs_tldr_tldr", vars = {card.ability.extra.mult}}
        end
]]
SMODS.Joker {
    key = "tldr_joker",
    atlas = 'AikoyoriJokers',
	pools = { ["Meme"] = true },
    pos = {
        x = 6,
        y = 1
    },
    soul_pos = {
        x = 7,
        y = 1
    },
    rarity = 1,
    cost = 2,
    loc_vars = function(self, info_queue, card)

    
        info_queue[#info_queue+1] = G.P_TAGS["tag_charm"]
        info_queue[#info_queue+1] = G.P_CENTERS["c_akyrs_umbral_intrusive_thoughts"]
        local completed_nodes = {}
        for i = 1, 10 do
            local is_completed = AKYRS.get_tldr_condition_from_index(i)
            completed_nodes[#completed_nodes+1] = {
                n = G.UIT.T,
                config = {
                    colour = is_completed and G.C.GREEN or G.C.RED,
                    scale = 0.4,
                    text = i
                }
            }
        end
        return {
            scale = 0.9,
            vars = { 
                card.ability.extra.xmult_adequate,
                card.ability.extra.mult_adequate
            },
            main_end = {
                { n = G.UIT.R, config = { padding = 0.1, colour = G.C.CLEAR, r = 0.1}, nodes = {
                    AKYRS.ui_auto_table(completed_nodes, { columns = 5, w = 0.5, h = 0.5 })
                }}
            }
        }
    end,
    config = {
        extra = {
            mult_adequate = 2,
            xmult_adequate = 4.5,
            xmult = 3
        },
    },
    calculate = function(self, card, context)
        if context.joker_main and G.GAME.akyrs_tldr_conditions_all_done then
            return  {
                xmult = card.ability.extra.xmult_adequate
            }
        end
        if context.individual and not context.before and not context.after and not context.end_of_round and not G.GAME.akyrs_tldr_conditions_all_done then
            if context.cardarea == G.hand or context.cardarea == G.play then
                return {
                    mult = card.ability.extra.mult_adequate
                }
            end 
        end
    end,
    blueprint_compat = true,
	demicoloncompat = true,
}

SMODS.Joker {
    atlas = 'AikoyoriJokers',
    key = "reciprocal_joker",
    pos = {
        x = 1,
        y = 1
    },
    rarity = 1,
    cost = 2,
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
            }
        }
    end,
    config = {
        extra = {
        },
    },
    calculate = function(self, card, context)
        if context.joker_main or context.forcetrigger then
            return {
                message = localize('k_akyrs_reciprocaled'),
                func = function()
                    mult = mod_mult(hand_chips / mult)

                    update_hand_text({ delay = 0, immediate = false }, { mult = mult, chips = hand_chips })
                end
            }
        end
    end,
	demicoloncompat = true,
    blueprint_compat = true,
}

SMODS.Joker {
    atlas = 'AikoyoriJokers2',
    key = "inverse_joker",
    pos = {
        x = 3,
        y = 0,
    },
    rarity = 1,
    cost = 2,
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
            }
        }
    end,
    config = {
        extra = {
        },
    },
    calculate = function(self, card, context)
        if context.joker_main or context.forcetrigger then
            return {
                message = localize('k_akyrs_inversed'),
                func = function()
                    hand_chips = mod_mult(mult / hand_chips)

                    update_hand_text({ delay = 0, immediate = false }, { mult = mult, chips = hand_chips })
                end
            }
        end
    end,
	demicoloncompat = true,
    blueprint_compat = true,
}

SMODS.Joker {
    atlas = 'AikoyoriJokers',
    key = "kyoufuu_all_back",
    pools = { ["Vocaloid"] = true, ["J-POP"] = true },
    pos = {
        x = 2,
        y = 1
    },
    rarity = 1,
    cost = 3,
    loc_vars = function(self, info_queue, card)
        return {
        }
    end,
    config = {
        extra = {
        },
    },
    calculate = function(self, card, context)
        if context.hand_drawn or context.forcetrigger then
            return {
                message = localize('k_akyrs_drawn_discard'),
                func = function()
                    AKYRS.simple_event_add(
                        function ()
                            G.FUNCS.draw_from_discard_to_deck()

                            AKYRS.simple_event_add(
                                function ()
                                    AKYRS.remove_dupes(G.deck.cards)
                                    return true
                                end, 0
                            )
                            return true
                        end, 0
                    )
                end
            }
        end
    end,
    blueprint_compat = false,
}

SMODS.Joker {
    atlas = 'AikoyoriJokers',
    pools = { ["Tech"] = true, },
    key = "2fa",
    pos = {
        x = 3,
        y = 1
    },
    rarity = 1,
    cost = 3,
    loc_vars = function(self, info_queue, card)
        if AKYRS.config.show_joker_preview then
            info_queue[#info_queue + 1] = AKYRS.DescriptionDummies["dd_akyrs_2fa_example"]
        end
        return {
            vars = {
                card.ability.extra.extra,
                card.ability.extra.chips
            }
        }
    end,
    config = {
        extra = {
            chips = 0,
            extra = 8,
        },
    },
    calculate = function(self, card, context)
        if context.before or context.forcetrigger and not context.blueprint then
            for i, _card in ipairs(G.play.cards) do
                SMODS.scale_card(card, { ref_table = card.ability.extra, ref_value = "chips", scalar_value = "extra" })
            end
            return {
                message = localize("k_akyrs_2fa_generate")
            }
        end
        if (context.joker_main or context.forcetrigger) then
            return {
                chips = card.ability.extra.chips
            }
        end
        if context.end_of_round and context.main_eval and not context.blueprint then
            return {
                message = localize("k_akyrs_2fa_reset"),
                func = function()
                    card.ability.extra.chips = card.ability.extra.chips / 2
                end
            }
        end
        if context.after and not context.blueprint then
            return {
                func = function()
                    AKYRS.do_things_to_card(G.play.cards, function (cdx, index)
                        local original_rank = cdx:get_id()
                        local original_suit = cdx.base.suit
                        local _rank = nil
                        local _suit = nil
                        while _rank == nil or _suit == nil do
                            _rank = pseudorandom_element(SMODS.Ranks, pseudoseed('akyrs2far'))
                            _suit = pseudorandom_element(SMODS.Suits, pseudoseed('akyrs2fas'))
                        end
                        assert(SMODS.change_base(cdx, _suit.key, _rank.key))          
                    end)
                    delay(4.0)
                end,
                message = localize("k_akyrs_2fa_regen"),
            }
        end
    end,
    demicoloncompat = true,
    blueprint_compat = true,
}
-- gaslighting 
SMODS.Joker{
    
    atlas = 'AikoyoriJokers',
    key = "gaslighting",
    pos = {
        x = 4,
        y = 1
    },
    rarity = 1,
    cost = 4,
    config = {
        extra = {
            xmult = 1,
            extra = 0.5,
            chance = 3,
            super_mario = 1,
        },
    },
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.extra,
                card.ability.extra.xmult,
            }
        }
    end,
    calculate = function(self, card, context)
        if context.joker_main or context.forcetrigger then
            return {
                xmult = card.ability.extra.xmult
            }
        end
        if context.final_scoring_step and G.GAME.blind and not context.blueprint then
                G.E_MANAGER:add_event(
                    Event{
                        func = function ()
                            if SMODS.last_hand_oneshot then
                                SMODS.reset_card(card, {
                                    ref_table = card.ability.extra,
                                    ref_value = 'xmult',
                                    reset_value = 1,
                                })
                            else 
                                
                                SMODS.scale_card(card, { ref_table = card.ability.extra, ref_value = "xmult", scalar_value = "extra" })
                            end
                            return true
                        end
                    }
                )
                if SMODS.last_hand_oneshot then
                    return {
                        message = localize("k_akyrs_extinguish")
                    }
                else 
                    return {
                        message = localize("k_akyrs_burn"),
                    }
                end
        end
 
    end,
    demicoloncompat = true,
    blueprint_compat = true,
}

-- hibana 
SMODS.Joker{
    atlas = 'AikoyoriJokers',
    key = "hibana",
    pools = { ["Vocaloid"] = true, ["J-POP"] = true },
    pos = {
        x = 5,
        y = 1
    },
    soul_pos = {
        x = 8,
        y = 1
    },
    rarity = 3,
    cost = 7,
    possible_table = {
        {"Ace", "Rank", {"k_aces", "dictionary"}},
        {"Face Cards", "Condition", {"k_face_cards","dictionary"}},
        {"Hearts", "Suit", {"Hearts", 'suits_plural'}},
        {"5", "Rank", {"5", "ranks"}}
    },
    config = {
        immutable = {
            akyrs_cycler = 1,
        },
    },
    set_ability = function (self, card, initial, delay_sprites)
        if card.ability.immutable.akyrs_cycler ~= 1 and card.ability.immutable.akyrs_cycler ~= 2 and card.ability.immutable.akyrs_cycler ~= 3 and card.ability.immutable.akyrs_cycler ~= 4 then
            card.ability.immutable.akyrs_cycler = 1
        end
    end,
    loc_vars = function(self, info_queue, card)
        if card.ability.immutable.akyrs_cycler ~= 1 and card.ability.immutable.akyrs_cycler ~= 2 and card.ability.immutable.akyrs_cycler ~= 3 and card.ability.immutable.akyrs_cycler ~= 4 then
            card.ability.immutable.akyrs_cycler = 1
        end
        local table = self.possible_table[math.floor(card.ability.immutable.akyrs_cycler)]
        info_queue[#info_queue+1] = { key = "dd_akyrs_hibana_conditions", set = "DescriptionDummy"}
        return {
            vars = {
                localize(table[3][1],table[3][2]),
                card.ability.immutable.akyrs_cycler,
            }
        }
    end,
    calculate = function (self, card, context)
        if context.akyrs_mod_card_draw and context.sort_area == G.deck then
            local is_mod = false
            for _, prio in ipairs(context.priorities) do
                local cx = prio.card
                local pos, tot = AKYRS.where_self_in_scoring(card)
                local priority = (tot - pos) + 1
                if card.ability.immutable.akyrs_cycler == 1 then
                    if cx:get_id() == 14 then
                        prio.priority = prio.priority + priority
                        is_mod = true
                    end
                elseif card.ability.immutable.akyrs_cycler == 2 then
                    if cx:is_face() then
                        prio.priority = prio.priority + priority
                        is_mod = true
                    end
                elseif card.ability.immutable.akyrs_cycler == 3 then
                    if cx:is_suit("Hearts") then
                        prio.priority = prio.priority + priority
                        is_mod = true
                    end
                elseif card.ability.immutable.akyrs_cycler == 4 then
                    if cx:get_id() == 5 then
                        prio.priority = prio.priority + priority
                        is_mod = true
                    end
                end
            end
            return {
                priority_modified = is_mod,
            }
        end
        if ((context.end_of_round and context.main_eval) or context.forcetrigger) then
            if card.ability.immutable.akyrs_cycler ~= 1 and card.ability.immutable.akyrs_cycler ~= 2 and card.ability.immutable.akyrs_cycler ~= 3 and card.ability.immutable.akyrs_cycler ~= 4 then
                card.ability.immutable.akyrs_cycler = 1
            end
            card.ability.immutable.akyrs_cycler = (card.ability.immutable.akyrs_cycler % 4) + 1
            return {
                message = localize('k_akyrs_hibana_change')
            }
        end
    end,
    add_to_deck = function (self, card, from_debuff)        
        card.ability.immutable.akyrs_cycler = math.floor(card.ability.immutable.akyrs_cycler)
    end,
    remove_from_deck = function (self, card, from_debuff)

    end,
    demicoloncompat = true,
    hpot_unbreedable = true,
}


SMODS.Joker{
    atlas = 'AikoyoriJokers',
    key = "centrifuge",
    pools = { ["Science"] = true },
    pos = {
        x = 0, y = 2
    },
    rarity = 2,
    cost = 2,
    config = {
        extra = {
            rank_delta = 1,
            chips = 4,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                1,
                card.ability.extra.chips
            }
        }
    end,
    calculate = function (self, card, context)
        if context.after and #G.play.cards >= 3 and not context.blueprint then

            for i, card2 in ipairs(G.play.cards) do
                
                G.E_MANAGER:add_event(Event{
                    trigger = 'after',
                    blocking = false,
                    -- the abs thing is so it does the center to the sides effect
                    delay = 0.2*AKYRS.get_speed_mult(card),
                    func = function ()
                        if G.play and G.play.cards then
                            local percent = math.abs(1.15 - (i-0.999)/(#G.play.cards-0.998)*0.3)
                            if G.play.cards[i] then
                                G.play.cards[i]:flip()
                            end
                            play_sound('card1', percent);
                        end
                        return true
                    end
                })
                --[[
                G.E_MANAGER:add_event(
                    Event{
                        trigger = 'after',
                        delay = 0.5*AKYRS.get_speed_mult(card),
                        func = function ()
                            local rankToChangeTo = card2.base.value
                            local ed = poll_edition("akyrs_centrifuge_absurd_edition",1, true, true)
                            local en = SMODS.poll_enhancement({guaranteed = true, key = "akyrs_centrifuge_absurd"})
                            if type(en) == "string" then en = G.P_CENTERS[en] end
                            local rim = true
                            if i == 1 or i == #G.play.cards then
                                rankToChangeTo = pseudorandom_element(SMODS.Ranks[card2.base.value].next,pseudoseed("akyrscentrifuge"))
                            else
                                en = G.P_CENTERS["m_akyrs_scoreless"]
                                rankToChangeTo = pseudorandom_element(SMODS.Ranks[card2.base.value].prev,pseudoseed("akyrscentrifuge"))
                                rim = false
                            end
                            card2:flip()
                            assert(SMODS.change_base(card2, nil, rankToChangeTo))
                            return true
                        end
                    }
                )]]
            end
            delay(0.1*AKYRS.get_speed_mult(card)+0.3*#G.play.cards)
        end
        if context.joker_main then
            return {
                chips = card.ability.extra.chips * #G.play.cards,
                message = localize("k_akyrs_centrifuged")
            }
        end
    end,
    demicoloncompat = true,

}


SMODS.Joker{
    atlas = 'AikoyoriJokers',
    key = "neurosama",
    pools = { ["Vtuber"] = true, },
    pos = {
        x = 1, y = 2
    },
    rarity = 3,
    cost = 6,
    config = {
        name = "Neuro Sama",
        extras = {
            xmult = 1,
            xmult_inc = 0.05,
        }
    },
    loc_vars = function (self,info_queue, card)
        return {
            vars = {
                card.ability.extras.xmult,
                card.ability.extras.xmult_inc
            }
        }
    end,
    calculate = function (self, card, context)
        if context.individual and context.cardarea == G.play and not context.blueprint then
            local s = AKYRS.get_suit_freq_from_cards(G.play.cards)
            if s then
                if (context.other_card:is_suit("Hearts") or (context.other_card:is_suit("Spades"))) and (s["Spades"] > 0 and s["Hearts"] > 0) then
                    return {
                        func = function ()
                            SMODS.scale_card(card, { ref_table = card.ability.extras, ref_value = "xmult", scalar_value = "xmult_inc" })
                        end
                    }
                end
            end
        end
        if context.joker_main or context.forcetrigger then
            return {
                xmult = card.ability.extras.xmult
            }
        end
    end,
    blueprint_compat = true,
    demicoloncompat = true,
    hpot_unbreedable = true,
}

SMODS.Joker{
    atlas = 'AikoyoriJokers',
    key = "evilneuro",
    pools = { ["Vtuber"] = true, },
    pos = {
        x = 2, y = 2
    },
    rarity = 3,
    cost = 6,
    config = {
        name = "Evil Neuro",
        extras = {
            xchips = 1,
            xchips_inc = 0.05,
        }
    },
    loc_vars = function (self,info_queue, card)
        return {
            vars = {
                card.ability.extras.xchips,
                card.ability.extras.xchips_inc
            }
        }
    end,
    calculate = function (self, card, context)
        if context.individual and context.cardarea == G.play and not context.blueprint and not next(context.poker_hands["Flush"]) then
            local s = AKYRS.get_suit_freq_from_cards(G.play.cards)
            if s then
                if (context.other_card:is_suit("Clubs") or (context.other_card:is_suit("Diamonds"))) and (s["Clubs"] > 0 and s["Diamonds"] > 0) then
                    return {
                        message_card = card,
                        func = function ()
                            SMODS.scale_card(card, { ref_table = card.ability.extras, ref_value = "xchips", scalar_value = "xchips_inc" })
                        end
                    }
                end
            end
        end
        if context.joker_main or context.forcetrigger then
            return {
                xchips = card.ability.extras.xchips
            }
        end
    end,
    blueprint_compat = true,
    demicoloncompat = true,
    hpot_unbreedable = true,
}

-- happy ghast family

-- also for future reference scale_card should not be used on round timer

SMODS.Joker{
    atlas = 'AikoyoriJokers',
    key = "dried_ghast",
    pools = { ["Minecraft"] = true, },
    pos = {
        x = 3, y = 2
    },
    rarity = 3,
    cost = 6,
    config = {
        name = "Dried Ghast",
        extras = {
            rounds_left = 2
        }
    },
    loc_vars = function (self,info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["j_akyrs_ghastling"]
        return {
            vars = {
                card.ability.extras.rounds_left,
                2
            }
        }
    end,
    calculate = function (self, card, context)
        if context.setting_blind and not context.blueprint then
            return {
                message = localize("k_akyrs_dried"),
                func = function ()
                    card.ability.current_round_discards = G.GAME.round_resets.discards
                    G.GAME.current_round.discards_left = 0
                end
            }
        end
        if context.selling_card and context.card == card and not context.blueprint then
            G.GAME.current_round.discards_left = card.ability.current_round_discards 
        end
        if ((context.end_of_round and context.main_eval) or context.forcetrigger) and not context.blueprint then
            if not card.ability.do_not_decrease then
                return {
                    message = localize("k_akyrs_moisture"),
                    func = function ()
                        card.ability.extras.rounds_left = card.ability.extras.rounds_left - 1
                        if card.ability.extras.rounds_left <= 0 then
                            SMODS.destroy_cards({card})
                            local c = SMODS.add_card({ key = "j_akyrs_ghastling"})
                            c.ability.akyrs_from_dried = true
                        end
                    end
                }
            else
                return {
                    func = function ()
                        card.ability.do_not_decrease = false
                    end
                }
            end

        end
    end,
    demicoloncompat = true,
}

SMODS.Joker{
    atlas = 'AikoyoriJokers',
    key = "ghastling",
    pools = { ["Minecraft"] = true, },
    pos = {
        x = 4, y = 2
    },
    rarity = 3,
    cost = 8,
    config = {
        name = "Ghastling",
        extras = {
            rounds_left = 20,
            mult = 6,
            mult_g = 4,
        }
    },
    in_pool = function (self, args)
        return false
    end,
    loc_vars = function (self,info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["j_akyrs_happy_ghast"]
        return {
            vars = {
                card.ability.extras.rounds_left,
                card.ability.extras.mult,
                card.ability.extras.mult_g,
                
            }
        }
    end,
    calculate = function (self, card, context)
        if (context.after and context.cardarea == G.jokers or context.forcetrigger) and not context.blueprint then
            if not card.ability.do_not_decrease then
                return {
                    message = localize("k_akyrs_growth"),
                    func = function ()
                        card.ability.extras.rounds_left = card.ability.extras.rounds_left - (#SMODS.find_card("j_ice_cream") + 1)
                        if card.ability.extras.rounds_left <= 0 then
                            SMODS.destroy_cards({card})
                            if card.ability.akyrs_from_dried then
                                check_for_unlock({ type = "akyrs_happy_ghast_grown_from_dried"})
                            end
                            SMODS.add_card({ key = "j_akyrs_happy_ghast"})
                        end
                    end
                }
            else
                return {
                    func = function ()
                        card.ability.do_not_decrease = false
                    end
                }
            end

        end
        if (context.end_of_round and context.main_eval) then
            return {
                func = function ()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extras,
                        ref_value = 'mult',
                        scalar_value = 'mult_g',
                    })
                end
            }
        end
        if (context.joker_main or context.forcetrigger) then
            return {
                mult = card.ability.extras.mult
            }
        end
    end,
    demicoloncompat = true,
    blueprint_compat = true
}


SMODS.Joker{
    atlas = 'AikoyoriJokers',
    key = "happy_ghast",
    pools = { ["Minecraft"] = true, },
    pos = {
        x = 5, y = 2
    },
    rarity = 3,
    cost = 10,
    config = {
        name = "Happy Ghast",
        extras = {
            xmult = 4.32,
        }
    },
    in_pool = function (self, args)
        return false
    end,
    loc_vars = function (self,info_queue, card)
        return {
            vars = {
                card.ability.extras.xmult,
            }
        }
    end,
    calculate = function (self, card, context)
        if context.joker_main or context.forcetrigger then
            return {
                xmult = card.ability.extras.xmult
            }
        end
    end,
    demicoloncompat = true,
    blueprint_compat = true
}

-- charred roach
SMODS.Joker{
    atlas = 'AikoyoriJokers',
    pools = { ["Meme"] = true, },
    key = "charred_roach",
    pos = {
        x = 6, y = 2
    },
    rarity = 2,
    cost = 7,
    config = {
        name = "Charred Roach",
        extras = {
        }
    },
    demicoloncompat = true,
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["e_akyrs_burnt"]
        
    end,
    calculate = function (self, card, context)
        if context.akyrs_card_remove and context.card_getting_removed.config.center_key ~= "j_akyrs_charred_roach" and not (context.card_getting_removed.edition and context.card_getting_removed.edition.key == "e_akyrs_burnt")
        then
            return {
                func = function ()
                    local crm = context.card_getting_removed
                    if crm.ability.set == "Joker" and crm.config.center_key ~= "j_akyrs_ash_joker" then
                        local copy = copy_card(crm,nil,nil,nil, true)
                        copy:set_edition('e_akyrs_burnt')
                        copy.sell_cost = 0
                        G.jokers:emplace(copy)
                    end
                    if (crm.ability.set == "Enhanced" or crm.ability.set == "Default") and not (SMODS.has_enhancement(crm,"m_akyrs_ash_card")) then
                        G.playing_card = (G.playing_card and G.playing_card + 1) or 1
                        local copy = copy_card(crm,nil,nil,G.playing_card, true)
                        G.deck.config.card_limit = G.deck.config.card_limit + 1
                        table.insert(G.playing_cards, copy)
                        copy:set_edition('e_akyrs_burnt')
                        if #G.hand.cards > 0 then
                            G.hand:emplace(copy)
                        else
                            G.deck:emplace(copy)
                        end
                        copy:add_to_deck()
                        copy.sell_cost = 0
                        copy:start_materialize(nil)
                        playing_card_joker_effects({copy})
                    end
                end
            }
        end
    end

}
-- ash joker
SMODS.Joker{
    atlas = 'AikoyoriJokers',
    key = "ash_joker",
    pos = {
        x = 7, y = 2
    },
    rarity = 1,
    cost = 0,
    config = {
        name = "Ash Joker",
        extras = {
            chips = 35,
            chips_gain = 15,
            echips = 2,
            odds = 4
        }
    },
    loc_vars = function (self, info_queue, card)
        local n, d = SMODS.get_probability_vars(card, 1, card.ability.extras.odds, 'akyrs_ash_joker_adequate')
        return {
            vars = {
                card.ability.extras.chips,
                n,
                d,
                card.ability.extras.chips_gain
            }
        }
    end,
    calculate = function (self, card, context)
        if context.joker_main or context.forcetrigger then
            return {
                chips = card.ability.extras.chips
            }
        end
        if (context.end_of_round and context.main_eval) then
            local odder = SMODS.pseudorandom_probability(card,"akyrs_ash_joker_adequate", 1, card.ability.extras.odds)
            if odder then
                card.ability.akyrs_ash_disintegrate = odder
            else
                SMODS.scale_card(card, { ref_table = card.ability.extras, ref_value = "chips", scalar_value = "chips_gain" })
            end
        end
    end,
    demicoloncompat = true,
}
-- chicken jockey
SMODS.Joker{
    atlas = 'AikoyoriJokers',
    pools = { ["Meme"] = true, },
    key = "chicken_jockey",
    pos = {
        x = 9, y = 2
    },
    rarity = 2,
    cost = 6,
    config = {
        name = "Chicken Jockey",
        extras = {
            count = 0,
        }
    },
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = localize{key = "j_popcorn", vars = {20,4}}
        return {
            vars = {
            }
        }
    end,
    blueprint_compat = true,
	demicoloncompat = true,
    calculate = function (self, card, context)
        if context.buying_card and context.card.ability.set ~= "Joker" then
            --- @type Card
            local _c = context.card
            AKYRS.simple_event_add(function ()
                if AKYRS.has_room(G.jokers) then
                    SMODS.add_card({ set = "Joker", key = "j_popcorn"})
                    card.ability.extras.count = (card.ability.extras.count or 0) + 1
                    if card.ability.extras.count >= 5 then
                        unlock_achievement("ach_akyrs_average_daily_scrandle")
                    end
                end
                return true
            end,0)
        end
    end
}


-- TETORIS
SMODS.Joker {
    key = "tetoris",
    pools = { ["Vocaloid"] = true, ["J-POP"] = true , ["Teto"] = true },
    atlas = 'AikoyoriJokers',
    pos = {
        x = 0, y = 3
    },
    rarity = 3,
    cost = 10,
    config = {
        name = "Tetoris",
        extras = {
            immutable = {
                counter = 0
            }
        }
    },
    loc_vars = function (self, info_queue, card)
    end,
    calculate = function (self, card, context)
    end,
    hpot_unbreedable = true,
    blueprint_compat = false,
}

SMODS.Joker{
    pools = { ["Rhythm Games"] = true, ["Maimai"] = true, ["Music"] = true,  },
    key = "mukuroju_no_hakamori",
    atlas = 'AikoyoriJokers',
    pos = {
        x = 3, y = 3
    },
    rarity = 3,
    cost = 7,
    config = {
        name = "躯樹の墓守",
        extras = {
            xmult = 1,
            xmult_add = 0.5,
            target = 8,
            reached = 0,
        }
    },
    loc_vars = function (self, info_queue, card)
        local vars = {
                card.ability.extras.xmult_add,
                card.ability.extras.xmult,
                card.ability.extras.target,
                card.ability.extras.reached,
            }
        info_queue[#info_queue+1] = { key = "dd_akyrs_mukuroju_no_hakamori"..((card.akyrs_hover_num) % 2 == 0 and "_en" or ""), set = "DescriptionDummy", vars = vars}
        return {
            key = self.key ..((card.akyrs_hover_num) % 2 == 0 and "" or "_en"),
            vars = vars
        }
    end,
    calculate = function (self, card, context)
        if context.change_rank then
            return {
                func = function()
                    card.ability.extras.reached = card.ability.extras.reached + 1 
                    if card.ability.extras.reached >= card.ability.extras.target then
                        SMODS.scale_card(card, { ref_table = card.ability.extras, ref_value = "xmult", scalar_value = "xmult_add" })
                        card.ability.extras.reached = 0
                    end
                end
            }
        end
        if context.joker_main then
            return {
                xmult = card.ability.extras.xmult
            }
        end
    end,
    blueprint_compat = true,
    perishable_compat = false,

}
SMODS.Joker{
    pools = { ["Minecraft"] = true },
    key = "emerald",
    atlas = 'AikoyoriJokers',
    pos = {
        x = 4, y = 3
    },
    rarity = "akyrs_emerald",
    cost = 2,
    config = {
        name = "Emerald",
        extras = {
            xcost = 2,
            pluscost = 4,
            ecost = 2,
            amnt = 0,
        },
        emerald_sell_cost = 15,
    },
    add_to_deck = function (self, card, from_debuff)
        G.GAME.akyrs_has_capability_to_trade = true
        AKYRS.simple_event_add(function ()
            local emerald_list = AKYRS.filter_table(G.jokers.cards, function (cd, ind)
                return cd.config.center.key == self.key
            end, true, true)
            --print(#emerald_list, G.jokers.config.card_limit, #emerald_list == G.jokers.config.card_limit)
            if #emerald_list == G.jokers.config.card_limit then
                check_for_unlock({ type = "full_emerald_in_slot" })
            end
            return true
        end, 0, "akyrs_desc")
    end,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.xcost,
                card.cost,
                card.ability.extras.amnt,
                card.ability.emerald_sell_cost,
                elements = {
                    AKYRS.emerald_icon({ scale = 0.6 })
                },
            }
        }
    end,
    in_pool = function (self, args)
        return true, {
            allow_duplicates = next(SMODS.find_card("j_akyrs_emerald"))
        }       
    end,
    add_to_deck = function (self, card, from_debuff)
        if not AKYRS.ShopPages['shoppage_akyrs_villager_trading']:is_enabled() then
            AKYRS.toggle_shop_availability('shoppage_akyrs_villager_trading', true)
            G.FUNCS.akyrs_shift_hud(true)
        end
    end,
}
SMODS.Joker{
    pools = { ["Terraria"] = true, },
    key = "shimmer_bucket",
    atlas = 'AikoyoriJokers',
    pos = {
        x = 5, y = 3
    },
    rarity = 3,
    cost = 15,
    config = {
        name = "Shimmer Bucket",
        extras = {
            create_factor = 2,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.create_factor,
            }
        }
    end,
    calculate = function (self, card, context)
        if context.ending_shop and not context.blueprint then
            local index = AKYRS.find_index(G.jokers.cards,card)
            if index and #G.jokers.cards > 1 and G.jokers.cards[index-1] and index > 1 then
                local othercard = G.jokers.cards[index-1]
                if not SMODS.is_eternal(othercard,card) then
                    local rarity = othercard.config.center.rarity
                    SMODS.destroy_cards({othercard})
                    othercard:remove_from_deck()
                    for i=1, card.ability.extras.create_factor do
                        SMODS.calculate_effect({
                            func = function ()
                                SMODS.add_card{rarity = AKYRS.rarity_map(rarity), set = "Joker", legendary = (rarity == 4)}
                            end
                        }, card)
                    end
                    AKYRS.simple_event_add(function ()
                        SMODS.destroy_cards({card})
                        return true
                    end)
                end
            end
        end
    end,
    eternal_compat = false
}

SMODS.Joker{
    key = "space_elevator",
    pools = { ["Satisfactory"] = true, },
    atlas = 'AikoyoriJokers',
    pos = {
        x = 6, y = 3
    },
    rarity = 2,
    cost = 7,
    config = {
        name = "Space Elevator",
        extras = {
            phase = 1,
            target_play = 10,
            played = 0,
            target_rank = nil,
            ranks_chosen = {}
        }
    },
    loc_vars = function (self, info_queue, card)
        card.ability.extras.phase = math.floor(card.ability.extras.phase)
        card.ability.extras.target_play = math.floor(card.ability.extras.target_play)
        
        if card.ability.extras.phase > 5 or card.ability.extras.phase < 1 then 
            card.ability.extras.phase = 1
        end
        return {
            vars = {
                card.ability.extras.target_play,
                card.ability.extras.target_rank and localize(card.ability.extras.target_rank,"ranks") or "<"..localize("k_rank")..">",
                card.ability.extras.phase,
                card.ability.extras.played,
            }
        }
    end,
    add_to_deck = function (self, card, from_debuff)
        local r = pseudorandom_element(AKYRS.get_p_card_ranks(card.ability.extras.ranks_chosen),pseudoseed("akyrs_space_elevator")) 
            or pseudorandom_element(SMODS.Ranks,pseudoseed("akyrs_space_elevator")) 
        if r then
            card.ability.extras.target_rank = r.key
            card.ability.extras.ranks_chosen[r.key] = true
        end
        card.ability.extras.played = 0
    end,
    calculate = function (self, card, context)
        if context.individual and not context.forcetrigger and not context.repetition and not context.repetition_only and not context.blueprint and not context.retrigger_joker and context.cardarea == G.play then
            if not SMODS.has_no_rank(context.other_card) and context.other_card.base.value then
                if context.other_card.base.value == card.ability.extras.target_rank then
                    card.ability.extras.played = card.ability.extras.played + 1
                    --print(card.ability.extras.played)
                    if card.ability.extras.played >= card.ability.extras.target_play then
                        card.ability.extras.phase = card.ability.extras.phase + 1
                        local r = pseudorandom_element(AKYRS.get_p_card_ranks(card.ability.extras.ranks_chosen),pseudoseed("akyrs_space_elevator"))
                        if not r then
                            EMPTY(card.ability.extras.ranks_chosen)
                            r = pseudorandom_element(AKYRS.get_p_card_ranks(card.ability.extras.ranks_chosen),pseudoseed("akyrs_space_elevator"))
                        end
                        if r then
                            card.ability.extras.target_rank = r.key
                            card.ability.extras.ranks_chosen[r.key] = true
                        end
                        if card.ability.extras.phase > 5 then
                            SMODS.add_card{ key = "c_soul", set = "Spectral", edition = "e_negative"}
                            card.ability.extras.phase = 1
                        else
                            SMODS.add_card{ set = "Spectral", edition = "e_negative" }
                        end
                        card.ability.extras.target_play = pseudorandom(pseudoseed("akyrs_space_elevator_num"),5*card.ability.extras.phase+7,7*card.ability.extras.phase)
                        card.ability.extras.played = 0
                        return {
                            message = localize("k_akyrs_sendoff")
                        }
                    else
                        return {
                            message = localize("k_akyrs_received")
                        }
                    end
                end
            end
        end
    end,
    perishable_compat = false
}


SMODS.Joker{
    key = "turret",
    atlas = 'AikoyoriJokers',
    pools = { ["Portal"] = true, },
    pos = {
        x = 7, y = 3
    },
    rarity = 2,
    cost = 4, 
    config = {
        extras = {
            mulx = 2
        }
    },
    loc_vars = function (self, info_queue, card)
        if G.jokers then
            local index = AKYRS.find_index(G.jokers.cards,card)
            if index and #G.jokers.cards > 1 and G.jokers.cards[index+1] and index < #G.jokers.cards then
                local othercard = G.jokers.cards[index+1]
                return {
                    vars = 
                    {
                        math.max(othercard.sell_cost * card.ability.extras.mulx,0),
                        card.ability.extras.mulx
                    }
                }
            end
        end
        return {
            vars = {
                "??",
                card.ability.extras.mulx
            }
        }
    end,
    calculate = function (self, card, context)
        if context.selling_card and context.card == card and not context.blueprint then
            
            local index = AKYRS.find_index(G.jokers.cards,card)
            if index and #G.jokers.cards > 1 and G.jokers.cards[index+1] and index < #G.jokers.cards then
                local othercard = G.jokers.cards[index+1]
                return {
                    func = function ()
                        SMODS.destroy_cards({othercard}, {bypass_eternal = true})
                    end,
                    dollars = math.max(othercard.sell_cost * card.ability.extras.mulx,0)
                }
            end
        end
    end,
    eternal_compat = false,
}
SMODS.Joker{
    key = "aether_portal",
    atlas = 'AikoyoriJokers',
    pools = { ["Minecraft"] = true, },
    pos = {
        x = 8, y = 3
    },
    blueprint_compat = false,
    rarity = 2,
    cost = 7, 
    config = {
        extras = {
            odds = 4
        }
    },
    loc_vars = function (self, info_queue, card)
        local n,d = SMODS.get_probability_vars(card, 1, card.ability.extras.odds,"akyrs_aether_chance")
        return {
            vars = {
                n,
                d
            }
        }
    end,
    calculate = function (self, card, context)
        if context.setting_blind and not context.blueprint then
            
            local index = AKYRS.find_index(G.jokers.cards,card)
            if index and #G.jokers.cards > 1 and G.jokers.cards[index-1] and index > 1 then
                local other = G.jokers.cards[index-1]
                local filtered_pool = AKYRS.filter_table(G.P_CENTER_POOLS.Edition,function (c,i,a)
                    if c then
                        if (c.in_pool and c:in_pool({source = "akyrs_aether_portal"})) or not c.in_pool then
                            if (c.weight or 0) > 0 then
                                return true
                            end
                        end
                    end
                end,false,true)
                local edition = pseudorandom_element(filtered_pool, "akyrs_aether_portal_pick")
                if edition then
                    other:set_edition(edition.key)
                end
                if SMODS.pseudorandom_probability(card,"akyrs_aether_portal",1,card.ability.extras.odds) then
                    SMODS.destroy_cards({card})
                end
            end
        end
    end
}

SMODS.Joker{
    key = "corkscrew",
    atlas = 'AikoyoriJokers',
    pools = { ["Hamsterball"] = true, },
    pos = {
        x = 9, y = 3
    },
    rarity = 1,
    cost = 3,
    config = {
        extras = { xmult = 2.2, immutable = {index = 1} }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.xmult
            }
        }
    end,
    calculate = function (self, card, context)
        if context.before then
            if card.area and card.area.cards then
                return {
                    func = function ()
                        local where = pseudorandom("akyrs_corkscrew_move_target",1,#card.area.cards)
                        local current = AKYRS.find_index(card.area.cards,card)
                        card.area.cards[where],card.area.cards[current or 1] = card.area.cards[current],card.area.cards[where]
                        card.area:align_cards()
                    end
                }
            end
        end
        if context.joker_main then
            return {
                    xmult = card.ability.extras.xmult
            }
        end
    end,
    blueprint_compat = true
}
SMODS.Joker{
    key = "goodbye_sengen",
    atlas = 'AikoyoriJokers',
    pools = { ["Vocaloid"] = true, ["J-POP"] = true },
    pos = {
        x = 0, y = 4
    },
    rarity = 2,
    cost = 7,
    config = {
    },
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["c_justice"]
        return {
        }
    end,
    calculate = function (self, card, context)
        if context.destroy_card and not context.blueprint then
            if context.destroy_card == context.full_hand[1] and #context.full_hand == 1 and G.GAME.current_round.hands_played == 0 then
                if AKYRS.has_room(G.consumeables) then
                    return {
                        func = function()
                            AKYRS.simple_event_add(
                                function ()
                                    SMODS.add_card{ key = "c_justice", set = "Tarot" } 
                                    return true
                                end, 0
                            )
                        end,
                        message = localize('k_plus_tarot'),
                        colour = G.C.PURPLE,
                        remove = true
                    }
                end
                return {
                    remove = true
                }
            end
        end

    end,
}

SMODS.Joker{
    key = "liar_dancer", 
    atlas = 'AikoyoriJokers',
    pools = { ["Vocaloid"] = true, ["J-POP"] = true },
    pos = {
        x = 1, y = 4
    },
    rarity = 2,
    cost = 6,
    config = {
    },
    loc_vars = function (self, info_queue, card)
    end,
    calculate = function (self, card, context)
    end
}
SMODS.Joker{
    key = "pissandshittium",
    atlas = 'AikoyoriJokers',
    pools = { ["Meme"] = true },
    pos = {
        x = 4, y = 4
    },
    rarity = 1,
    cost = 2,
    config = {
        extras = {
            mult = 6.000,
            dola = 1,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.dola
            }
        }
    end,
    calculate = function (self, card, context)
        if context.joker_main then
            return {
                message = localize("k_akyrs_pissandshittium"),
                colour = AKYRS.C.PISSANDSHITTIUM,
                remove_default_message = true,
                dollars = card.ability.extras.dola,
            }
        end
    end,
    blueprint_compat = true
}
SMODS.Joker{
    key = "pandora_paradoxxx",
    atlas = 'AikoyoriJokers',
    pools = { ["Rhythm Games"] = true, ["Maimai"] = true, ["Music"] = true, },
    pos = {
        x = 5, y = 4
    },
    rarity = 3,
    cost = 9,
    config = {
        extras = {
            count = 15,
            current = 0,
        }
    },
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = {set = "Tag", key = "tag_standard"}
        -- numerator & denominator :3
        return {
            vars = {
                card.ability.extras.count,
                card.ability.extras.current
            }
        }

    end,
    calculate = function (self, card, context)
        if context.before then
            return {
                func = function ()
                    for _,_c in ipairs(context.scoring_hand) do
                        card.ability.extras.current = card.ability.extras.current + 1
                        SMODS.calculate_effect({
                            juice_card = _c,
                            message = localize("k_akyrs_pandora_hit")
                        }, card)
                        if card.ability.extras.current >= card.ability.extras.count then 
                            SMODS.calculate_effect({
                                message = localize("k_akyrs_pandora_give_tag"),
                                func = function()
                                    AKYRS.simple_event_add(function()  
                                        local tag = Tag("tag_standard")
                                        add_tag(tag)
                                        card.ability.extras.current = 0
                                        return true
                                    end)
                                end
                            }, card)
                        end
                    end
                end
            }
        end
    end,
    blueprint_compat = true
}
SMODS.Joker{
    key = "story_of_undertale",
    atlas = 'AikoyoriJokers',
    pools = { ["Meme"] = true,  ["Undertale"] = true, },
    pos = {
        x = 6, y = 4
    },
    rarity = 2,
    cost = 9,
    config = {
        extras = {
            route = "neutral",
            xmult = 2.5,
        }
    },
    in_pool = function (self, args)
        return G.GAME.round_resets.ante >= 4
    end,
    loc_vars = function (self, info_queue, card)
        return {
            key = self.key .. (not AKYRS.is_collection_area(card.area) and ("_"..card.ability.extras.route) or ""),
            vars = {
                card.ability.extras.xmult
            }
        }
    end,
    set_ability = function (self, card, initial, delay_sprites)
        card.ability.extras.route = G.GAME.akyrs_ut_route or card.ability.extras.route
        if card.ability.extras.route == "genocide" then
            card:add_sticker('eternal', true)
        end
    end,
    calculate = function (self, card, context)
        if (context.end_of_round and context.main_eval) and not context.blueprint and card.ability.extras.route ~= "genocide" then
            return {
                func = function ()
                    local rarity = card.ability.extras.route == "pacifist" and "Legendary" or "Rare"
                    SMODS.add_card{rarity = rarity, legendary = rarity == "Legendary", set = "Joker"}
                    SMODS.destroy_cards({card})
                end
            }
        end
        if card.ability.extras.route == "genocide" then
            if context.joker_main then
                return {
                    xmult = card.ability.extras.xmult
                }
            end
        end
    end,
    blueprint_compat = true
}
SMODS.Joker{
    key = "no_hints_here",
    atlas = 'AikoyoriJokers',
    pools = { ["Rhythm Games"] = true, ["ADOFAI"] = true, ["Music"] = true,  },
    pos = {
        x = 7, y = 4
    },
    rarity = 2,
    cost = 6,
    config = {
        extras = {
            xmult = 3,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.xmult,
            }
        }
    end,
    calculate = function (self, card, context)
        if context.joker_main then
            return {
                xmult = card.ability.extras.xmult
            }
        end
    end,
    blueprint_compat = true
}
SMODS.Joker{
    key = "brushing_clothes_pattern",
    atlas = 'AikoyoriJokers',
    pools = { ["Rhythm Games"] = true, ["Chunithm"] = true },
    pos = {
        x = 8, y = 4
    },
    rarity = 2,
    cost = 6,
    config = {
        extras = {
        }
    },
    loc_vars = function (self, info_queue, card)
    end,
    calculate = function (self, card, context)
        if context.press_play then
            local held_cards = AKYRS.filter_table(G.hand.cards, function (cd)
                return not cd.highlighted
            end,true,true)
            return {
                func = function ()
                    if held_cards[1] then
                        local cx = held_cards[1] 
                        cx.area:remove_card(cx)
                        G.play:emplace(cx)
                    end
                end
            }
        end
    end,
    blueprint_compat = true
}

SMODS.Joker{
    key = "you_tried",
    atlas = 'AikoyoriJokers',
    pools = { ["Meme"] = true, },
    pos = {
        x = 9, y = 4
    },
    rarity = 3,
    cost = 12,
    config = {
        extras = {
            ante_set = 3,
            money_set = 4,
            lives_mp = 1,
            lives_mp_set = 4,
            lives_mp_set_money = 31,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            key = self.key .. AKYRS.mp_check("","_mp"),
            vars = {
                AKYRS.mp_check(card.ability.extras.ante_set, card.ability.extras.lives_mp),
                AKYRS.mp_check(card.ability.extras.money_set,card.ability.extras.lives_mp_set_money),
            }
        }
    end,
    calculate = function (self, card, context)
        if context.final_scoring_step and AKYRS.is_mp() then
            card.ability.extras.last_life = MP.GAME.lives
            card.ability.extras.unset = true
        end
        if context.end_of_round and context.game_over and not context.blueprint and not AKYRS.is_mp() then
            SMODS.destroy_cards({card})
            return {
                saved = localize("k_akyrs_you_tried"),
                func = function ()
                    local old_ante = G.GAME.round_resets.ante
                    ease_ante((-math.floor(G.GAME.round_resets.ante/2)))
                end
            }
        end
    end,
}

SMODS.Joker{
    key = "don_chan",
    atlas = 'AikoyoriJokers',
    pools = { ["Rhythm Games"] = true, ["Taiko no Tatsujin"] = true, },
    pos = {
        x = 0, y = 5
    },
    rarity = 1,
    cost = 5,
    config = {
        extras = {
            percent = .1,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.percent * 100,
            }
        }
    end,
    calculate = function (self, card, context)
        if context.joker_main or context.forcetrigger then
            return {
                mult = hand_chips * card.ability.extras.percent,
                func = function ()
                    AKYRS.simple_event_add(function ()
                        play_sound('akyrs_don',percent or 1, 0.6)
                        return true
                    end)
                end,
            }
        end
    end,
    blueprint_compat = true,
	demicoloncompat = true,
}
SMODS.Joker{
    key = "katsu_chan",
    atlas = 'AikoyoriJokers',
    pools = { ["Rhythm Games"] = true, ["Taiko no Tatsujin"] = true, },
    pos = {
        x = 1, y = 5
    },
    rarity = 1,
    cost = 5,
    config = {
        extras = {
            percent = .1,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.percent * 100,
            }
        }
    end,
    calculate = function (self, card, context)
        if context.joker_main or context.forcetrigger then
            return {
                chips = mult * card.ability.extras.percent,
                func = function ()
                    AKYRS.simple_event_add(function ()
                        play_sound('akyrs_katsu',percent or 1, 0.6)
                        return true
                    end)
                end,
            }
        end
    end,
    blueprint_compat = true,
	demicoloncompat = true,
}



SMODS.Joker{
    key = "lagtrain",
    atlas = 'AikoyoriJokers',
    pools = { ["Vocaloid"] = true, ["J-POP"] = true },
    pos = {
        x = 2, y = 5
    },
    rarity = 2,
    cost = 8,
    config = {
        extras = {
            chips = 0,
            chips_g = 12,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.chips_g,
                card.ability.extras.chips,
            }
        }
    end,
    calculate = function (self, card, context)
        if context.individual and context.cardarea == "unscored" then
            SMODS.scale_card(context.other_card, { ref_table = context.other_card.ability, ref_value = "perma_bonus", scalar_table = card.ability.extras,scalar_value = "chips_g", })
        end
        if context.joker_main or context.forcetrigger then
            return {
                chips = card.ability.extras.chips
            }
        end
    end,
    blueprint_compat = true,
	demicoloncompat = true,
}


SMODS.Joker{
    key = "bocchi",
    atlas = 'AikoyoriJokers',
    pools = { ["Anime"] = true, ["Bocchi the Rock"] = true, ["Kessoku Band"] = true, },
    pos = {
        x = 3, y = 5
    },
    rarity = 3,
    cost = 9,
    config = {
        extras = {
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.xmult_g,
                card.ability.extras.xmult,
            }
        }
    end,
    calculate = function (self, card, context)
        if context.before then
            return {
                func = function ()
                    local x = AKYRS.filter_table(G.jokers.cards,function(t) return AKYRS.is_in_pool(t,"Kessoku Band") end, true, true)
                    for i = 1, #x do
                        local seal = SMODS.poll_seal({guaranteed = true, key = "akyrs_bocchi_seals"})
                        SMODS.add_card{ set = "Enhanced", suit = "Spades", seal = seal, area = G.hand }
                    end
                end
            }
        end
    end,
    blueprint_compat = true,
	demicoloncompat = true,
}

SMODS.Joker{
    key = "kita",
    atlas = 'AikoyoriJokers',
    pools = { ["Anime"] = true, ["Bocchi the Rock"] = true, ["Kessoku Band"] = true, },
    pos = {
        x = 4, y = 5
    },
    rarity = 2,
    cost = 6,
    config = {
        extras = {
        }
    },
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = {set = "Tarot", key = "c_lovers", vars = {1, localize("k_akyrs_wild_card")}}
        return {
        }
    end,
    calculate = function (self, card, context)
        if (context.before or context.forcetrigger) then
            return {
                message = localize("k_akyrs_kitan"),
                colour = G.C.RED,
                func = function ()
                    local sts, stschk = AKYRS.get_suits(G.play.cards)
                    if (next(context.poker_hands["Flush"]) and stschk["Hearts"]) or context.forcetrigger then
                        if AKYRS.has_room(G.consumeables) then
                            SMODS.add_card({key = "c_lovers", set = "Tarot"})
                        end
                    end
                end
            }
        end
    end,
    blueprint_compat = true,
	demicoloncompat = true,
    hpot_unbreedable = true,
}

SMODS.Joker{
    key = "ryou",
    evalx = function (card) return card.ability.extras.used end,
    atlas = 'AikoyoriJokers',
    pools = { ["Anime"] = true, ["Bocchi the Rock"] = true, ["Kessoku Band"] = true, },
    pos = {
        x = 5, y = 5
    },
    rarity = 2,
    cost = 6,
    config = {
        extras = {
            reserve = 24,
            deduct = 6,
            gain = 1,
            used = false,
        }
    },
    akyrs_joker_use_btn = true,
    akyrs_joker_use_btn_text = function (self, card)
        return "b_use"
    end,
    akyrs_joker_can_use = function (self, card)
        return not card.ability.extras.used
    end,
    akyrs_joker_use = function (self, card)
        local moneyz = math.min(card.ability.extras.deduct,card.ability.extras.reserve)
        ease_dollars(moneyz)
        card:juice_up()
        card.ability.extras.reserve = card.ability.extras.reserve - moneyz
        card.ability.extras.used = true
        if card.ability.extras.reserve <= 0 then
            SMODS.calculate_effect({
                message = localize("k_eaten_ex")
            }, card)
            SMODS.destroy_cards({card})
        end
    end,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                SMODS.signed_dollars(card.ability.extras.deduct),
                SMODS.signed_dollars(card.ability.extras.reserve),
                localize("k_akyrs_"..(card.ability.extras.used and "" or "not_").."used"),
                SMODS.signed_dollars(card.ability.extras.gain),
            }
        }
    end,
    calculate = function (self, card, context)
        if context.individual and context.cardarea == 'unscored' and context.other_card:is_suit('Clubs') then
            return {
                func = function ()
                    SMODS.scale_card( card, {
                        ref_table = card.ability.extras,
                        ref_value = "reserve",
                        scalar_value = "gain"
                    })
                end
            }
        end
        if (context.end_of_round and context.main_eval) then
            return {
                func = function ()
                    card.ability.extras.used = false
                    juice_card_until(card, self.evalx, true)
                end,
                message = localize("k_reset"),
            }
        end
    end,
    hpot_unbreedable = true,
}


SMODS.Joker{
    key = "nijika",
    atlas = 'AikoyoriJokers',
    pools = { ["Anime"] = true, ["Bocchi the Rock"] = true, ["Kessoku Band"] = true, },
    pos = {
        x = 6, y = 5
    },
    rarity = 2,
    cost = 8,
    config = {
        extras = {
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
        }
    end,
    calculate = function (self, card, context)
        if context.joker_main and next(context.poker_hands.Straight) then
            local diac = 0
            for _,cr in ipairs(G.play.cards) do
                if cr:is_suit("Diamonds") then
                    diac = diac + 1
                end
            end
            if diac >= 1 then
                return {
                    message = localize("k_akyrs_nijika_planet"),
                    func = function ()
                        local pl = AKYRS.get_most_played()
                        SMODS.add_card({key = pl, edition = "e_negative"})
                    end
                }
            end
        end
    end,
	demicoloncompat = true,
    hpot_unbreedable = true,
}

SMODS.Joker {
    
    key = "blue_portal",
    atlas = 'AikoyoriJokers',
    pools = { ["Portal"] = true, ["Video Games"] = true, },
    pos = {
        x = 2, y = 4
    },
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["j_akyrs_orange_portal"]
        return {
            vars = {card.ability.extras.xc},
            main_end = {
                AKYRS.link_code_ui(card.ability.extras.link, G.C.ORANGE)
            }
        }
    end,
    set_ability = function (self, card, initial, delay_sprites)
        card.ability.extras.link = AKYRS.random_string(10)
    end,
    add_to_deck = function (self, card, from_debuff)
        AKYRS.simple_event_add(
            function()
                local c1 = SMODS.add_card({ key = "j_akyrs_orange_portal"})
                c1.ability.extras.link = card.ability.extras.link
                return true
            end
        )
    end,
    remove_from_deck = function (self, card, from_debuff)
        local s = SMODS.find_card("j_akyrs_orange_portal")
        for _,_c in ipairs(s) do
            if _c.ability.extras.link == card.ability.extras.link then
                SMODS.destroy_cards({_c})
            end
        end
    end,
    
    rarity = 3,
    cost = 9,
    config = {
        extras = {
            link = "??????????",
            xc = 2.5
        }
    },
    calculate = function (self, card, context)
        if context.joker_main then
            return {
                xchips = card.ability.extras.xc
            }
        end
    end,
    blueprint_compat = true,
	demicoloncompat = true,
}

SMODS.Joker {
    
    key = "orange_portal",
    atlas = 'AikoyoriJokers',
    pools = { ["Portal"] = true, ["Video Games"] = true, },
    pos = {
        x = 3, y = 4
    },
    in_pool = function (self, args)
        return false
    end,
    loc_vars = function (self, info_queue, card)
        return {
            vars = { card.ability.extras.xm },
            main_end = {
                AKYRS.link_code_ui(card.ability.extras.link, G.C.BLUE)
            }
        }
    end,
    remove_from_deck = function (self, card, from_debuff)
        local s = SMODS.find_card("j_akyrs_blue_portal")
        for _,_c in ipairs(s) do
            if _c.ability.extras.link == card.ability.extras.link then
                SMODS.destroy_cards({_c})
            end
        end
    end,
    rarity = "akyrs_unique",
    cost = 9,
    config = {
        extras = {
            link = "??????????",
            xm = 2.5,
        }
    },
    calculate = function (self, card, context)
        if context.joker_main then
            return {
                xmult = card.ability.extras.xm
            }
        end
    end,
    blueprint_compat = true,
	demicoloncompat = true,
}


SMODS.Joker {
    
    key = "koshitan",
    atlas = 'AikoyoriJokers',
    pools = { ["Shikanokonokonokokoshitantan"] = true, ["Anime"] = true,},
    pos = {
        x = 7, y = 5
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = { card.ability.extras.taketh, card.ability.extras.addth },
        }
    end,
    rarity = 2,
    cost = 5,
    config = {
        extras = {
            taketh = 1,
            addth = 5
        }
    },
    calculate = function (self, card, context)
        if context.setting_blind then
            return {
                dollars = -card.ability.extras.taketh,
                message = localize("k_akyrs_value_up"),
                func = function ()
                    AKYRS.simple_event_add(
                        function ()
                            card.ability.extra_value = (card.ability.extra_value or 0) + card.ability.extras.addth
                            card:set_cost()
                            return true
                        end
                    )
                end
            }
        end
    end,
    blueprint_compat = true,
	demicoloncompat = true,
    hpot_unbreedable = true,
}


SMODS.Joker {
    
    key = "nokotan",
    atlas = 'AikoyoriJokers',
    pools = { ["Shikanokonokonokokoshitantan"] = true, ["Anime"] = true,},
    pos = {
        x = 8, y = 5
    },
    loc_vars = function (self, info_queue, card)
        local value = 0
            if card.area and card.area.cards then
            local location = AKYRS.find_index(card.area.cards, card)
            --- @type Card
            local left_card = card.area.cards[location-1]
            --- @type Card
            local right_card = card.area.cards[location+1]
            if left_card then value = value + left_card.sell_cost end
            if right_card then value = value + right_card.sell_cost end
        end
        return {
            vars = { card.ability.extras.scaleth, value * card.ability.extras.scaleth },
        }
    end,
    rarity = 2,
    cost = 6,
    config = {
        extras = {
            scaleth = 2,
        }
    },
    calculate = function (self, card, context)
        if context.joker_main and card.area and card.area.cards then
            local location = AKYRS.find_index(card.area.cards, card)
            --- @type Card
            local left_card = card.area.cards[location-1]
            --- @type Card
            local right_card = card.area.cards[location+1]
            local value = 0
            if left_card then value = value + left_card.sell_cost end
            if right_card then value = value + right_card.sell_cost end
            return {
                mult = card.ability.extras.scaleth * value
            }
        end
    end,
    blueprint_compat = true,
	demicoloncompat = true,
    hpot_unbreedable = true,
}


SMODS.Joker {
    
    key = "koshian",
    atlas = 'AikoyoriJokers',
    pools = { ["Shikanokonokonokokoshitantan"] = true, ["Anime"] = true,},
    pos = {
        x = 9, y = 5
    },
    loc_vars = function (self, info_queue, card)
        local n, d = SMODS.get_probability_vars(card, 2, 2, "koshian_calc")
        card.sell_cost = n * d
        return {
            vars = { n, d },
        }
    end,
    rarity = 1,
    cost = 3,
    config = {
        
    },
    add_to_deck = function (self, card, dt)
        local n, d = SMODS.get_probability_vars(card, 2, 2, "koshian_calc")
        card.sell_cost = n * d
    end,
    
    calculate = function (self, card, context)
        
    end,
    hpot_unbreedable = true,
}



SMODS.Joker {
    key = "bashame",
    enhancement_gate = "m_akyrs_canopy_card",
    atlas = 'AikoyoriJokers',
    pools = { ["Shikanokonokonokokoshitantan"] = true, ["Anime"] = true,},
    pos = {
        x = 0, y = 6
    },
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["m_akyrs_canopy_card"]
        return {
            vars = { card.ability.extra },
        }
    end,
    rarity = 2,
    cost = 5,
    config = {
        extra = 3
    },
    calculate = function (self, card, context)
        if context.individual and context.cardarea == G.play and not context.blueprint then
            if SMODS.get_enhancements(context.other_card)["m_akyrs_canopy_card"] then
                return {
                    message = localize("k_akyrs_value_up"),
                    func = function()
                        card.ability.extra_value = card.ability.extra_value + card.ability.extra
                        card:set_cost()
                    end
                } 
            end
        end
    end,
    blueprint_compat = false,
	demicoloncompat = true,
    hpot_unbreedable = true,
}

SMODS.Joker {
    key = "gift_voucher",
    atlas = 'guestJokerArts',
    pos = { x = 2, y = 0 },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.type and localize("k_"..string.lower(card.ability.extras.type or "fakecenter")) or "<"..localize("k_consumable_type")..">"
            }
        }
    end,
    rarity = 2,
    cost = 7,
    config = {
        extras = {
            type = nil
        }
    },
    set_ability = function (self, card, initial, delay_sprites)
    end,
    add_to_deck = function (self, card, from_debuff)
        local sts = AKYRS.get_consumable_set()
        card.ability.extras.type = pseudorandom_element(sts, "akyrs_gift_voucher_initial")
    end,
    calculate = function (self, card, context)
        if (context.end_of_round and context.main_eval) then
            return {
                func = function()
                    local sts = AKYRS.get_consumable_set()
                    card.ability.extras.type = pseudorandom_element(sts, "akyrs_gift_voucher")
                end,
                message = localize("k_akyrs_gift_change")
            }
        end
    end,
    blueprint_compat = false,
	demicoloncompat = true,
}

SMODS.Joker {
    key = "sushi",
    atlas = 'AikoyoriJokers',
    pos = { x = 5, y = 6 },
    pools = { Food = true },
    config = {
        extras = {
            chips = 300,
            reduce_chips = -75,
        }
    },
    rarity = 3,
    cost = 7,

    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.chips,
                card.ability.extras.reduce_chips,
            }
        }
    end,
    calculate = function (self, card, context)
        if context.joker_main then
            return {
                chips = card.ability.extras.chips
            }
        end
        if context.buying_card and context.card and context.card ~= card and context.card.ability and context.card.ability.set == "Joker" and not context.blueprint then
            return {
                func = function ()
                    SMODS.scale_card(card,{
                        ref_table = card.ability.extras,
                        ref_value = "chips",
                        scalar_value = "reduce_chips",
                        scaling_message = { message = localize("k_akyrs_downgrade_ex") },
                    })
                    if card.ability.extras.chips <= 0 then
                        AKYRS.simple_event_add(function ()
                            card.pinch.x = true
                            SMODS.calculate_effect(
                                { message = localize("k_akyrs_ate_up")},
                                card
                            )
                            card:remove()
                            return true
                        end, 0.5)
                    end
                end,
            }
        end
    end,
    blueprint_compat = true,
}

SMODS.Joker {
    key = "biochamber",
    atlas = 'AikoyoriJokers',
    pos = { x = 7, y = 6 },
    pools = { ["Video Games"] = true, ["Factorio"] = true, },
    config = {
    },
    rarity = 2,
    cost = 7,
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["j_akyrs_nutrient"]
        return {
            vars = {
                
            }
        }
    end,
    calculate = function (self, card, context)
        if context.press_play then
            return {
                func = function()
                    AKYRS.simple_event_add(
                        function() 
                            if AKYRS.has_room(G.jokers) then
                                SMODS.add_card{ key = "j_akyrs_nutrient"}
                            end
                            return true
                        end, 0
                    )
                end
            }
        end
    end,
}

SMODS.Joker {
    key = "nutrient",
    atlas = 'AikoyoriJokers',
    pos = { x = 8, y = 6 },
    pools = { ["Video Games"] = true, Food = true, ["Factorio"] = true,  },
    config = {
        extras = {
            xc = 1.6,
            reduce = -0.2
        }
    },
    rarity = 1,
    cost = 1,
    in_pool = function (self, args)
        return false
    end,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.xc,
                -card.ability.extras.reduce
            }
        }
    end,
    calculate = function (self, card, context)
        if (context.end_of_round and context.main_eval) and not context.blueprint then
            return {
                func = function()
                    AKYRS.simple_event_add(function ()
                        SMODS.scale_card(card,{
                            ref_table = card.ability.extras,
                            ref_value = "xc",
                            scalar_value = "reduce",
                            scaling_message = { message = localize("k_akyrs_downgrade_ex") },
                        })
                        if card.ability.extras.xc <= 1 then
                            card.pinch.x = true
                            SMODS.calculate_effect(
                                { message = localize("k_akyrs_ate_up")},
                                card
                            )
                            SMODS.destroy_cards({card})
                        end
                        return true
                    end, 0)
                end
            }
        end
        if context.joker_main then
            return {
                xchips = card.ability.extras.xc
            }
        end
    end,
    blueprint_compat = true,
}

SMODS.Joker {
    key = "shine_bright_like_a_diamond",
    pools = { Meme = true },
    atlas = 'AikoyoriJokers',
    pos = { x = 9, y = 6 },

    config = {
        extras = {
        }
    },
    rarity = 2,
    cost = 4,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {

            }
        }
    end,
    calculate = function (self, card, context)
        if context.press_play then
            return {
                func = function()
                    AKYRS.simple_event_add(function() 
                        local c2 = SMODS.add_card({suit = "Diamonds", rank = "Ace", area = G.play})
                        SMODS.calculate_context({ playing_card_added = true, cards = { c2 } })
                        return true
                    end, 0)
                end
            }
        end
    end,
    blueprint_compat = true,
}

SMODS.Joker {
    key = "so_close",
    pools = { ["Video Game"] = true, ["Peggle"] = true },
    atlas = 'AikoyoriJokers',
    pos = { x = 0, y = 7 },

    config = {
        extras = {
            score_xbase = 0.1
        }
    },
    rarity = 2,
    cost = 7,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.score_xbase * 100
            }
        }
    end,
    calculate = function (self, card, context)
        if context.joker_main and context.poker_hands and next(context.poker_hands["Two Pair"]) then
            return {
                score = card.ability.extras.score_xbase * (G.GAME.blind.chips or 0)
            }
        end
    end,
    blueprint_compat = true,
}

SMODS.Joker {
    key = "snow_pea",
    atlas = 'AikoyoriJokers',
    pools = { ["Video Game"] = true, ["Plants vs Zombies"] = true },
    pos = { x = 1, y = 7 },

    config = {
        extras = {
            xscore = 1.75,
        },
    },
    rarity = 3,
    cost = 8,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.xscore
            }
        }
    end,
    calculate = function (self, card, context)
        if context.joker_main then
            local clubs_100 = AKYRS.filter_table(context.full_hand, function (c)
                return (not SMODS.has_any_suit(c)) and c:is_suit("Clubs")
            end, true, true)
            if #clubs_100 == #context.full_hand then
                return {
                    xscore = card.ability.extras.xscore
                }
            end
        end
    end,
    blueprint_compat = true,
}

SMODS.Joker {
    key = "konton_boogie",
    atlas = 'AikoyoriJokers',
    pos = { x = 2, y = 7 },
    pools = { ["Vocaloid"] = true, },

    config = {
        extras = {
            gain = 0.5,
            lose = 0.6,
            xmult = 1,
            reset_to = 1,
        },
    },
    rarity = 2,
    cost = 8,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.gain,
                card.ability.extras.lose,
                card.ability.extras.xmult,
            }
        }
    end,
    calculate = function (self, card, context)
        if context.end_of_round and context.main_eval and not context.blueprint then
            return {
                message = localize('k_plus_joker'),
                func = function ()
                    SMODS.reset_card(card, {
                        ref_table = card.ability.extras,
                        ref_value = 'xmult',
                        reset_value = card.ability.extras.reset_to,
                    })
                end
            }
        end
        if context.individual and context.cardarea == 'unscored' and not context.blueprint and not (#context.full_hand == #context.scoring_hand) then
            return {
                func = function ()
                    message = localize('k_plus_joker'),
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extras,
                        ref_value = 'xmult',
                        scalar_value = 'gain',
                    })
                end
            }
        end
        if context.joker_main then
            return {
                xmult = card.ability.extras.xmult
            }
        end
    end,
    perishable_compat = false,
}

SMODS.Joker {
    key = "yamada_perfect",
    atlas = 'AikoyoriJokers',
    pos = { x = 3, y = 7 },
    pools = { ["Vocaloid"] = true, },
    config = {
        extras = {
            gain = 0.1,
            lose = 0.1,
            xchips = 1,
            suit = nil,
        },
    },
    set_ability = function (self, card, initial, delay_sprites)
    end,
    add_to_deck = function (self, card, from_debuff)
        card.ability.extras.suit = pseudorandom_element(SMODS.Suits,"akyrs_yamadaperfect_suit").key
    end,
    rarity = 2,
    cost = 6,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.gain,
                card.ability.extras.lose,
                card.ability.extras.xchips,
                card.ability.extras.suit and localize(card.ability.extras.suit,"suits_plural") or ("<"..localize("k_suit")..">"),
                colours = {
                    card.ability.extras.suit and G.C.SUITS[card.ability.extras.suit] or G.C.FILTER
                }
            }
        }
    end,
    calculate = function (self, card, context)
        if context.before then
            return {
                func = function ()
                    for _,cd in ipairs(G.play.cards) do
                        if cd:is_suit(card.ability.extras.suit) then
                            SMODS.scale_card(card, {
                                ref_table = card.ability.extras,
                                ref_value = 'xchips',
                                scalar_value = 'lose',
                                scaling_message = { message = localize("k_akyrs_downgrade_ex") },
                                operation = function(ref_table, ref_value, initial, scalar_value)
                                    ref_table[ref_value] = math.max(ref_table[ref_value] - scalar_value, 1)
                                end,
                            })
                        end
                    end
                end
            }
        end
        if context.individual and not context.blueprint and context.cardarea == G.play then
            if not card.ability.extras.suit then
                card.ability.extras.suit = pseudorandom_element(SMODS.Suits,"akyrs_yamadaperfect_suit").key
            end
            if context.other_card and context.other_card:is_suit(card.ability.extras.suit) then
                -- moved to per card effect
            elseif context.poker_hands and next(context.poker_hands["Flush"]) and not context.other_card:is_suit(card.ability.extras.suit) then
                SMODS.calculate_effect({
                    func = function ()
                        SMODS.scale_card(card, {
                            ref_table = card.ability.extras,
                            ref_value = 'xchips',
                            scalar_value = 'gain',
                        })
                    end
                }, card)
            end
        end
        if context.joker_main then
            return {
                xchips = card.ability.extras.xchips
            }
        end
        if context.after and context.cardarea == card.area then
            return {
                message = localize("k_reset"),
                func = function ()
                    card.ability.extras.suit = pseudorandom_element(SMODS.Suits,"akyrs_yamadaperfect_suit").key
                end,
            }
        end
    end,
    perishable_compat = false,
}

SMODS.Joker {
    key = "trend_angelina",
    atlas = 'AikoyoriJokers',
    pos = { x = 4, y = 7 },
    pools = { ["Vocaloid"] = true, },
    config = {
        extras = {
            gain = 0.3,
            lose = 0.7,
            xscore = 1,
        },
    },
    rarity = 2,
    cost = 6,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.gain,
                card.ability.extras.lose,
                card.ability.extras.xscore,
            }
        }
    end,
    calculate = function (self, card, context)
        if context.before and not context.blueprint then
            if context.poker_hands and next(context.poker_hands["Straight"]) then
                SMODS.calculate_effect({
                    func = function ()
                        SMODS.scale_card(card, {
                            ref_table = card.ability.extras,
                            ref_value = 'xscore',
                            scalar_value = 'gain',
                        })
                    end
                }, card)
            end
            return {
                func = function ()
                    local freq = AKYRS.get_ranks_freq_from_cards(context.scoring_hand)
                    for k, v in pairs(freq) do
                        if v > 1 then
                            SMODS.calculate_effect({
                                func = function ()
                                    for _, cx in ipairs(context.scoring_hand) do
                                        if cx:get_id() == k then
                                            cx:juice_up(0.2, 0.2)
                                        end
                                    end
                                    SMODS.scale_card(card, {
                                        ref_table = card.ability.extras,
                                        ref_value = 'xscore',
                                        scalar_value = 'lose',
                                        scaling_message = { message = localize("k_akyrs_downgrade_ex") },
                                        operation = function(ref_table, ref_value, initial, scalar_value)
                                            ref_table[ref_value] = math.max(ref_table[ref_value] - scalar_value, 1)
                                        end,
                                    })
                                end
                            }, card)
                        end
                    end
                end
            }
        end
        if context.joker_main then
            return {
                xscore = card.ability.extras.xscore
            }
        end
    end,
    perishable_compat = false,
}

SMODS.Joker {
    key = "xaleidoscopix",
    atlas = 'AikoyoriJokers',
    pos = { x = 5, y = 7 },
    pools = { ["Maimai"] = true, },
    config = {
        extras = {
            xchips = 1,
            xchips_gain = 0.3,
            times_needed = 15,
            times_achieved = 0,
        },
    },
    rarity = 3,
    cost = 8,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.xchips,
                card.ability.extras.times_needed,
                card.ability.extras.times_achieved,
                card.ability.extras.xchips_gain,
            }
        }
    end,
    calculate = function (self, card, context)
        if context.before and not context.blueprint then
            return {
                func = function()
                    for i, cd in ipairs(G.play.cards) do
                        if cd:is_suit("Diamonds") then
                            card.ability.extras.times_achieved = card.ability.extras.times_achieved + 1
                            if card.ability.extras.times_achieved >= card.ability.extras.times_needed then
                                card.ability.extras.times_achieved = 0
                                SMODS.scale_card(card, {
                                    ref_table = card.ability.extras,
                                    ref_value = "xchips",
                                    scalar_value = "xchips_gain"
                                })
                            end
                        end
                    end
                end
            }
        end
        if context.individual and context.other_card:is_suit("Diamonds") and context.cardarea == G.play then
            return {
                xchips = card.ability.extras.xchips,
            }
        end
    end,
    perishable_compat = false,
}

SMODS.Joker {
    key = "butcher_vanity",
    atlas = 'AikoyoriJokers',
    pos = { x = 6, y = 7 },
    pools = { ["Vocaloid"] = true, },
    config = {
        extras = {
            xmult = 1.5,
        },
    },
    rarity = 3,
    cost = 7,
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = AKYRS.DescriptionDummies["dd_akyrs_pure_cards_tip"]
        return {
            vars = {
                card.ability.extras.xmult,
            }
        }
    end,
    calculate = function (self, card, context)
        if context.individual and context.other_card:is_face() and context.cardarea == G.hand and context.other_card.ability.akyrs_special_card_type == "rank" then
            return {
                xmult = card.ability.extras.xmult
            }
        end
        if context.akyrs_postdraw_to_play then
            local cd = context.postdraw_card
            if cd:is_face() and not cd.ability.akyrs_special_card_type then
                AKYRS.do_things_to_card({cd}, function (card, index)
                    local cd2 = SMODS.copy_card(cd)
                    AKYRS.set_special_card_type(cd, "rank")
                    AKYRS.set_special_card_type(cd2, "suit")
                    SMODS.calculate_context({ playing_card_added = true, cards = { cd2 } })
                end)
            end
        end
    end,
}

SMODS.Joker {
    key = "deck_shovel",
    atlas = 'AikoyoriJokers',
    pos = { x = 8, y = 7 },
    pools = {  },
    akyrs_no_retriggers = true,
    config = {
        extras = {
            --dug_suits = {"Clubs", "Hearts", "Diamonds", "Spades",},
            --dug_ranks = {"Ace", "2", "3", "4", "5", "6", "7", "8", "9", "10", "Jack", "Queen","King"},
            dug_suits = {},
            dug_ranks = {},
            hooked = false,
        },
    },
    rarity = 2,
    cost = 4,
    loc_vars = function (self, info_queue, card)
        local nodes_suits = {}
        for _,st in ipairs(card.ability.extras.dug_suits) do
            nodes_suits[#nodes_suits+1] = {
                n = G.UIT.T,
                config = {
                    colour = G.C.SUITS[st],
                    scale = 0.4,
                    text = localize(st, "suits_plural")
                }
            }
        end
        local nodes_ranks = {}
        for _,st in ipairs(card.ability.extras.dug_ranks) do
            nodes_ranks[#nodes_ranks+1] = {
                n = G.UIT.T,
                config = {
                    colour = G.C.UI.TEXT_DARK,
                    scale = 0.4,
                    text = localize(st, "ranks")
                }
            }
        end
        local hassmth = (#nodes_suits > 0 or #nodes_ranks > 0)
        return {
            vars = {
                
            },
            main_end = hassmth and {
                { n = G.UIT.R, config = { padding = 0.1, colour = G.C.CLEAR, r = 0.1}, nodes = {
                    AKYRS.ui_auto_table(nodes_suits, { w = 1.5, columns = 2}),
                    AKYRS.ui_auto_table(nodes_ranks,  { w = 0.9 }),
                }}
            }
        }
    end,
    calculate = function (self, card, context)
        if context.hand_drawn and not context.repetition then
            return {
                func = function()
                    local bs = nil
                    if SMODS.find_card(self.key)[1] == card then -- TODO: figure out how to make this only activate for one joker
                        for _, cd in ipairs(G.hand.cards) do
                            if cd.ability.akyrs_just_drawn then
                                if AKYRS.is_in_table(card.ability.extras.dug_suits, cd.base.suit) and not SMODS.has_no_suit(cd) then
                                    bs = true
                                end
                                if AKYRS.is_in_table(card.ability.extras.dug_ranks, cd.base.value) and not SMODS.has_no_rank(cd) then
                                    bs = true
                                end
                            end
                            AKYRS.simple_event_add(function()
                                if cd.ability.akyrs_just_drawn then
                                    if AKYRS.is_in_table(card.ability.extras.dug_suits, cd.base.suit) and not SMODS.has_no_suit(cd) and not cd.highlighted then
                                        G.hand:add_to_highlighted(cd)
                                        cd.ability.akyrs_auto_discarded = true
                                    end
                                    if AKYRS.is_in_table(card.ability.extras.dug_ranks, cd.base.value) and not SMODS.has_no_rank(cd) and not cd.highlighted then
                                        G.hand:add_to_highlighted(cd)
                                        cd.ability.akyrs_auto_discarded = true
                                    end
                                end
                                return true
                            end, 0.0)
                        end
                    end
                    if bs and (not G.AKYRS_LOCK_CARD_SELECTION or G.AKYRS_LOCK_CARD_SELECTION == card) then
                        G.AKYRS_LOCK_CARD_SELECTION = card
                        SMODS.calculate_effect({
                            message = localize("k_akyrs_shoveled_ex"),
                        }, card)
                        AKYRS.simple_event_add(function()
                            G.FUNCS.discard_cards_from_highlighted(nil, true)
                            if #G.deck.cards > 0 then
                                AKYRS.simple_event_add(function()
                                    AKYRS.fill_hand()
                                    AKYRS.force_save()
                                    return true
                                end)
                            else
                                G.AKYRS_LOCK_CARD_SELECTION = nil
                            end
                            return true
                        end)
                    else
                        G.AKYRS_LOCK_CARD_SELECTION = nil
                    end
                end
            }
        end
        if context.discard and not context.hook and not context.repetition_only then
            return {
                func = function()
                    local cd = context.other_card
                    if not AKYRS.is_in_table(card.ability.extras.dug_suits, cd.base.suit) and not SMODS.has_no_suit(cd) then
                        card.ability.extras.dug_suits[#card.ability.extras.dug_suits+1] = cd.base.suit
                        
                    end
                    if not AKYRS.is_in_table(card.ability.extras.dug_ranks, cd.base.value) and not SMODS.has_no_rank(cd) then
                        card.ability.extras.dug_ranks[#card.ability.extras.dug_ranks+1] = cd.base.value
                    end
                end
            }
        end
        if context.after and not context.repetition_only then
            return {
                func = function()
                    card.ability.extras.dug_suits = {}
                    card.ability.extras.dug_ranks = {}
                end
            }
        end
    end,
    blueprint_compat = false,
}

SMODS.Joker {
    key = "mikudashi",
    atlas = 'AikoyoriJokers',
    pos = { x = 7, y = 7 },
    pools = { ["Vocaloid"] = true, },
    config = {
        extras = {
            xchips = 1.4,
        },
    },
    blueprint_compat = true,
    rarity = 3,
    cost = 6,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.xchips,
            }
        }
    end,
    calculate = function (self, card, context)
        if context.individual and context.cardarea == G.play and context.other_card:is_suit("Hearts") then
            return {
                xchips = card.ability.extras.xchips
            }
        end
    end,
}
SMODS.Joker {
    key = "companion_cube",
    atlas = 'AikoyoriJokers',
    pos = { x = 1, y = 3 },
    pools = { ["Portal"] = true, },
    config = {
        extras = {
            mult = 10,
        }
    },
    rarity = 1,
    cost = 2,
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["m_akyrs_ash_card"]
        return {
            vars = {
                card.ability.extras.mult
            }
        }
    end,
    blueprint_compat = true,
    calculate = function (self, card, context)
        if context.individual and context.cardarea == G.play then
            if SMODS.has_enhancement(context.other_card,"m_akyrs_ash_card") then
                return {
                    mult = card.ability.extras.mult
                }
            end
        end
        if context.akyrs_pre_play and not context.blueprint then
            return {
                func = function ()
                    local hearts = AKYRS.filter_table(context.akyrs_pre_play_cards, function (c,i,d)
                        return c:is_suit("Hearts")
                    end, true, true)
                    AKYRS.do_things_to_card(hearts, function (cd, index)
                        cd:set_ability(G.P_CENTERS["m_akyrs_ash_card"])
                    end, {dont_unhighlight = true, stay_flipped_delay = 1,stagger = 0.5,finish_flipped_delay = 0.5, fifo = true})
                end
            }
        end
    end,
}
SMODS.Joker {
    key = "edge",
    atlas = 'AikoyoriJokers',
    pos = { x = 2, y = 3 },
    pools = {  },
    config = {
    },
    rarity = 2,
    cost = 5,
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS.e_polychrome
        return {
            vars = {
            }
        }
    end,
    calculate = function (self, card, context)
        if context.hand_drawn then
            return {
                func = function ()
                    local candidates = AKYRS.filter_table(G.hand.cards, function (c, i)
                        return not (c.edition and c.edition.key == "e_polychrome")
                    end, true, true)
                    if #candidates == #G.hand.cards then
                        SMODS.calculate_effect({
                            func = function ()
                                local candidate = pseudorandom_element(candidates, "akyrs_edge_pick")
                                AKYRS.do_things_to_card({candidate}, function (c, i)
                                    c:set_edition({ ["polychrome"] = true })
                                end)
                            end,
                            message = localize("k_akyrs_edge_prism")
                        }, card)
                    end
                end
            }
        end
    end
}

SMODS.Joker {
    key = "7wonders",
    atlas = 'AikoyoriJokers',
    pos = { x = 9, y = 7 },
    pools = {  },
    config = {
        extras = {
            xscore = 2.5
        },
    },
    rarity = 3,
    cost = 7,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.xscore
            }
        }
    end,
    calculate = function (self, card, context)
        if context.before then 
            local all_sevens = AKYRS.filter_table(G.playing_cards, function (c, i)
                return c:get_id() == 7
            end, true, true)
            local all_scored_sevens = AKYRS.filter_table(all_sevens, function (c, i)
                return c.ability.akyrs_scored_this_round
            end, true, true)
            local non_matching = AKYRS.filter_table(all_sevens, function (c, i)
                return AKYRS.find_index(all_scored_sevens, c) == nil
            end, true, true)
            if #non_matching == 0 then
                AKYRS.SEVEN_WONDERS_CARDS_THAT_SHOULD_GIVE_XSCORE = all_sevens[#all_sevens]
            end
        end
        if context.individual and context.cardarea == G.play and context.other_card == AKYRS.SEVEN_WONDERS_CARDS_THAT_SHOULD_GIVE_XSCORE then
            AKYRS.SEVEN_WONDERS_CARDS_THAT_SHOULD_GIVE_XSCORE = nil
            return {
                xscore = card.ability.extras.xscore
            }
        end
    end
}
SMODS.Joker {
    key = "sulfur_cube",
    atlas = 'AikoyoriJokers',
    pos = { x = 0, y = 8 },
    pools = {  },
    config = {
        extras = {
            cost = 1,
            copying_key = nil
        }
    },
    rarity = 1,
    cost = 3,
    loc_vars = function (self, info_queue, card)
        local key = card.ability.extras.copying_key or nil
        local ui = false
        if key and card.akyrs_sulphur_card then
            card.akyrs_sulphur_card.ability_UIBox_table = card.akyrs_sulphur_card:generate_UIBox_ability_table()
            ui = G.UIDEF.card_h_popup(card.akyrs_sulphur_card)
            ui.n = G.UIT.R
        end
        return {
            vars = {
                SMODS.signed_dollars(card.ability.extras.cost)
            },
            main_end = ui and {ui}
        }
    end,
    akyrs_joker_use_btn = true,
    akyrs_joker_use_btn_text = function (self, card)
        return "k_reroll"
    end,
    akyrs_joker_can_use = function (self, card)
        return not (G.GAME.dollars - card.ability.extras.cost < G.GAME.bankrupt_at)
    end,
    akyrs_joker_use = function (self, card)
        ease_dollars(-card.ability.extras.cost)
        local k = SMODS.poll_object{ type = "Joker", seed = "akyrs_sulfur_cube" }
        card.ability.extras.copying_key = k
        if card.akyrs_sulphur_card then
            card.akyrs_sulphur_card:remove()
            card.akyrs_sulphur_card = nil
        end
        card:juice_up()
        card.akyrs_sulphur_card = Card(card.T.x, card.T.y, 0, 0, nil, G.P_CENTERS[k],  {bypass_discovery_center = true, bypass_discovery_ui = true})
        AKYRS.remove_value_from_table(G.I.CARD, card.akyrs_sulphur_card)
        card.akyrs_sulphur_card.akyrs_parent = card
        card.akyrs_sulphur_card:add_to_deck()
    end,
    add_to_deck = function (self, card, from_debuff)
        local k = SMODS.poll_object{ type = "Joker", seed = "akyrs_sulfur_cube" }
        card.ability.extras.copying_key = k
        card.akyrs_sulphur_card = Card(card.T.x, card.T.y, 0, 0, nil, G.P_CENTERS[k],  {bypass_discovery_center = true, bypass_discovery_ui = true})
        AKYRS.remove_value_from_table(G.I.CARD, card.akyrs_sulphur_card)
        card.akyrs_sulphur_card.akyrs_parent = card
        card.akyrs_sulphur_card.akyrs_super_parent = card.akyrs_super_parent or card
        card.akyrs_sulphur_card:add_to_deck()
    end,
    update = function (self, card, dt)
        if card.akyrs_sulphur_card then
            card.akyrs_sulphur_card.T.x = card.T.x + G.CARD_W / 2
            card.akyrs_sulphur_card.T.y = card.T.y + G.CARD_H / 2
            card.akyrs_sulphur_card.T.w = 0
            card.akyrs_sulphur_card.T.h = 0
            card.akyrs_sulphur_card.akyrs_parent = card
            card.akyrs_sulphur_card.akyrs_super_parent = card.akyrs_super_parent or card
            card.akyrs_sulphur_card.akyrs_recurse_level = (card.akyrs_recurse_level or 0) + 1
        else
            card.akyrs_sulphur_card = nil
        end
    end,
    calculate = function (self, card, context)
        if (context.end_of_round and context.main_eval) then
            SMODS.calculate_effect({
                func = function()
                    card.ability_UIBox_table = nil
                    local k = SMODS.poll_object{ type = "Joker", seed = "akyrs_sulfur_cube" }
                    card.ability.extras.copying_key = k
                    if card.akyrs_sulphur_card then
                        card.akyrs_sulphur_card:remove()
                        card.akyrs_sulphur_card = nil
                    end
                    card.akyrs_sulphur_card = Card(card.T.x, card.T.y, 0, 0, nil, G.P_CENTERS[k] )
                    AKYRS.remove_value_from_table(G.I.CARD, card.akyrs_sulphur_card)
                    card.akyrs_sulphur_card.akyrs_parent = card
                    card.akyrs_sulphur_card:add_to_deck()
                end,
                message = localize("k_reset")
            }, card)
        end
        if card.akyrs_sulphur_card then
            local ret = {card.akyrs_sulphur_card:calculate_joker(context)}
            return unpack(ret)
        end
    end
}


SMODS.Joker {
    key = "snooze",
    atlas = 'AikoyoriJokers',
    pos = { x = 1, y = 8 },
    pools = {  },
    config = {
    },
    rarity = 2,
    cost = 5,
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = AKYRS.Scenarios['sc_akyrs_smog']
        return {
            vars = {
            }
        }
    end,
    calculate = function (self, card, context)
        if context.ending_shop then
            return {
                func = function ()
                    if not AKYRS.is_scenario_type_active({ colour = 'pink', side = 'dark' }) then
                        AKYRS.add_scenario_tag(AKYRS.Scenario_Tag('sc_akyrs_smog'))
                    end
                end
            }
        end
    end,
    blueprint_compat = true,
    perishable_compat = true,
}

SMODS.Joker {
    key = "tono_goranshin",
    atlas = 'AikoyoriJokers',
    pos = { x = 2, y = 8 },
    pools = {  },
    config = {
    },
    rarity = 1,
    cost = 3,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
            }
        }
    end,
    calculate = function (self, card, context)
        if context.individual and context.cardarea == G.play then
            return {
                mult = ((context.other_card.VT.r % 2*math.pi) * 2) / math.pi
            }
        end
    end,
}

SMODS.Joker {
    key = "telepathy",
    atlas = 'AikoyoriJokers',
    pos = { x = 3, y = 8 },
    pools = {  },
    config = {
    },
    rarity = 2,
    cost = 5,
    generate_ui = function(self, info_queue, card, desc_nodes, specific_vars, full_UI_table)
        SMODS.Joker.generate_ui(self, info_queue, card, desc_nodes, specific_vars, full_UI_table)
        if AKYRS.should_show_card_previews() then
            local all_tele = SMODS.find_card(self.key)
            local location = AKYRS.find_index(all_tele, card)
            local items = {}
            if location and G.discard.cards then
                location = location - 1
                local cards_scoring = {}
                local discards_count = #G.discard.cards
                if discards_count then
                    for i = 1 + location*5, math.min((location + 1) * 5, #G.discard.cards)  do
                        cards_scoring[#cards_scoring+1] = copy_card(G.discard.cards[#G.discard.cards + 1 - i])
                    end
                end
                AKYRS.card_area_preview(G.akyrs_telepathy_show, desc_nodes, {
                    override = true,
                    cards = cards_scoring,
                    w = 2.4,
                    h = 0.6,
                    ml = 0,
                    scale = 0.5,
                })
            end
        end
    end,
    calculate = function (self, card, context)
        
    end,
    blueprint_compat = false,
    perishable_compat = true,
}

SMODS.Joker {
    key = "bubble",
    atlas = 'AikoyoriJokers',
    pos = { x = 4, y = 8 },
    pools = {  },
    config = {
        extras = {
            discards = 0,
            d_g = 2,
            d_m = -1,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                SMODS.signed(card.ability.extras.discards),
                SMODS.signed(card.ability.extras.d_g),
                SMODS.signed(card.ability.extras.d_m),
            }
        }
    end,
    rarity = 3,
    cost = 8,
    calculate = function (self, card, context)
        if context.setting_blind then
            return {
                func = function ()
                    ease_discard(card.ability.extras.discards)
                end
            }
        end
        if context.selling_self and context.selling_card and not context.blueprint then
            return {
                func = function ()
                    ease_discard(-card.ability.extras.discards)
                end
            }
        end
        if context.remove_playing_cards and not context.blueprint then
            for _, cr in ipairs(context.removed) do
                if cr.config.center.key == 'c_base' then
                    return {
                        func = function ()
                            SMODS.scale_card(card, {
                                ref_table = card.ability.extras,
                                ref_value = 'discards',
                                scalar_value = 'd_g',
                            })
                        end
                    }
                end
            end
        end
        if context.after and not context.individual and not context.blueprint then
            return {
                func = function ()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extras,
                        ref_value = 'discards',
                        scalar_value = 'd_m',
                    })
                    card.ability.extras.discard = math.max(card.ability.extras.discards, 0)
                end
            }
        end
    end,
    blueprint_compat = true,
    perishable_compat = true,
}


SMODS.Joker {
    key = "shoka",
    atlas = 'AikoyoriJokers',
    pos = { x = 5, y = 8 },
    pools = {  },
    config = {
        extras = {
            cards_draw = 5,

        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                (card.ability.extras.cards_draw),
            }
        }
    end,
    rarity = 2,
    cost = 4,
    calculate = function (self, card, context)
        if context.press_play then
            
        end
        if context.akyrs_pre_play then
            return {
                func = function ()
                    if G.deck.cards then
                        for i = 1, math.min(to_number(card.ability.extras.cards_draw), #G.deck.cards) do
                            AKYRS.simple_event_add(function ()
                                local _c = G.deck.cards[#G.deck.cards]
                                if _c then
                                    _c.area:remove_card(_c)
                                    G.play:emplace(_c)
                                end
                                return true
                            end, 0)
                        end
                    end
                end
            }
        end
    end,
    blueprint_compat = true,
    perishable_compat = true,
}

SMODS.Joker {
    key = "aipai_dancehall",
    atlas = 'AikoyoriJokers',
    pos = { x = 6, y = 8 },
    pools = {  },
    config = {
        extras = {
            immutable = {
                pi_location = 1,
            },
            mult_g = 4,
            mult_p = 0,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                localize('f_akyrs_localize_ordered_number')(card.ability.extras.immutable.pi_location),
                AKYRS.const.pi[card.ability.extras.immutable.pi_location],
                SMODS.signed(card.ability.extras.mult_p),
                SMODS.signed(card.ability.extras.mult_g),
                AKYRS.const.pi[card.ability.extras.immutable.pi_location - 2] or "",
                AKYRS.const.pi[card.ability.extras.immutable.pi_location - 1] or "",
                AKYRS.const.pi[card.ability.extras.immutable.pi_location + 1] or "?",
                AKYRS.const.pi[card.ability.extras.immutable.pi_location + 2] or "?",
            }
        }
    end,
    rarity = 2,
    cost = 6,
    perishable_compat = false,
    calculate = function (self, card, context)
        if context.akyrs_pre_play and not context.blueprint_card then
            if #context.akyrs_pre_play_cards == math.max(math.min(AKYRS.const.pi[card.ability.extras.immutable.pi_location],G.GAME.starting_params.play_limit), 1) then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extras,
                    ref_value = "mult_p",
                    scalar_value = 'mult_g'
                })
                card.ability.extras.immutable.pi_location = math.min(card.ability.extras.immutable.pi_location + 1,#AKYRS.const.pi)
            else
                SMODS.reset_card(card, {
                    ref_table = card.ability.extras,
                    ref_value = "mult_p",
                    reset_value = 0
                })
                card.ability.extras.immutable.pi_location = 1
            end
        end
        if context.joker_main then
            return {
                mult = card.ability.extras.mult_p
            }
        end
    end
}

SMODS.Joker {
    key = "mr_virtualizer",
    atlas = 'AikoyoriJokers',
    pos = { x = 7, y = 8 },
    pools = {  },
    config = {
        extras = {
            suit = "Clubs"
        }
    },
    akyrs_joker_use_btn = true,
    akyrs_joker_use = function (self, card)
        local ind = AKYRS.find_index(SMODS.Suit.obj_buffer, card.ability.extras.suit)
        card:juice_up()
        G.hand:unhighlight_all()
        if ind then
            card.ability.extras.suit = SMODS.Suit.obj_buffer[(ind) % 4 + 1]
        else
            card.ability.extras.suit = SMODS.Suit.obj_buffer[1]
        end
        for _, cd in ipairs(G.playing_cards) do
            SMODS.recalc_debuff(cd)
        end
    end,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                localize(card.ability.extras.suit,'suits_plural'),
                colours = {
                    G.C.SUITS[card.ability.extras.suit] or G.C.BLUE
                }
            }
        }
    end,
    rarity = 2,
    cost = 5,
    blueprint_compat = false,
}

SMODS.Joker {
    key = "outlaws",
    atlas = 'AikoyoriJokers',
    pos = { x = 8, y = 8 },
    pools = {  },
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
    rarity = 2,
    cost = 7,
    calculate = function (self, card, context)
        if context.mod_probability and context.trigger_obj then
            if context.trigger_obj.is and context.trigger_obj:is(Card) and (context.trigger_obj or {}).base and context.trigger_obj:is_suit("Clubs") then
                return {
                    numerator = context.numerator * 6
                }
            end
        end
    end,
    blueprint_compat = false,
}

SMODS.Joker {
    key = "doro_no_bunzai",
    atlas = 'AikoyoriJokers',
    pos = { x = 9, y = 8 },
    pools = {  },
    config = {
        extras = {
            xmult = 2.5,
        }
    },
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = { set = "Other", key = "akyrs_attention" }
        return {
            vars = {
                card.ability.extras.xmult,
            }
        }
    end,
    rarity = 3,
    cost = 8,
    calculate = function (self, card, context)
        if context.individual and context.cardarea == G.play and not SMODS.has_no_rank(context.other_card) and context.other_card.ability.akyrs_attention then
            return {
                xmult = card.ability.extras.xmult
            }
        end
        if context.after and not context.blueprint then
            return {
                func = function ()
                    local temp_ID = 1e10
                    local raised_card = nil
                    for i=1, #G.hand.cards do
                        if temp_ID >= G.hand.cards[i].base.id and not SMODS.has_no_rank(G.hand.cards[i]) then 
                            temp_ID = G.hand.cards[i].base.id
                            raised_card = G.hand.cards[i]
                        end
                    end
                    local cards_with_this_id = AKYRS.filter_table(G.hand.cards, function (c, i)
                        return not SMODS.has_no_rank(c) and c.base.id == temp_ID
                    end, true, true)
                    AKYRS.do_things_to_card(cards_with_this_id, function (_card, index)
                        SMODS.Stickers.akyrs_attention:apply(_card, true)
                    end)
                end
            }
        end
    end,
}

SMODS.Joker {
    key = "spicy_pillow",
    atlas = 'AikoyoriJokers',
    pos = { x = 0, y = 9 },
    pools = {  },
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
    akyrs_joker_use_btn = true,
    akyrs_joker_can_use = function (self, card)
        return G.STATE == G.STATES.SELECTING_HAND and not AKYRS.is_mp_nemesis() and not (G.GAME.blind or {}).boss
    end,
    akyrs_joker_use = function (self, card)
        card.ability.akyrs_pillow_saved = true
        for i = #G.hand.cards, 1, -1 do
            local c = G.hand.cards[i]
            AKYRS.simple_event_add(function ()
                SMODS.destroy_cards(c)
                return true
            end)
        end
        
        AKYRS.force_end_round()
    end,
    rarity = 2,
    cost = 6,
    calculate = function (self, card, context)
        if context.end_of_round and context.game_over and card.ability.akyrs_pillow_saved then
            return {
                saved = localize("k_akyrs_pillow_spicy"),
                func = function()
                    AKYRS.simple_event_add(function ()
                        card:start_dissolve()
                        return true
                    end)
                end
            }
        end
    end,
    blueprint_compat = false,
}


SMODS.Joker {
    key = "shade_no_hokori",
    atlas = 'AikoyoriJokers',
    pos = { x = 2, y = 9 },
    pools = {  },
    config = {
        extras = {
            rank = "???",
        }
    },
    add_to_deck = function (self, card, initial, delay_sprites)
        card.ability.extras.rank = pseudorandom_element(SMODS.Ranks, 'akyrs_shade_no_hokori_rank').key
    end,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.rank == "???" and ("<"..localize("k_rank")..">") or localize(card.ability.extras.rank,"ranks"),
            }
        }
    end,
    rarity = 3,
    cost = 6,
    calculate = function (self, card, context)
        if context.pre_discard and not context.hook then
            return {
                func = function ()
                    if card.ability.extras.rank and SMODS.Ranks[card.ability.extras.rank]then
                        local cards_filter = AKYRS.filter_table(context.full_hand, function (cd)
                            return SMODS.Ranks[card.ability.extras.rank].id == cd:get_id() and cd:is_suit("Spades")
                        end, true, true)
                        if #cards_filter > 0 then
                            local ph = G.FUNCS.get_poker_hand_info(context.full_hand)
                            SMODS.upgrade_poker_hands{
                                hands = { ph },
                                level_up = 1
                            }
                        end
                    end

                end
            }
        end
        if context.after and not context.blueprint then
            card.ability.extras.rank = pseudorandom_element(SMODS.Ranks, 'akyrs_shade_no_hokori_rank').key
        end
    end,
}

SMODS.Joker {
    key = "incredible_ink",
    atlas = 'AikoyoriJokers',
    pos = { x = 3, y = 9 },
    pools = {  },
    config = {
    },
    rarity = 2,
    cost = 5,
    config = {
        extras = {
            link = "??????????",
            max_hx = 2
        }
    },
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = { set = "Other", key = "akyrs_marked", vars = { card.ability.extras.link }}
        return {
            vars = {
                card.ability.extras.max_hx
            },
            main_end = {
                AKYRS.link_code_ui(card.ability.extras.link, G.C.BLACK)
            }
        }
    end,
    akyrs_joker_use_btn = true,
    akyrs_joker_can_use = function (self, card)
        return G.hand.highlighted and #G.hand.highlighted <= card.ability.extras.max_hx and #G.hand.highlighted > 0
    end,
    akyrs_joker_use = function (self, card)
        AKYRS.map(G.playing_cards, function(cx) 
            if cx.ability.akyrs_marked == card.ability.extras.link then
                SMODS.Stickers.akyrs_marked:apply(cx, nil)
                if cx.area == G.hand then
                    cx:juice_up()
                end
            end
        end, true)
        AKYRS.do_things_to_card(G.hand.highlighted, function (_card, index)
            SMODS.Stickers.akyrs_marked:apply(_card, card.ability.extras.link)
        end)
    end,
    remove_from_deck = function (self, card, from_debuff)
        AKYRS.map(G.playing_cards, function(cx) 
            if cx.ability.akyrs_marked == card.ability.extras.link then
                SMODS.Stickers.akyrs_marked:apply(cx, nil)
                if cx.area == G.hand then
                    cx:juice_up()
                end
            end
        end, true)
    end,
    set_ability = function (self, card, initial, delay_sprites)
        card.ability.extras.link = AKYRS.random_string(10)
    end,
    blueprint_compat = false,
}

SMODS.Joker {
    key = "superliminal",
    atlas = 'AikoyoriJokers',
    pos = { x = 4, y = 9 },
    pools = {  },
    config = {
    },
    rarity = 3,
    cost = 6,
    config = {
        extras = {
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                
            },
        }
    end,
    calculate = function (self, card, context)
        if context.akyrs_pre_play then
            return {
                func = function ()
                    local face_downs = AKYRS.filter_table(context.akyrs_pre_play_cards, function (c1, i)
                        return c1.facing == 'back'
                    end, true, true)
                    local face_ups = AKYRS.filter_table(context.akyrs_pre_play_cards, function (c1, i)
                        return c1.facing == 'front' and not SMODS.has_no_rank(c1) and not SMODS.has_no_suit(c1)
                    end, true, true)
                    if #face_ups > 0 and #face_downs > 0 then
                        AKYRS.do_things_to_card(face_downs, function (_card, index)
                            local face_up_choice = pseudorandom_element(face_ups, "akyrs_superliminal_face_up_picks")
                            SMODS.change_base(_card, face_up_choice.base.suit, face_up_choice.base.value )
                        end)
                    end
                end
            }
        end
    end,
    blueprint_compat = false,
}

SMODS.Joker {
    key = "darekanuitekure",
    atlas = 'AikoyoriJokers',
    pos = { x = 5, y = 9 },
    pools = {  },
    config = {
    },
    rarity = 1,
    cost = 6,
    config = {
        extras = {
            blindsize = 2,
            dollar_award = 5,
            dollar_addition_per = 2,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.blindsize,
                card.ability.extras.dollar_award,
                card.ability.extras.dollar_addition_per,
            },
        }
    end,
    calculate = function (self, card, context)
        if context.setting_blind then
            return {
                xblindsize = card.ability.extras.blindsize
            }
        end
        if context.modify_final_cashout then
            return {
                modify = card.ability.extras.dollar_award + card.ability.extras.dollar_addition_per * G.GAME.current_round.hands_played,
                cashout_row = { 
                    name = 'custom_akyrs_dareanuitekure', 
                    pitch = 0.95,
                    bonus = true,
                    text_scale = 0.5,
                    text = localize("k_akyrs_darekanuitekure_cash"),
                    text_colour = G.C.MONEY,
                }
            }
        end
    end,
    remove_from_deck = function (self, card, from_debuff)
        if G.GAME.blind.in_blind then
            SMODS.calculate_effect({
                xblindsize = 1 / card.ability.extras.blindsize
            }, card)
        end
    end,
    blueprint_compat = false,
}

SMODS.Joker {
    key = "yoidore_shirazu",
    atlas = 'AikoyoriJokers',
    pos = { x = 6, y = 9 },
    pools = {  },
    config = {
    },
    rarity = 1,
    cost = 4,
    config = {
        extras = {
            used_this_hand = false,
            chips = 0,
            chips_g = 5,
        }
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                SMODS.signed(card.ability.extras.chips),
                SMODS.signed(card.ability.extras.chips_g),
            },
        }
    end,
    akyrs_joker_use_btn = true,
    akyrs_joker_can_use = function (self, card)
        return G.hand and G.hand.cards and #G.hand.cards > 0 and not card.ability.extras.used_this_hand
    end,
    akyrs_joker_use = function (self, card)
        stop_use()
        table.sort(G.hand.cards, function(a,b) return a.T.x < b.T.x end) -- lol!
        AKYRS.do_things_to_card(G.hand.cards, function (_card, index)
            SMODS.modify_rank(_card, 1)
        end)
        SMODS.scale_card(
            card,{
                ref_table = card.ability.extras,
                ref_value = 'chips',
                scalar_value = 'chips_g'
            }
        )
        card.ability.extras.used_this_hand = true
    end,
    calculate = function (self, card, context)
        if context.after and not context.blueprint then
            return {
                func = function()
                    card.ability.extras.used_this_hand = false
                end
            }
        end
        if context.joker_main then
            return {
                chips = card.ability.extras.chips
            }
        end
    end,
    perishable_compat = false,
}

SMODS.Joker {
    key = "yoru_ni_kakeru",
    atlas = 'AikoyoriJokers',
    pos = { x = 7, y = 9 },
    pools = {  },
    config = {
    },
    rarity = 3,
    cost = 7,
    config = {
        extras = {
            charges = 0,
            charges_per_use = 4,
            counts = 2,
        }
    },
    akyrs_joker_use_btn = true,
    akyrs_joker_can_use = function (self, card)
        return G.hand and G.hand.cards and #G.hand.cards > 0 and #G.hand.highlighted == math.floor(card.ability.extras.counts) and card.ability.extras.charges >= card.ability.extras.charges_per_use
    end,
    akyrs_joker_use = function (self, card)
        table.sort(G.hand.highlighted, function(a,b) return a.T.x < b.T.x end) -- lol!
        AKYRS.do_things_to_card(G.hand.highlighted, function (_card, index)
            if index ~= #G.hand.highlighted then
                SMODS.copy_card(G.hand.highlighted[#G.hand.highlighted], { new_card = _card })
            end
        end)
        card.ability.extras.charges = card.ability.extras.charges - card.ability.extras.charges_per_use
    end,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.charges,
                card.ability.extras.charges_per_use,
                math.floor(card.ability.extras.counts),
            },
        }
    end,
    calculate = function (self, card, context)
        if context.remove_playing_cards then
            return {
                func = function()
                    SMODS.scale_card(
                        card,{
                            ref_table = card.ability.extras,
                            ref_value = 'charges',
                            scalar_factor = #context.removed or 0
                        }
                    )
                end
            }
        end
    end,
    blueprint_compat = false,
    perishable_compat = false,
}

SMODS.Joker {
    key = "loser_girl",
    atlas = 'AikoyoriJokers',
    pos = { x = 8, y = 9 },
    pools = {  },
    config = {
    },
    rarity = 1,
    cost = 3,
    config = {
        extras = {
        }
    },
    
    loc_vars = function (self, info_queue, card)
        return {
            key = self.key .. (AKYRS.is_mp() and "_mp" or ""),
            vars = {
            },
        }
    end,
    calculate = function (self, card, context)
        if context.end_of_round and context.game_over and not AKYRS.is_mp() then
            return {
                saved = true,
                func = function()
                    G.SETTINGS.paused = true
                    G.GAME.akyrs_start_args.seed = G.GAME.pseudorandom.seed
                    G.GAME.akyrs_start_args.akyrs_same_seed = true
                    G.FUNCS.start_run(nil, G.GAME.akyrs_start_args)
                end
            }
        end
    end,
    blueprint_compat = false,
}

SMODS.Joker {
    key = "twrp",
    atlas = 'AikoyoriJokers',
    pos = { x = 9, y = 9 },
    pools = {  },
    config = {
    },
    rarity = 2,
    cost = 6,
    config = {
        extras = {
            used = false,
        }
    },
    akyrs_joker_use_btn = true,
    akyrs_joker_can_use = function (self, card)
        return not card.ability.extras.used and card.ability.extras.card_used and AKYRS.has_room(G.consumeables)
    end,
    akyrs_joker_use = function (self, card)
        SMODS.add_card{ key = card.ability.extras.card_used }
        card.ability.extras.used = true
    end,
    loc_vars = function (self, info_queue, card)
        local config = {} 
        local loc_vars = {}
        if card.ability.extras.card_used then 
            config = G.P_CENTERS[card.ability.extras.card_used]
            info_queue[#info_queue+1] = config
            if config.loc_vars then
                local c = config:loc_vars(info_queue,config:create_fake_card())
                loc_vars = c.vars or {}
            end
        end
        local loc_args = card.ability.extras.card_used and {
            set = config.set,
            key = config.key,
            type = "name_text",
            vars = loc_vars
        } or "ph_akyrs_unknown"
        return {
            vars = {
                localize(loc_args),
            },
        }
    end,
    calculate = function (self, card, context)
        if context.blind_defeated and (context.blind or {}).boss then
            return {
                func = function()
                    card.ability.extras.used = false
                end
            }
        end
        if context.using_consumeable then
            return {
                func = function()
                    card.ability.extras.card_used = context.consumeable.config.center.key
                end
            }
        end
    end,
    blueprint_compat = false,
}



SMODS.Joker {
    key = "chicken_roll",
    atlas = 'AikoyoriJokers2',
    pos = { x = 0, y = 0 },
    pools = {  },
    config = {
        extras = {
            creates = 3,
            rounds = 0,
            rounds_total = 3,
        }
    },
    rarity = 2,
    cost = 2,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.rounds,
                card.ability.extras.rounds_total,
                card.ability.extras.creates,
            }
        }
    end,
    calculate = function (self, card, context)
        if context.selling_card and context.card == card and card.ability.extras.rounds >= card.ability.extras.rounds_total then
            return {
                func = function ()
                    for i = 1, card.ability.extras.creates do
                        SMODS.add_card({
                            set = "Consumeables",
                            edition = 'e_negative',
                        })
                    end
                end
            }
        end
        if context.end_of_round and not context.repetition and not context.individual then
            return {
                func = function ()
                    card.ability.extras.rounds = card.ability.extras.rounds + 1
                    if card.ability.extras.rounds >= card.ability.extras.rounds_total then
                        juice_card_until(card, function(card) return card.ability.extras.rounds >= card.ability.extras.rounds_total end)
                    end
                end,
                message = localize("k_upgrade_ex"),
            }
        end
    end,
    blueprint_compat = false,
}


SMODS.Joker {
    key = "cartoongirl",
    atlas = 'AikoyoriJokers2',
    pos = { x = 1, y = 0 },
    pools = {  },
    config = {
        extras = {
            spades_scored = 0,
            spades_scored_req = 25,
        }
    },
    rarity = 3,
    cost = 7,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extras.spades_scored,
                card.ability.extras.spades_scored_req,
            }
        }
    end,
    calculate = function (self, card, context)
        if context.individual and context.other_card:is_suit('Spades') and context.cardarea == G.play and not context.end_of_round and not context.blueprint then
            return {
                func = function ()
                    card.ability.extras.spades_scored = card.ability.extras.spades_scored + 1
                end,
                message = localize("k_upgrade_ex"),
            }
        end
        if context.akyrs_shop_spawn_item then
            while card.ability.extras.spades_scored >= card.ability.extras.spades_scored_req do
                SMODS.calculate_effect({
                    func = function()
                        AKYRS.simple_event_add(function()
                            local voucher_key = SMODS.poll_object { type = 'Voucher' } 
                            local vch_cd = SMODS.add_voucher_to_shop(voucher_key)
                            vch_cd.ability.akyrs_free_card = true -- free
                            vch_cd:set_cost()
                            return true 
                        end)
                        card.ability.extras.spades_scored = card.ability.extras.spades_scored - card.ability.extras.spades_scored_req
                    end,
                    message = localize("k_akyrs_cartoongirl_melody")
                }, card)
            end
        end
    end,
    perishable_compat = false,
}

SMODS.Joker {
    key = "chinese_speaker",
    atlas = 'AikoyoriJokers2',
    pos = { x = 2, y = 0 },
    pools = {  },
    config = {
        extras = {
            dolarido = 1,
        }
    },
    rarity = 1,
    cost = 2,
    set_ability = function (self, card, initial, delay_sprites)
        AKYRS.simple_event_add(function ()
            if card.area and not card.area.config.collection and not card.added_to_deck then
                play_sound("akyrs_bluetooth_ready_to_pair")
                SMODS.calculate_effect({
                    extra = {
                        message = localize("k_akyrs_speaker_ready_to_pair_2")
                    },
                    message = localize("k_akyrs_speaker_ready_to_pair_1")
                }, card)
            end
            return true
        end)
    end,
    add_to_deck = function (self, card, from_debuff)
        AKYRS.simple_event_add(function ()
            if card.area and not card.area.config.collection then
                play_sound("akyrs_bluetooth_pair_success")
                SMODS.calculate_effect({
                    extra = {
                        message = localize("k_akyrs_speaker_connected_2")
                    },
                    message = localize("k_akyrs_speaker_connected_1")
                }, card)
            end
            return true
        end)
    end,
    remove_from_deck = function (self, card, from_debuff)
        play_sound("akyrs_bluetooth_power_off")
        SMODS.calculate_effect({
            message = localize("k_akyrs_speaker_power_off")
        }, card)
    end,
    loc_vars = function (self, info_queue, card)
        return {
            key = self.key .. (AKYRS.should_calculate_word() and "_letter" or ""),
            vars = {
                SMODS.signed_dollars(card.ability.extras.dolarido),
            }
        }
    end,
    calculate = function (self, card, context)
        if context.setting_blind and not context.blueprint then
            return {
                func = function ()
                    AKYRS.simple_event_add(function ()
                        if card.area and not card.area.config.collection then
                            play_sound("akyrs_bluetooth_incoming_call")
                            SMODS.calculate_effect({
                                message = localize("k_akyrs_speaker_incoming_call")
                            }, card)
                        end
                        return true
                    end)
                end
            }
        end
        if context.debuff_hand and (next(context.poker_hands['Three of a Kind']) or #context.poker_hands['Pair'] == 0) and not G.GAME.aiko_current_word then
            return {
                debuff = true,
                debuff_text = localize("k_akyrs_must_play_pairs"),
            }
        end
        if context.end_of_round and context.main_eval and G.GAME.dollars <= 4 and not context.blueprint then
            return {
                func = function ()
                    AKYRS.simple_event_add(function ()
                        if card.area and not card.area.config.collection then
                            play_sound("akyrs_bluetooth_low_battery")
                            SMODS.calculate_effect({
                                extra = {
                                    message = localize("k_akyrs_speaker_low_battery_2")
                                },
                                message = localize("k_akyrs_speaker_low_battery_1")
                            }, card)
                        end
                        return true
                    end)
                end
            }
        end
        if context.individual and not context.end_of_round and context.cardarea == 'unscored' then
            return {
                dollars = card.ability.extras.dolarido
            }
        end
    end,
}


SMODS.Joker {
    key = "matryoshka",
    atlas = 'AikoyoriJokers2',
    pos = { x = 4, y = 0 },
    pools = {  },
    config = {
        extras = {
            pack = 1,
            nume = 1,
            denom = 3,
        }
    },
    rarity = 3,
    cost = 8,
    loc_vars = function (self, info_queue, card)
        local n, d = SMODS.get_probability_vars(card, card.ability.extras.nume, card.ability.extras.denom, "akyrs_matryoshka_boosters")
        return {
            vars = {
                SMODS.signed(card.ability.extras.pack),
                n,
                d
            }
        }
    end,
    calculate = function (self, card, context)
        if context.open_booster then
            return {
                func = function ()
                    AKYRS.simple_event_add(
                        function ()
                            if G.pack_cards and not SMODS.pseudorandom_probability(card, "akyrs_matryoshka_boosters", card.ability.extras.nume, card.ability.extras.denom) then
                                for i = 1, card.ability.extras.pack do
                                    SMODS.calculate_effect({
                                        func = function ()
                                            local x = SMODS.add_card{ area = G.pack_cards, set = 'Booster' }
                                            x.cost = 0
                                        end,
                                        message = localize("k_akyrs_inception_ex"),
                                    }, card)
                                end
                            end
                            return true
                        end
                    )
                end
            }
        end
    end,
}

SMODS.Joker {
    key = "coolish",
    atlas = 'AikoyoriJokers2',
    pos = { x = 5, y = 0 },
    pools = {  },
    config = {
        extras = {
            xchips = 3,
            xchips_d = 0.2,
        }
    },
    rarity = 1,
    cost = 3,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                (card.ability.extras.xchips),
                (card.ability.extras.xchips_d),
            }
        }
    end,
    calculate = function (self, card, context)
        if context.initial_scoring_step then
            return {
                xchips = card.ability.extras.xchips
            }
        end
        if context.after then
            return {
                func = function ()
                    SMODS.scale_card(card, {
                        operation = '-',
                        ref_table = card.ability.extras,
                        ref_value = 'xchips',
                        scalar_value = 'xchips_d',
                        scaling_message = { message = localize('k_akyrs_downgrade_ex') },
                    })
                    if card.ability.extras.xchips <= 1 then
                        SMODS.destroy_cards({card})
                    end
                end
            }
        end
    end,
}

SMODS.Joker {
    key = "secretary",
    atlas = 'inky_secretary',
    pos = { x = 0, y = 0 },
    pools = {  },
    config = {
    },
    loc_vars = function (self, info_queue, card)
        return {
            key = self.key .. AKYRS.mp_check("","_mp")
        }
    end,
    rarity = 3,
    cost = 9,
    akyrs_joker_use_btn = true,
    akyrs_joker_can_use = function (self, card)
        if AKYRS.mp_check("","_mp") then
            return true
        end
        return G.GAME.blind.boss and not G.GAME.blind.disabled
    end,
    akyrs_joker_use = function (self, card)
        if AKYRS.is_mp() then
            AKYRS.ease_lives_mp(1)
            return true
        end
        G.GAME.blind:disable()
        ease_dollars(-G.GAME.dollars / 2)
    end,
}


SMODS.Joker {
    key = "laplus_darkness",
    atlas = 'AikoyoriJokers2',
    pos = { x = 6, y = 0 },
    pools = {  },
    config = {
        extras = {

        }
    },
    rarity = 2,
    cost = 5,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
            }
        }
    end,
    calculate = function (self, card, context)
        if context.buying_card and (context.card.ability.set == "Voucher" or context.card.ability.set == "Bet") then
            return {
                func = function ()
                    AKYRS.simple_event_add(function ()
                        SMODS.add_card{ set = "Umbral", edition = 'e_negative' }
                        return true
                    end)
                end,
                message = localize('k_akyrs_plus_umbral'),
                colour = G.C.AKYRS_UMBRAL_P,
                remove = true,
            }
        end
    end,
}

SMODS.Joker {
    key = "jelly_hoshiumi",
    atlas = 'AikoyoriJokers2',
    pos = { x = 7, y = 0 },
    pools = {  },
    config = {
        extras = {

        }
    },
    rarity = 1,
    cost = 4,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
            }
        }
    end,
    calculate = function (self, card, context)
        if context.setting_blind then
            return {
                func = function ()
                    AKYRS.simple_event_add(function ()
                        if #G.GAME.akyrs_scenario > 0 then
                            pseudorandom_element(G.GAME.akyrs_scenario, 'akyrs_jerry_vtuber_select'):remove()
                        end
                        AKYRS.add_scenario_tag(AKYRS.Scenario_Tag(AKYRS.get_random_scenario_key(nil, nil, { any_colour = true, any_side = true})))
                        return true
                    end, 0)
                end
            }
        end
    end,
}

SMODS.Joker {
    key = "rin_penrose",
    atlas = 'AikoyoriJokers2',
    pos = { x = 8, y = 0 },
    pools = {  },
    config = {
        extras = {

        }
    },
    rarity = 2,
    cost = 6,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
            }
        }
    end,
    calculate = function (self, card, context)
        if context.skip_blind then
            return {
                func = function ()
                    AKYRS.simple_event_add(function ()
                        if AKYRS.has_room(G.consumeables) then
                            SMODS.add_card{ set = "Replicant", edition = 'e_polychrome' }
                        end
                        return true
                    end)
                end,
                message = localize('k_akyrs_plus_replicant'),
                colour = G.C.AKYRS_REPLICANT_O,
                remove = true,
            }
        end
    end,
}


SMODS.Joker {
    key = "arch_illager",
    atlas = 'AikoyoriJokers2',
    pos = { x = 9, y = 0 },
    pools = {  },
    config = {
        extras = {
            dollars = 12,
            act = false,
        }
    },
    rarity = 2,
    cost = 8,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                SMODS.signed_dollars(card.ability.extras.dollars),
            }
        }
    end,
    calculate = function (self, card, context)
        if context.setting_blind and not context.blind.boss then
            return {
                func = function ()
                    local key = SMODS.poll_object{ type = "Blind" }
                    G.GAME.blind:set_blind(G.P_BLINDS[key])
                    SMODS.calculate_context({ setting_blind = true, blind = G.P_BLINDS[key] })
                    card.ability.extras.act = true
                end,
                dollars = card.ability.extras.dollars,
            }
        end
        if context.end_of_round and not context.repetition and not context.individual then
            return {
                func = function ()
                    card.ability.extras.act = false
                end
            }
        end
    end,
}

AKYRS.no_dupes_key = {
    j_akyrs_dupe_glitch = true
}

SMODS.Joker {
    key = "dupe_glitch",
    atlas = 'AikoyoriJokers2',
    pos = { x = 0, y = 1 },
    pools = {  },
    config = {
        extras = {

        }
    },
    rarity = 3,
    cost = 8,
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS.e_negative
        info_queue[#info_queue+1] = { set = "Other", key = "akyrs_self_destructs" }
        return {
            vars = {
                
            }
        }
    end,
    calculate = function (self, card, context)
        if context.akyrs_add_to_deck and not context.card.ability.akyrs_dupe_glitched and not AKYRS.no_dupes_key[context.card.config.center.key] then
            return {
                func = function ()
                    local card2 = SMODS.copy_card(context.card, {no_add = true})
                    card2:set_edition({ negative = true })
                    SMODS.Stickers.akyrs_self_destructs:apply(card2, true)
                    card2.ability.akyrs_dupe_glitched = true
                    SMODS.add_to_deck(card2)
                end,
            }
        end
    end,
}

SMODS.Joker {
    key = "the_geometers_sketchpad",
    atlas = 'AikoyoriJokers2',
    pos = { x = 1, y = 1 },
    pools = {  },
    config = {
    },
    in_pool = function (self, args)
        return true, {
            allow_duplicates = true,
        }
    end,
    rarity = 3,
    cost = 9,
    weight = 5,
    loc_vars = function (self, info_queue, card)
        local pos = AKYRS.where_self_in_scoring(card)
        return {
            vars = {
                2 ^ (pos == 0 and 1 or pos)
            }
        }
    end,
    calculate = function (self, card, context)
        if context.akyrs_mod_scoring_value then
            local is_roundable = type(context.scoring_value) == 'number' or (is_number and is_number(context.scoring_value)) -- アミュレット愛してる
            if is_roundable then
                local pos = AKYRS.where_self_in_scoring(card)
                return {
                    scoring_value = math.ceil(context.scoring_value / (2 ^ pos)) * (2 ^ pos)
                }
            end
        end
    end
}

SMODS.Joker {
    key = "red_from_angry_birds",
    atlas = 'AikoyoriJokers2',
    pos = { x = 2, y = 1 },
    pools = {  },
    config = {
        extras = {
            used_this_hand = false,
        }
    },
    in_pool = function (self, args)
    end,
    rarity = 2,
    cost = 5,
    loc_vars = function (self, info_queue, card)
        
        return {
            vars = {
                
            }
        }
    end,
    akyrs_joker_use_btn = true,
    akyrs_joker_can_use = function (self, card)
        return not card.ability.extras.used_this_hand and G.hand.cards and #G.hand.highlighted >= 3
    end,
    akyrs_joker_use = function (self, card)
        local card2kill = pseudorandom_element(G.hand.highlighted, 'akyrs_red_angry_birds_raa_heeya')
        SMODS.destroy_cards({ card2kill })
        card.ability.extras.used_this_hand = true
        G.hand:unhighlight_all()
    end,
    calculate = function (self, card, context)
        if context.after and not context.blueprint then
            return {
                func = function()
                    card.ability.extras.used_this_hand = false
                end
            }
        end
    end
}
