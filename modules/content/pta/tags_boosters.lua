local sizetable = {
    normal = { choose = 1, from = 3, cost = 4 , weight = 1 },
    jumbo  = { choose = 1, from = 5, cost = 6 , weight = 1 },
    mega   = { choose = 2, from = 5, cost = 8 , weight = 0.25 },
    ultra  = { choose = 3, from = 7, cost = 10, weight = 0.01 },
}
for c, sz in ipairs({ "normal", "jumbo", "mega", "ultra" }) do
    local sizer = sizetable[sz]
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
                key = "p_akyrs_risk_pack_"..sz
            }
        end,
        atlas = 'ptaBooster', pos = { x = c, y = 0 },
        group_key = "k_akyrs_risk_pack",
        cost = sizer.cost,
        weight = sizer.weight,
        kind = "risk_pack",
        create_card = function (self, card, i) 
            return SMODS.create_card { set = 'Risk', skip_materialize = true, key_append = '_risk_akyrs'}
        end,
    }
end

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
            tag:yep("+",G.C.AKYRS_UMBRAL_P,function ()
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