-- This file contains general hooks that has a bunch of things in them

local igo = Game.init_game_object
function Game:init_game_object()
    local ret = igo(self)
    ret.aiko_cards_playable = 5
    ret.starting_params.akyrs_start_with_no_cards = false
    ret.starting_params.deck_size_letter = 1
    ret.akyrs_character_stickers_enabled = false
    ret.akyrs_wording_enabled = false
    ret.akyrs_has_not_spelled_a_single_word = false
    ret.akyrs_temptation_resisted = false
    ret.akyrs_mathematics_enabled = false
    ret.akyrs_letters_mult_enabled = false
    ret.akyrs_letters_xmult_enabled = false
    ret.akyrs_parser_var = AKYRS.math_default_const
    ret.aiko_last_mult = 0
    ret.aiko_last_chips = 0
    ret.aiko_has_quasi = false
    ret.akyrs_any_drag = false
    ret.akyrs_ultimate_freedom = false
    ret.aiko_current_wordaiko_current_word = nil
    ret.aiko_current_word_table = {}
    ret.aiko_words_played = {}
    ret.letters_to_give = {}
    ret.akyrs_ranks_played = {}
    ret.akyrs_suits_played = {}
    ret.akyrs_pure_hand_modifier = { multiplier = 2, power = 1, level = 1, played = 0 }
    ret.akyrs_pure_unlocked = false
    ret.akyrs_generated_but_not_redeemed_vouchers_check = {}
    ret.akyrs_list_of_generated_but_not_redeemed_vouchers = {}
    ret.akyrs_redemption_codes = {
        normal = AKYRS.get_random_redemption_code("normal"),
        super = AKYRS.get_random_redemption_code("super"),
        ultra = AKYRS.get_random_redemption_code("ultra"),
    }
    ret.aiko_letters_consumable_rate = 0
    ret.current_round.akyrs_scoring_set = nil
    -- table of key { n_add = 0, d_add = 1, n_mult = 1, d_mult = 1 } // tho only one of these should exist
    ret.akyrs_prob_mod = {

    }
    AKYRS.replenishLetters()
    ret.current_round.akyrs_picked_poker_hands = "High Card"
    ret.current_round.akyrs_round_played_cards = {}
    ret.current_round.aiko_round_played_words = {}
    ret.current_round.aiko_round_correct_letter = {}
    ret.current_round.aiko_round_misaligned_letter = {}
    ret.current_round.aiko_round_incorrect_letter = {}
    ret.current_round.aiko_played_suits = {}
    ret.current_round.aiko_played_ranks = {}
    ret.current_round.aiko_played_ench = {}
    ret.current_round.akyrs_last_played_letters = {}
    ret.current_round.discards_sub = 0
    ret.current_round.hands_sub = 0
    ret.current_round.aiko_infinite_hack = "8"
    ret.current_round.advanced_blind = false
    ret.akyrs_last_ante = nil
    ret.akyrs_umbral_atmosphere_score_inc = 100
    ret.akyrs_umbral_atmosphere_uses = 0
    ret.akyrs_umbral_intrusive_usage_set = -4
    ret.round_resets.blind_choices.akyrs_Solo = ""
    ret.round_resets.blind_states.akyrs_Solo = "Upcoming"
    ret.current_round.akyrs_hands_played = {}

    -- this one prevents crashes
    ret.modifiers.scaling = ret.modifiers.scaling or 1

    -- this one is for life :3
    ret.akyrs_life = 500
    ret.akyrs_life_internal = 500
    ret.akyrs_starting_life = 500
    ret.akyrs_life_disp = "500"
    ret.akyrs_life_decay_mode = "none"
    ret.akyrs_life_cover_sprite = "normal"
    ret.akyrs_life_heal = { round = 0, ante = 0, }
    ret.akyrs_life_reroll_cost = 5
    ret.akyrs_life_randomize_hand_judgment_cost = 20
    ret.akyrs_life_upgrade_card_hand_judgment_cost = 4
    ret.akyrs_life_upgrade_joker_hand_judgment_cost = 15
    ret.akyrs_life_draw_whole_cost = 30
    ret.akyrs_life_draw_one_cost = 3
    ret.akyrs_life_top_up_dollars = 1
    ret.akyrs_life_top_up_life = 10

    ret.akyrs_tldr_conditions = {
        won_blind_oneshot = false,
        has_sold_tldr = false,
        got_charm_tag = false,
        used_replicant = false,
        redeemed_voucher = false,
        sold_a_rare_joker = false,
        used_intrusive_thought = false,
        joker_slots_filled = false,
        straight_and_flush_played_in_one_round = false,
        have_at_least_two_eight_of_hearts = false,
    }
    ret.akyrs_tldr_conditions_all_done = false

    ret.akyrs_chicanery_rerolls_info = {
        common_left = 0,
        common_has = 0,
        uncommon_left = 0,
        uncommon_has = 0,
        rare_left = 0,
        rare_has = 0,
        purchased_this_round = false,
        buy_cost = 2,
    }

    ret.akyrs_is_villager_trading_enabled = false
    ret.akyrs_emerald = 0
    ret.akyrs_emerald_text = "0"

    ret.akyrs_scenario = {}

    ret.akyrs_redeemed_bets = {}
    ret.akyrs_redeemed_bet_key_table = {}

    ret.akyrs_deals = {}
    ret.akyrs_deals_reroll_price = 2
    ret.akyrs_deals_add_row_price = 3
    ret.akyrs_deals_added_rows = 0
    ret.akyrs_enchantsmith_buy_ebook_cost = 10
    ret.akyrs_free_shops = 0
    ret.akyrs_abilities = {}
    ret.akyrs_risk_used = {}

    ret.akyrs_ut_route = "pacifist"
    ret.akyrs_cards_modified = 0
    ret.akyrs_won_current_blind = 0
    ret.akyrs_risk_prelude_steps = 0

    ret.akyrs_assist_enabled = AKYRS.config.enable_assist_options
    if AKYRS.config.enable_assist_options then
        ret.akyrs_assist_options = copy_table(AKYRS.config.assist_options)
    end

    return ret
end

function SMODS.current_mod.reset_game_globals(run_start)
    G.GAME.current_round.discards_sub = 0
    G.GAME.current_round.hands_sub = 0
    G.GAME.current_round.aiko_infinite_hack = "∞"
    if G.GAME.akyrs_last_ante ~= G.GAME.round_resets.ante or G.GAME.akyrs_letter_target then
        G.GAME.akyrs_letter_target = pseudorandom_element(AKYRS.raw_scrabble_letters, pseudoseed(G.GAME.pseudorandom.seed.."akyrs".."letter_pick"))
        G.GAME.akyrs_last_ante = G.GAME.round_resets.ante
    end
    G.GAME.akyrs_won_current_blind = 0
    EMPTY(G.GAME.akyrs_last_played_letters)
    G.GAME.akyrs_last_played_letters = {}
    G.GAME.current_round.akyrs_last_action = nil
    G.GAME.current_round.aiko_played_suits = {}
    G.GAME.current_round.aiko_played_ranks = {}
    G.GAME.current_round.aiko_played_ench = {}
    G.GAME.current_round.akyrs_hands_played = {}
    local is_kdx = AKYRS.get_life_mode() == 'kaleidoscope'

    G.GAME.akyrs_life_reroll_cost = 5
    G.GAME.akyrs_life_top_up_dollars = 1
    
    G.GAME.akyrs_life_randomize_hand_judgment_cost = 20
    G.GAME.akyrs_life_upgrade_card_hand_judgment_cost = 4
    G.GAME.akyrs_life_upgrade_joker_hand_judgment_cost = 15
    G.GAME.akyrs_life_draw_whole_cost = 30
    G.GAME.akyrs_enchantsmith_buy_ebook_cost = math.floor(math.max(10, G.GAME.akyrs_enchantsmith_buy_ebook_cost / 2))
    G.GAME.akyrs_life_draw_one_cost = 3

    
    G.GAME.akyrs_deals_reroll_price = 2
    G.GAME.akyrs_deals_add_row_price = 3
    G.GAME.akyrs_deals_added_rows = 0
    if G.GAME.akyrs_boss_selects and G.GAME.blind_on_deck == 'Boss' and G.GAME.akyrs_boss_selected_index then
        G.GAME.akyrs_boss_selects[G.GAME.akyrs_boss_selected_index].defeated = true
        local win_all = true
        for _, boss in ipairs(G.GAME.akyrs_boss_selects) do
            if not boss.defeated then win_all = false break end
        end
        G.GAME.akyrs_all_boss_defeated = win_all
        G.GAME.akyrs_boss_selected_index = nil
        G.GAME.akyrs_boss_selected = nil
    end

    G.GAME.akyrs_life_top_up_life = is_kdx and 15 or 10
    local candidate_hands = AKYRS.filter_table(AKYRS.keyvalue_to_list(G.GAME.hands), function (hand_info, ind)
        return hand_info[2].played > 0
    end, false, true)
    if #candidate_hands > 0 then
        local hand_to_set = pseudorandom_element(candidate_hands, "akyrs_candidate_hand_for_bosses")
        if G.GAME.current_round.akyrs_picked_poker_hands then G.GAME.current_round.akyrs_picked_poker_hands = hand_to_set[1] end
    end

    G.GAME.akyrs_deals = AKYRS.generate_deals(6)
end


local gameUpdate = Game.update

function Game:update(dt)
    if G.GAME then
        G.GAME.modifiers.scaling = G.GAME.modifiers.scaling or 1
        local s = gameUpdate(self, dt)
        local life_pulse = false
        G.GAME.akyrs_last_life = G.GAME.akyrs_last_life or G.GAME.akyrs_life
        G.GAME.akyrs_life_disp = (""..AKYRS.format_string(G.GAME.akyrs_life))
        if AKYRS.life_sprite then
            if AKYRS.get_life_cover_type() == "normal" then
                if G.GAME.akyrs_life <= 0 or G.GAME.akyrs_lost_from_life then
                    AKYRS.life_sprite:set_sprite_pos(AKYRS.get_life_sprite_pos("over"))
                elseif G.GAME.akyrs_life < 10 then
                    AKYRS.life_sprite:set_sprite_pos(AKYRS.get_life_sprite_pos("verylow"))
                    if G.GAME.akyrs_last_life >= 10 then
                        life_pulse = true
                    end
                elseif G.GAME.akyrs_life < 100 then
                    AKYRS.life_sprite:set_sprite_pos(AKYRS.get_life_sprite_pos("low"))
                    if G.GAME.akyrs_last_life >= 100 then
                        life_pulse = true
                    end
                else
                    AKYRS.life_sprite:set_sprite_pos(AKYRS.get_life_sprite_pos("normal"))
                end
            else
                if AKYRS.get_life_mode() == "kaleidoscope" then
                    AKYRS.life_sprite:set_sprite_pos(AKYRS.get_life_sprite_pos("kaleidoscope"))
                else
                    AKYRS.life_sprite:set_sprite_pos(AKYRS.get_life_sprite_pos("kaleidoscope_pre"))
                end
            end
        end
        if life_pulse then
            AKYRS.life_sprite:juice_up(0.1, 0)
        end
        G.GAME.akyrs_last_life = G.GAME.akyrs_life

        if AKYRS.get_life() <= 0 and not G.GAME.AKYRS_DEAD then
            if AKYRS.get_assist_config('life_no_autolose', false) then
                G.GAME.akyrs_lost_from_life = true
            else
                AKYRS.force_lose()
            end
        end
        if not G.GAME.akyrs_emerald then
            G.GAME.akyrs_emerald = 0
        end
        if #G.E_MANAGER.queues.akyrs_sfx == 0 then
            G.AKYRS_EMERALDS = G.GAME.akyrs_emerald
        end
        if G.AKYRS_EMERALDS then
            G.GAME.akyrs_emerald_text = number_format(G.AKYRS_EMERALDS)
        end
        
        G.GAME.alphabet_rate = G.GAME.alphabet_rate or 0
        if (G.GAME.akyrs_character_stickers_enabled and G.GAME.akyrs_wording_enabled) and G.GAME.alphabet_rate == 0 then
            G.GAME.alphabet_rate = 1
        end
        if not (G.GAME.akyrs_character_stickers_enabled or G.GAME.akyrs_wording_enabled) and G.GAME.alphabet_rate > 0 then
            G.GAME.alphabet_rate = 0
        end
        if G.GAME.blind and G.GAME.blind.debuff.requirement_scale and not G.GAME.blind.disabled then
            if G.GAME.current_round.hands_left >= 1 and G.GAME.current_round.hands_played > 0 then
                G.GAME.blind.chips = G.GAME.chips * G.GAME.blind.debuff.requirement_scale
                G.GAME.blind.chip_text = number_format(G.GAME.blind.chips)
            end
        end
        AKYRS.expensive_calculation()
    end

    --print(collectgarbage("count"))

    return s
