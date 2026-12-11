local caSave = CardArea.save
function CardArea:save(cardAreaTable)
    if G.GAME.akyrs_any_drag and cardAreaTable then
        cardAreaTable.akyrs_drag_to_target_save = self.states.collide.can
    end
    return caSave(self,cardAreaTable)
end
local caLoad = CardArea.load
function CardArea:load(cardAreaTable)
    
    if G.GAME.akyrs_any_drag and cardAreaTable then
        self.states.collide.can = cardAreaTable.akyrs_drag_to_target_save
    end
    return caLoad(self,cardAreaTable)
end
local v_scu = set_consumeable_usage
function set_consumeable_usage(card)
    

    return v_scu(card)
end


function Card:akyrs_flip_y()
    if self.facing == 'front' then 
        self.flipping = 'akyrs_f2b_y'
        self.facing='back'
        self.pinch.y = true
    elseif self.facing == 'back' then
        self.ability.wheel_flipped = nil
        self.flipping = 'akyrs_b2f_y'
        self.facing='front'
        self.pinch.y = true
    end
end
-- basically function get_front_spriteinfo(_front) returns pos n shit
AKYRS.sprite_info_override = function (_center,_front, card, orig_a, orig_p, cardargs)
    --if not _center or not _front then return end
    --print(card.config.center_key,_front.suit,_front.value)
    _center = _center or card.config.center
    _front = _front or card.base
    if card and card.ability and card.ability.akyrs_special_card_type == "suit" then
        return AKYRS.suit_to_atlas(_front.suit, card)
    end
    if card and card.ability and card.ability.akyrs_special_card_type == "rank" then
        return AKYRS.rank_to_atlas(_front.value, card)
    end

    return orig_a, orig_p
end


AKYRS.should_playing_card_loc_hooks = function (_c, card)
    if not _c or not card then return false end
    --print(_c)
    return not not card.ability.akyrs_special_card_type
end

AKYRS.playing_card_loc_hooks = function (_c,full_UI_table,specific_vars,card)
    if card and card.ability and card.ability.akyrs_special_card_type == "rank" then
        localize{type = 'other', key = 'akyrs_playing_card_rank', set = 'Other', nodes = full_UI_table.name, vars = {localize(specific_vars.value, 'ranks'), localize(specific_vars.suit, 'suits_plural'), colours = {specific_vars.colour}}}
    end
    if card and card.ability and card.ability.akyrs_special_card_type == "suit" then
        localize{type = 'other', key = 'akyrs_playing_card_suit', set = 'Other', nodes = full_UI_table.name, vars = {localize(specific_vars.value, 'ranks'), localize(specific_vars.suit, 'suits_plural'), colours = {specific_vars.colour}}}
    end
end

AKYRS.should_score_chips = function (_c, card)
    --print(_c)
    if card.is_null 
    -- add your score chip condition here idk
    then return false end
    if card.ability.akyrs_special_card_type == "suit" then
        return false
    end
    return true
end

function AKYRS.nada(...) return ... end

