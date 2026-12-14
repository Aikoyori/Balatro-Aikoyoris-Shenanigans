-- this file focuses on PURE scoring/joker calculation hooks
function Card.aiko_trigger_external(card)
end

--[[
]]
local hookCalFx = SMODS.calculate_effect
AKYRS.repetable_fx_calc = function(effect, scored_card, from_edition, pre_jokers)
    local card = effect.card or scored_card
    if card and card.ability then
        if AKYRS.should_calculate_risks() and card.ability.set == 'Enhanced' then
            local n, d = 1, 1
            AKYRS.map(G.GAME.akyrs_risk_used, function (item, index)
                if item.key == 'c_akyrs_risk_stunted' and item.ability then
                    local n2, d2 = SMODS.get_probability_vars(item, item.ability.extras.n,item.ability.extras.d,'akyrs_risk_stunted_odds' )
                    -- example if it's 1 in 3 to NOT trigger and there are 2 of them
                    -- 1 * (1 - 1/3) = 2/3 chance it can activate
                    -- 2/3 * (1 - 1/3) = 4/9 chance
                    n = n * (d2 - n2)
                    d = d * d2
                end
            end)
            -- so n and d are chance it should still activate
            if pseudorandom('akyrs_risk_stunted_chance') > (n / d) then
                return hookCalFx({ message = localize("k_nope_ex"), colour = G.C.SECONDARY_SET.Risk,}, card, from_edition, pre_jokers)
            end
        end
    end
    if card and card.ability and card.ability.akyrs_oxidising and not effect.akyrs_ignore_copper_calculation and next(r) then
        local psrd = pseudorandom(pseudoseed("akyrs_oxidising_"..card.config.center_key))
        local compr
        if Talisman then compr = to_big(psrd) * to_big(4) > to_big(card.ability.akyrs_oxidising - 1) else compr = psrd * 4 > card.ability.akyrs_oxidising - 1 end
        if not compr then
            return hookCalFx({ message = localize("k_nope_ex"), colour = HEX("b74912"),}, card, from_edition, pre_jokers)
        end
    end
    local r = hookCalFx(effect, scored_card, from_edition, pre_jokers)
    return r
end
SMODS.calculate_effect = function(effect, scored_card, from_edition, pre_jokers)
    local r,x,b,c = AKYRS.repetable_fx_calc(effect, scored_card, from_edition, pre_jokers)
    local extratrigs = (scored_card and scored_card.ability and scored_card.ability.akyrs_card_extra_triggers) and scored_card.ability.akyrs_card_extra_triggers or 0
    extratrigs = extratrigs + (scored_card and scored_card.edition and scored_card.edition.akyrs_card_extra_triggers or 0)
    if extratrigs > 0 then
        for i = 1, extratrigs do
            --print("RE-actual-TRIGGERED")
            --[[
            G.E_MANAGER:add_event(Event(
            {trigger = 'before', 
            blocking = true, 
            blockable = true, 
            func = function () 
                scored_card:juice_up(0.1); 
                AKYRS.repetable_fx_calc(effect, scored_card, from_edition, pre_jokers)
                return true
            end}),'base')
            
            ]]
            scored_card:juice_up(0.1); 
            AKYRS.repetable_fx_calc(effect, scored_card, from_edition, pre_jokers)
        end
    end
    return r,x,b,c
end
--[[
local evalCardHook = eval_card
function eval_card(card,context)
    
    local r,s = evalCardHook(card,context)
    local extratrigs = card.ability and card.ability.akyrs_card_extra_triggers or 0
    extratrigs = extratrigs + (card.edition and card.edition.akyrs_card_extra_triggers or 0)
    if extratrigs > 0 then
        for i = 1, extratrigs do
            print("RE-actual-TRIGGERED")
            r,s = evalCardHook(card,context)
        end
    end
    return r,s
end
]]

