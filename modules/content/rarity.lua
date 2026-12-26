SMODS.Rarity{
    key = "emerald",
    default_weight = 0.3,
    badge_colour = HEX('73ff33'),
    disable_if_empty = true,
    pools = {
        ["Joker"] = true
    },
    get_weight = function(self, weight, object_type)
        local x = SMODS.find_card("j_akyrs_emerald")
        return (G.GAME and next(x)) and 0.45 + 0.05 * #x or 0.02
    end,

}

SMODS.Rarity{
    key = "slop",
    default_weight = 0,
    get_weight = function (self, weight, object_type)
        return G.GAME.akyrs_slop_thickens and 0.65 or 0
    end,
    badge_colour = HEX('8c94a3'),
    disable_if_empty = true,
    pools = {
        ["Joker"] = true
    },

}

SMODS.Rarity{
    key = "unique",
    default_weight = 0,
    badge_colour = HEX('ed9a78'),
    pools = {
        ["Joker"] = true
    },

}

-- display only rarity, it does not serve other purpose than look funny

SMODS.Rarity{
    key = "dud", 
    default_weight = 0.00,
    badge_colour = HEX('648F8C'),
    disable_if_empty = true,
    pools = {
        ["Joker"] = true
    },

}
