
AKYRS.pure_hands_modifier = 2

AKYRS.change_letter_to = function(card,letter,respect_wild)
    if not card or not letter then return false end
    if respect_wild and card.ability.aikoyori_letters_stickers == "#" then
        card.ability.aikoyori_pretend_letter = letter
    else
        card:set_letters(letter)
    end
    
end

-- i hate writing lua in the patch\
-- also return blind requirement
AKYRS.mod_blind_requirement = function(blind,chips)
    if blind.debuff.akyrs_anteth_power_of_x_blind_req then
        local ante_power = G.GAME.round_resets.ante ^ blind.debuff.akyrs_anteth_power_of_x_blind_req_power * blind.debuff.akyrs_anteth_power_of_x_blind_req_multiplier
        chips = chips * blind.debuff.akyrs_anteth_power_of_x_blind_req ^ ante_power
    end
    if blind.debuff.akyrs_decrease_per_skips_this_ante then
        local count = 0
        for sel, opt in pairs(G.GAME.round_resets.blind_states) do
            if opt == "Skipped" then count = count + 1 end
        end
        chips = chips - blind.debuff.akyrs_decrease_per_skips_this_ante * count * get_blind_amount(G.GAME.round_resets.ante)
    end
    
    if G.GAME.akyrs_ante_power_size then
        local ante = G.GAME.round_resets.ante
        if Talisman then
            chips = to_big(chips):pow(ante)
        else
            chips = math.pow(chips,ante)
        end
    end
    if G.GAME.akyrs_ante_multiply_power_size then
        local ante = G.GAME.round_resets.ante
        if Talisman then
            chips = to_big(chips) * (ante ^ G.GAME.akyrs_ante_multiply_power_size)
        else
            chips = (chips * ante ^ G.GAME.akyrs_ante_multiply_power_size)
        end
    end
    if G.GAME.akyrs_ante_multiply_size then
        local ante = G.GAME.round_resets.ante
        if Talisman then
            chips = to_big(chips) * (ante)
        else
            chips = (chips * ante)
        end
    end
    return chips
end

-- this one returns a node so we can add it to the blind popup
AKYRS.mod_blind_display = function(blind)
    if blind.debuff.akyrs_anteth_power_of_x_blind_req then
        local blind_exp_has_power = blind.debuff.akyrs_anteth_power_of_x_blind_req_power and blind.debuff.akyrs_anteth_power_of_x_blind_req_power ~= 1
        local blind_exp_has_multi = blind.debuff.akyrs_anteth_power_of_x_blind_req_multiplier and blind.debuff.akyrs_anteth_power_of_x_blind_req_multiplier ~= 1

        local pwrd = blind.debuff.akyrs_anteth_power_of_x_blind_req .. "^" .. 
            (blind_exp_has_multi and "("..blind.debuff.akyrs_anteth_power_of_x_blind_req_multiplier or "") ..
            (blind_exp_has_power and "("..localize('k_akyrs_power_ante').."^"..blind.debuff.akyrs_anteth_power_of_x_blind_req_power..")" or localize('k_akyrs_power_ante')) ..
            (blind_exp_has_multi and ")" or "") 


        return {n=G.UIT.T, config={text = pwrd..localize('k_x_base'), scale = 0.4, colour = G.C.RED}}
    end
end

function AKYRS.does_hand_only_contain_symbols(cardarea)
    if G.deck and G.deck.cards and #G.deck.cards > 0 then return false end
    for i,k in ipairs(cardarea.cards) do
        if tonumber(k.ability.aikoyori_letters_stickers) then
            return false
        end
    end
    return true
end

