
SMODS.Tag{
    key = "risky_tag",
    loc_vars = function (self, info_queue, tag)
        info_queue[#info_queue+1] = G.P_CENTERS["p_akyrs_pta_risk_pack_mega"]
    end,
    atlas = "ptaTags", pos = { x = 0, y = 0 },
    apply = function (self, tag, context)
        if context.type == 'new_blind_choice' then
            local lock = tag.ID
            G.CONTROLLER.locks[lock] = true
            tag:yep("+",G.C.SECONDARY_SET.Risk,function ()
                local key = 'p_akyrs_pta_risk_pack_mega'
                local card = Card(G.play.T.x + G.play.T.w/2 - G.CARD_W*1.27/2,
                G.play.T.y + G.play.T.h/2-G.CARD_H*1.27/2, G.CARD_W*1.27, G.CARD_H*1.27, G.P_CARDS.empty, G.P_CENTERS[key], {bypass_discovery_center = true, bypass_discovery_ui = true})
                card.cost = 0
                card.from_tag = true
                G.FUNCS.use_card({config = {ref_table = card}})
                card:start_materialize()
                G.CONTROLLER.locks[lock] = nil
                return true
            end)
            tag.triggered = true
            return true
        end 
    end
}

local sizetable = {
    normal_1 = { choose = 1, from = 3, cost = 4 , weight = 1 },
    normal_2 = { choose = 1, from = 3, cost = 4 , weight = 1 },
    jumbo  = { choose = 1, from = 5, cost = 6 , weight = 1 },
    mega   = { choose = 2, from = 5, cost = 8 , weight = 0.25 },
    ultra  = { choose = 3, from = 7, cost = 10, weight = 0.01 },
}

for c, sz in ipairs({ "normal_1", "normal_2", "jumbo", "mega", "ultra" }) do
    local sizer = sizetable[sz]
    local normal_key = string.match(sz, 'normal')
    SMODS.Booster{
        key = "pta_risk_pack_"..sz,
        set = "Booster",
        config = { extra = sizer.from , choose = sizer.choose },
        loc_vars = function(self, info_queue, card)
            return {
                vars = {
                    card.ability.choose,
                    card.ability.extra,
                },
                key = "p_akyrs_risk_pack_"..(normal_key and 'normal' or sz)
            }
        end,
        atlas = 'ptaBooster', pos = { x = c - 1, y = 0 },
        group_key = "k_akyrs_risk_pack",
        cost = sizer.cost,
        weight = sizer.weight,
        kind = "risk_pack",
        create_card = function (self, card, i) 
            return SMODS.create_card { set = 'Risk', skip_materialize = true, key_append = '_risk_akyrs', soulable = true}
        end,
        ease_background_colour = function(self)
            ease_background_colour({ new_colour = G.C.SET.Risk, special_colour = G.C.SECONDARY_SET.Risk})
        end,
    }
end
for c, sz in ipairs({ "normal_1", "normal_2", "jumbo", "mega", "ultra" }) do
    local sizer = sizetable[sz]
    local normal_key = string.match(sz, 'normal')
    SMODS.Booster{
        key = "pta_reward_pack_"..sz,
        set = "Booster",
        config = { extra = sizer.from - 1 , choose = sizer.choose },
        loc_vars = function(self, info_queue, card)
            return {
                vars = {
                    card.ability.choose,
                    card.ability.extra,
                },
                key = "p_akyrs_reward_pack_"..(normal_key and 'normal' or sz)
            }
        end,
        atlas = 'ptaBooster', pos = { x = c - 1, y = 1 },
        group_key = "k_akyrs_reward_pack",
        cost = sizer.cost,
        weight = 0,
        kind = "reward_pack",
        draw_hand = true,
        create_card = function (self, card, i) 
            return SMODS.create_card { set = 'Reward', skip_materialize = true, key_append = 'akyrs_reward_boosters', soulable = true, append = 'akyrs_reward_boosters' }
        end,
        ease_background_colour = function(self)
            ease_background_colour({ new_colour = G.C.SET.Reward, special_colour = G.C.SECONDARY_SET.Reward})
        end,
    }
end
for c, sz in ipairs({ "normal", "jumbo", "mega", "ultra" }) do
    local sizer = sizetable[sz]
    SMODS.Tag{
        key = "reward_tag_tier_"..c,
        loc_vars = function (self, info_queue, tag)
            info_queue[#info_queue+1] = G.P_CENTERS["p_akyrs_pta_reward_pack_"..(sz == 'normal' and "normal_1" or sz)]
        end,
        in_pool = function (self, args)
            return false
        end,
        atlas = "ptaTags", pos = { x = c, y = 0 },
        apply = function (self, tag, context)
            if context.type == 'new_blind_choice' then
                local lock = tag.ID
                G.CONTROLLER.locks[lock] = true
                tag:yep("+",G.C.SECONDARY_SET.Reward,function ()
                    local key = "p_akyrs_pta_reward_pack_"..sz..(sz == 'normal' and "_"..pseudorandom('akyrs_reward_tag_normal',1,2) or '')
                    local card = Card(G.play.T.x + G.play.T.w/2 - G.CARD_W*1.27/2,
                    G.play.T.y + G.play.T.h/2-G.CARD_H*1.27/2, G.CARD_W*1.27, G.CARD_H*1.27, G.P_CARDS.empty, G.P_CENTERS[key], {bypass_discovery_center = true, bypass_discovery_ui = true})
                    card.cost = 0
                    card.from_tag = true
                    G.FUNCS.use_card({config = {ref_table = card}})
                    card:start_materialize()
                    G.CONTROLLER.locks[lock] = nil
                    return true
                end)
                tag.triggered = true
                return true
            end 
        end
    }
end