AKYRS.mod_card_displays = function(_c,card,desc_nodes,specific_vars, full_UI_table)
    if card and card.ability and card.ability.akyrs_special_card_type == "rank" then
        localize{type = 'other', key = 'akyrs_no_suit', nodes = desc_nodes}
    end
    if card and card.ability and card.ability.akyrs_special_card_type == "suit" then
        localize{type = 'other', key = 'akyrs_no_rank', nodes = desc_nodes}
    end
    --print(full_UI_table)
    local scl = 0.32*(G.F_MOBILE_UI and 1.5 or 1)
    if _c.akyrs_applicable_hands and SMODS.Attributes[_c.akyrs_applicable_hands] then
        local new_infos = AKYRS.text_prefabinator(AKYRS.loc_to_lines({
            keys_table = (AKYRS.debug_opts.show_all_hands and AKYRS.nada or AKYRS.hands_filter_visible)(SMODS.Attributes[_c.akyrs_applicable_hands].keys),
            misc_category = "poker_hands",
        }), G.C.UI.TEXT_DARK)
        new_infos.name = localize(_c.akyrs_hand_set or 'k_akyrs_multi_hand_upgrade_tooltip')
        new_infos.name_styled = AKYRS.text_prefab{ text = localize(_c.akyrs_hand_set or 'k_akyrs_multi_hand_upgrade_tooltip'), scale = scl, uit = G.UIT.R, no_shadow = true }
        full_UI_table.info[#full_UI_table.info+1] = new_infos
    end
end


local cardSetSpriteHook = Card.set_sprites
function Card:set_sprites(_c,_f)
    local x = cardSetSpriteHook(self,_c,_f)
    _c = _c or self.config.center
    if _c and AKYRS.should_conceal_card(self, _c) then
        for key, spriters in pairs(self.children) do
            if self.children[key] and key ~= "center" and key ~= "shadow" and key ~= "back" and key ~= "front" then
                if spriters.atlas then
                    spriters.atlas = G.ASSET_ATLAS["akyrs_blank"]
                    spriters:set_sprite_pos({ x = 0, y = 0})
                end
            elseif key == "center" then
                spriters.atlas = G.ASSET_ATLAS["akyrs_eggymariHatenaSprite"]
                spriters.scale.x = 71
                spriters.scale.y = 95
                spriters.T.w = G.CARD_W
                spriters.T.h = G.CARD_H
                spriters:set_sprite_pos({ x = 0, y = 0})
            end
        end
    end
    --[[
    if self.seal == "akyrs_twin" and self.akyrs_copying_joker then
        cardSetSpriteHook(self, akyrs_copying_joker.config.center)
    end
    ]]
    if AKYRS.should_draw_letter(self) then
        if self:get_letter_with_pretend() then
            local letters = AKYRS.word_splitter(self:get_letter_with_pretend())
            if self.akyrs_letter and type(self.akyrs_letter) == "table" then
                for _,lt in ipairs(self.akyrs_letter) do
                    lt:remove()
                end
                self.akyrs_letter = nil
            end
            for i = #letters, 1, -1 do
                local letter_to_render = letters[i]
                local _atlas, _pos = AKYRS.get_sprite_for_letter(self,letter_to_render)
                if _atlas and _pos then
                    self.akyrs_letter = self.akyrs_letter or {}
                    if self.akyrs_letter[i] then self.akyrs_letter[i]:remove() end
                    self.akyrs_letter[i] = Sprite(self.T.x, self.T.y, self.T.w, self.T.h, _atlas, _pos)
                    self.akyrs_letter[i].states.hover = self.states.hover
                    self.akyrs_letter[i].states.click = self.states.click
                    self.akyrs_letter[i].states.drag = self.states.drag
                    self.akyrs_letter[i].states.collide.can = false
                    local maj = self.akyrs_letter[i + 1] or self
                    self.akyrs_letter[i]:set_role({role_type = "Minor", major = maj, draw_major = maj, xy_bond = "Strong", r_bond = "Strong"})
                end
            end
        end
    end
    if self.akyrs_card_sprites then
        self.T.w = self.akyrs_card_sprites.w
        self.T.h = self.akyrs_card_sprites.h
        self.children.center.T.w = self.akyrs_card_sprites.w
        self.children.center.T.h = self.akyrs_card_sprites.h
        self.children.center.atlas = SMODS.get_atlas(self.akyrs_card_sprites.atlas)
        self.children.center:set_sprite_pos(self.akyrs_card_sprites.pos)
    end
    return x
end


local gen_voucher_key_hook = get_next_voucher_key
function get_next_voucher_key(tag)
    local x = gen_voucher_key_hook(tag)
    if x then
        G.GAME.akyrs_list_of_generated_but_not_redeemed_vouchers = G.GAME.akyrs_list_of_generated_but_not_redeemed_vouchers or {}
        G.GAME.akyrs_generated_but_not_redeemed_vouchers_check = G.GAME.akyrs_generated_but_not_redeemed_vouchers_check or {}
        G.GAME.akyrs_generated_but_not_redeemed_vouchers_check[x] = true
        table.insert(G.GAME.akyrs_list_of_generated_but_not_redeemed_vouchers,x)
        AKYRS.remove_dupes(G.GAME.akyrs_list_of_generated_but_not_redeemed_vouchers)
    end
    return x
end

local get_next_vouchers_hook = SMODS.get_next_vouchers
function SMODS.get_next_vouchers(vouchers)
    local v = get_next_vouchers_hook(vouchers)
    if v and #v > 0 then
        for _,x in ipairs(v) do
            G.GAME.akyrs_list_of_generated_but_not_redeemed_vouchers = G.GAME.akyrs_list_of_generated_but_not_redeemed_vouchers or {}
            G.GAME.akyrs_generated_but_not_redeemed_vouchers_check = G.GAME.akyrs_generated_but_not_redeemed_vouchers_check or {}
            G.GAME.akyrs_generated_but_not_redeemed_vouchers_check[x] = true
            table.insert(G.GAME.akyrs_list_of_generated_but_not_redeemed_vouchers,x)
        end
        AKYRS.remove_dupes(G.GAME.akyrs_list_of_generated_but_not_redeemed_vouchers)

    end
    return v
end

-- remove redeemed voucher from the pool of possible pool
local cardRedeem = Card.redeem
function Card:redeem()
    local x = {cardRedeem(self)}
    
    if self.ability.set == "Voucher" then
        G.GAME.akyrs_list_of_generated_but_not_redeemed_vouchers = G.GAME.akyrs_list_of_generated_but_not_redeemed_vouchers or {}
        G.GAME.akyrs_generated_but_not_redeemed_vouchers_check = G.GAME.akyrs_generated_but_not_redeemed_vouchers_check or {}
        if self.akyrs_from_fomo then G.GAME.current_round.voucher.spawn[G.GAME.current_round.voucher[1]] = false end

        G.GAME.akyrs_generated_but_not_redeemed_vouchers_check[self.config.center_key] = nil
        AKYRS.remove_value_from_table(G.GAME.akyrs_list_of_generated_but_not_redeemed_vouchers,self.config.center_key)
        AKYRS.trigger_tldr_conditions("redeemed_voucher")

    end
    if self.ability.set == "Bet" then
        stop_use()
        if not self.config.center.discovered then
            discover_card(self.config.center)
        end
        discover_card(self)
        local key = self.config.center.key
        self.akyrs_temp_T = self.T
        table.insert(G.GAME.akyrs_redeemed_bets, key)
        G.GAME.akyrs_redeemed_bet_key_table[key] = (G.GAME.akyrs_redeemed_bet_key_table[key] or 0) + 1

        self.states.hover.can = false
        local top_dynatext = nil
        local bot_dynatext = nil
        
        G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.4, func = function()
                top_dynatext = DynaText({string = localize{type = 'name_text', set = self.config.center.set, key = self.config.center.key}, colours = {G.C.WHITE}, rotate = 1,shadow = true, bump = true,float=true, scale = 0.9, pop_in = 0.6/G.SPEEDFACTOR, pop_in_rate = 1.5*G.SPEEDFACTOR})
                bot_dynatext = DynaText({string = localize('k_redeemed_ex'), colours = {G.C.WHITE}, rotate = 2,shadow = true, bump = true,float=true, scale = 0.9, pop_in = 1.4/G.SPEEDFACTOR, pop_in_rate = 1.5*G.SPEEDFACTOR, pitch_shift = 0.25})
                self:juice_up(0.3, 0.5)
                play_sound('card1')
                play_sound('coin1')
                self.children.top_disp = UIBox{
                    definition =    {n=G.UIT.ROOT, config = {align = 'tm', r = 0.15, colour = G.C.CLEAR, padding = 0.15}, nodes={
                                        {n=G.UIT.O, config={object = top_dynatext}}
                                    }},
                    config = {align="tm", offset = {x=0,y=0},parent = self}
                }
                self.children.bot_disp = UIBox{
                        definition =    {n=G.UIT.ROOT, config = {align = 'tm', r = 0.15, colour = G.C.CLEAR, padding = 0.15}, nodes={
                                            {n=G.UIT.O, config={object = bot_dynatext}}
                                        }},
                        config = {align="bm", offset = {x=0,y=0},parent = self}
                    }
            return true end }))
        if self.cost ~= 0 then
            ease_dollars(-self.cost)
            inc_career_stat('c_shop_dollars_spent', self.cost)
        end
        set_voucher_usage(self)
        check_for_unlock({type = 'run_redeem'})
        --G.GAME.current_round.voucher = nil
        self:apply_to_run()

        delay(0.6)
        SMODS.calculate_context({buying_card = true, card = self})
        G.E_MANAGER:add_event(Event({trigger = 'after', delay = 2.6, func = function()
            top_dynatext:pop_out(4)
            bot_dynatext:pop_out(4)
            return true end }))
        
        G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.5, func = function()
            self.children.top_disp:remove()
            self.children.top_disp = nil
            self.children.bot_disp:remove()
            self.children.bot_disp = nil
            self:start_dissolve()
            G.GAME.used_jokers[key] = nil
            AKYRS.simple_event_add(
                function ()
                    AKYRS.force_save()
                    return true
                end, 0
            )
        return true end }))
        
    end
    return unpack(x)