AKYRS.make_new_card_area = function(config)
    if not config then config = {} end
    local height = config.h or 1.25
    local width = config.w or 1
    local card_limit = config.card_limit or 52
    local margin_left = config.ml or 0.
    local margin_top = config.mt or 0
    local type = config.type or "title"
    local temporary = config.temporary or false
    local akyrs_pile_drag = config.pile_drag or nil
    local highlight_limit = config.highlight_limit or 0
    local emplace_func = config.emplace_func or nil
    local sol_emplace_func = config.sol_emplace_func or nil
    local use_room = config.use_room or true
    local ca = CardArea(
        (use_room and G.ROOM.T.x or 0) + margin_left * (use_room and G.ROOM.T.w or 1), (use_room and G.ROOM.T.h or 0) + margin_top
        , width , height,
        {card_limit = card_limit, type = type, highlight_limit = highlight_limit, akyrs_emplace_func = emplace_func, akyrs_sol_emplace_func = sol_emplace_func, temporary = temporary, akyrs_pile_drag=akyrs_pile_drag }
    )
    ca.states.collide.can = true
    ca.states.release_on.can = true
    return ca
end

AKYRS.destroy_existing_cards = function(cardarea)
    if cardarea and cardarea.cards then
        for i,k in ipairs(cardarea.cards) do
            SMODS.destroy_cards({k})
        end
    end
    if cardarea then 
        cardarea:remove()
    end
end