end

local cardUpdateHook = Card.update
function Card:update(dt)
    local x = cardUpdateHook(self,dt)
    if self.akyrs_double_click_wait then
        if self.akyrs_double_click_wait == 0 then
            
        end
        self.akyrs_double_click_wait = math.max(0, self.akyrs_double_click_wait - dt)
    end
    if G.GAME.akyrs_ultimate_freedom and not self.states.drag.can then
        self.states.drag.can = true
    end
    if G.GAME.akyrs_ultimate_freedom and not self.states.click.can then
        self.states.click.can = true
    end
    if G.STATE == G.STATES.HAND_PLAYED then
        self.ability.akyrs_executed_debuff = false
        if self.area == G.play then
            for suitkey, suit in pairs(SMODS.Suits) do
                if(suitkey ~= nil and self:is_suit(suitkey) and G.GAME.current_round.aiko_played_suits) then
                    G.GAME.current_round.aiko_played_suits[suitkey] = (G.GAME.current_round.aiko_played_suits[suitkey] or 0) + 1
                end
            end
            if(self:get_id() and G.GAME.current_round.aiko_played_ranks) and self:get_id() then
                G.GAME.current_round.aiko_played_ranks[self:get_id()] = (G.GAME.current_round.aiko_played_ranks[self:get_id()] or 0) + 1
            end
            if(self:get_id() and G.GAME.current_round.aiko_played_ench) and self.config.center_key then
                G.GAME.current_round.aiko_played_ench[self.config.center_key] = (G.GAME.current_round.aiko_played_ench[self.config.center_key] or 0) + 1
            end
        end

    end
    if self.ability.akyrs_stay_sigma then
        self.getting_sliced = false
        self.ability.akyrs_stay_sigma = true
        self.ability.akyrs_sigma = true
    end
    if self.ability.akyrs_sigma then
        self.ability.akyrs_stay_sigma = true
        self.children.center.pinch.x = false
        self.children.center.pinch.y = false
        self.ability.perishable = false
    end
    if self.config.center_key == "j_akyrs_emerald" then
        local emerald = SMODS.find_card("j_akyrs_emerald")
        self.ability.extras.amnt = #emerald
        self.sell_cost = (self.cost + #emerald) * self.ability.extras.xcost
    end
    if G.STATE == G.STATES.SELECTING_HAND then
        if not self.ability.akyrs_executed_debuff and G.GAME.blind and not G.GAME.blind.disabled then
            if G.GAME.blind.debuff.akyrs_suit_debuff_hand then
                for suit, _ in pairs(G.GAME.current_round.aiko_played_suits) do
                    if self:is_suit(suit) then
                        self:set_debuff(true)
                    end
                end
            end
            if G.GAME.blind.debuff.akyrs_rank_debuff_hand then
                if G.GAME.current_round.aiko_played_ranks[self:get_id()] and self:get_id() then
                    self:set_debuff(true)
                end
            end
            if G.GAME.blind.debuff.akyrs_enhancement_debuff_hand then
                if self.config.center_key and self.ability.set == "Enhanced" and G.GAME.current_round.aiko_played_ench[self.config.center_key] then
                    self:set_debuff(true)
                end
            end
            if G.GAME.blind.debuff.akyrs_all_seals_perma_debuff then
                if self.seal and not self.ability.akyrs_undebuffable then
                    self.ability.akyrs_perma_debuff = true
                end
            end
            self.ability.akyrs_executed_debuff = true
        elseif G.GAME.blind and G.GAME.blind.disabled then
            if G.GAME.blind.debuff.akyrs_suit_debuff_hand or G.GAME.blind.debuff.aiko_played_ranks then
                self:set_debuff(false)
            end
            self.ability.akyrs_executed_debuff = true
            
        end
    end
    -- permanent debuff shenanigans
    if self.ability.akyrs_undebuffable then
        self.ability.akyrs_perma_debuff = false
        self.ability.perma_debuff = false
        self:set_debuff(false)
    end
    if self.ability.akyrs_perma_debuff and not self.ability.akyrs_undebuffable then
        self:set_debuff(true)
    end
    if self.ability.akyrs_forced_selection and not self.ability.akyrs_undebuffable and self.area and self.area.highlighted then
        local isAlreadyInHighlighted = false
        for gg,gk in ipairs(self.area.highlighted) do
            if gk == self then
                isAlreadyInHighlighted = true
                break
            end
        end
        if not isAlreadyInHighlighted and #self.area.highlighted < self.area.config.highlighted_limit and self.area ~= G.play then
            self:highlight(true)
            self.area:add_to_highlighted(self, G.CONTROLLER.HID.controller)
            self.ability.forced_selection = true
        end
    end
end

function AKYRS.expensive_calculation()
    --nuGC(nil,nil, false)
    if G.STATE == G.STATES.HAND_PLAYED then
        G.GAME.current_round.akyrs_executed_debuff = false


        if G.GAME.akyrs_mathematics_enabled and G.GAME.akyrs_character_stickers_enabled and not G.GAME.blind.debuff.akyrs_scoring_set then
            AKYRS.set_scoring_parameter_backup('akyrs_math_display')
            G.GAME.blind.debuff = G.GAME.blind.debuff or {}
            G.GAME.blind.debuff.akyrs_scoring_set = true
        end
    end
    if G.STATE == G.STATES.BLIND_SELECT then
        if G.GAME.blind and G.GAME.blind.debuff and G.GAME.blind.debuff.initial_action_acted then
            G.GAME.blind.debuff.initial_action_acted = nil
        end
    end
    if G.STATE == G.STATES.SELECTING_HAND then
        
        if AKYRS.should_calculate_word() and G.GAME.blind.debuff.akyrs_is_puzzle_blind then
            if not G.GAME.blind.disabled and not G.GAME.blind.defeated and not G.GAME.current_round.akyrs_scoring_set then
                AKYRS.set_scoring_parameter_backup('akyrs_puzzle_display')
            end
        end
        if not G.GAME.blind.debuff.initial_action_act_set and not G.GAME.blind.disabled then
            G.GAME.blind.debuff.initial_action_acted = false
            G.GAME.blind.debuff.initial_action_act_set = true
        end
        if  G.GAME.blind.debuff.akyrs_pick_cards and not G.GAME.blind.disabled then
            if AKYRS.picker_initial_action and not G.GAME.blind.debuff.initial_action_acted then
                AKYRS.picker_initial_action()
                G.GAME.blind.debuff.initial_action_acted = true
            end
        end
    end
    

end

function customDeckHooks(self, card_protos)
    if self.GAME.starting_params.akyrs_start_with_no_cards then
        return {}
    end
    return card_protos
end


local cardSetCostHook = Card.set_cost
function Card:set_cost()
    if (G.GAME.akyrs_free_shops or 0) > 0 then
        self.cost = 0
        return
    end
    local ret = cardSetCostHook(self)
    if self.ability.akyrs_self_destructs then
        self.cost = 1
    end
    if self.ability.akyrs_sale and not self.ability.couponed then
        self.cost = 1
    end
    if self.area and self.ability.akyrs_free_card then self.cost = 0 end
    return ret
end



local cardRemoveHookFirst = Card.remove
function Card:remove()
    if self.akyrs_letter and type(self.akyrs_letter) == "table" then
        for _,lt in ipairs(self.akyrs_letter) do
            lt:remove()
        end
        self.akyrs_letter = nil
    end
    if self.akyrs_sulphur_card then
        self.akyrs_sulphur_card:remove_from_deck()
        self.akyrs_sulphur_card:remove()
        self.akyrs_sulphur_card = nil
    end
    return cardRemoveHookFirst(self)
end

local cardRemoveHook = Card.remove
function Card:remove()
    local area = self.area or self.akyrs_lastcardarea

    if (not (AKYRS.sigmaable_areas(area) and self.ability.akyrs_sigma)) or (AKYRS.is_card_not_sigma(self)) or area.being_removed then
        --print("CARD CAN BE REMOVED SAFELY")
        if not G.AKYRS_RUN_BEING_DELETED and not (area and (area.config.collection or area.config.temporary or area.config.view_deck)) and area and AKYRS.game_areas(area) then
            if not area.being_removed then

                pcall(SMODS.calculate_context,{ akyrs_card_remove = true, card_getting_removed = self, being_sold = self.akyrs_is_being_sold })
            end
        end

        local l = cardRemoveHook(self)
        self.REMOVED = true
        return l
    elseif not self.area then
        local copy = copy_card(self)
        cardRemoveHook(self)
        AKYRS.simple_event_add(
            function ()
                area:emplace(copy)
                return true
            end, 0
        )
        AKYRS.nope_buzzer(self,nil,G.C.playable)
    end

end

local cardDissolveHook = Card.start_dissolve
function Card:start_dissolve(dissolve_colours, silent, dissolve_time_fac, no_juice)

    if (AKYRS.is_card_not_sigma(self)) or not (AKYRS.sigmaable_areas(self.area) and self.ability.akyrs_sigma) then
        cardDissolveHook(self,dissolve_colours, silent, dissolve_time_fac, no_juice)
    end
end


local endRoundHook = end_round
function end_round()
    -- heavy handed as hell approach i do not like it but it should only let end_round run once at least in theory
    if G.AKYRS_ACTIVATED_END_ROUND then
        
        G.STATE = G.STATES.ROUND_EVAL
        return true
    end

    
    local shouldNotEndRoundPuzzleBlind = G.GAME.current_round.advanced_blind and not G.GAME.aiko_puzzle_win and true or nil
    local shouldNotEndRoundMathDeck = G.GAME.akyrs_mathematics_enabled and not AKYRS.is_value_within_threshold(G.GAME.blind.chips,G.GAME.chips,G.GAME.akyrs_math_threshold)
    G.GAME.akyrs_won_current_blind = (G.GAME.akyrs_won_current_blind or 0) + 1
    local flags = SMODS.calculate_context({akyrs_prevent_win = true, blind = G.GAME.blind, times_won = G.GAME.akyrs_won_current_blind}, nil)
    --print(flags.prevent_win and "win prevented" or "fuck the fuck?")
    local should_not_end_round = not ((shouldNotEndRoundPuzzleBlind or shouldNotEndRoundMathDeck or flags.prevent_win) and (G.GAME.current_round.hands_left > 0))
    if G.AKYRS_FORCED_END_ROUND == true then
        should_not_end_round = false
    end
    if (not should_not_end_round) then
        G.STATE = G.STATES.SELECTING_HAND
        G.STATE_COMPLETE = false
    else
        local ret = endRoundHook()
        G.AKYRS_FORCED_END_ROUND = nil
        G.AKYRS_ACTIVATED_END_ROUND = true
        --AKYRS.end_round_hook()
        return ret
    end
end


local updateSelectHandHook = Game.update_selecting_hand
function Game:update_selecting_hand(dt)
    local ret = updateSelectHandHook(self, dt)
    G.AKYRS_ACTIVATED_END_ROUND = nil
    if not self.aiko_wordle and AKYRS.checkBlindKey("bl_akyrs_the_thought") then
        self.aiko_wordle = UIBox {
            definition = create_UIBOX_Aikoyori_WordPuzzleBox(),
            config = { align = "b", offset = { x = 0, y = 0.4 }, major = G.jokers, bond = 'Weak' }
        }
    elseif G.GAME.aiko_current_word ~= nil then
        G.GAME.aiko_current_word = nil
    end


    return ret
end

local updateHandPlayedHook = Game.update_hand_played
function Game:update_hand_played(dt)
    local ret = updateHandPlayedHook(self, dt)
    G.AKYRS_ACTIVATED_END_ROUND = nil
    if self.aiko_wordle then
        self.aiko_wordle:remove(); self.aiko_wordle = nil
    end
    if not self.aiko_wordle and AKYRS.checkBlindKey("bl_akyrs_the_thought") then
        self.aiko_wordle = UIBox {
            definition = create_UIBOX_Aikoyori_WordPuzzleBox(),
            config = { align = "b", offset = { x = 0, y = 0.4 }, major = G.jokers, bond = 'Weak' }
        }
    end
    return ret
end

local updateNewRoundHook = Game.update_new_round
function Game:update_new_round(dt)
    local ret = updateNewRoundHook(self, dt)
    if self.aiko_wordle then
        self.aiko_wordle:remove(); self.aiko_wordle = nil
    end
    return ret
end


local deleteRunHook = Game.delete_run
function Game:delete_run()
    self.AKYRS_RUN_BEING_DELETED = true
    local ret = deleteRunHook(self)

    if self.aiko_wordle then
        self.aiko_wordle:remove(); self.aiko_wordle = nil
    end
    self.AKYRS_RUN_BEING_DELETED = nil
    return ret
end


function Card:a_cool_fucking_spin(time, radian)
    Moveable.a_cool_fucking_spin(self, time, radian)
end

function Moveable:a_cool_fucking_spin(time, radian, ease)
    if G.SETTINGS.reduced_motion then return end
    local radian = radian or math.pi * 2

    G.E_MANAGER:add_event(Event({
        trigger = 'ease',
        blockable = false,
        type = ease or 'lerp',
        ref_table = self.VT,
        ref_value = 'r',
        ease_to = radian,
        delay = time,
        func = (function(t)
            self.akyrs_rot_force = t
            return t
        end)
    }))
end

local removeNode = Node.remove
function Node:remove()
    self.being_removed = true
    return removeNode(self)
end

local add2highlightHook = CardArea.add_to_highlighted
function CardArea:add_to_highlighted(card, silent)
    local ret = add2highlightHook(self,card,silent)
    if AKYRS.checkBlindKey("bl_akyrs_the_picker") and not G.GAME.blind.disabled and self == G.hand then
        if G.GAME.blind.debuff.primed and not G.GAME.blind.debuff.lock and AKYRS.picker_primed_action and not G.GAME.blind.debuff.acted and G.STATE == G.STATES.SELECTING_HAND then
            AKYRS.picker_primed_action()
            G.GAME.blind.debuff.acted = true
        end
    end
    return ret
end

local removeFhighlightHook = CardArea.remove_from_highlighted
function CardArea:remove_from_highlighted(card, force)
    
    if self and self == G.hand and G.STATE == G.STATES.SELECTING_HAND then
        G.GAME.aikoyori_evaluation_value = 0
    end
    if AKYRS.NO_UNHIGHLIGHT and G.STATE == G.STATES.DRAW_TO_HAND then
        return
    end
    local ret = removeFhighlightHook(self,card, force)
    if AKYRS.checkBlindKey("bl_akyrs_the_picker") and not G.GAME.blind.disabled and self == G.hand then
        if G.GAME.blind.debuff.primed and not G.GAME.blind.debuff.lock and AKYRS.picker_primed_action and not G.GAME.blind.debuff.acted and G.STATE == G.STATES.SELECTING_HAND then
            AKYRS.picker_primed_action()
            G.GAME.blind.debuff.acted = true
        end
    end
    return ret
end
local unhighlightallHook = CardArea.unhighlight_all
function CardArea:unhighlight_all()
    if self and self == G.hand and G.STATE == G.STATES.SELECTING_HAND then
        G.GAME.aikoyori_evaluation_value = 0
    end
    if AKYRS.NO_UNHIGHLIGHT and G.STATE == G.STATES.DRAW_TO_HAND then
        return
    end
    local ret = unhighlightallHook(self)

    if AKYRS.checkBlindKey("bl_akyrs_the_picker") and not G.GAME.blind.disabled and self == G.hand then
        if G.GAME.blind.debuff.primed and not G.GAME.blind.debuff.lock and AKYRS.picker_primed_action and not G.GAME.blind.debuff.acted and G.STATE == G.STATES.SELECTING_HAND then
            AKYRS.picker_primed_action()
            G.GAME.blind.debuff.acted = true
        end
    end
    return ret
end

local dcfhHook = G.FUNCS.discard_cards_from_highlighted 
G.FUNCS.discard_cards_from_highlighted = function (e,hook)
    
    if G.GAME.starting_params.akyrs_inversion_deck then
        AKYRS.invert_selection(G.hand, hook)
    end

    if AKYRS.checkBlindKey("bl_akyrs_the_picker") and not G.GAME.blind.disabled then
        G.GAME.blind.debuff.primed = false
    end
    if G.hand then
        for i, jo in ipairs(G.hand.cards) do
            jo.ability.akyrs_just_drawn = nil
        end
    end
    
    if G.hand and G.hand.highlighted then
        for _, _c in ipairs(G.hand.highlighted) do
            if _c.ability.akyrs_attention then
                return ret
            end
        end
    end

    if G.GAME.blind and not G.GAME.blind.disabled then
        if G.GAME.blind.debuff.akyrs_alternate_action and G.GAME.current_round.akyrs_last_action == "discard" and not hook then
            stop_use()
            G.CONTROLLER:save_cardarea_focus('hand')
            ease_discard(-1)
            AKYRS.simple_event_add(
                function ()
                    for _,c in ipairs(G.hand.highlighted) do
                        c:highlight(false)
                    end
                    G.buttons:get_UIE_by_ID("discard_button").disable_button = false
                    G.hand.highlighted = {}
                    return true
                end, 0
            )
            return
        end
        
        if G.GAME.akyrs_trade_hand_discard and not hook then
            G.GAME.round_resets.discards = G.GAME.round_resets.discards - 1
            G.GAME.round_resets.hands = G.GAME.round_resets.hands + 1
            ease_hands_played(1)
        end

        if G.GAME.blind.debuff.akyrs_reduce_other then
            ease_hands_played(-G.GAME.blind.debuff.akyrs_reduce_other)
            AKYRS.simple_event_add(
                function ()
                    if G.GAME.current_round.hands_left <= 0 then
                        end_round()
                    end
                    return true
                end, 0
            )
        end
        
    end
    if AKYRS.is_scenario_active("sc_akyrs_tornado") then
        local hlght = {}
        for _, cd in ipairs(G.hand.cards) do
            cd:highlight(false)
            table.insert(hlght, cd)
        end
        G.hand.highlighted = hlght
    end
    G.GAME.current_round.akyrs_last_action = "discard"
    local r = dcfhHook(e,hook)
    
    if AKYRS.is_scenario_active("sc_akyrs_tornado") then
        local hlght = {}
        G.hand.highlighted = hlght
    end
    
    return r
end

local playCardEval = G.FUNCS.play_cards_from_highlighted

G.FUNCS.play_cards_from_highlighted = function(e)
    AKYRS.RISK_BACKFIRE_REVERSE = false
    AKYRS.RISK_BACKFIRE_REVERSE = nil
    if AKYRS.should_calculate_risks() then
        local n, d = 1, 1
        AKYRS.map(G.GAME.akyrs_risk_used, function (item, index)
            if item.key == 'c_akyrs_risk_backfire' then
                local n2, d2 = SMODS.get_probability_vars(item, item.ability.extras.n,item.ability.extras.d,'akyrs_risk_backfire_odds' )
                -- example if it's 1 in 3 to NOT trigger and there are 2 of them
                -- 1 * (1 - 1/3) = 2/3 chance it can activate
                -- 2/3 * (1 - 1/3) = 4/9 chance
                n = n * (d2 - n2)
                d = d * d2
            end
        end)
        -- so n and d are chance it should still activate
        if pseudorandom('akyrs_risk_backfire_chance') > (n / d) then
            AKYRS.RISK_BACKFIRE_REVERSE = true
        end
    end
    if G.GAME.blind.debuff.akyrs_reduce_other then
        ease_discard(-G.GAME.blind.debuff.akyrs_reduce_other)
    end
    for i, jo in ipairs(G.playing_cards) do
        jo.ability.akyrs_just_drawn = nil
    end
    if G.GAME.starting_params.akyrs_inversion_deck then
        AKYRS.invert_selection(G.hand)
    end
    if G.GAME.akyrs_trade_hand_discard then
        AKYRS.simple_event_add(
            function ()
                G.GAME.round_resets.discards = G.GAME.round_resets.discards + 1
                G.GAME.round_resets.hands = G.GAME.round_resets.hands - 1
                ease_discard(1)
                --[[
                AKYRS.simple_event_add(
                    function ()
                        if G.GAME.round_resets.hands <= 0 and not G.GAME.akyrs_trade_hand_discard == "mp" then
                            AKYRS.force_lose()
                        end
                        return true
                    end
                )]]
                return true
            end
        )
    end
    AKYRS.map(G.hand.cards, function (c, i)
        c.ability.akyrs_held_in_hand = true
    end)
    local ret = playCardEval(e)
    return ret
end


local loadBlind = Blind.load
function Blind:load(blindTable)
    local r = loadBlind(self,blindTable)
        if G.P_BLINDS[blindTable.config_blind] then
        AKYRS.blind_choice_icon_change({ animation = self.children.animatedSprite, config = G.P_BLINDS[blindTable.config_blind], blind_obj = self }, { set_blind = true, load_blind = true })
    else
        self.children.animatedSprite.states.visible = false
    end
    if AKYRS.checkBlindKey("bl_akyrs_the_picker") and not G.GAME.blind.disabled then
        self.debuff.lock = true
        G.E_MANAGER:add_event(Event{
            trigger = "before",
            delay = 0,
            func = function ()
                self.debuff.initial_action_act_set = false
                
                G.E_MANAGER:add_event(Event{
                    func = function ()
                        self.debuff.primed = true
                        self.debuff.acted = false
                        G.E_MANAGER:add_event(Event{
                            trigger = "before",
                            func = function ()
                                self.debuff.lock = false
                                return true
                            end
                })
                        return true
                    end
                })
                return true
            end
        })
    end
    return r
end


local eval_hook = G.FUNCS.evaluate_play
G.FUNCS.evaluate_play = function(e)
    for i, c in ipairs(G.play.cards) do
        c.ability.akyrs_played_this_round = true
    end
    G.GAME.akyrs_ranks_played = G.GAME.akyrs_ranks_played or {}
    G.GAME.akyrs_suits_played = G.GAME.akyrs_suits_played or {}
    for i,c in ipairs(G.play.cards) do
        if not SMODS.has_no_rank(c) and c:get_id() then
            G.GAME.akyrs_ranks_played[c:get_id()] = (G.GAME.akyrs_ranks_played[c:get_id()] or 0) + 1
        end
        if not SMODS.has_no_suit(c) and c.base and c.base.suit then
            G.GAME.akyrs_suits_played[c.base.suit] = (G.GAME.akyrs_suits_played[c.base.suit] or 0) + 1
        end
    end
    --print(G.GAME.aikoyori_evaluation_value)
    if G.GAME.akyrs_mathematics_enabled and not AKYRS.is_finite(G.GAME.aikoyori_evaluation_value) then
        AKYRS.blocking_unlock_achievement("ach_akyrs_div_0_math")
        AKYRS.simple_event_add(function ()
        error([[Galaxy Collapse!




Obviously this is not a real crash please do not report else I will have to remove your kneecaps.

Press [R] to restart your game.














Also technically this crash saves you from bricked runs so thank me later :D
















































        ]],4)
        return true
        end, 0,"achievement")
        return {}
    end
    if G.GAME.aikoyori_evaluation_value and G.GAME.akyrs_mathematics_enabled and G.GAME.akyrs_character_stickers_enabled then
        
        attention_text({
            scale =  1.5, text = ""..G.GAME.aikoyori_evaluation_value, hold = 15, align = 'tm',
            major = G.play, offset = {x = 0, y = -1}
        })
    end
    if G.GAME.aikoyori_variable_to_set and G.GAME.aikoyori_value_to_set_to_variable and not G.GAME.aikoyori_evaluation_value and G.GAME.akyrs_mathematics_enabled and G.GAME.akyrs_character_stickers_enabled then
        attention_text({
            scale =  1.5, text = G.GAME.aikoyori_variable_to_set.." = "..tostring(G.GAME.aikoyori_value_to_set_to_variable), hold = 15, align = 'tm',
            major = G.play, offset = {x = 0, y = -1}
        })
    end
   
    if G.GAME.blind.debuff.akyrs_perma_selection then
        if type(G.GAME.blind.debuff.akyrs_perma_selection) == "table" then
            local ps = G.GAME.blind.debuff.akyrs_perma_selection
            for i, k in ipairs(G.play.cards) do
                if SMODS.pseudorandom_probability(G.GAME.blind, ps.seed, ps.num, ps.denum) then
                    k.ability.akyrs_forced_selection = true
                end
            end
        else
            for i, k in ipairs(G.play.cards) do
                k.ability.akyrs_forced_selection = true
            end
        end
    end
    -- print(#G.play.cards)
    local word_split = nil
    if G.GAME.akyrs_character_stickers_enabled and G.GAME.akyrs_wording_enabled or AKYRS.word_blind() then

        
        local aiko_current_word_split = {}
        word_split = {}
        local cards = {}
        for i, k in ipairs(G.play.cards) do
            table.insert(cards,k)
        end
        table.sort(cards,AKYRS.hand_sort_function)
        for i, v in ipairs(cards) do
            if v.ability and v.ability.aikoyori_letters_stickers then
                local alpha = v.ability.aikoyori_letters_stickers:lower()
                if alpha == "#" and v.ability.aikoyori_pretend_letter then
                    -- if wild is set fr tbh
                    alpha = v.ability.aikoyori_pretend_letter:lower()
                elseif alpha == "#" and AKYRS.config.wildcard_behaviour == 3 then -- if it's unset in mode 3 then just make it a random letter i guess
                    alpha = '★'
                end
                
                for _, ltr in ipairs(AKYRS.word_splitter(alpha)) do
                    table.insert(aiko_current_word_split, ltr)
                    word_split[string.upper(ltr)] = true
                end
            end 
        end
        local w = table.concat(aiko_current_word_split,"")
        check_for_unlock({type = "akyrs_spell_word", word = w, lowercase_word = string.lower(w)})
        if string.lower(w) == "gaster" then
            SMODS.restart_game()
        end
        
        local wordData = {}
        
        local all_wildcards = true
        for _, val in ipairs(aiko_current_word_split) do
            if val ~= "#" then
                all_wildcards = false
                break
            end
        end
        if all_wildcards then
            if AKYRS.example_words[#aiko_current_word_split - 2] then
                G.GAME.aiko_current_word = string.lower(AKYRS.example_words[#aiko_current_word_split - 2])
                wordData.valid = true
                wordData.word = G.GAME.aiko_current_word
            end
        else
            wordData = AKYRS.check_word(aiko_current_word_split)
        end


        --print(wordData)
        if wordData.valid then
            check_for_unlock({type = "akyrs_spell_valid_word", word = w, lowercase_word = string.lower(w)})
            G.GAME.akyrs_has_not_spelled_a_single_word = false
            G.GAME.aiko_current_word = wordData.word
            G.GAME.aiko_current_word_table = aiko_current_word_split
            G.GAME.aiko_words_played[wordData.word] = true
            G.GAME.current_round.aiko_round_played_words[wordData.word] = true
            if AKYRS.config.wildcard_behaviour == 4 then -- set letters in hand  on mode 4 lol !!!
                for g,card in ipairs(G.play) do
                    if card.ability.aikoyori_letters_stickers == "#" and aiko_current_word_split and aiko_current_word_split[g] then
                        card.ability.aikoyori_pretend_letter = aiko_current_word_split[g]
                    end
                end
            end
        end
    end
    if G.GAME.aiko_current_word then
        attention_text({
            scale =  1.5, text = string.upper(G.GAME.aiko_current_word), hold = 15, align = 'tm',
            major = G.play, offset = {x = 0, y = -1}
        })
    end
    if(G.GAME.aiko_current_word) then
            
        local word_table = {}
        for char in G.GAME.aiko_current_word:gmatch(".") do
            table.insert(word_table, char)
        end
        for k,v in ipairs(G.hand.cards) do
            if v.highlighted then
                local _card = copy_card(v, nil, nil, G.playing_card)
                _card.ability.akyrs_self_destructs = true
                _card:set_letters(v.ability.aikoyori_letters_stickers)
                G.deck.config.card_limit = G.deck.config.card_limit + 1
                table.insert(G.playing_cards, _card)
                G.deck:emplace(_card)
                _card:add_to_deck()
            end

        end
        if G.GAME.word_todo then
            local todo_table = {}
            for char in G.GAME.word_todo:gmatch(".") do
                table.insert(todo_table, char)
            end

            local result_string = ""
            local result_string_arr = {}
            for i, char in ipairs(todo_table) do
                if word_table[i] and string.upper(word_table[i]) == string.upper(char) then
                    result_string = result_string .. "-"
                    table.insert(result_string_arr,"-")
                else
                    result_string = result_string .. char
                    table.insert(result_string_arr,char)
                end
            end
            local word_for_display = {
    
            }
            local letter_count = {
    
            }
            for _, char in ipairs(result_string_arr) do
                local lower_char = string.lower(char)
                letter_count[lower_char] = (letter_count[lower_char] or 0) + 1
            end
    
            for i, char in ipairs(word_table) do
                if todo_table[i] and string.upper(char) == string.upper(todo_table[i]) then
                    G.GAME.current_round.aiko_round_correct_letter[string.lower(char)] = true
                    table.insert(word_for_display,{string.lower(char), 1})
                elseif letter_count[string.lower(char)] and letter_count[string.lower(char)] > 0 then
                    if not G.GAME.current_round.aiko_round_correct_letter[string.lower(char)] then
                        G.GAME.current_round.aiko_round_misaligned_letter[string.lower(char)] = true
                    end
                    table.insert(word_for_display,{string.lower(char), letter_count[string.lower(char)] > 0 and 2 or 3})
                    letter_count[string.lower(char)] = letter_count[string.lower(char)] - 1
                else
                    if not G.GAME.current_round.aiko_round_correct_letter[string.lower(char)] and not G.GAME.current_round.aiko_round_misaligned_letter[string.lower(char)] then
                        G.GAME.current_round.aiko_round_incorrect_letter[string.lower(char)] = true
                    end
                    table.insert(word_for_display,{string.lower(char), 3})
                end
            end
            
    
            table.insert(G.GAME.current_round.aiko_round_played_words,word_for_display)    
            if string.upper(G.GAME.word_todo) == string.upper(G.GAME.aiko_current_word) then
                --print("WIN!")
                G.GAME.aiko_puzzle_win = true
            end
        end
    end
    local ret = eval_hook(e)
    
    if( G.GAME.akyrs_character_stickers_enabled and G.GAME.akyrs_wording_enabled or AKYRS.word_blind() ) and word_split then
        EMPTY(G.GAME.akyrs_last_played_letters)
        G.GAME.akyrs_last_played_letters = word_split
    end
    if G.GAME.aikoyori_variable_to_set and G.GAME.aikoyori_value_to_set_to_variable then
        AKYRS.parser_set_var(G.GAME.aikoyori_variable_to_set , G.GAME.aikoyori_value_to_set_to_variable)
    end
    if G.GAME.aikoyori_evaluation_value and G.GAME.akyrs_mathematics_enabled and G.GAME.akyrs_character_stickers_enabled then
        --print(G.GAME.aikoyori_evaluation_value, "ororo")
        if G.GAME.aikoyori_evaluation_replace then
            ease_chips(G.GAME.aikoyori_evaluation_value)
        else
            ease_chips(G.GAME.chips + G.GAME.aikoyori_evaluation_value)
        end
    end
    if G.GAME.akyrs_mathematics_enabled and G.GAME.akyrs_character_stickers_enabled then
        G.GAME.aikoyori_evaluation_value = 0
        AKYRS.simple_event_add(function ()
            G.SCORE_DISPLAY_QUEUE = {}
            return true
        end)
    else
        G.GAME.aikoyori_evaluation_value = nil
    end
    G.GAME.aikoyori_variable_to_set = nil
    G.GAME.aikoyori_value_to_set_to_variable = nil
    G.GAME.aiko_current_word = nil
    
    G.GAME.aiko_current_word_table = {}
    
    G.GAME.current_round.akyrs_last_action = "play"
    return ret
end


local cardAreaInitHook = CardArea.init
function CardArea:init(X, Y, W, H, config)
    local r = cardAreaInitHook(self,X,Y,W,H,config)    
    if G.GAME.akyrs_ultimate_freedom and not self.states.collide.can then
        self.states.collide.can = true
    end
    return r
end

AKYRS.original_set_ability = Card.set_ability

function Card:set_ability(c,i,d)
    if self and self.ability and self.ability.akyrs_sigma then return end
    -- this one is for collection
    if self.config.center and not (self.config.center.set == "Enhanced" or self.config.center.set == "Default") and (AKYRS.card_any_drag()) and not AKYRS.is_mod_loaded("Cryptlib") then
        self.is_null = true
    end
    local r = AKYRS.original_set_ability(self,c,i,d)
    
    if G.GAME.akyrs_trade_hand_discard then
        if c.key == "j_akyrs_kyoufuu_all_back" then
            self:add_sticker('akyrs_self_destructs', true)
        end
    end
    self:akyrs_mod_card_value_init(c, i, d)

    if self.config.center and self.config.card then
        if self.config.center and self.config.center.set == "Enhanced" or self.config.center.set == "Default" and not self.is_null then
            self:set_base(self.config.card, i)
            if self.ability.akyrs_special_card_type == "suit" then
                self.base.nominal = 0
            elseif SMODS.Ranks[self.config.card.value] then
                self.base.nominal = SMODS.Ranks[self.config.card.value].nominal
            end
        end
    end
    if self then
        if not self.akyrs_judgement then
            self.akyrs_judgement = "judgement_akyrs_none"
        end
    end
    if self.config.center or c then
        if (self.config.center or c).set == "Joker" and AKYRS.should_conceal_card(self, (self.config.center or c)) then
            self.T.w = G.CARD_W
            self.T.h = G.CARD_H
            AKYRS.simple_event_add(
                function ()
                    self.cost = 5
                    self.sell_cost = 3
                    return true
            end, 0)
        end
        if AKYRS.should_act_as_consumable(self.config.center or c) then
            self.ability.consumeable = {}
        end
    end


    if(i) then
        self.akyrs_old_ability = AKYRS.deep_copy(self.ability)
    end
    return r
end

function AKYRS.change_base_set_card(self)
    if not AKYRS.game_areas(self.area) then return end
    if (G.GAME.akyrs_any_drag or G.GAME.akyrs_ultimate_freedom) then
        AKYRS.simple_event_add(
            function ()
                if self and not (self.config.center.set == "Enhanced" or self.config.center.set == "Default") then
                    local card = pseudorandom_element(G.P_CARDS,pseudoseed("akyrsmodcard"))
                    self:set_base(card)
                    if self.children and self.children.front then
                        self.children.front:remove()
                        self.children.front = nil
                    end
                    --print(self.base)
                    --print("TS IS SO ASS" ,suit.key,rank.key)
                    --print(self.base)
                    --[[
                        if self.ability.set == "Voucher" then
                            self:set_base(AKYRS.construct_case_base("akyrs_voucher","akyrs_non_playing"), true)
                        elseif self.ability.set == "Booster" then
                            self:set_base(AKYRS.construct_case_base("akyrs_booster","akyrs_non_playing"), true)
                        elseif self.ability.consumeable then
                            self:set_base(AKYRS.construct_case_base("akyrs_consumable","akyrs_non_playing"), true)
                        elseif self.ability.set == "Joker" then
                            self:set_base(AKYRS.construct_case_base("akyrs_joker","akyrs_non_playing"), true)
                        else
                            self:set_base(AKYRS.construct_case_base("akyrs_thing","akyrs_non_playing"), true)
                        end
                    ]]
                end
                return true
            end, 0, "akyrs_misc")
    end
end

local cardBaseHooker = Card.set_base
function Card:set_base(card, initial, manual_sprites)
    -- will fix later
    if not initial and card and card.value and self and self.base then
        if card.value ~= self.base.value or card.suit ~= self.base.suit then
            G.GAME.akyrs_cards_modified = (G.GAME.akyrs_cards_modified or 0) + 1
            if G.GAME.akyrs_ut_route ~= "genocide" then
                G.GAME.akyrs_ut_route = "neutral"
            end
        end
    end
    if self.config.card and not initial and AKYRS.from_change_base and (AKYRS.from_change_base or {}).card == self then
        local og_suit = self.config.card.suit
        local og_rank = self.config.card.value
        --print(AKYRS.from_change_base)
        if self.ability.akyrs_special_card_type then
            if self.ability.akyrs_special_card_type == 'suit' and AKYRS.from_change_base.rank and not AKYRS.from_mod_rank then
                AKYRS.set_special_card_type(self, nil)
            end
            if self.ability.akyrs_special_card_type == 'rank' and AKYRS.from_change_base.suit then
                AKYRS.set_special_card_type(self, nil)
            end
        end
        if self.is_null then
            local ranked, suited
            if AKYRS.from_change_base.rank and not AKYRS.from_mod_rank then
                AKYRS.set_special_card_type(self, 'rank')
                self.is_null = false
                ranked = true
            end
            if AKYRS.from_change_base.suit then
                AKYRS.set_special_card_type(self, 'suit')
                self.is_null = false
                suited = true
            end
            if ranked and suited then
                AKYRS.set_special_card_type(self, nil)
            end
        end
        --print("not initial and has card config")
    end
    local ret = cardBaseHooker(self, card, initial, manual_sprites)
    self.aiko_draw_delay = math.random() * 1.75 + 0.25
    self.aiko_draw_delay_2 = math.random()
    self.akyrs_impostor_card = false
    if self.base.name and not self.ability.aikoyori_letters_stickers then
        self.ability.forced_letter_render = false
        self:set_letters_random()
    end
    if self.config.center and self.config.card then
        if self.config.card and self.config.center.set == "Enhanced" or self.config.center.set == "Default" then
            if self.ability.akyrs_special_card_type == "suit" then
                self.base.nominal = 0
            elseif SMODS.Ranks[self.config.card.value] then
                self.base.nominal = SMODS.Ranks[self.config.card.value].nominal
            end
        end
    end
    
    return ret
end
local cardInitHook = Card.init
function Card:init(X, Y, W, H, card, center, params)
    local ret = cardInitHook(self, X, Y, W, H, card, center, params)

    
    self.akyrs_upgrade_sliced = false
    self.akyrs_enchantments_data = self.akyrs_enchantments_data or {}
    self.akyrs_card_unique_id = AKYRS.random_string(16)
    
    return ret
end

local cardAreaEmplaceFunction = CardArea.emplace
function CardArea:emplace(c,l,fl)
    
    if c and type(c) == "table" then
        c.akyrs_lastcardarea = self
        if self == G.discard then
            c.ability.akyrs_already_discarded = true
            c.ability.akyrs_just_drawn = nil
        end
        if self == G.hand then
            c.ability.akyrs_just_drawn = true
        end
    end
    if type(location) == 'number' then
        
    end
    local x = {cardAreaEmplaceFunction(self,c,l,fl)}
    if c and type(c) == "table" then
        if self == G.discard then
            c.ability.akyrs_auto_discarded = false
        end
    end
    if self == G.jokers and not AKYRS.has_room(self) then
        AKYRS.trigger_tldr_conditions("joker_slots_filled")
    end
    return unpack(x)
end

local setCAHook = Card.set_card_area
function Card:set_card_area(area)
    local x = setCAHook(self,area)
    if area and type(area) == "table" then
        self.akyrs_lastcardarea = area
    end
    return x
end

AKYRS.do_not_misprint = {
    ["j_misprint"] = true
}

function Card:akyrs_mod_card_value_init(center, initial, delay)
    local xcenter = (center or self.config.center)
    if not G.OVERLAY_MENU then 
        if G.GAME.modifiers.akyrs_misprint and (not (self.ability or {}).misprinted or xcenter.set == "Enhanced") and xcenter and not AKYRS.do_not_misprint[xcenter.key] then
            --local x = self.ability
            --print(y.config)
            AKYRS.mod_card_values(self,{random = {digits_min = -4, digits_max = 4, min = 1e-4, max = 1e4,scale = 1, can_negate = false}, prefer_original_value = G.SETTINGS.paused or center})
            --print(y.config)
            self.ability.misprinted = true
        end

        if G.GAME.selected_back_key then
            if G.GAME.selected_back_key.akyrs_mod_value_conf and type(G.GAME.selected_back_key.akyrs_mod_value_conf) == 'function' and not self.ability.akyrs_deck_modified and not G.SETTINGS.paused then
                AKYRS.mod_card_values(self, { func = G.GAME.selected_back_key.akyrs_mod_value_conf } )
                self.ability.akyrs_deck_modified = true
            end
        end
    end
    
    if self.config.center_key == "j_akyrs_emerald" then
        self.sell_cost = self.cost * self.ability.extras.xcost
        if self.sell_cost ~= self.sell_cost then self.sell_cost = 1e300 end
    end
    if #SMODS.find_card("j_akyrs_gift_voucher") > 0 then
        local gifts = SMODS.find_card("j_akyrs_gift_voucher")
        for _, _c in ipairs(gifts) do
            if self.config.center.set == _c.ability.extras.type then
                AKYRS.simple_event_add(
                    function ()
                        if self.area == G.shop_jokers or self.area == G.load_shop_jokers and self.cost ~= 0 then
                            self.cost = 0
                            AKYRS.juice_like_tarot(self)
                            AKYRS.force_save()
                        end
                        return true
                    end, 0
                )
            end
        end
    end
    if G.GAME.modifiers.akyrs_all_cards_are_stone then
        if self.ability.set == "Default" or self.ability.set == "Enhanced" then
            AKYRS.original_set_ability(self,G.P_CENTERS["m_stone"], initial, delay)
            if not self.ability.bonus or self.ability.bonus == 0 then
                self.ability.bonus = 50
            end
        end
    end
  
end

local cardSave = Card.save
function Card:save()
    local c = cardSave(self)
    c.is_null = self.is_null
    c.akyrs_old_ability = self.akyrs_old_ability
    c.akyrs_upgrade_sliced = self.akyrs_upgrade_sliced
    c.akyrs_impostor_card = self.akyrs_impostor_card
    c.debuffed_by_blind = self.debuffed_by_blind
    c.akyrs_judgement = self.akyrs_judgement
    c.akyrs_special_cost = self.akyrs_special_cost
    c.akyrs_currency = self.akyrs_currency
    c.akyrs_enchantments = self.akyrs_enchantments
    c.akyrs_stored_enchantments = self.akyrs_stored_enchantments
    c.akyrs_enchantments_data = self.akyrs_enchantments_data
    c.akyrs_card_unique_id = self.akyrs_card_unique_id
    if self.akyrs_sulphur_card then
        c.akyrs_sulphur_card = self.akyrs_sulphur_card:save()
    end
    return c
end

local cardLoad = Card.load
function Card:load(cardTable, other_card)
    local c = cardLoad(self, cardTable, other_card)
    self.is_null = cardTable.is_null
    self.akyrs_old_ability = cardTable.akyrs_old_ability
    self.akyrs_upgrade_sliced = cardTable.akyrs_upgrade_sliced
    self.akyrs_impostor_card = cardTable.akyrs_impostor_card
    self.debuffed_by_blind = cardTable.debuffed_by_blind
    self.akyrs_enchantments = cardTable.akyrs_enchantments
    self.akyrs_judgement = cardTable.akyrs_judgement
    self.akyrs_special_cost = cardTable.akyrs_special_cost
    self.akyrs_currency = cardTable.akyrs_currency
    self.akyrs_stored_enchantments = cardTable.akyrs_stored_enchantments
    self.akyrs_enchantments_data = cardTable.akyrs_enchantments_data or {}
    self.akyrs_card_unique_id = cardTable.akyrs_card_unique_id

    if cardTable.akyrs_sulphur_card then
        self.akyrs_sulphur_card = Card(card.T.x, card.T.y, 0, 0, nil, G.P_CENTERS[k],  {bypass_discovery_center = true, bypass_discovery_ui = true})
        Card.load(self.akyrs_sulphur_card, cardTable.akyrs_sulphur_card)
        self.akyrs_sulphur_card.akyrs_parent = self
        AKYRS.simple_event_add(function()
            AKYRS.remove_value_from_table(G.I.CARD, self.akyrs_sulphur_card)
        return true
        end, 0.1, "akyrs_misc")
    end
    
    _c = self.config.center

    if _c and AKYRS.should_conceal_card(self, _c) then
        for key, spriters in pairs(self.children) do
            if self.children[key] and key ~= "center" and key ~= "shadow" and key ~= "back" then
                if spriters.atlas then
                    spriters.atlas = G.ASSET_ATLAS["akyrs_blank"]
                    spriters:set_sprite_pos({ x = 0, y = 0})
                end
            elseif key == "center" then
                AKYRS.simple_event_add(
                    function ()
                        spriters.T.w = G.CARD_W
                        spriters.T.h = G.CARD_H
                        return true
                    end, 0, "other"
                )
            end
        end
    end
    return c
end

local crui = Card.remove_UI
function Card:remove_UI()
    if self.akyrs_sulphur_card then
        crui(self.akyrs_sulphur_card)
    end
    return crui(self)
end

local getNominalHook = Card.get_nominal
function Card:get_nominal(mod)
    if self.is_null and self.ability.aikoyori_letters_stickers then
        return -10 - string.byte(self.ability.aikoyori_letters_stickers)
    end
    if not AKYRS.should_score_chips(self.config.center, self) and not mod then
        return -10
    end
    local ret = getNominalHook(self, mod)
    if self.ability and self.ability.akyrs_special_card_type then
        local mult = 1
        local rank_mult = 1
        if mod == 'suit' then mult = 10000 end
        local suit_nominal = self.base.suit_nominal
        local rank_nominal = self.base.nominal
        local face_nominal = self.base.face_nominal
        local orig_suit_nominal = self.base.suit_nominal_original
        if self.ability.effect == 'Stone Card' or (self.config.center.no_suit and self.config.center.no_rank) then
            mult = -10000
        elseif self.config.center.no_suit then
            mult = 0
        elseif self.config.center.no_rank then
            rank_mult = 0
        end
        if mod == "suit" and self.ability.akyrs_special_card_type == "rank" then
            suit_nominal = suit_nominal - 50
            orig_suit_nominal = 0
        elseif not mod and self.ability.akyrs_special_card_type == "suit" then
            rank_nominal = rank_nominal - 50
            face_nominal = 0
        end
        ret = 10*rank_nominal*rank_mult + suit_nominal*mult + (orig_suit_nominal or 0)*0.0001*mult + 10*face_nominal*rank_mult + 0.000001*self.unique_val
    end
    return ret
end

AKYRS.types_to_sort_sticker = {
        joker = true,
        consumeable = true,
        shop = true,
        hand = true,
        play = true,
        voucher = true,
}

AKYRS.area_to_sort_pinned = {
        "jokers",
        "consumeables",
        "hand",
        "play",
}

local cardAreaAlignHook = CardArea.align_cards
function CardArea:align_cards()
    local r = cardAreaAlignHook(self)
    if self.config.type == 'akyrs_credits' and self.cards then

        for k, card in ipairs(self.cards) do
            if not card.states.drag.is then 
                --card.T.r = 0.2*(-#self.cards/2 - 0.5 + k)/(#self.cards)+ (G.SETTINGS.reduced_motion and 0 or 1)*0.02*math.sin(2*G.TIMERS.REAL+card.T.x)
                local max_cards = math.max(#self.cards, self.config.temp_limit)
                card.T.x = self.T.x + (self.T.w-self.card_w)*((k-1)/math.max(max_cards-1, 1) - 0.5*(#self.cards-max_cards)/math.max(max_cards-1, 1)) + 0.5*(self.card_w - card.T.w)

                local highlight_height = G.HIGHLIGHT_H
                if not card.highlighted then highlight_height = 0 end
                card.T.y = self.T.y - highlight_height + (G.SETTINGS.reduced_motion and 0 or 1)*0.04*math.sin(2.*G.TIMERS.REAL + card.T.y*1.471 + card.T.x*1.471) -- + math.abs(1.3*(-#self.cards/2 + k-0.5)/(#self.cards))^2
                card.T.x = card.T.x + card.shadow_parrallax.x/30
            end
        end
        --table.sort(self.cards, function (a, b) return a.T.x + a.T.w/2 < b.T.x + b.T.w/2 end)
    end
    if self.config.type == 'akyrs_solitaire_tableau' then
        for k, card in ipairs(self.cards) do
            if not card.states.drag.is and not card.is_being_pulled then 
                --card.T.r = 0.2*(-#self.cards/2 - 0.5 + k)/(#self.cards)+ (G.SETTINGS.reduced_motion and 0 or 1)*0.02*math.sin(2*G.TIMERS.REAL+card.T.x)
                local face_down_cards = {}
                local face_up_cards = {}

                for _, card in ipairs(self.cards) do
                    if card.area == self then
                        if card.facing == 'back' then
                            table.insert(face_down_cards, card)
                        else
                            table.insert(face_up_cards, card)
                        end
                    end

                end

                table.sort(face_up_cards, function(a, b)
                    -- aces should be last :3
                    if a.base.id == 14 then return false end return a.base.id > b.base.id
                end)

                for _, card in ipairs(face_up_cards) do
                    table.insert(face_down_cards, card)
                end

                self.cards = face_down_cards
                card.T.y = self.T.y + 0.5 * (k-1)
                card.T.x = self.T.x
            end
            
            if not card.is_being_pulled and not card.akyrs_card_held then
                card.states.collide.can = true
                card.states.drag.can = true
                card.states.click.can = true
            else
                
            end

            if (AKYRS.SOL.current_state ~= AKYRS.SOL.states.START_DRAW and AKYRS.SOL.current_state ~= AKYRS.SOL.states.INACTIVE) then
                if k == #self.cards then
                    card.following_cards = nil
                    card.card_held = nil
                    if card.facing == 'back' then
                        card:flip()
                        card.sprite_facing = card.facing
                    end
                    card.ability.akyrs_solitaire_revealed = true
                else
                    if not card.ability.akyrs_solitaire_revealed then
                            
                        card.states.drag.can = false
                        card.states.click.can = false
                        if card.sprite_facing == 'front' then
                            card.sprite_facing = 'back'
                        end
                        if card.facing == 'front' then
                            card.facing = 'back'
                        end
                    end
                end 
            else
                card.states.collide.can = false
                card.states.drag.can = false
                card.states.click.can = false
            end
            if AKYRS.SOL.current_state == AKYRS.SOL.states.START_DRAW then
                card.facing = 'back'
                card.sprite_facing = 'back'
            end

        end
        --table.sort(self.cards, function (a, b) return a.T.y + a.T.y/2 < b.T.y + b.T.y/2 end)
    end
    if self.config.type == 'akyrs_solitaire_foundation' then

        for k, card in ipairs(self.cards) do
            if not card.states.drag.is then 
                --card.T.r = 0.2*(-#self.cards/2 - 0.5 + k)/(#self.cards)+ (G.SETTINGS.reduced_motion and 0 or 1)*0.02*math.sin(2*G.TIMERS.REAL+card.T.x)

                card.T.y = self.T.y
                card.T.x = self.T.x
            end
        end
        --table.sort(self.cards, function (a, b) return a.T.y + a.T.y/2 < b.T.y + b.T.y/2 end)
    end
    if self.config.type == 'akyrs_solitaire_waste' then

        for k, card in ipairs(self.cards) do
            if not card.states.drag.is then 
                local xm = math.max(0, (k - #self.cards) + 2 )
                card.T.y = self.T.y
                card.T.x = self.T.x + (xm)*0.5
            end
            if k == #self.cards then
                card.states.drag.can = true
                card.states.click.can = true
            else
                card.states.drag.can = false
                card.states.click.can = false
            end
        end
        --table.sort(self.cards, function (a, b) return a.T.y + a.T.y/2 < b.T.y + b.T.y/2 end)
    end
    if self.config.type == 'akyrs_cards_temporary_dragged' then

        for k, card in ipairs(self.cards) do
            if not card.states.drag.is and not card.is_being_pulled then 
                --card.T.r = 0.2*(-#self.cards/2 - 0.5 + k)/(#self.cards)+ (G.SETTINGS.reduced_motion and 0 or 1)*0.02*math.sin(2*G.TIMERS.REAL+card.T.x)

                card.T.y = self.T.y + 0.5 * (k)
                card.T.x = self.T.x
            end

        end
        --table.sort(self.cards, function (a, b) return a.T.y + a.T.y/2 < b.T.y + b.T.y/2 end)
    end
    if self.config.type == 'akyrs_collections' then
        for k, card in ipairs(self.cards) do
            card.T.r = 0.1*(-#self.cards/2 - 0.5 + k)/(#self.cards)+ (G.SETTINGS.reduced_motion and 0 or 1)*0.02*math.sin(2*G.TIMERS.REAL+card.T.x)
            local max_cards = math.max(#self.cards, self.config.temp_limit)
            card.T.x = self.T.x + (self.T.w-self.card_w)*((k-1)/math.max(max_cards-1, 1) - 0.5*(#self.cards-max_cards)/math.max(max_cards-1, 1)) + 0.5*(self.card_w - card.T.w)
            if #self.cards > 2 or (#self.cards > 1 and self == G.consumeables) or (#self.cards > 1 and self.config.spread) then
                card.T.x = self.T.x + (self.T.w-self.card_w)*((k-1)/(#self.cards-1)) + 0.5*(self.card_w - card.T.w)
            elseif #self.cards > 1 and self ~= G.consumeables then
                card.T.x = self.T.x + (self.T.w-self.card_w)*((k - 0.5)/(#self.cards)) + 0.5*(self.card_w - card.T.w)
            else
                card.T.x = self.T.x + self.T.w/2 - self.card_w/2 + 0.5*(self.card_w - card.T.w)
            end
            local highlight_height = G.HIGHLIGHT_H/2
            --if not card.highlighted then highlight_height = 0 end
            card.T.y = self.T.y + self.T.h/2 - card.T.h/2 - highlight_height+ (G.SETTINGS.reduced_motion and 0 or 1)*0.03*math.sin(0.666*G.TIMERS.REAL+card.T.x)
            card.T.x = card.T.x + card.shadow_parrallax.x/30
        end
        table.sort(self.cards, function (a, b) return a.T.x + a.T.w/2 - 100*(a.pinned and a.sort_id or 0) < b.T.x + b.T.w/2 - 100*(b.pinned and b.sort_id or 0) end)
    end
    local is_sortable_area = false
    for _, ar in ipairs(AKYRS.area_to_sort_pinned) do
        if G[ar] == self then is_sortable_area = true break end
    end
    if self.config and self.config.type and (AKYRS.types_to_sort_sticker[self.config.type] or is_sortable_area) then
        table.sort(self.cards, function (a, b) return a.T.x + a.T.w/2 - 100*(a.pinned and a.sort_id or a.ability.akyrs_pinned_right and (#self.cards - a.sort_id) or 0) < b.T.x + b.T.w/2 - 100*(b.pinned and b.sort_id or b.ability.akyrs_pinned_right and (#self.cards - b.sort_id) or 0) end)
    end

    if G.GAME.akyrs_ultimate_freedom and not self.states.collide.can then
        self.states.collide.can = true
    end
    if G.GAME.akyrs_ultimate_freedom and self == G.play and self.states.collide.can then
        self.states.collide.can = false
    end
end

local cardAreaDrawHook = CardArea.draw
function CardArea:draw()
    local r = cardAreaDrawHook(self)

    self.ARGS.draw_layers = self.ARGS.draw_layers or self.config.draw_layers or {'shadow', 'card'}
    for k, v in ipairs(self.ARGS.draw_layers) do
        if self.config.type == 'akyrs_credits' or self.config.type == 'akyrs_solitaire_tableau' or self.config.type == 'akyrs_solitaire_foundation' or self.config.type == 'akyrs_solitaire_waste' or self.config.type == 'akyrs_cards_temporary_dragged' or self.config.type == 'akyrs_collections' and self.cards then 
            for i = 1, #self.cards do 
                if self.cards[i] ~= G.CONTROLLER.focused.target or self == G.hand then
                    if G.CONTROLLER.dragging.target ~= self.cards[i] then self.cards[i]:draw(v) end
                end
            end
        end
    end

    if self == G.deck and G.hand then
        if not self.children.akyrs_deck_peek and G.deck_preview and AKYRS.should_render_deck_preview() then 
            local cds = {}
            for i = #G.deck.cards, (#G.deck.cards - G.hand.config.card_limit + 1), -1 do
                cds[#cds+1] = copy_card(G.deck.cards[i])
            end
            local uiex = AKYRS.card_area_preview(G.akyrs_deck_peek_cardarea, {}, {
                override = true,
                cards = cds,
                w = 3.0,
                h = 0.5,
                ml = 0,
                scale = 0.5,
            })
            self.children.akyrs_deck_peek = UIBox{
                definition = 
                    {n=G.UIT.ROOT, config = {align = 'cm', padding = 0.1, r =0.1, colour = G.C.CLEAR}, nodes={
                        {n=G.UIT.R, config={align = "cm", padding = 0.05, r =0.1, colour = adjust_alpha(G.C.BLACK, 0.5),func = 'set_button_pip', focus_args = {button = 'triggerright', orientation = 'bm', scale = 0.6}, button = 'deck_info'}, nodes={
                            uiex
                        }},
                    }},
                config = { align = 'cm', offset = {x=0,y=-6.7}, major = G.hand, parent = G.hand}
            }
            --self.children.akyrs_deck_peek.states.collide.can = false
        end
        if G.deck_preview and AKYRS.should_render_deck_preview() then 
            self.children.akyrs_deck_peek:draw() 
        elseif not G.deck_preview and self.children.akyrs_deck_peek then
            self.children.akyrs_deck_peek:remove()
            self.children.akyrs_deck_peek = nil
        end
    end
    return r
end


local applyToRunBackHook = Back.apply_to_run

function Back:apply_to_run()
    if self.effect.config.akyrs_starting_letters then
        G.GAME.starting_params.akyrs_starting_letters = self.effect.config.akyrs_starting_letters
    end
    if self.effect.config.akyrs_letters_no_uppercase then
        G.GAME.starting_params.akyrs_letters_no_uppercase = self.effect.config.akyrs_letters_no_uppercase
    end
    local c = applyToRunBackHook(self)


    if self.effect.config.akyrs_selection then
        AKYRS.simple_event_add(
            function ()
                
                SMODS.change_play_limit(self.effect.config.akyrs_selection)
                SMODS.change_discard_limit(self.effect.config.akyrs_selection)
                return true
            end
        )
    end
    if self.effect.config.akyrs_start_with_no_cards then
        G.GAME.starting_params.akyrs_start_with_no_cards = true
    end
    if self.effect.config.akyrs_character_stickers_enabled then
        G.GAME.akyrs_character_stickers_enabled = true
    end
    if self.effect.config.akyrs_wording_enabled then
        G.GAME.akyrs_wording_enabled = true
        G.GAME.akyrs_has_not_spelled_a_single_word = true
    end

    if self.effect.config.akyrs_mathematics_enabled then
        G.GAME.akyrs_mathematics_enabled = true
    end
    if self.effect.config.akyrs_random_scale then
        G.GAME.akyrs_random_scale = self.effect.config.akyrs_random_scale
    end
    if self.effect.config.akyrs_letters_mult_enabled then
        G.GAME.akyrs_letters_mult_enabled = true
    end
    if self.effect.config.akyrs_letters_xmult_enabled then
        G.GAME.akyrs_letters_xmult_enabled = true
    end
    if self.effect.config.akyrs_power_of_x_scaling then
        G.GAME.akyrs_power_of_x_scaling = self.effect.config.akyrs_power_of_x_scaling
    end
    if self.effect.config.akyrs_always_skip_shops then
        G.GAME.akyrs_always_skip_shops = self.effect.config.akyrs_always_skip_shops
    end
    if self.effect.config.akyrs_no_skips then
        G.GAME.akyrs_no_skips = self.effect.config.akyrs_no_skips
    end
    if self.effect.config.akyrs_gain_selection_per_ante then
        G.GAME.akyrs_gain_selection_per_ante = self.effect.config.akyrs_gain_selection_per_ante
    end
    if self.effect.config.akyrs_split_deck then
        G.GAME.starting_params.akyrs_split_deck = self.effect.config.akyrs_split_deck
    end
    if self.effect.config.akyrs_split_rank_deck then
        G.GAME.starting_params.akyrs_split_rank_deck = self.effect.config.akyrs_split_rank_deck
    end
    if self.effect.config.akyrs_split_suit_deck then
        G.GAME.starting_params.akyrs_split_suit_deck = self.effect.config.akyrs_split_suit_deck
    end
    if self.effect.config.akyrs_inversion_deck then
        G.GAME.starting_params.akyrs_inversion_deck = self.effect.config.akyrs_inversion_deck
    end
    if self.effect.config.akyrs_down_deck then
        G.GAME.starting_params.akyrs_down_deck = self.effect.config.akyrs_down_deck
    end

    if self.effect.config.akyrs_starting_life then
        G.GAME.akyrs_life_decay_mode = "normal"
        G.GAME.akyrs_life = self.effect.config.akyrs_starting_life
        G.GAME.akyrs_life_internal = self.effect.config.akyrs_starting_life
        G.GAME.akyrs_starting_life = self.effect.config.akyrs_starting_life
        AKYRS.toggle_shop_availability('shoppage_akyrs_life_shop', true, true)
        G.GAME.akyrs_should_slide_open_first_shop = true
    end
    
    if self.effect.config.akyrs_life_decay_mode then
        G.GAME.akyrs_life_decay_mode = self.effect.config.akyrs_life_decay_mode
        if G.GAME.akyrs_life_decay_mode == "kaleidoscope" then
            G.GAME.akyrs_life_cover_sprite = "kaleidoscope"
        end
    end
    
    if self.effect.config.akyrs_life_heal then
        local t = {
            round = 0,
            ante = 0,
        }
        if self.effect.config.akyrs_life_heal.round then
            t.round = self.effect.config.akyrs_life_heal.round
        end
        if self.effect.config.akyrs_life_heal.ante then
            t.ante = self.effect.config.akyrs_life_heal.ante
        end
        G.GAME.akyrs_life_heal = t
    end

    if self.effect.config.akyrs_ultimate_freedom then
        G.GAME.starting_params.akyrs_ultimate_freedom = self.effect.config.akyrs_ultimate_freedom
    end

    if self.effect.config.akyrs_any_drag then
        G.GAME.akyrs_any_drag = self.effect.config.akyrs_any_drag
        AKYRS.simple_event_add(
            function()
                G.jokers.states.collide.can = true
                G.consumeables.states.collide.can = true
                G.hand.states.collide.can = true
                G.deck.states.collide.can = true
                return true
            end, 0.02
        )
    end
    if G.GAME.starting_params.akyrs_any_drag then
        G.GAME.akyrs_any_drag = G.GAME.starting_params.akyrs_any_drag
        AKYRS.simple_event_add(
            function()
                G.jokers.states.collide.can = true
                G.consumeables.states.collide.can = true
                G.hand.states.collide.can = true
                G.deck.states.collide.can = true
                return true
            end, 0.02
        )
    end
    if G.GAME.starting_params.akyrs_ultimate_freedom then
        G.GAME.akyrs_temptation_resisted = true
        G.GAME.akyrs_ultimate_freedom = G.GAME.starting_params.akyrs_ultimate_freedom
    end

    if G.GAME.starting_params.akyrs_hatena_deck then
        G.GAME.akyrs_hatena_deck = G.GAME.starting_params.akyrs_hatena_deck
    end

    if G.GAME.starting_params.akyrs_hatena_everything then
        G.GAME.akyrs_hatena_deck = G.GAME.starting_params.akyrs_hatena_everything
    end

    if self.effect.config.akyrs_trade_hand_discard then
        G.GAME.akyrs_trade_hand_discard = self.effect.config.akyrs_trade_hand_discard
        if AKYRS.is_mp() then
            G.GAME.akyrs_trade_hand_discard = "mp"
        end
    end

    if self.effect.config.akyrs_math_threshold then
        G.GAME.akyrs_math_threshold = self.effect.config.akyrs_math_threshold
    else
        G.GAME.akyrs_math_threshold = 10
    end
    if self.effect.config.akyrs_hide_normal_hands then
        for k, v in pairs(G.GAME.hands) do
            if (k~= "High Card" and not self.effect.config.akyrs_hide_high_card) or (self.effect.config.akyrs_hand_to_not_hide and not self.effect.config.akyrs_hand_to_not_hide[k]) then
                v.visible = false
            else
                v.visible = true
            end
        end
    end
    if G.GAME.starting_params.akyrs_starting_letters then
        AKYRS.initialise_deck_letter(G.GAME.starting_params.akyrs_starting_letters)
    end
    AKYRS.simple_event_add(
        function ()
            if G.GAME.modifiers.akyrs_start_with_letter_deck then
                G.GAME.starting_params.akyrs_starting_letters = AKYRS.scrabble_letters
                AKYRS.initialise_deck_letter(G.GAME.starting_params.akyrs_starting_letters)
                G.GAME.akyrs_character_stickers_enabled = true
                G.GAME.akyrs_wording_enabled = true
                G.GAME.akyrs_has_not_spelled_a_single_word = true
                SMODS.change_play_limit(1e100)
                SMODS.change_discard_limit(1e100)
            end
            return true
        end, 0
    )
    return c
end

local function comparePriority(a,b)
    return a.priority <= b.priority
end



local evalRnd = G.FUNCS.evaluate_round
G.FUNCS.evaluate_round = function()
    if G.GAME.modifiers.akyrs_half_debuff then
        local slf = {}
        for x, ca in ipairs(G.I.CARDAREA) do
            if ca and ca.cards and ca ~= G.vouchers then
                for i, k in ipairs(ca.cards) do
                    if not k.akyrs_self_destructs then
                        table.insert(slf, k)
                    end
                end
            end
        end
        -- Randomly sort slf
        for i = #slf, 2, -1 do
            local j = math.random(i)
            slf[i], slf[j] = slf[j], slf[i]
        end
        -- Only apply to half the cards
        local half_count = math.floor(#slf / 2)
        for i = 1, half_count do
            local k = slf[i]
            if not k.debuff then
                k.ability.akyrs_perma_debuff = true
                k:juice_up(0.9, 0.5)
            end
        end
    end
    local ret = evalRnd()
    if G.GAME.modifiers.akyrs_half_self_destruct then
        local slf = {}
        for x, ca in ipairs(G.I.CARDAREA) do
            if ca and ca.cards and ca ~= G.vouchers then
                for i, k in ipairs(ca.cards) do
                    if not k.akyrs_self_destructs then
                        table.insert(slf, k)
                    end
                end
            end
        end
        -- Randomly sort slf
        for i = #slf, 2, -1 do
            local j = math.random(i)
            slf[i], slf[j] = slf[j], slf[i]
        end
        -- Only apply to half the cards
        local half_count = math.floor(#slf / 2)
        for i = 1, half_count do
            local k = slf[i]
            if not k.debuff then
                k.ability.akyrs_self_destructs = true
                k:juice_up(0.9, 0.5)
            end
        end
    end
    return ret
end


G.FUNCS.akyrs_difficult_blind_alert = function(e)
    if not e.children.alert then
        e.children.alert = UIBox{
          definition = create_UIBox_card_alert({no_bg = true,text = localize('k_akyrs_difficult'), scale = 0.3}),
          config = {
            instance_type = 'ALERT',
            align="tri",
            offset = {x = 0.3, y = -0.18},
            major = e, parent = e}
        }
        e.children.alert.states.collide.can = false
    end
end

G.FUNCS.akyrs_do_nothing = function(e)
end

local XmainMenuHook = Game.main_menu
function Game:main_menu(ctx)
    local r = XmainMenuHook(self,ctx)
    AKYRS.RISK_BACKFIRE_REVERSE = nil
    AKYRS.RISK_BACKFIRE_CARDAREA = nil
    if G.akyrs_additional_blinds then
        AKYRS.map(G.akyrs_additional_blinds, function (item, index)
            item:remove()
        end)
        G.akyrs_additional_blinds = nil
    end
    if (G.PROFILES[G.SETTINGS.profile].akyrs_balance == "absurd" and (MP) and true) then
        G.AKYRS_MULTIPLAYER_NOTICE_INTRO = true
        AKYRS.start_onboarding(true, true)
    elseif (G.PROFILES[G.SETTINGS.profile].akyrs_balance == "absurd" and not Talisman) then
        G.AKYRS_TALISMAN_NOTICE_INTRO = true
        AKYRS.set_bal("adequate")
    else
        AKYRS.start_onboarding()
    end
    return r
end


local startMaterializeHook = Card.start_materialize
function Card:start_materialize(cols, slnt, timefac)
    if not cols and not AKYRS.should_conceal_card(self,self.config.center) then
        if self.ability.set == "Umbral" then
            cols = { G.C.AKYRS_UMBRAL_P, G.C.AKYRS_UMBRAL_Y }
        elseif self.ability.set == "Replicant" then
            cols = { G.C.AKYRS_REPLICANT_O, G.C.AKYRS_REPLICANT_P }
        elseif self.ability.set == "Alphabet" then
            if AKYRS.non_letter_symbols_reverse[self.ability.extra.letter] then
                cols = {HEX("3b82f6")}
            elseif self.ability.extra.letter == "#" then
                cols = {HEX("ff2d8d")}
            elseif tonumber(self.ability.extra.letter) then
                cols = {HEX("0ca400")}
            elseif self.ability.extra.letter:match("[AEIOUaeiou]") then
                cols = {HEX("2d99ff")}
            elseif self.ability.extra.letter:match("[Yy]") then
                cols = {HEX("f59e0b")} 
            else
                cols = {HEX("52525b")}
            end
        end
    end
    if AKYRS.should_conceal_card(self,self.config.center) then
        cols = {HEX("000000")}
    end
    local h = startMaterializeHook(self, cols, slnt, timefac)
    return h
end

local blindDisable = Blind.disable
function Blind:disable()
    if self.debuff.akyrs_cannot_be_disabled and not G.AKYRS_FORCE_BLIND_DISABLE then
        AKYRS.nope_buzzer()
        return
    end
    return blindDisable(self)
end

AKYRS.can_boss_be_rerolled = function (boss_key)
    if G.P_BLINDS[boss_key] and G.P_BLINDS[boss_key].debuff.akyrs_cannot_be_rerolled then return false end
    return true
end

local rerollBossHook = G.FUNCS.reroll_boss 
G.FUNCS.reroll_boss = function(e)
    
    if not AKYRS.can_boss_be_rerolled(G.GAME.round_resets.blind_choices.Boss) then
        local uib = G.blind_select_opts.boss:get_UIE_by_ID("blind_desc")
        AKYRS.nope_buzzer(uib and uib.children and uib.children[1] and uib.children[1].children[1].children[1] or nil)

    else
        local x = rerollBossHook(e)
        return x
    end
end

local reroll_button_hook = G.FUNCS.reroll_boss_button
G.FUNCS.reroll_boss_button = function(e)
    if not AKYRS.can_boss_be_rerolled(G.GAME.round_resets.blind_choices.Boss) then
        e.config.colour = G.C.UI.BACKGROUND_INACTIVE
        e.config.button = nil
        e.children[1].children[1].config.shadow = false
        if e.children[2] then e.children[2].children[1].config.shadow = false end 
    else
        local x = reroll_button_hook(e)
        return x
    end

end

local getNewBossHook = get_new_boss
get_new_boss = function()
    if G.GAME.modifiers.akyrs_all_blinds_are then
        return G.GAME.modifiers.akyrs_all_blinds_are
    end
    if not AKYRS.can_boss_be_rerolled(G.GAME.round_resets.blind_choices.Boss) and not G.GAME.akyrs_blind_just_defeated then
        -- ts never getting fixed bro: FIX THIS
        return G.GAME.round_resets.blind_choices.Boss
    else
        G.GAME.akyrs_blind_just_defeated = nil
        local x = getNewBossHook()
        return x
    end

end

local blindDefeatHook = Blind.defeat
function Blind:defeat(silent)
    if self then
        G.GAME.akyrs_blind_just_defeated = true
    end
    local x = blindDefeatHook(self,silent)
    return x
end

local selectBlindHook = G.FUNCS.select_blind
G.FUNCS.select_blind = function(e)
    G.GAME.akyrs_ui_should_recalculate = true
    if G.GAME.modifiers.akyrs_obtain_every_round then
        if AKYRS.has_room(G.jokers) then
            SMODS.add_card({ key = G.GAME.modifiers.akyrs_obtain_every_round })
        end
    end
    return selectBlindHook(e)
end

local setBlindHook = Blind.set_blind
function Blind:set_blind(blind, initial, silent)
    if G.GAME.akyrs_risk_prelude_steps and G.GAME.akyrs_risk_prelude_steps > 0 and G.P_BLINDS[G.GAME.round_resets.blind_choices[G.GAME.blind_on_deck]].boss and blind ~= G.P_BLINDS.bl_akyrs_pta_prelude then
        G.GAME.akyrs_prelude_to_go = G.GAME.round_resets.blind_choices[G.GAME.blind_on_deck] ~= 'bl_akyrs_pta_prelude' and G.GAME.round_resets.blind_choices[G.GAME.blind_on_deck] or G.GAME.akyrs_prelude_to_go
        local r = self:set_blind(G.P_BLINDS.bl_akyrs_pta_prelude, initial, silent)
        G.GAME.akyrs_risk_prelude_steps = G.GAME.akyrs_risk_prelude_steps - 1
        return r
    end

    if blind and G.GAME.akyrs_ui_should_recalculate then
        AKYRS.recalculate_blind_ui()
        G.GAME.akyrs_ui_should_recalculate = nil
    end
    if G.GAME.blind and G.GAME.blind.in_blind and not G.GAME.blind.defeated and G.GAME.blind.debuff.akyrs_cannot_be_overridden and 
    (not G.GAME.blind.debuff.akyrs_can_be_replaced_by or G.GAME.blind.debuff.akyrs_can_be_replaced_by[blind.key])
    then
        --AKYRS.nope_buzzer()
    else
        return setBlindHook(self,blind, initial, silent)
    end
end

local rst_blind = reset_blinds
function reset_blinds()
    if G.GAME.modifiers.akyrs_all_blinds_are then
        rst_blind()
        for bl, cho in pairs(G.GAME.round_resets.blind_choices) do
            G.GAME.round_resets.blind_choices[bl] = G.GAME.modifiers.akyrs_all_blinds_are
        end
    else
        rst_blind()
    end
end

local dfd2h = G.FUNCS.draw_from_deck_to_hand
function G.FUNCS.draw_from_deck_to_hand(...)
    if G.STATE == G.STATES.ROUND_EVAL then return end
    return dfd2h(...)
end

local card_use_cons = Card.use_consumeable
function Card:use_consumeable(...)
    AKYRS.STATE_BEFORE_USE = G.STATE
    if G.GAME.starting_params.akyrs_inversion_deck then
        AKYRS.invert_selection(G.hand)
    end
    if self.config.center.set == 'Risk' and not self.debuff then
        AKYRS.voucher_style_text(self, {
            top_text = localize{type = 'name_text', set = "Risk", key = self.config.center.key },
            bottom_text = localize('k_akyrs_applied_ex'),
        })
    end
    return card_use_cons(self,...)
end

local showman_hook = SMODS.showman
function SMODS.showman(c_k)
    if G.GAME.modifiers.akyrs_allow_duplicates then
        return true
    end
    if G.P_CENTERS[c_k] then
        if G.P_CENTERS[c_k].rarity and G.P_CENTERS[c_k].rarity == 'akyrs_slop' then
            return true
        end
    end
    return showman_hook(c_k)
end


function AKYRS.save_unlocks()
    AKYRS.save_pool(AKYRS.Enchantments)
    AKYRS.save_pool(AKYRS.Judgements)
    AKYRS.save_pool(AKYRS.Scenarios)
end

function AKYRS.load_unlocks(meta)
    AKYRS.load_pool(AKYRS.Enchantments, meta)
    AKYRS.load_pool(AKYRS.Judgements, meta)
    AKYRS.load_pool(AKYRS.Scenarios, meta)
end

function AKYRS.reset_pools()
end

local fchook = SMODS.find_card
function SMODS.find_card(key, count_debuffed)
    local results = fchook(key, count_debuffed)
    if not G.jokers or not G.jokers.cards then return {} end
    for _, area in ipairs(SMODS.get_card_areas('jokers')) do
        if area.cards then
            for _, v in pairs(area.cards) do
                if v and type(v) == 'table' and v.akyrs_sulphur_card and v.akyrs_sulphur_card.config.center.key == key and (count_debuffed or not v.debuff) then
                    table.insert(results, v.akyrs_sulphur_card)
                end
            end
        end
    end
    return results
end

local cuis = G.FUNCS.chip_UI_set
G.FUNCS.chip_UI_set = function(e)
    if AKYRS.is_scenario_active("sc_akyrs_smog") then
        e.config.scale = 0.8
        G.GAME.chips_text = "?????"
        G.GAME.blind.chip_text = "?????"
        return
    end
    if G.GAME.akyrs_mathematics_enabled then
        e.config.scale = 0.8
        G.GAME.blind.chip_text = (G.GAME.blind.chips or '0') .. ""
    end
    return cuis(e)
end

local skpb = G.FUNCS.skip_blind
G.FUNCS.skip_blind = function(e)
    local x = {skpb(e)}
    for _, col in ipairs({"Small", "Big", "Boss"}) do
        local lowercasecol = string.lower(col)
        local opt = G.GAME.round_resets.blind_choices[col]
        if (G.P_BLINDS[opt].config or {}).akyrs_update_on_skip then
            local skip_from = G.GAME.blind_on_deck == 'Big' and 'Small' or G.GAME.blind_on_deck == 'Boss' and 'Big' or 'Small'
            if skip_from ~= col then AKYRS.update_blind_select_column(lowercasecol) end
        end
    end
    return unpack(x)
end

local illegal_states = {
    [15] = true,
    [6] = true,
    [17] = true,
    [18] = true,
    [999] = true,
}

local clopen = Card.open
function Card:open()
    G.GAME.AKYRS_INCEPTION_PACK_INTERRUPT = illegal_states[G.STATE] and (G.GAME.AKYRS_INCEPTION_PACK_INTERRUPT or G.GAME.PACK_INTERRUPT or G.STATE) or G.STATE

    if self.ability.set == "Booster" and booster_obj then
        if SMODS.OPENED_BOOSTER then
            local delayfac = 1
            stop_use()
            if G.booster_pack then
            if G.booster_pack_sparkles then G.booster_pack_sparkles:fade(1*delayfac) end
            if G.booster_pack_stars then G.booster_pack_stars:fade(1*delayfac) end
            if G.booster_pack_meteors then G.booster_pack_meteors:fade(1*delayfac) end
            G.booster_pack.alignment.offset.y = G.ROOM.T.y + 9

            G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.2*delayfac,blocking = false, blockable = false,
            func = function()
                G.booster_pack:remove()
                G.booster_pack = nil
                return true
            end}))
            G.E_MANAGER:add_event(Event({trigger = 'after',delay = 1*delayfac,blocking = false, blockable = false,
            func = function()
                if G.booster_pack_sparkles then G.booster_pack_sparkles:remove(); G.booster_pack_sparkles = nil end
                if G.booster_pack_stars then G.booster_pack_stars:remove(); G.booster_pack_stars = nil end
                if G.booster_pack_meteors then G.booster_pack_meteors:remove(); G.booster_pack_meteors = nil end
                return true
            end}))
            end

            delay(0.2*delayfac)
            G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.2*delayfac,
            func = function()
            if G.pack_cards then G.pack_cards:remove(); G.pack_cards = nil; end
            G.FUNCS.draw_from_hand_to_deck()
            G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.2*delayfac,
                func = function()
                    G.CONTROLLER.interrupt.focus = true
                    
                    G.E_MANAGER:add_event(Event({func = function()        
                        if G.shop then G.CONTROLLER:snap_to({node = G.shop:get_UIE_by_ID('next_round_button')}) end
                    return true end }))
                return true
            end}))
            G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.2*delayfac,
                func = function()
                    save_run()
                    return true
            end}))

            return true
            end}))
        end
    end
    local x = {clopen(self)}
    AKYRS.simple_event_add(function ()
        if G.GAME.AKYRS_INCEPTION_PACK_INTERRUPT then
            G.GAME.PACK_INTERRUPT = G.GAME.AKYRS_INCEPTION_PACK_INTERRUPT or G.GAME.PACK_INTERRUPT
        end
        return true
    end, 0)
    return unpack(x)
end

local xpxcdht = G.FUNCS.end_consumeable
G.FUNCS.end_consumeable = function(e, delayfac)
    local endcd = {xpxcdht(e, delayfac)}
    AKYRS.simple_event_add(function ()

        -- TARGET: your state ig im tired
        AKYRS.simple_event_add(function ()
            if not booster_obj then
                if G.shop then 
                    G.E_MANAGER:add_event(Event({
                    trigger = 'before', delay = 0.2,
                    func = function()
                        G.STATE = G.STATES.SHOP
                        return true
                    end}))
                end
                if G.blind_select then
                    G.E_MANAGER:add_event(Event({
                    trigger = 'before', delay = 0.2,
                    func = function()
                        G.STATE = G.STATES.BLIND_SELECT
                        return true
                    end}))
                end
                if G.round_eval then
                    G.E_MANAGER:add_event(Event({
                    trigger = 'before', delay = 0.2,
                    func = function()
                        G.STATE = G.STATES.ROUND_EVAL
                        return true
                    end}))
                end
            end
            AKYRS.simple_event_add(function ()
                if not G.booster_pack then
                    if G.shop and G.shop.alignment.offset.py then 
                        G.E_MANAGER:add_event(Event({
                        trigger = 'before', delay = 0.2,
                        func = function()
                            G.shop.alignment.offset.y = -5.3
                            G.STATE = G.STATES.SHOP
                            return true
                        end}))
                    end
                    if G.blind_select and G.blind_select.alignment.offset.py then
                        G.E_MANAGER:add_event(Event({
                        trigger = 'before', delay = 0.2,
                        func = function()
                            G.blind_select.alignment.offset.y = 0.8-(G.hand.T.y - G.jokers.T.y) + G.blind_select.T.h
                            G.blind_select.alignment.offset.x = 0
                            G.STATE = G.STATES.BLIND_SELECT
                            return true
                        end}))
                    end
                    if G.round_eval and G.round_eval.alignment.offset.py then
                        G.E_MANAGER:add_event(Event({
                        trigger = 'before', delay = 0.2,
                        func = function()
                            G.round_eval.alignment.offset.y = -7.8
                            G.STATE = G.STATES.ROUND_EVAL
                            return true
                        end}))
                    end
                end
                return true
            end, 0)
            AKYRS.force_save()
            G.GAME.AKYRS_INCEPTION_PACK_INTERRUPT = nil 
            return true
        end, 0.2)
        return true
    end, 0)
    return unpack(endcd)
end

local smodscardselectarea = SMODS.card_select_area
function SMODS.card_select_area(card, pack)
    local select_area, can_also_use
    if card.ability.set == "Booster" and not AKYRS.booster_normal_routine(card, pack) then
        -- fuck all this actuallygggggggggfghdgsdgjkl;sdgjvwsjlgjldsgjsdfkld
        --print(pack.key)
        --[[
        if pack.select_card then -- Pack is now first priority because they apparently use the same function 
            if type(pack.select_card) == "function" then
                select_area, can_also_use = pack:select_card(card, pack)
            else
                select_area = pack.select_card
            end
        end]]
        return select_area, can_also_use
    end
    return smodscardselectarea(card, pack)
end
function AKYRS.no_skip_blind()
    return G.GAME.akyrs_no_skips or G.GAME.akyrs_strange_sequence
end

local bl_stfl = Blind.stay_flipped
function Blind:stay_flipped(a, c, f)
    c.ability.akyrs_drawn_on_hand = c.ability.akyrs_drawn_on_hand or G.GAME.current_round.hands_played
    return bl_stfl(self, a, c, f)
end


local c_setdbf = Card.set_debuff
function Card:set_debuff(v)
    if AKYRS.has_enchantment('ench_akyrs_immaculate') then return c_setdbf(self, false) end
    return c_setdbf(self, v)
end

local c_set_edition = Card.set_edition
function Card:set_edition(e,c,i,d)
    if AKYRS.has_enchantment('ench_akyrs_immaculate') then return c_set_edition(self, nil ,c ,i ,d ) end
    return c_set_edition(self, e,c,i,d)
end

local card_remove_f_d = Card.remove_from_deck
function Card:remove_from_deck(from_debuff)
    if self.added_to_deck and self.akyrs_enchantments then
        for _, ench in ipairs(self.akyrs_enchantments) do
            local ench_obj = AKYRS.Enchantments[ench[1]]
            ench_obj:remove_ench(self, ench[2])
        end
    end
    return card_remove_f_d(self, from_debuff)
end


local wingamehook = win_game
function win_game(...)
    if not G.GAME.akyrs_lost_from_life then
        return wingamehook(...)
    end
end