end

AKYRS.hand_display_mod = function(hand,text,disp_text,poker_hands)
    if not hand then return end
    local are_pure = true
    for _,c in ipairs(hand) do
        if not c.ability.akyrs_special_card_type and not (SMODS.has_no_rank(c) and SMODS.has_no_suit(c)) then
            are_pure = false
            break
        end
    end
    if are_pure and #hand > 0 then
        G.GAME.akyrs_pure_hand_modifier = G.GAME.akyrs_pure_hand_modifier or { multiplier = 2, power = 1, level = 1, played = 0 }
        -- what the fuck balatro why is this tostring function essential to it working????
        local _ = tostring(rawget(G.GAME.hands[text], "mult") or 1)
        local _2 = tostring(rawget(G.GAME.hands[text], "chips") or 1)
        local pre_mult = rawget(G.GAME.hands[text], "mult") or 1
        local pre_chips = rawget(G.GAME.hands[text], "chips") or 1
        --print(rawget(G.GAME.hands[text], "mult"))
        local hm = G.GAME.akyrs_pure_hand_modifier
        local final_mult, final_chips
        if Cryptid and Cryptid.ascend then 
            pre_mult = Cryptid.ascend(pre_mult)
            pre_chips = Cryptid.ascend(pre_chips)
        end
        if Talisman and type(hm) == "table" and type(to_big(hm.multiplier)) == "table" then
            hm.multiplier = to_big(hm.multiplier)
            hm.power = to_big(hm.power)
            pre_mult = to_big(pre_mult)
            pre_chips = to_big(pre_chips)
            -- i fucking hate this
            local _,_2 = tostring(pre_mult),tostring(pre_chips)
            final_mult = pre_mult * to_big(hm.multiplier):pow(hm.power)
            final_chips = pre_chips * to_big(hm.multiplier):pow(hm.power)
        else
            final_mult = pre_mult * hm.multiplier ^ hm.power
            final_chips = pre_chips * hm.multiplier ^ hm.power
        end
        local m_d = "+"..tostring(final_mult-pre_mult)..""
        local h_d = "+"..tostring(final_chips-pre_chips)..""
        local m = final_mult
        local h = final_chips
        local hand_name = localize{ type = "variable", key = "k_akyrs_pure", vars = {disp_text}}
        update_hand_text({immediate = true, nopulse = true, delay = 0}, {handname=hand_name, level=G.GAME.hands[text].level, mult = m_d, chips = h_d, StatusText = true})
        update_hand_text({immediate = nil, nopulse = true, delay = 0}, {handname=hand_name, level=G.GAME.hands[text].level .."×"..tostring(hm.level), mult = m, chips = h})
        
        return true
    end