function AKYRS.draw_card(from, to, percent, dir, sort, card, delay, mute, stay_flipped, vol, discarded_only, forced_facing)
    if not to or not to.cards then return true end
    percent = percent or 50
    delay = delay or 0.1 
    if dir == 'down' then 
        percent = 1-percent
    end
    sort = sort or false
    local drawn = nil

    G.E_MANAGER:add_event(Event({
        trigger = 'before',
        delay = delay,
        blocking = not (G.SETTINGS.GAMESPEED >= 999 and ((to == G.hand and from == G.deck) or (to == G.deck and from == G.hand))), -- Has to be these specific draws only, otherwise it's buggy
        
        func = function()
            if not to or not to.cards then return true end
            if card then 
                if from then card = from:remove_card(card) end
                if card then drawn = true end
                if card and to == G.hand and not card.states.visible then
                    card.states.visible = true
                end
                local stay_flipped = G.GAME and G.GAME.blind and G.GAME.blind:stay_flipped(to, card, from)
                if to then
                    to:emplace(card, nil, stay_flipped)
                else
                    
                end
                if card and forced_facing then 
                    card.sprite_facing = forced_facing
                    card.facing = forced_facing
                end
            else
            if not to then return true end
                card = to:draw_card_from(from, stay_flipped, discarded_only)
                if card then drawn = true end
                if card and to == G.hand and not card.states.visible then
                    card.states.visible = true
                end
                if card and forced_facing then 
                    card.sprite_facing = forced_facing
                    card.facing = forced_facing
                end
            end
            if not mute and drawn then
                if from == G.deck or from == G.hand or from == G.play or from == G.jokers or from == G.consumeables or from == G.discard then
                    G.VIBRATION = G.VIBRATION + 0.6
                end
                play_sound('card1', 0.85 + percent*0.2/100, 0.6*(vol or 1))
            end
            if sort then
                to:sort()
            end
            SMODS.drawn_cards = SMODS.drawn_cards or {}
            if card and card.playing_card then SMODS.drawn_cards[#SMODS.drawn_cards+1] = card end
            
            if card and forced_facing then 
                card.facing = forced_facing
                card.sprite_facing = forced_facing
            end
            return true
        end
      }),"akyrs_desc")
end
function AKYRS.instant_draw_card(from, to, percent, dir, sort, card, mute, stay_flipped, vol, discarded_only, forced_facing)
    percent = percent or 50
    if dir == 'down' then 
        percent = 1-percent
    end
    sort = sort or false
    local drawn = nil

    if card then 
        if from then card = from:remove_card(card) end
        if card then drawn = true end
        if card and to == G.hand and not card.states.visible then
            card.states.visible = true
        end
        local stay_flipped = G.GAME and G.GAME.blind and G.GAME.blind:stay_flipped(to, card, from)
        if to then
            to:emplace(card, nil, stay_flipped)
        else
            
        end
        if card and forced_facing then 
            card.sprite_facing = forced_facing
            card.facing = forced_facing
        end
    else
        card = to:draw_card_from(from, stay_flipped, discarded_only)
        if card then drawn = true end
        if card and to == G.hand and not card.states.visible then
            card.states.visible = true
        end
        if card and forced_facing then 
            card.sprite_facing = forced_facing
            card.facing = forced_facing
        end
    end
    if not mute and drawn then
        if from == G.deck or from == G.hand or from == G.play or from == G.jokers or from == G.consumeables or from == G.discard then
            G.VIBRATION = G.VIBRATION + 0.6
        end
        play_sound('card1', 0.85 + percent*0.2/100, 0.6*(vol or 1))
    end
    if sort then
        to:sort()
    end
    SMODS.drawn_cards = SMODS.drawn_cards or {}
    if card and card.playing_card then SMODS.drawn_cards[#SMODS.drawn_cards+1] = card end
    
    if card and forced_facing then 
        card.facing = forced_facing
        card.sprite_facing = forced_facing
    end
    return true
        
end

function AKYRS.getGameOverBlindText()
    if G.GAME.blind and G.GAME.blind.config and G.GAME.blind.config.blind and G.GAME.blind.config.blind.key then
        if (G.GAME.blind.config.blind.key == "bl_akyrs_the_thought") then
            return string.upper(G.GAME.word_todo)
        else
            return nil
        end
    else
        return nil
    end
end


function AKYRS.getBlindText(key, collection)
    if G.GAME.akyrs_mathematics_enabled then
        return {
            localize("ph_akyrs_math_score_1")..G.GAME.akyrs_math_threshold..localize("ph_akyrs_math_score_2")
            ,nil
        }
    elseif (key == "bl_akyrs_the_thought") and ((G.GAME.blind and not G.GAME.blind.disabled) or collection) then
        return {localize("ph_aiko_beat_puzzle"),localize("ph_word_puzzle")}
    elseif (key == "bl_akyrs_the_bomb") and ((G.GAME.blind and not G.GAME.blind.disabled) or collection) then
        return {localize("ph_aiko_defuse"),localize("ph_aiko_bomb")}
    elseif (key == "bl_akyrs_the_bent") and ((G.GAME.blind and not G.GAME.blind.disabled) or collection) then
        local blind_config = G.P_BLINDS[key].config
        local live_blind = (G.GAME.blind and G.GAME.blind.effect or { times_left = blind_config.times_left })
        local times_left = 2
        if collection then
            times_left = blind_config.times_left
        else
            times_left = live_blind.times_left
        end
        --print(collection, times_left)
        return {localize("ph_akyrs_play_for"),localize({ type = "variable", vars = { times_left }, key = "ph_akyrs_hand" .. (times_left ~= 1 and "s" or "") })}
    else
        if AKYRS.is_scenario_active("sc_akyrs_smog") then
            return {nil, "?????"}
        end
        return {nil,nil}
    end
end

function AKYRS.getCashOutText(config,scale,stake_sprite, num_dollars)
    
    if G.GAME.aiko_puzzle_win then
        config.saved = false
        G.GAME.current_round.dollars = G.GAME.current_round.dollars + G.GAME.blind.dollars
        return {n=G.UIT.C, config={padding = 0.05, align = 'cm', minw = 2}, nodes={
            {n=G.UIT.R, config={align = 'cm'}, nodes={
                {n=G.UIT.O, config={object = DynaText({string = {' '..localize('ph_puzzle_clear')..' '}, colours = {G.C.EDITION}, shadow = true, pop_in = 0, float = true, scale = .8*scale, silent = true})}}
            }}
        }}
    end
    if config.saved then return end

    if G.GAME.akyrs_mathematics_enabled then
        return {n=G.UIT.C, config={padding = 0.05, align = 'cm'}, nodes={
            {n=G.UIT.R, config={align = 'cm'}, nodes={
                {n=G.UIT.O, config={object = DynaText({string = {' '..localize("ph_akyrs_math_score_1")..G.GAME.akyrs_math_threshold..localize("ph_akyrs_math_score_2")..' '}, colours = {G.C.UI.TEXT_LIGHT}, shadow = true, pop_in = 0, scale = 0.4*scale, silent = true})}}
            }},
            {n=G.UIT.R, config={align = 'cm', minh = 0.8}, nodes={
                {n=G.UIT.O, config={w=0.5,h=0.5 , object = stake_sprite, hover = true, can_collide = false}},
                {n=G.UIT.T, config={text = G.GAME.blind.chip_text, scale = scale_number(G.GAME.blind.chips, scale, 100000), colour = G.C.RED, shadow = true}}
            }}
        }}
    end
end
function AKYRS.setCashOutDollars(config,scale,stake_sprite, num_dollars)
end

function AKYRS.mod_skip_box(blind_type, runinfo, original)
    
    blind_type = blind_type or 'Small'
    local blind_choice = {
        config = G.P_BLINDS[G.GAME.round_resets.blind_choices[blind_type]],
    }

    if blind_choice.config.debuff.akyrs_cannot_be_skipped or G.GAME.akyrs_no_skips then
        return nil
    end
    return original
end

function AKYRS.blind_handler()
    if G.GAME.blind_on_deck == 'Boss' then
        G.GAME.current_round.voucher = SMODS.get_next_vouchers()
        G.GAME.round_resets.blind_states.Boss = 'Defeated'
        if AKYRS.is_mod_loaded("Cryptid") then
            -- thanks cryptid
            if G.GAME.current_round.cry_voucher_stickers.pinned == false then
                G.GAME.current_round.voucher = SMODS.get_next_vouchers()
                G.GAME.current_round.cry_voucher_stickers = Cryptid.next_voucher_stickers()
                G.GAME.current_round.cry_voucher_edition = cry_get_next_voucher_edition() or {}
                G.GAME.current_round.cry_bonusvouchers = {}
                G.GAME.cry_bonusvouchersused = {}
                for i = 1, G.GAME.cry_bonusvouchercount do
                    G.GAME.current_round.cry_bonusvouchers[i] = SMODS.get_next_vouchers()
                end
                if G.GAME.modifiers.cry_no_vouchers then
                    very_fair_quip = pseudorandom_element(G.localization.misc.very_fair_quips, pseudoseed("cry_very_fair"))
                end
            end
        end
        G.GAME.GB_BLINDS_SKIPPED_THIS_ANTE = 0
        for k, v in ipairs(G.playing_cards) do
            v.ability.played_this_ante = nil
            v.ability.discarded_this_ante = nil
        end
    else
        if G.GAME.round_resets.blind_states then
            G.GAME.round_resets.blind_states[G.GAME.blind_on_deck] = 'Defeated'
        end
    end
    for k, v in ipairs(G.playing_cards) do
        if v.ability then
            if v.ability.extras then
                if (v.ability.extras.akyrs_can_downrank == false) then
                    v.ability.extras.akyrs_can_downrank = true
                end
                if (v.ability.extras.must_be_played_immediately == true) then
                    v.ability.extras.must_be_played_immediately = false
                end
                if (v.ability.boss_must_be_played_immediately == true) then
                    v.ability.boss_must_be_played_immediately = false
                end
                if (v.ability.akyrs_held_in_hand == true) then
                    v.ability.akyrs_held_in_hand = false
                end
            end
            v.ability.akyrs_already_discarded = nil
        end
    end
end

---@param card Card card
---@param sprite Sprite sprite
---@params overlay number[] colour idk
function AKYRS.back_render_override(card, sprite, overlay)
    -- performance wise it should not be TOO bad from general testing
    if (sprite.atlas.key == "akyrs_deckBacks" and sprite.sprite_pos.x == 3 and sprite.sprite_pos.y == 1) or AKYRS.debug_opts.enchant_everything then
        --sprite:draw_shader('dissolve',nil,nil,overlay and true)
        sprite:draw_shader('akyrs_enchanted',nil,card.ARGS.send_to_shader,overlay and true)
        return true
    end
    return nil
end

---@param self Game game
AKYRS.mod_playing_cards = function(self)
    if self.GAME.starting_params.akyrs_split_deck then
        local cards = {}
        for i = 1, #G.playing_cards do
            ---@type Card
            local _c = G.playing_cards[i]
            local _c2 = AKYRS.copy_p_card(_c,nil, nil, nil, nil, G.deck)
            table.insert(cards,_c2)
            AKYRS.set_special_card_type(_c, "suit")
        end
        for _, _c2 in ipairs(cards) do
            AKYRS.set_special_card_type(_c2, "rank")
        end
    end
    if self.GAME.starting_params.akyrs_split_rank_deck then
        local cards = {}
        for i = 1, #G.playing_cards do
            ---@type Card
            local _c = G.playing_cards[i]
            AKYRS.set_special_card_type(_c, "rank")
        end
    end
    if self.GAME.starting_params.akyrs_split_suit_deck then
        local cards = {}
        for i = 1, #G.playing_cards do
            ---@type Card
            local _c = G.playing_cards[i]
            AKYRS.set_special_card_type(_c, "suit")
        end
    end
end

function AKYRS.defeated_by_center_ui(center_key) 
    label = localize('k_defeated_by')
    local center = G.P_CENTERS[center_key]
    local c = Card(0,0, G.CARD_W, G.CARD_H, nil, center)
    local area = AKYRS.card_area_preview( G.akyrs_lose, nil, {
        override = true,
        w = 1,
        h = 0.9,
        ml = 0,
        mb = 0.5,
        scale = 0.8,
        cards = {c},
        type = "akyrs_credits",
    })
    
    return {
        {n=G.UIT.R, config={align = "cm", minh = 0.6}, nodes={
        {n=G.UIT.O, config={object = DynaText({string = localize{type ='name_text', key = center_key, set = center.set}, colours = {G.C.WHITE},shadow = true, float = true,maxw = 2.2, scale = 0.45})}}
        }},
        {n=G.UIT.R, config={align = "cm", padding = 0.1}, nodes={area}
        },
    }, label
end

function AKYRS.add_custom_cashout_rows(dollars, pitch)
    local cloud_cards = AKYRS.filter_table(G.playing_cards, function (cd,i,a)
        return SMODS.has_enhancement(cd,"m_akyrs_cloud_card")
    end, true, true)
    if #cloud_cards > 0 then
        local is_cloudy = AKYRS.is_scenario_active("sc_akyrs_cloudy")
        local mony =  (#cloud_cards * (is_cloudy and 3 or 1))
	    add_round_eval_row(
            { 
                name = 'custom_akyrs_cloud_add', 
                dollars = mony,
                pitch = 0.95,
                bonus = true,
                text_scale = 0.5,
                text = localize("k_akyrs_cloud_card_tally"..(is_cloudy and "_buffed" or "")),
                text_colour = G.C.BLUE,
            })
        dollars = dollars + mony
    end
    if G.GAME.akyrs_payouts_multiplier and G.GAME.akyrs_payouts_multiplier ~= 1 then
	    add_round_eval_row(
            { 
                name = 'custom_akyrs_payouts_mult', 
                dollars = (dollars * (G.GAME.akyrs_payouts_multiplier - 1)),
                pitch = 0.95,
                bonus = true,
                text_scale = 0.5,
                text = localize({type = "variable", key = "k_akyrs_payout_multiplier", vars = { G.GAME.akyrs_payouts_multiplier }}),
                text_colour = G.C.MONEY,
            })
        dollars = dollars * G.GAME.akyrs_payouts_multiplier
    end
    return dollars
end


function AKYRS.mod_cards_scoring(cards_table, context)
    local returnval = {}
    for _, c in ipairs(cards_table) do
        returnval[#returnval+1] = c
    end
    local telepathies = SMODS.find_card("j_akyrs_telepathy")
    if #telepathies >= 1 and (context.cardarea == G.hand) then
        --print(returnval)
        local discards_count = #G.discard.cards
        if discards_count then
            for i = 1, math.min(5 * #telepathies, discards_count) do
                returnval[#returnval+1] = G.discard.cards[#G.discard.cards + 1 - i]
            end
        end
    end
    local tetorises = SMODS.find_card("j_akyrs_tetoris")
    if #tetorises >= 1 and (context.cardarea == G.play) then
        local reverse = true
        for i = 1, #tetorises do
            if reverse then
                for i = #cards_table, 1, -1 do
                    if SMODS.in_scoring(cards_table[i], context.scoring_hand) then
                        returnval[#returnval+1] = cards_table[i]
                    end
                end
            else
                for _, c in ipairs(cards_table) do
                    if SMODS.in_scoring(c, context.scoring_hand) then
                        returnval[#returnval+1] = c
                    end
                end
            end 
            reverse = not reverse
        end
    end
    return returnval
end
function AKYRS.mod_joker_type_scoring(tbl_o_ca, _context)
    if AKYRS.RISK_BACKFIRE_REVERSE then
        -- TODO: i have given up smods is jank i need to somehow reverse scoring order while still maintaining it in G.jokers
        local tbl = AKYRS.map(tbl_o_ca, function (cardar, index)
            if cardar == G.jokers and G.jokers.cards then
                if not AKYRS.RISK_BACKFIRE_CARDAREA then
                    table.sort(G.jokers.cards, function (a, b)
                        return a.T.x > b.T.x
                    end) 
                    AKYRS.RISK_BACKFIRE_CARDAREA = true
                end
                return G.jokers
            end
            return cardar
        end, true)
        return tbl
    end
    return tbl_o_ca
end

function AKYRS.create_shop_ui_key(shop_key)
    G[shop_key] = G[shop_key] or UIBox{
        definition = AKYRS.dyn_container_maker({
            AKYRS.close_button_prefab(shop_key),
            AKYRS.ShopPages[shop_key]:create_ui()}),
        config = {align='tmi', offset = {x=0,y=G.ROOM.T.y+11},major = G.hand, bond = 'Weak'}
    }
end

function AKYRS.shop_hooks(dt)
    -- automatically create shops as i add them
    for _, shop_key in ipairs(AKYRS.ShopPages_Buffer) do
        if AKYRS.ShopPages[shop_key]:is_enabled() then
            AKYRS.create_shop_ui_key(shop_key)
        end
    end
    if G.GAME.akyrs_should_slide_open_first_shop and G.GAME.round == 1 then
        G.FUNCS.akyrs_shift_hud(true)
    end
end

function AKYRS.end_shop_hooks(dt)
    for _, shop_key in ipairs(AKYRS.ShopPages_Buffer) do
        if G[shop_key] then
            G[shop_key]:remove()
            G[shop_key] = nil
        end
    end
    G.FUNCS.akyrs_shift_hud(false)
    G.GAME.akyrs_free_shops = math.max(0, G.GAME.akyrs_free_shops - 1)
    if G.AKYRS_SHOP_OVERLAY then G.AKYRS_SHOP_OVERLAY:remove() G.AKYRS_SHOP_OVERLAY = nil end
end

function AKYRS.deal_with_leftover_uis(self) -- game
    G.AKYRS_ACTIVE_SHOP = nil
    for _, shop_key in ipairs(AKYRS.ShopPages_Buffer) do
        if G[shop_key] then
            G[shop_key]:remove()
            G[shop_key] = nil
        end
    end
end

function AKYRS.cards_being_destroyed(card)
    if card.akyrs_enchantments then
        if #card.akyrs_enchantments > 0 then
            local unbreaking = AKYRS.filter_table(card.akyrs_enchantments, function (en, i)
                return en[1] == "ench_akyrs_unbreaking"
            end, true, true)
            local max_ub = 0
            for i, j in ipairs(unbreaking) do
                if j[2] > max_ub then max_ub = j[2] end
            end
            if max_ub > 0 then
                local result = SMODS.pseudorandom_probability(card, "akyrs_ench_unbreaking", max_ub * 25, 100, nil, true)
                if result then
                    local card = SMODS.copy_card(card, { strip_edition = true})
                end
            end
        end
    end
end

AKYRS.can_card_be_used = function (card)
    if not AKYRS.is_in_typical_area(card.area) and not card.akyrs_parent then return false end
    if card.config.center.akyrs_joker_use_btn then
        return true
    end
    return false
    
end

AKYRS.full_hand_recalc = function ()
    return next(SMODS.find_card("j_akyrs_liar_dancer")) or G.GAME.akyrs_character_stickers_enabled
end

AKYRS.should_tick_down = function ()
    return #G.E_MANAGER.queues.base <= 5
end

function AKYRS.spawn_shop_items()
    local bet_key = SMODS.poll_object{ type = "Bet" }
    if not G.GAME.akyrs_strange_sequence then
        if bet_key ~= 'j_joker' then -- is pool is empty or something idk i added this because this might spawn jimbo with superrogue so
            SMODS.add_voucher_to_shop(bet_key)
        end
    end
    SMODS.calculate_context({ akyrs_shop_spawn_item = true })
end

function AKYRS.should_use_default_blind_handler()
    return AKYRS.is_mod_loaded("Cryptid")
end

function AKYRS.cannot_be_rerolled_away(c)
    return c.ability.akyrs_locked
end

function AKYRS.prefer_original_for_redemption(c)
    return c and c.ability.set == "Bet"
end

function AKYRS.should_render_deck_preview()
    return G.GAME.akyrs_vision_enabled
end

function AKYRS.booster_normal_routine()
    return AKYRS.is_mod_loaded('Spectrallib') or AKYRS.is_mod_loaded('Cryptid') 
end


function AKYRS.boss_music()
    if G.GAME and G.STAGE == G.STAGES.RUN and G.GAME.round_resets and G.GAME.round_resets.blind_choices and G.GAME.round_resets.blind_choices.Boss then
        local blind = G.P_BLINDS[G.GAME.round_resets.blind_choices.Boss] or {}
        return (blind.debuff or {}).akyrs_blind_difficulty
    end
    return AKYRS.debug_opts.boss_music 
end


function AKYRS.custom_music_modulation(dt)
    if G.GAME.akyrs_strange_sequence then
        return (G.PITCH_MOD or 1)*(1 - dt) + dt*(11/(10 + (G.GAME.akyrs_strange_sequence_modulate or 1)))
    end
end

function AKYRS.get_enchantment_value(card, ench_obj)
    -- if card then return value end
    -- i gave up using calculate context because it was causing infinite loop so for now here it is
    local level = ench_obj[2]
    --print('premod',ench_obj[1], level)
    local ench_center = AKYRS.Enchantments[ench_obj[1]]
    if ench_center.can_overlevel_by <= 0 then return level end
    if card.area and card.area.cards then
        local i = AKYRS.find_index(card.area.cards, card)
        if i then
            local prevc = card.area.cards[i - 1]
            if prevc then
                level = level + (AKYRS.get_max_level_enchantments_for(prevc, 'ench_akyrs_power') or 0)
            end
            local nextc = card.area.cards[i + 1]
            if nextc then
                level = level + (AKYRS.get_max_level_enchantments_for(nextc, 'ench_akyrs_power') or 0)
            end
        end
    end
    --print('postmod',ench_obj[1], level)
    
    return math.min(level, ench_center.max_level + ench_center.can_overlevel_by or 0)
end


function AKYRS.get_assist_config( key, default )
    if AKYRS.is_mp() then return default end
    if (G.STAGE == G.STAGES.MAIN_MENU and AKYRS.config.enable_assist_options) or (G.STAGE == G.STAGES.RUN and G.GAME.akyrs_assist_enabled) then
        local conf_table = G.STAGE == G.STAGES.RUN and G.GAME.akyrs_assist_options or AKYRS.config.assist_options
        return conf_table[key] or default
    end
    return default
end
function AKYRS.get_scenario_ability(scenario_center)
    local ab = copy_table(scenario_center)
    
    return ab
end

function AKYRS.blind_choice_icon_change(blind_choice, args)
    args = args or {}
    if G.GAME.akyrs_risk_prelude_steps and G.GAME.akyrs_risk_prelude_steps > 0 and (blind_choice.config.boss) then
        local showdown = not (blind_choice.config.boss.min <= math.max(1, G.GAME.round_resets.ante) and ((math.max(1, G.GAME.round_resets.ante))%G.GAME.win_ante ~= 0 or G.GAME.round_resets.ante < 2))
        local new_blind = SMODS.create_sprite(0,0, 0.8, 0.8, SMODS.get_atlas('akyrs_ptaBlinds'), { x = 0, y = 2 }) 
        ---@type AnimatedSprite
        blind_choice.animation = blind_choice.animation
        if args.set_blind then
            if not blind_choice.blind_obj.akyrs_casted_blind then
                new_blind:define_draw_steps({
                    {shader = 'dissolve', shadow_height = 0.05},
                    {shader = 'dissolve'}
                })
                new_blind:set_role({
                            role_type = 'Minor', draw_major = G.GAME.blind.children.animatedSprite , major = G.GAME.blind.children.animatedSprite,
                            offset = { x = 0.8, y = 0.8 },
                        }) 
                G.GAME.blind.children[#G.GAME.blind.children+1] = new_blind
                new_blind.parent = G.GAME.blind.children.animatedSprite 
            end
        else
            local totarget = blind_choice.blind_obj or blind_choice.animation
            new_blind:define_draw_steps({
                {shader = 'dissolve', shadow_height = 0.05},
                {shader = 'dissolve'}
            })
            new_blind:set_role({
                role_type = 'Minor', draw_major = blind_choice.animation, major = blind_choice.animation,
                offset = { x = 0.8, y = 0.8 },
            })
            totarget.children[#totarget.children+1] = new_blind
            new_blind.parent = blind_choice.animation
        end
    end
    if G.GAME.akyrs_pta_cast_blinds and (blind_choice.config.boss) then
        for i, v in ipairs(G.GAME.akyrs_pta_cast_blinds) do
            local blcfg = G.P_BLINDS[v]
            local new_blind = SMODS.create_sprite(0,0, 0.5, 0.5, SMODS.get_atlas(blcfg.atlas) or 'blind_chips', blcfg.pos) 
            local distance_from_blind = args.set_blind and 1.1 or 0.8
            local pref_angle = ( 2 * math.pi ) / #G.GAME.akyrs_pta_cast_blinds * i + (math.pi / 2 * (#G.GAME.akyrs_pta_cast_blinds))
            local offset = {
                y = math.sin(pref_angle) * distance_from_blind + ( 0.7 - 0.25 + (args.set_blind and 0.05 or 0) ),
                x = math.cos(pref_angle) * distance_from_blind + ( 0.7 - 0.25 + (args.set_blind and 0.05 or 0) ),
            }
            new_blind.states.collide.can = true
            new_blind.hover = function(self)
                if not G.CONTROLLER.dragging.target or G.CONTROLLER.using_touch then
                    if not new_blind.hovering and new_blind.states.visible then
                        new_blind.hovering = true
                        new_blind.hover_tilt = 3
                        new_blind:juice_up(0.05, 0.02)
                        play_sound('chips1', math.random() * 0.1 + 0.55, 0.12)
                        if true then
                            new_blind.config.h_popup = create_UIBox_blind_popup(blcfg, true)
                            new_blind.config.h_popup_config = {
                                major = self.children.focused_ui or new_blind, parent = new_blind,
                                align = args.set_blind and "br" or "bmi",
                                xy_bond = 'Strong',
                                r_bond = 'Weak',
                                wh_bond = 'Weak',
                                offset = args.set_blind and {
                                    x = 0.1, y = -0.9,
                                } or {
                                    x = 0, y = -0.8,
                                }
                            }
                        end
                        Node.hover(new_blind)
                    end
                end
            end
            new_blind.stop_hover = function()
                new_blind.hovering = false; Node.stop_hover(new_blind); new_blind.hover_tilt = 0
            end
            if args.set_blind then
                if not blind_choice.blind_obj.akyrs_casted_blind then
                    new_blind:define_draw_steps({
                        {shader = 'dissolve', shadow_height = 0.05},
                        {shader = 'dissolve'}
                    })
                    new_blind:set_role({
                                role_type = 'Minor', draw_major = G.GAME.blind.children.animatedSprite , major = G.GAME.blind.children.animatedSprite,
                                offset = offset,
                            }) 
                    G.GAME.blind.children[#G.GAME.blind.children+1] = new_blind
                    new_blind.parent = G.GAME.blind.children.animatedSprite 
                end
            else
                local totarget = blind_choice.blind_obj or blind_choice.animation
                new_blind:define_draw_steps({
                    {shader = 'dissolve', shadow_height = 0.05},
                    {shader = 'dissolve'}
                })
                new_blind:set_role({
                    role_type = 'Minor', draw_major = blind_choice.animation, major = blind_choice.animation,
                    offset = offset,
                })
                totarget.children[#totarget.children+1] = new_blind
                new_blind.parent = blind_choice.animation
            end
        end
    end
    return blind_choice
end