--[[
local vanillaRanks = {"2","3","4","5","6","7","8","9","10","Jack","Queen","King","Ace"}
local prevRankMap = {"Ace","2","3","4","5","6","7","8","9","10","Jack","Queen","King"}
AKYRS.RanksPrevSet = {}
for j, k in ipairs(vanillaRanks) do
    AKYRS.RanksPrevSet[k] = SMODS.Ranks[k].prev
    local rankIsAlreadyInThere = false
    for i, v in ipairs(AKYRS.RanksPrevSet[k]) do
        if prevRankMap[i] == v then
            rankIsAlreadyInThere = true
        end
    end
    if not rankIsAlreadyInThere then
        SMODS.Rank:take_ownership(k,{
            prev = {
                unpack(AKYRS.RanksPrevSet[k]),
                prevRankMap[j]
            }
        }, true)
    end
end
]]

local get_blind_amount_hook = get_blind_amount
function get_blind_amount(ante)
    if AKYRS.is_mp() then
        ante = ante - #SMODS.find_card('j_akyrs_loser_girl')
    end
    local r = get_blind_amount_hook(ante)
    if G.GAME.akyrs_power_of_x_scaling then
        if Talisman then
            r = to_big(G.GAME.akyrs_power_of_x_scaling):pow(ante)*10
        else
            r = math.pow(G.GAME.akyrs_power_of_x_scaling,ante)*10
        end
    end
    if G.GAME.akyrs_random_scale then
        if Talisman then
            G.GAME.akyrs_blind_random = G.GAME.akyrs_blind_random or (r*(pseudorandom(pseudoseed("akyrs_random_scale"),to_number(G.GAME.akyrs_random_scale.min)*1000,to_number(G.GAME.akyrs_random_scale.max)*1000))/1000)
        else
            G.GAME.akyrs_blind_random = G.GAME.akyrs_blind_random or (r*(pseudorandom(pseudoseed("akyrs_random_scale"),G.GAME.akyrs_random_scale.min*1000,G.GAME.akyrs_random_scale.max*1000))/1000)
        end
        r = G.GAME.akyrs_blind_random
    end
    return r
end

-- taking over high card so it doesn't do the thing
local highcard_func = SMODS.PokerHands['High Card'].evaluate
SMODS.PokerHand:take_ownership("High Card",{
    evaluate = function (parts, hand)
        if not G.GAME.akyrs_mathematics_enabled then
            return highcard_func(parts,hand)
        end
        return {}
    end
})

-- if not G.GAME.akyrs_win_checked then
--     AKYRS.simple_event_add(
--         function ()
--             if not G.GAME.akyrs_win_checked and not AKYRS.is_mod_loaded("NotJustYet") then
--                 AKYRS.force_check_win({ force_draw = true})
--             end
--             return true
--         end, 0
--     )
-- end

local calc_indiv_fx = SMODS.calculate_individual_effect
SMODS.calculate_individual_effect = function(effect, scored_card, key, amount, from_edition)
        if key ~= 'scoring_value' then
            local flags = SMODS.calculate_context({ akyrs_mod_scoring_value = true, card = scored_card, scoring_key = key, scoring_value = amount })
            if flags and flags.scoring_value then
                amount = flags.scoring_value
            end
        end
        
        local aaa = {calc_indiv_fx(effect, scored_card, key, amount, from_edition)}
        --print(key,amount)

        if effect == 'akyrs_no_calculate' then
            G.GAME.akyrs_no_calculate = true
        end
        local real_card = effect.message_card or effect.juice_card or scored_card or effect.card or effect.focus
        --[[
        if real_card and real_card.akyrs_enchantments then
            if #real_card.akyrs_enchantments > 0 then
                local fire_aspect = AKYRS.filter_table(real_card.akyrs_enchantments, function (en, i)
                    return en[1] == "ench_akyrs_fire_aspect"
                end, true, true)
                local max_fa = 0
                for i, j in ipairs(fire_aspect) do
                    if j[2] > max_fa then max_fa = j[2] end
                end
                if max_fa > 0 then
                    SMODS.mod_score({ mult = max_fa * 0.02 + 1, card = real_card, effect = effect })
                end
            end
        end]]
    return unpack(aaa)
end