end
AKYRS.base_cm_mod = function(hand,poker_info,b_chip,b_mult,already_ran)
    if not hand then return end
    local are_pure = true
    for _,c in ipairs(hand) do
        if not c.ability.akyrs_special_card_type and not (SMODS.has_no_rank(c) or SMODS.has_no_suit(c)) then
            are_pure = false
            break
        end
    end
    if are_pure and #hand > 0 then
        for _,c in ipairs(hand) do
            c:set_debuff(false)
        end
        local text = poker_info[1]
        G.GAME.akyrs_pure_unlocked = true
        G.GAME.akyrs_pure_hand_modifier = G.GAME.akyrs_pure_hand_modifier or { multiplier = 2, power = 1, level = 1, played = 0 }
        -- this function runs twice so
        G.GAME.akyrs_pure_hand_modifier.played = (G.GAME.akyrs_pure_hand_modifier.played or 0) + (already_ran and 0 or 1)
        local hand_vals = {
            mult = b_mult,
            chips = b_chip,
        }
        -- what the fuck balatro why is this tostring function essential to it working????
        local _ = tostring(rawget(hand_vals, "mult") or 1)
        local _2 = tostring(rawget(hand_vals, "chips") or 1)
        local pre_mult = rawget(hand_vals, "mult") or 1
        local pre_chips = rawget(hand_vals, "chips") or 1
        --print(rawget(G.GAME.hands[text], "mult"))
        local hm = G.GAME.akyrs_pure_hand_modifier
        local final_mult, final_chips
        if Talisman and type(hm) == "table" and type(to_big(hm.multiplier)) == "table" then
            hm.multiplier = to_big(hm.multiplier)
            hm.power = to_big(hm.power)
            pre_mult = to_big(pre_mult)
            pre_chips = to_big(pre_chips)
            -- i fucking hate this
            local _,_2 = tostring(pre_mult),tostring(pre_chips)
            final_mult = pre_mult * to_big(hm.multiplier):pow(hm.power)
            final_chips = pre_chips * to_big(hm.multiplier):pow(hm.power)
        else
            final_mult = pre_mult * hm.multiplier ^ hm.power
            final_chips = pre_chips * hm.multiplier ^ hm.power
        end
        local hand_name = localize{ type = "variable", key = "k_akyrs_pure", vars = {poker_info[2]}}
        mult = mod_mult(final_mult)
        hand_chips = mod_chips(final_chips)
        update_hand_text({delay = 0, immediate = true}, {handname= not already_ran and hand_name, chips = hand_chips, mult = mult})
        return true
    end
end

local smods_eternal = SMODS.is_eternal
function SMODS.is_eternal(card,trigger)
    if card and type(card) == "table" then
        if card.ability.akyrs_sigma or card.ability.akyrs_stay_sigma then
            return true
        end
        if card.ability.akyrs_attention then
            return true
        end
    end
    return smods_eternal(card,trigger)
end

local cardarea_sort = CardArea.sort
function CardArea:sort(method)
    if G.GAME and G.GAME.akyrs_character_stickers_enabled and not method then
        self.config.sort = ""
        return cardarea_sort(self,self.config.sort)
    end
    return cardarea_sort(self,method)
end

local func_bfs = G.FUNCS.buy_from_shop

G.FUNCS.buy_from_shop = function (e)
    local c1 = e.config.ref_table
    if c1.config.center_key == "j_akyrs_blue_portal" and not AKYRS.has_room(G.jokers, c1, 1) then
        --print("!!!!")
        alert_no_space(c1,G.jokers)
        e.disable_button = nil
        return false
    else
        return func_bfs(e)
    end
end

local card_click = Card.click
function Card:click()
    if G.AKYRS_LOCK_CARD_SELECTION and not G.OVERLAY_MENU then
        return
    end
    if self.akyrs_double_click_wait and self.akyrs_double_click_wait > 0 and G.AKYRS_LAST_CLICKED == self and self.facing == "front" then
        --self.following_cards = nil
        --print("double click detected")
        --self:akyrs_calculate_following_cards()
        --AKYRS.SOL.klondike_quick_stack(self)
        self:akyrs_double_click()
        G.AKYRS_LAST_CLICKED = nil
        self.akyrs_double_click_wait = 0
    else
        G.AKYRS_LAST_CLICKED = self
        self.akyrs_double_click_wait = 0.2 * G.SETTINGS.GAMESPEED
    end
    return card_click(self)
end

function Card:akyrs_double_click()
    --print("double click detected") 
    if self.config and self.config.center and self.area then
        if SMODS.has_enhancement(self,"m_akyrs_canopy_card") and self.ability.extras.akyrs_can_downrank and self.area == G.hand and G.STATE ~= G.STATES.HAND_PLAYED then
            self.ability.extras.akyrs_can_downrank = false
            AKYRS.do_things_to_card({self}, function (card, index)
                card = SMODS.modify_rank(card, -1)
            end)
        end
        if not G.GAME.akyrs_flora_deck_activated and G.GAME.akyrs_floral_deck and self.playing_card and not G.SETTINGS.paused then
            G.GAME.akyrs_flora_deck_activated = true
            AKYRS.do_things_to_card({self}, function (card, index)
                card = SMODS.modify_rank(card, -1)
            end)
        end
    end