local smodgetprobvar = SMODS.get_probability_vars
function SMODS.get_probability_vars(trigger_obj, base_numerator, base_denominator, identifier, from_roll, non_modifiable)
    local n, d = smodgetprobvar(trigger_obj, base_numerator, base_denominator, identifier, from_roll, non_modifiable)
    if not non_modifiable then
        G.GAME.akyrs_prob_mod = G.GAME.akyrs_prob_mod or {}
        for _, mod in ipairs(G.GAME.akyrs_prob_mod) do
            if mod.n_add then
                n = n + mod.n_add
            end
            if mod.d_add then
                d = d + mod.d_add
            end
            if mod.n_mult then
                n = n * mod.n_mult
            end
            if mod.d_mult then
                n = n * mod.d_mult
            end
        end
    end
    if not non_modifiable and ((trigger_obj or {}).ability or {}).akyrs_prob_mod then
        local m = trigger_obj.ability.akyrs_prob_mod
        for _, mod in ipairs(m) do
            if mod.n_add then
                n = n + mod.n_add
            end
            if mod.d_add then
                d = d + mod.d_add
            end
            if mod.n_mult then
                n = n * mod.n_mult
            end
            if mod.d_mult then
                n = n * mod.d_mult
            end
        end
    end
    return n, d
end


local calcrep = SMODS.calculate_repetitions
SMODS.calculate_repetitions = function(card, context, reps)
    if G.GAME.blind and G.GAME.blind.debuff.akyrs_no_retriggers and not G.GAME.blind.disabled then
        return {}
    end
    if card.config.center.akyrs_no_retriggers then
        return {}
    end
	local reps = calcrep(card, context, reps)
	reps = reps or {}
	return reps
end

local easedol = ease_dollars
ease_dollars = function(amnt, insta)
    if G.GAME.blind and G.GAME.blind.debuff.akyrs_no_gain_cash and not G.GAME.blind.disabled then
        return 
    end
    return easedol(amnt, insta)
end


-- detect animation skip
local cardevalstat = card_eval_status_text
function card_eval_status_text(...)
	local args = { ... }
    G.AKYRS_CARD_EVAL_RAN = true
    local r = {cardevalstat(...)}
    return unpack(r)
end

local add_tag_ref = add_tag
function add_tag(...)
    local args = { ... }
    if args[1] == G.P_TAGS["tag_charm"] then
        AKYRS.trigger_tldr_conditions("got_charm_tag")
    end
    local rx = add_tag_ref(...)
    return rx
    
end
local rep_in = SMODS.insert_repetitions
SMODS.insert_repetitions = function(ret, eval, effect_card, _type)
    
    --print(ret)
    --print(eval)
    --print(_type)
    if G.GAME.blind and G.GAME.blind.debuff.akyrs_no_retriggers and not G.GAME.blind.disabled then
        return 
    end
    if ((effect_card.config or {}).center or {}).akyrs_no_retriggers then
        return 
    end
    return rep_in(ret, eval, effect_card, _type)

end


function AKYRS.custom_save_field()
    local ret = {}
    local tags = {}
    for k, v in ipairs(G.GAME.akyrs_scenario) do
        if (type(v) == "table") and v.is and v:is(AKYRS.Scenario_Tag) then 
        local tagSer = v:save()
        if tagSer then tags[k] = tagSer end
        end
    end
    ret.scenario_tags = tags
    ret.special_blinds = AKYRS.map(G.akyrs_additional_blinds, function (item, index)
        return item:save()
    end)
    return ret