end

AKYRS.should_conceal_card = function(card, center)
    if not card and center then return G.GAME.akyrs_hatena_everything end
    if not card then return G.GAME.akyrs_hatena_deck or G.GAME.akyrs_hatena_everything end
    local config = (card.config and card.config.center or center)
    return (G.GAME.akyrs_hatena_deck and config.set == "Joker") or (G.GAME.akyrs_hatena_everything) or (card.ability and card.ability.akyrs_concealed)
end

function G.FUNCS.akyrs_use_snatch(e)
    e.config.ref_table.cost = 0
    G.FUNCS.use_card(e)
end

local create_card_for_shop_hook = create_card_for_shop
function create_card_for_shop(area)
    ---@type Card
    local card = create_card_for_shop_hook(area) 
    if G.GAME.starting_params.akyrs_down_deck then
        if card and card.ability.set == "Joker" then
            card.flipping = 'f2b'
            card.facing = "back"
            card.sprite_facing = "back"
            AKYRS.simple_event_add(function ()
                card.flipping = 'f2b'
                card.facing = "back"
                card.sprite_facing = "back"
                return true
            end,0, "akyrs_misc")
        end
    end
    return card
end

local ca_sort = CardArea.sort

function CardArea:sort(mezod)
    local x = ca_sort(self, mezod)
    self.config.sort = method or self.config.sort
    if self.config.sort == 'akyrs_alpha asc' then 
        table.sort(self.cards, function (a, b) return string.lower(a:get_letter_with_pretend()) == string.lower(b:get_letter_with_pretend()) and a:get_letter_with_pretend() < b:get_letter_with_pretend() or string.lower(a:get_letter_with_pretend()) < string.lower(b:get_letter_with_pretend()) end )
    elseif self.config.sort == 'akyrs_alpha desc' then 
        table.sort(self.cards, function (a, b) return string.lower(a:get_letter_with_pretend()) == string.lower(b:get_letter_with_pretend()) and a:get_letter_with_pretend() > b:get_letter_with_pretend() or string.lower(a:get_letter_with_pretend()) > string.lower(b:get_letter_with_pretend()) end )
    end
end

local createBTN = create_UIBox_buttons
function create_UIBox_buttons()
    local text_scale = 0.45
    local x = createBTN()
    if AKYRS.should_calculate_word() then
        table.insert(x.nodes[2].nodes[1].nodes[2].nodes,
        {n=G.UIT.C, config={align = "cm", minh = 0.7, minw = 0.9, padding = 0.1, r = 0.1, hover = true, colour =G.C.ORANGE, button = "akyrs_sort_alpha", shadow = true}, nodes={
            {n=G.UIT.T, config={text = localize('k_akyrs_alphabetically'), scale = text_scale*0.7, colour = G.C.UI.TEXT_LIGHT}}
        }})
    end
    return x
end

function G.FUNCS.akyrs_sort_alpha(e)
    G.hand:sort('akyrs_alpha asc')
    play_sound('paper1')
end


local ca2d = Card.add_to_deck
function Card:add_to_deck(frdb)
    SMODS.calculate_context({ akyrs_add_to_deck = true, card = self })
    local x = ca2d(self, frdb)
    AKYRS.check_8H_tldr()
    return x
end


local cuibt = create_UIBox_blind_tag
function create_UIBox_blind_tag(blind_choice, run_info)
    
    local extras = cuibt(blind_choice, run_info)
    local extras2 = AKYRS.mod_skip_box(blind_choice, run_info, extras)
    return extras2
end

function AKYRS.get_card_rotation(card)
    local x = card.akyrs_rot_force or 0
    if AKYRS.is_scenario_tag_active('sc_akyrs_mushroom') then
        x = x + math.sin(card.aiko_draw_delay * G.TIMERS.REAL / 7) * math.pi * 2 + card.aiko_draw_delay_2 * G.TIMERS.REAL * math.pi * 0.2
    end
    if next(SMODS.find_card('j_akyrs_tono_goranshin')) then
        x = x + math.sin(card.aiko_draw_delay_2 * 1.4 * G.TIMERS.REAL / 7) * math.pi * 2 + card.aiko_draw_delay * 0.8 * G.TIMERS.REAL * math.pi * 0.2
    end
    if G.SETTINGS.reduced_motion then
        x = x / 10
    end
    return x
end

function AKYRS.non_fanning_areas(ca)
    return ca == G.pack_cards
end

function AKYRS.rotate_cards(c, is_rapid_update)
    if AKYRS.get_card_rotation(c) and (not c.states.drag.is) and not c.akyrs_rotated then
        c.akyrs_T = c.T.r
        c.T.r = c.T.r + AKYRS.get_card_rotation(c)
        c.akyrs_rotated_times = (c.akyrs_rotated_times or 0) + 1
        c.akyrs_rotated = true
    end
end

function AKYRS.post_rotate_cards(c, is_rapid_update)
    if AKYRS.get_card_rotation(c) and c.akyrs_rotated then
        c.akyrs_rotated_times = (c.akyrs_rotated_times or 0) - 1
        if not AKYRS.non_fanning_areas(c.area) and c.area then
            c.akyrs_rotated = false
            c.T.r = c.T.r - (AKYRS.get_card_rotation(c) or 0) 
        end
    end
end

local tag_save = Tag.save
function Tag:save()
    local x = tag_save(self)
    x.akyrs_enabled = self.akyrs_enabled
    return x
end

local tag_load = Tag.load
function Tag:load(tag_savetable)
    local loaded = tag_load(self, tag_savetable)
    self.akyrs_enabled = tag_savetable.akyrs_enabled
    return loaded
end

local adtg = add_tag
function add_tag(tagg)
    local adtgrt = {adtg(tagg)}
    
    local steps = {
        {shader = 'dissolve', shadow_height = 0.05},
        {shader = 'dissolve' },
    }
    if not tagg.akyrs_enabled then
        steps[#steps+1] = {shader = 'akyrs_debuff_fix'}
    end
    tagg.tag_sprite:define_draw_steps(steps) 
    return unpack(adtgrt)
end

local ccrrc = calculate_reroll_cost
function calculate_reroll_cost(skip_increment)
    if AKYRS.is_scenario_tag_active("sc_akyrs_buffet") then
        G.GAME.current_round.reroll_cost = 0
        return
    end
    return ccrrc(skip_increment)
end


local csboost = G.FUNCS.can_skip_booster
G.FUNCS.can_skip_booster = function(e)
    local booster_card = SMODS.OPENED_BOOSTER
    if booster_card then
        if booster_card.config.center.akyrs_can_skip then
            if not booster_card.config.center:akyrs_can_skip(booster_card) then
                e.config.colour = G.C.UI.BACKGROUND_INACTIVE
                e.config.button = nil
                return
            end
        end
    end
    return csboost(e)
end

local setjkwinhook = set_joker_win
 function setjkwinhook()
    if G.GAME.akyrs_do_not_give_win_stickers then
        return
    end
    return setjkwinhook(e)
end

local mod_rank = SMODS.modify_rank
function SMODS.modify_rank(...)
    AKYRS.from_mod_rank = true
    local x = { mod_rank(...) }
    AKYRS.from_mod_rank = nil
    return unpack(x)
end

local change_base_ref = SMODS.change_base
function SMODS.change_base(card, suit, rank, manual_sprites)
    AKYRS.from_change_base = { card = card, suit = suit, rank = rank }
    local x = { change_base_ref(card, suit, rank, manual_sprites) }
    AKYRS.from_change_base = nil
    return unpack(x)
end

local change_suit_ref = Card.change_suit
function Card:change_suit(new_suit)
    AKYRS.from_change_base = { card = self, suit = new_suit, rank = nil }
    local x = { change_suit_ref(self, new_suit) }
    AKYRS.from_change_base = nil
    return unpack(x)
end

local getdefaultvars = SMODS.get_default_ability_vars
function SMODS.get_default_ability_vars(center, card, no_copy)
    local vars = getdefaultvars(center, card, no_copy)
    vars.akyrs_prob_mod = vars.akyrs_prob_mod or {}
    return vars
end