end
function AKYRS.custom_load_field(st)
    if st and st.akyrs_custom_save then
        local saveTable = st.akyrs_custom_save
        G.GAME.akyrs_scenario = {}
        local tags = saveTable.scenario_tags or {}
        local special_blinds = saveTable.special_blinds or {}
        for k, v in ipairs(tags) do
            local _tag = AKYRS.Scenario_Tag('sc_akyrs_genesis')
            _tag:load(v)
            AKYRS.add_scenario_tag(_tag)
        end
        G.akyrs_additional_blinds = {}
        for k, v in ipairs(special_blinds) do
            local ogb = G.GAME.blind
            local blind = Blind(0,0,1,4)
            G.GAME.blind = blind
            blind:load(v)
            blind.akyrs_casted_blind = true
            G.akyrs_additional_blinds[#G.akyrs_additional_blinds+1] = blind
            G.GAME.blind = ogb
        end
        
    end
end

function AKYRS.custom_scoring_targets(t, _context)
    for _, rsk in ipairs(AKYRS.get_used_risks_scoring_targets(_context)) do
        t[#t + 1] = { object = rsk.obj, scored_card = G.GAME.blind, set = "Risk", key = rsk.key }
    end
    for _, scenario_pair in ipairs(AKYRS.get_scenario_scoring_targets(_context)) do
        t[#t + 1] = { object = scenario_pair[1], scored_card = scenario_pair[1].HUD_tag or (G.deck and G.deck.cards[1] or G.deck), set = "Scenario", key = scenario_pair[1].key }
    end
    return t
end

function AKYRS.get_used_risks_scoring_targets(_context)
    local ret = {}
    if G.GAME and G.GAME.round_resets and G.GAME.round_resets.blind_choices and G.GAME.blind_on_deck then
        if (G.P_BLINDS[G.GAME.round_resets.blind_choices[G.GAME.blind_on_deck]] or {}).boss then
            for _, risk_obj in ipairs(G.GAME.akyrs_risk_used) do
                local risk_center = G.P_CENTERS[risk_obj.key]
                local func = type(_context) == "string" and _context or 'risk_calculate'
                if risk_center and type(risk_center[func]) == "function" then
                    --print(func..' wahoo')
                    local newthing = {
                        [func == 'risk_calculate' and 'calculate' or func] = function(self, context)
                            local x, y = risk_center[func](risk_center, risk_obj, context)
                            if x then
                                x.calculated = false
                                return x, y
                            end
                        end
                    }
                    table.insert(ret, { obj = newthing, key = risk_obj.key })
                end
            end
        end
    end
    return ret
end

function AKYRS.get_scenario_scoring_targets(_context)
    local ret = {}
    for _, scenario_key in ipairs(G.GAME.akyrs_scenario) do
        local scenario_obj = AKYRS.Scenarios[scenario_key.key]
        local func = type(_context) == "string" and _context or 'calculate'
        if scenario_obj and type(scenario_key[func]) == "function" and not scenario_key.removed then
            table.insert(ret, {scenario_key, scenario_obj})
        end
    end
    return ret
end

local getblindamounthook = get_blind_amount
function get_blind_amount(ante)
    if ante ~= math.floor(ante) then 
        local current, nextante, fract = math.floor(ante), math.ceil(ante), ante - math.floor(ante)
        return AKYRS.lerp(getblindamounthook(current),getblindamounthook(nextante),fract)
    end
    return getblindamounthook(ante)
end


local isgetter = SMODS.is_getter_context
function SMODS.is_getter_context(context)
    if context.akyrs_mod_enchantment_level then return "enchantments" end
    return isgetter(context)
end

local press_the_button = Controller.L_cursor_press
function Controller:L_cursor_press(x, y)
    if G.STAGE == G.STAGES.RUN and G.GAME and G.GAME.akyrs_scenario and AKYRS.get_assist_config('timer_use_clicks', false) then
        for _, sc in ipairs(G.GAME.akyrs_scenario) do
            if sc.config.akyrs_timed_scenario and (sc.config.tag_should_tick_down and sc.config.tag_should_tick_down(sc)) then
                AKYRS.mod_scenario_rounds(sc, -1 / AKYRS.get_assist_config('timer_multiplier', 1), false, true)
            end
        end
    end
    return press_the_button(self, x, y)
end

local a2phook = SMODS.add_to_pool
function SMODS.add_to_pool(proto, args)
    args = args or {}
    if AKYRS.get_assist_config('no_aikoshen_content', false) and proto.mod == AKYRS then
        return false
    end
    --print(args)
    if proto.set == 'Reward' and not (G.AKYRS_REWARD_IS_IN_POOL or AKYRS_CROSSMOD.source_to_allow_rewards[args.source or 'no']) then
        return false
    end
    if proto.set == 'Blind' and G.AKYRS_POOL_EXPERT_PLUS_ONLY then
        if (proto.debuff or {}).akyrs_blind_difficulty then
            return true, { akyrs_allow_all_bosses_regardless = true }
        else 
            return false
        end
    end
    return a2phook(proto, args)
end

local blSetTxt = Blind.set_text
function Blind:set_text()
    if not self.akyrs_casted_blind then
        return blSetTxt(self)
    end
end