--- STEAMODDED HEADER
--- MOD_NAME: Espalatro
--- MOD_ID: Espalatro
--- MOD_AUTHOR: [Francisarr]
--- MOD_DESCRIPTION: Los jokers más españoles
--- BADGE_COLOUR: AD1519

----------------------------------------------
------------MOD CODE -------------------------

local function odds(card)
    local denominator = card.ability.extra.chance
    if SMODS.get_probability_vars and SMODS.pseudorandom_probability then
        return SMODS.get_probability_vars(card, 1, denominator, 'esp_balatromotos')
    end
    return (G.GAME.probabilities or {}).normal or 1, denominator
end

local function tarot_roll(card)
    if SMODS.get_probability_vars and SMODS.pseudorandom_probability then
        return SMODS.pseudorandom_probability(card, 'balatromotos', 1, card.ability.extra.chance, 'esp_balatromotos')
    end
    local n, d = odds(card)
    return pseudorandom('balatromotos') < n / d
end

local function rank_is(card, id)
    if qui_func_is_id then return qui_func_is_id(card, id) end
    return card:get_id() == id
end

local function two_bonus(card)
    local chips = 0
    for _, v in ipairs(G.deck and G.deck.cards or {}) do
        if v:get_id() == 2 then chips = chips + card.ability.extra.chips_per_two end
    end
    return chips
end

local function seat_mult(extra)
    return 1 + math.floor(math.max(0, G.GAME.dollars or 0) / (extra.step or 5)) * extra.x_mult_per_5
end

local function recio_mult(extra)
    local count = 0
    for _, v in ipairs(G.playing_cards or {}) do
        local c = v.config.center
        if c ~= G.P_CENTERS.m_steel and c ~= G.P_CENTERS.m_gold
            and c ~= G.P_CENTERS.m_stone and c ~= G.P_CENTERS.c_base then
            count = count + 1
        end
    end
    return 1 + extra.multiplicador * count
end

local foods = {
    j_gros_michel = true, j_egg = true, j_ice_cream = true, j_cavendish = true,
    j_turtle_bean = true, j_diet_cola = true, j_popcorn = true, j_ramen = true,
    j_seltzer = true, j_estrellagalicia = true, j_roncola = true
}

local function food_mult(extra)
    local count = 0
    for _, v in ipairs(G.jokers and G.jokers.cards or {}) do
        local c = v.config.center
        if foods[c.key] or c.food or (c.pools and c.pools.Food) then count = count + 1 end
    end
    return 1 + count * (extra.gain or 1)
end

local jokers = {
    balatromotos = {
        name = "Balatro Motos",
        text = {
            "Por cada {C:attention}Reina{} que puntúa, hay un",
            "{C:green}#1# de #2#{} de generar una carta {C:tarot}Tarot{} aleatoria si hay espacio"
        },
        config = {
            extra = {
                chance = 5  
            }
        },
        pos = { x = 0, y = 0 },
        rarity = 1,
        cost = 5,
        blueprint_compat = true,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.individual then
                if context.cardarea == G.play then
                    if #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
                        if rank_is(context.other_card, 12) and tarot_roll(self) then
                            G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
                            return {
                                func = function()
                                    G.E_MANAGER:add_event(Event({
                                        trigger = 'before',
                                        delay = 0.0,
                                        func = function()
                                            local card = create_card('Tarot',G.consumeables, nil, nil, nil, nil, nil, 'balatromotos')
                                            card:add_to_deck()
                                            G.consumeables:emplace(card)
                                            G.GAME.consumeable_buffer = math.max(0, G.GAME.consumeable_buffer - 1)
                                            return true
                                        end
                                    }))
                                end,
                                sound = "balatromotos",
                                message = "¡Que entre la china!",
                                colour = G.C.BLACK,
                                card = self
                            }
                        end
                    end
                end
            end
        end,

        loc_def = function(self)
            return { odds(self) }
        end
    },

    jimbasybalatras = {
        name = "Jimbas y Balatras",
        text = {    
            "{C:chips}+#1#{} fichas a cada carta que {C:attention}puntúa{}",
            "por cada {C:attention}2{} que quede en el mazo",
            "{C:inactive}Actual {C:chips}+#2#{} fichas{C:inactive}"
        },
        config = {
            extra = {
                chips_per_two = 6
            }
        },
        pos = { x = 0, y = 0 },
        rarity = 1,
        cost = 4,
        blueprint_compat = true,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.individual and context.cardarea == G.play then
                local chips = two_bonus(self)
                if chips > 0 then
                    return {chips = chips, card = self, message = "JA JA JA", sound = "jimbasybalatras"}
                end
            end
        end,

        loc_def = function(self)
            return { self.ability.extra.chips_per_two, two_bonus(self) }
        end
    },

    seatibiza = {
        name = "Seat Ibiza 2005",
        text = {
            "{X:red,C:white}X#1#{} adicional por cada",
            "{C:money}$#3#{} que tengas",
            "{C:inactive}(Actual: multi {X:red,C:white}X#2#{C:inactive})"
        },
        config = {
            extra = {
                x_mult_per_5 = 0.1,
                step = 5
            }
        },
        pos = { x = 0, y = 0 },
        rarity = 3,
        cost = 8,
        blueprint_compat = true,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.joker_main then
                local mult = seat_mult(self.ability.extra)
                return {
                    Xmult_mod = mult,
                    card = self,
                    message = localize { type = 'variable', key = 'a_xmult', vars = { mult } }
                }
            end
        end,

        loc_def = function(self)
            local extra = self.ability.extra
            return {
                extra.x_mult_per_5,
                string.format("%.1f", seat_mult(extra)), extra.step or 5
            }
        end
    },

    antoniobalatro = {
        name = "Antonio Balatro",
        text = {
            "Si tienes el comodín",
            "{C:attention}Seat Ibiza 2005{},",
            "gana un {X:red,C:white}X#1#{} mult adicional"
        },
        config = { extra = {factor = 4} },
        pos = { x = 0, y = 0 },
        rarity = 3,
        cost = 9,
        blueprint_compat = false,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.joker_main and context.full_hand and not context.blueprint then
                local has_seat_ibiza = false
                if G and G.jokers and G.jokers.cards then
                    for _, joker in ipairs(G.jokers.cards) do
                        if joker.config.center.key == "j_seatibiza" then
                            has_seat_ibiza = true
                            break
                        end
                    end
                end

                if has_seat_ibiza then
                    return {
                        Xmult_mod = self.ability.extra.factor or 4,
                        card = self,
                        sound = "antoniobalatro",
                        message = localize { type = 'variable', key = 'a_xmult', vars = { self.ability.extra.factor or 4 } }
                    }
                end
            end
        end,

        loc_def = function(self)
            return { self.ability.extra.factor or 4 }
        end
    },

    balatrorivas = {
        name = "Balatro Rivas",
        text = {
            "Cada vez que una carta puntúa,",
            "Amador dice una de sus frases"
        },
        config = {
            extra = {}
        },
        pos = { x = 0, y = 0 },
        rarity = 1,
        cost = 2,
        blueprint_compat = false,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if not context or not context.individual or not context.cardarea or context.cardarea ~= G.play then
                return
            end

            local frases = {
                "¡Merengue, merengue!",
                "Amai",
                "¡Ay la Cuqui!",
                "Espartaco",
                "¡Aparcao!",
                "Pues te reviento",
                "¡Delantero Pichichi!",
                "¡A que te meto!",
                "¡Que vienen!",
                "Yo soy un vividor follador",
                "¡Tengo el salami en oferta!",
                "Soy un borderline",
                "¡Caña aquí!",
                "¡Ay mamá!",
                "Venga al lío",
                "¡Con dos cojones!"
            }

            local frase = pseudorandom_element(frases, pseudoseed('amador_rivas_frase'))

            if card_eval_status_text then
                card_eval_status_text(self, 'extra', nil, nil, nil, {
                    message = frase,
                    colour = G.C.BLACK
                })
            end
        end,

        loc_def = function(self)
            return {}
        end
    },

    alexelbalatro = {
        name = "AlexElBalatro",
        text = {
            "En tu {C:attention}último descarte{}",
            "destruye todas las cartas",
            "de {C:hearts}corazones{} y {C:diamonds}diamantes{}",
            "que {C:attention}selecciones{} para descartar"
        },
        config = {},
        pos = {x = 0, y = 0},
        rarity = 2,
        cost = 6,
        blueprint_compat = true,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.discard and context.other_card then
                if G.GAME.current_round.discards_left == 1 then
                    if context.other_card:is_suit("Hearts") or context.other_card:is_suit("Diamonds") then
                        if not G.GAME.mensajealexelbalatro then
                            G.GAME.mensajealexelbalatro = true
                            return {
                                message = "Vaya pedazo de mierda",
                                sound = "alexelbalatro",
                                card = self,
                                remove = true
                            }
                        else
                            return {
                                card = self,
                                remove = true
                            }
                        end
                    end
                end
                G.GAME.mensajealexelbalatro = false
            end
        end,

        loc_def = function(self)
            return {}
        end
    },

    balatrez360 = {
        name = "Balatrez360",
        text = {
            "En tu {C:attention}último descarte{}",
            "destruye todas las cartas",
            "de {C:spades}picas{} y {C:clubs}treboles{}",
            "que {C:attention}selecciones{} para descartar"
        },
        config = {},
        pos = {x = 0, y = 0},
        rarity = 2,
        cost = 6,
        blueprint_compat = true,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.discard and context.other_card then
                if G.GAME.current_round.discards_left == 1 then
                    if context.other_card:is_suit("Spades") or context.other_card:is_suit("Clubs") then
                        if not G.GAME.mensajebalatrez360 then
                            G.GAME.mensajebalatrez360 = true
                            return {
                                message = "AAAA",
                                sound = "balatrez360",
                                card = self,
                                remove = true
                            }
                        else
                            return {
                                card = self,
                                remove = true
                            }
                        end
                    end
                end
                G.GAME.mensajebalatrez360 = false
            end
        end,

        loc_def = function(self)
            return {}
        end
    },

    jimbiano = {
        name = "Jimbiano",
        text = {
            "Cada vez que se elige una {C:attention}ciega{}",
            "aumenta aleatoriamente el nivel de una {C:attention}mano de póker{} visible"
        },
        config = {},
        pos = { x = 0, y = 0 },
        rarity = 2,
        cost = 7,
        blueprint_compat = false,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.setting_blind and not context.blueprint then
                local possible_hands = {}
                for _, k in ipairs(G.handlist) do
                    if G.GAME.hands[k].visible then
                        table.insert(possible_hands, k)
                    end
                end
                if #possible_hands > 0 then
                    local k_chosen = pseudorandom_element(possible_hands, pseudoseed('jimbiano'))
                    update_hand_text({sound = 'button', volume = 0.7, pitch = 0.8, delay = 0.3}, {
                        handname = localize(k_chosen, 'poker_hands'),
                        chips = G.GAME.hands[k_chosen].chips,
                        mult = G.GAME.hands[k_chosen].mult,
                        level = G.GAME.hands[k_chosen].level
                    })
                    level_up_hand(self, k_chosen, false)

                    if card_eval_status_text then
                        card_eval_status_text(self, 'extra', nil, nil, nil, {
                            message = "¡Ignorante de la vida!",
                            colour = G.C.PURPLE,
                            sound = "jimbiano"
                        })
                    end
                end
            end
        end,

        loc_def = function(self)
            return {}
        end
    },

    mangelbalatrel = {
        name = "MangelBalatrel",
        text = {
            "Si juegas una mano que contiene al menos 3 {C:attention}Reyes{}",
            "deshabilita la {C:attention}ciega jefe{}"
        },
        config = {
            extra = {
                last_hand = 0
            }
        },
        pos = { x = 0, y = 0 },
        rarity = 1,
        cost = 6,
        blueprint_compat = false,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.before and context.full_hand and not context.blueprint then
                if G.GAME.blind and ((not G.GAME.blind.disabled) and (G.GAME.blind:get_type() == 'Boss')) then
                    local hand = context.full_hand
                    local king = 0
                    for i = 1, #hand do
                        if rank_is(hand[i], 13) then
                            king = king + 1
                        end
                    end
                    if king >= 3 then
                        G.GAME.blind:disable()
                        card_eval_status_text(self, 'extra', nil, nil, nil, {
                            message = "¡Terremotoo!",
                            colour = G.C.RED,
                            sound = "mangelbalatrel"
                        })
                    end
                end
            end
        end,

        loc_def = function(self)
            return {}
        end
    },

    estrellagalicia = {
        name = "Estrella Galicia",
        text = {
            "Reactiva todas las cartas de",
            "valor {C:attention}2 al 10{} cuando puntúan"
        },
        config = {},
        pos = { x = 0, y = 0 },
        rarity = 2,
        cost = 6,
        blueprint_compat = true,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.repetition then
                if context.cardarea == G.play then
                    if context.other_card:get_id()>= 2 and context.other_card:get_id() <= 10 then
                        return {
                            message = "¡Otra cerveza!",
                            repetitions = 1,
                            colour = G.C.YELLOW,
                            card = self
                        }
                    end
                end
            end
        end,

        loc_def = function(self)
            return {}
        end
    },

    balatreloyjimbon = {                                           
        name = "Balatrelo y Jimbón",                                
        text = {
            "{C:mult}+2{} multi por cada carta en mano",
            "sin jugar que sea {C:attention}par{} y",
            "{C:chips}+15{} fichas por cada {C:attention}impar{}",
            "{C:inactive}Te van a hacer el Aquello...{}"           
        },
        config = {}, 
        pos = { x = 0, y = 0 },                           
        rarity = 1,                                  
        cost = 5,                                   
        blueprint_compat = true,                         
        eternal_compat = true,                             
        unlocked = true,                                    
        discovered = true,                                                           
        atlas = nil,                                     
        soul_pos = nil,                                    

        calculate = function(self, context)                
            if context.individual then
                if context.cardarea == G.hand and not context.end_of_round then
                    if context.other_card:get_id() <= 10 and context.other_card:get_id() >= 0 and context.other_card:get_id()%2 == 0 then
                        return {
                            mult = 2,
                            card = self
                        }
                    elseif ((context.other_card:get_id() <= 10 and context.other_card:get_id() >= 0 and context.other_card:get_id()%2 == 1) or (context.other_card:get_id() == 14)) then
                        return {
                            chips = 15,
                            card = self
                        }
                    end
                end
            end
            return nil
        end,

        loc_def = function(self)
            return {}
        end
    },

    jimbosanchez = {
        name = "Jimbo Sánchez",
        text = {
            "Al final de cada {C:attention}ronda{}, si tienes",
            "al menos {C:money}$#2#{}, pierdes {C:red}$#2#{} y",
            "este comodín gana {C:mult}+#3#{} mult",
            "Al final de cada {C:attention}mano{}, se aplica el mult acumulado",
            "{C:inactive}(Actual {C:mult}+#1#{C:inactive} multi)"
        },
        config = {
            extra = {
                mult_per_round = 5,
                money_lost_per_round = 10,
                accumulated_mult = 0,
                already_triggered_this_round = false
            }
        },
        pos = { x = 0, y = 0 },
        rarity = 1,
        cost = 5,
        blueprint_compat = false,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            local extra = self.ability.extra

            if context.setting_blind and not context.blueprint then
                extra.already_triggered_this_round = false
            end

            if context.end_of_round and not context.individual and not context.repetition and not context.blueprint then
                if not extra.already_triggered_this_round and G.GAME.dollars >= extra.money_lost_per_round then
                    ease_dollars(-extra.money_lost_per_round, true)
                    extra.accumulated_mult = extra.accumulated_mult + extra.mult_per_round
                    extra.already_triggered_this_round = true

                    card_eval_status_text(self, 'extra', nil, nil, nil, {
                        message = "-$" .. extra.money_lost_per_round .. " | +" .. extra.mult_per_round .. " mult",
                        colour = G.C.RED,
                        sound = "jimbosanchez1"
                    })        
                end
            end

            if context.joker_main and context.full_hand and not context.blueprint then
                if extra.accumulated_mult > 0 then
                    return {
                        mult = extra.accumulated_mult,
                        message = "Son las 5, no he comido",
                        sound = "jimbosanchez2",
                        card = self
                    }
                end
            end
        end,

        loc_def = function(self)
            return {
                self.ability.extra.accumulated_mult,
                self.ability.extra.money_lost_per_round,
                self.ability.extra.mult_per_round
            }
        end
    },

    jimbowild = {
        name = "Jimbo Wild",
        text = {
            "Al final de cada jugada,",
            "{C:attention}sella{} aleatoriamente las cartas",
            "sin sello que queden en tu mano",
            "{C:inactive}Olvidonaa...{}"
        },
        config = {},
        pos = { x = 0, y = 0 },
        rarity = 3,
        cost = 8,
        blueprint_compat = false,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.after and context.cardarea == G.jokers and not context.blueprint then
                local changed = false
                for _, v in ipairs(G.hand.cards) do
                    if not v.seal then
                        local seal = pseudorandom_element({'Red', 'Blue', 'Gold', 'Purple'}, pseudoseed('esp_jimbowild'))
                        v:set_seal(seal, true)
                        G.GAME.blind:debuff_card(v)
                        v:juice_up()
                        changed = true
                    end
                end
                if changed then
                    G.hand:sort()
                    return {message = "¡Hoy vengo a follaros!", sound = "jimbowild", card = self}
                end
            end
        end,

        loc_def = function(self)
            return {  }
        end
    },

    jimbiesta = {
        name = "Jimbiesta",
        text = {
            "{C:chips}+#1#{} fichas en la",
            "{C:attention}última mano{} de la ronda"
        },
        config = {
            extra = {
                chips = 500
            }
        },
        pos = { x = 0, y = 0 },
        rarity = 2,
        cost = 7,
        blueprint_compat = true,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        effect = 'Chips',
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.joker_main and context.cardarea == G.jokers then
                if G.GAME.current_round.hands_left < 1 then
                    play_sound('jimbiesta')
                    return {
                        chips = self.ability.extra.chips
                    }
                end
            end
        end,

        loc_def = function(self)
            return { self.ability.extra.chips }
        end
    },

    balatrybait = {
        name = "BalatryBait",
        text = {
            "Según la rareza de los demás",
            "comodines sumará los siguientes multi:",
            "Común:{C:mult}+#1#{}, Inusual:{C:mult}+#2#{},",
            "Raro:{C:mult}+#3#{}, Legendario:{C:mult}+#4#{},"
        },
        config = {
            extra = {
                m1 = 5,
                m2 = 10,
                m3 = 15,
                m4 = 25,
                sounds = {  
                    [1] = 'balatrybait1',
                    [2] = 'balatrybait2', 
                    [3] = 'balatrybait3',
                    [4] = 'balatrybait4'
                }
            }
        },
        pos = { x = 0, y = 0 },
        rarity = 2,
        cost = 7,
        blueprint_compat = true,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.other_joker and self ~= context.other_joker then
                -- Verificar que el otro joker tenga configuración válida
                if context.other_joker.config and context.other_joker.config.center then
                    local rarity = context.other_joker.config.center.rarity
                    local bonus = {
                        [1] = self.ability.extra.m1,
                        [2] = self.ability.extra.m2,
                        [3] = self.ability.extra.m3,
                        [4] = self.ability.extra.m4
                    }
                    
                    if not bonus[rarity] then return end
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            context.other_joker:juice_up(0.5, 0.5)
                            return true
                        end
                    }))
                    
                    return {
                        message = localize{type='variable', key='a_mult', vars={bonus[rarity]}},
                        mult_mod = bonus[rarity],
                        sound = self.ability.extra.sounds[rarity]  -- Sonido dinámico
                    }
                end
            end
        end,

        loc_def = function(self)
            return {
                self.ability.extra.m1,  
                self.ability.extra.m2,  
                self.ability.extra.m3,  
                self.ability.extra.m4,  
            }
        end
    },

    balatrica = {
        name = "Balatrica",
        text = {
            "Parte de {X:red,C:white}X1{} y suma {X:red,C:white}X#1#{}",
            "por cada comodín de comida",
            "{C:inactive}(Actual: {X:red,C:white}X#2#{C:inactive})"
        },
        config = {extra = {gain = 1}},
        pos = { x = 0, y = 0 },
        rarity = 3,
        cost = 8,
        blueprint_compat = true,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,
        --SOLO FUNCIONA PARA LOS COMODINES VANILLA DEL JUEGO Y DE ESTE MOD
        calculate = function(self, context)
            if context.joker_main then
                local mult = food_mult(self.ability.extra or {})
                if mult > 1 then
                    return {Xmult_mod = mult, message = localize{type='variable', key='a_xmult', vars={mult}},
                        sound = "balatrica", card = self}
                end
            end
        end,

        loc_def = function(self)
            return { (self.ability.extra and self.ability.extra.gain) or 1, food_mult(self.ability.extra or {}) }
        end
    },

    balatroalonso = {
        name = "Balatro Alonso",
        text = {
            "Las cartas mejoradas ganan",
            "{C:chips}+#1#{} fichas permanentes la",
            "primera vez que anotan"
        },
        config = {
            extra = {
                chips = 33
            }
        },
        pos = { x = 0, y = 0 },
        rarity = 1,
        cost = 5,
        blueprint_compat = false,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.individual and context.cardarea == G.play then
                local other_card = context.other_card
                if other_card.config.center ~= G.P_CENTERS.c_base and not (other_card.ability and other_card.ability.fernandoalonso_bonus_applied) then
                    other_card.ability = other_card.ability or {}
                    other_card.ability.perma_bonus = (other_card.ability.perma_bonus or 0) + self.ability.extra.chips
                    other_card.ability.fernandoalonso_bonus_applied = true  
                    return {
                        message = "¡" .. self.ability.extra.chips .. "!",
                        colour = G.C.CHIPS,
                        card = self
                    }
                end
            end
        end,

        loc_def = function(self)
            return { self.ability.extra.chips }
        end
    },

    balatrente = {
        name = "Balatrente",
        text = {
            "Al seleccionar una {C:attention}ciega{}",
            "gana {C:money}$#1#{}"
        },
        config = {
            extra = { 
                cash = 5 
            } 
        },
        pos = { x = 0, y = 0 },
        rarity = 1,
        cost = 7,
        blueprint_compat = false,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.setting_blind and not context.blueprint then
                ease_dollars(self.ability.extra.cash)
                return {
                    message = "¿Nos hacemos unas pajillas?",
                    sound = "balatrente",
                    card = self
                }
            end
        end,

        loc_def = function(self)
            return { self.ability.extra.cash }
        end
    },

    roncola = {
        name = "Roncola",
        text = {
            "Al vender este comodín obtienes",
            "una etiqueta {C:attention}negativa{}, {C:attention}laminada{}",
            "o {C:attention}polícroma{}"
        },
        config = {},
        pos = { x = 0, y = 0 },
        rarity = 2,
        cost = 6,
        blueprint_compat = false,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.selling_self then
                G.E_MANAGER:add_event(Event({
                    func = (function()
                        --Holográfica no va, no se porque
                        local tags_elegir = {
                            'tag_negative',     
                            'tag_foil',       
                            'tag_polychrome' 
                        }
                        
                        local selected_tag = pseudorandom_element(tags_elegir, pseudoseed('roncola'))
                        
                        add_tag(Tag(selected_tag))
                        play_sound('generic1', 0.9 + math.random()*0.1, 0.8)
                        play_sound('holo1', 1.2 + math.random()*0.1, 0.4)
                        return true
                    end)
                }))
            end
        end,

        loc_def = function(self)
            return {}
        end
    },

    balatrorecio = {
        name = "Balatro Recio",
        text = {
            "Cada carta en tu baraja que no sea",
            "de {C:attention}acero{}, {C:attention}oro{}, {C:attention}piedra{} o {C:attention}base{}",
            "añade {X:red,C:white}X#1#{} al multiplicador",
            "{C:inactive}(Actual: multi {X:red,C:white}X#2#{})"
        },
        config = {
            extra = {
                multiplicador = 0.05
            }
        },
        pos = { x = 0, y = 0 },
        rarity = 1,
        cost = 6,

        blueprint_compat = false,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.joker_main then
                local mult = recio_mult(self.ability.extra)
                if mult > 1 then
                    return {Xmult_mod = mult, card = self, sound = "balatrorecio",
                        message = localize{type = 'variable', key = 'a_xmult', vars = {mult}}}
                end
            end
        end,

        loc_def = function(self)
            return { self.ability.extra.multiplicador, recio_mult(self.ability.extra) }
        end
    },

    balatropa = {
        name = "Balatropa",
        text = {
            "Crea una carta de {C:planet}planeta{}",
            "si se juega una mano",
            "con {C:money}$#1#{} o menos y hay espacio"
        },
        config = {extra = {limit = 4}},
        pos = { x = 0, y = 0 },
        rarity = 3,
        cost = 8,
        blueprint_compat = false,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.cardarea == G.jokers then
                if context.joker_main then
                    if #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
                        if G.GAME.dollars <= ((self.ability.extra and self.ability.extra.limit) or 4) then
                            G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
                            G.E_MANAGER:add_event(Event({
                                trigger = 'before',
                                delay = 0.0,
                                func = (function()
                                        local card = create_card('Planet', G.consumeables, nil, nil, nil, nil, nil, 'estopa')
                                        card:add_to_deck()
                                        G.consumeables:emplace(card)
                                        G.GAME.consumeable_buffer = math.max(0, G.GAME.consumeable_buffer - 1)
                                    return true
                                end)}))
                            return {
                                message = localize('k_plus_planet'),
                                sound = 'balatropa',
                                card = self
                            }
                        end
                    end
                end
            end
        end,

        loc_def = function(self)
            return { (self.ability.extra and self.ability.extra.limit) or 4 }
        end
    },

    balatrorajoy = {
        name = "Balatro Rajoy",
        text = {
            "Al comienzo de cada ronda",
            "ganas {C:blue}1 mano{}",
            " o {C:red}1 descarte{} en esa ronda"
        },
        config = {},
        pos = { x = 0, y = 0 },
        rarity = 2,
        cost = 6,
        blueprint_compat = false,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.setting_blind and not context.blueprint then
                local choice = pseudorandom_element({'hand', 'discard'}, pseudoseed('rajoy'))

                if choice == 'hand' then
                    ease_hands_played(1, true)
                    return {
                        message = "+1 Mano",
                        sound = "balatrorajoy1",
                        colour = G.C.BLUE,
                        card = self
                    }
                else
                    ease_discard(1, true)
                    return {
                        message = "+1 Descarte",
                        sound = "balatrorajoy2",
                        colour = G.C.RED,
                        card = self
                    }
                end
            end
        end,

        loc_def = function(self)
            return {}
        end
    },

    illojuan = {
        name = "IlloJuan",
        text = {
            "Cada vez que juegas una mano",
            "obtienes un bono aleatorio entre:",
            "{C:money}$#1#{}, {C:chips}+#2#{} fichas,",
            "{C:mult}+#3#{} mult o {X:red,C:white}X#4#{}"
        },
        config = {
            extra = {
                money = 20,
                chips = 700,
                mult = 100,
                xmult = 3
            }
        },
        pos = { x = 0, y = 0 },
        rarity = 4,
        cost = 12,
        blueprint_compat = true,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.full_hand and context.joker_main then
                local roll = pseudorandom_element({'money', 'chips', 'mult', 'xmult'}, pseudoseed('illojuan'))

                if roll == 'money' then
                    ease_dollars(self.ability.extra.money)
                    return {
                        message = "+$" .. self.ability.extra.money,
                        colour = G.C.MONEY,
                        card = self
                    }

                elseif roll == 'chips' then
                    return {
                        chips = self.ability.extra.chips,
                        colour = G.C.CHIPS,
                        card = self
                    }

                elseif roll == 'mult' then
                    return {
                        mult = self.ability.extra.mult,
                        colour = G.C.MULT,
                        card = self
                    }

                else
                    return {
                        Xmult_mod = self.ability.extra.xmult,
                        colour = G.C.XMULT,
                        card = self
                    }
                end
            end
        end,

        loc_def = function(self)
            return { self.ability.extra.money, self.ability.extra.chips, self.ability.extra.mult, self.ability.extra.xmult }
        end

    },

    cajarural = {
        name = "Gorra de Caja Rural",
        text = {
            "Al ser {C:attention}vendido{}, el valor de venta de los demás",
            "pasa a {C:attention}#1# veces el actual + su venta base{}"
        },
        config = {
            extra = {
                factor = 2
            }
        },
        pos = { x = 0, y = 0 },
        rarity = 2,
        cost = 7,
        blueprint_compat = false,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.selling_self then
                for k, v in ipairs(G.jokers.cards) do
                    if v ~= self and v.set_cost then
                        v.ability.extra_value = v.sell_cost * (self.ability.extra.factor or 2)
                        v:set_cost()
                    end
                end

            end
        end,

        loc_def = function(self)
            return { self.ability.extra.factor or 2 }
        end
    },

    eljimbomc = {
        name = "ElJimboMC",
        text = {
            "Si juegas una mano de {C:attention}Repóquer{},",
            "{C:attention}Full de color{} o {C:attention}Cinco de color{},",
            "genera una carta {C:spectral}espectral{} aleatoria si hay espacio"
        },
        config = {},
        pos = { x = 0, y = 0 },
        rarity = 1,
        cost = 6,
        blueprint_compat = false,
        eternal_compat = true,
        unlocked = true,
        discovered = true,
        atlas = nil,
        soul_pos = nil,

        calculate = function(self, context)
            if context.full_hand and context.joker_main and not context.blueprint then
                local hand = context.scoring_name

                if hand == "Five of a Kind" or hand == "Flush House" or hand == "Flush Five" then
                    if #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
                        G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1

                        G.E_MANAGER:add_event(Event({
                            trigger = 'before',
                            delay = 0.0,
                            func = function()
                                local card = create_card('Spectral', G.consumeables)
                                card:add_to_deck()
                                G.consumeables:emplace(card)
                                G.GAME.consumeable_buffer = math.max(0, G.GAME.consumeable_buffer - 1)
                                return true
                            end
                        }))

                        return {
                            message = "¡EYEYEYEY!",
                            sound = "eljimbomc",
                            colour = G.C.SPECTRAL,
                            card = self
                        }
                    end
                end
            end
        end,

        loc_def = function(self)
            return {}
        end
    }

}

function SMODS.INIT.Espalatro()
    --localization for the info queue key
    init_localization()

    SMODS.Sound:register_global(
        {key = "balatromotos", path = "assets/sounds/balatromotos.ogg"},
        {key = "jimbasybalatras", path = "assets/sounds/jimbasybalatras.ogg"},
        {key = "antoniobalatro", path = "assets/sounds/antoniobalatro.ogg"},
        {key = "jimbiano", path = "assets/sounds/jimbiano.ogg"},
        {key = "mangelbalatrel", path = "assets/sounds/mangelbalatrel.ogg"},
        {key = "jimbosanchez1", path = "assets/sounds/jimbosanchez1.ogg"},
        {key = "jimbosanchez2", path = "assets/sounds/jimbosanchez2.ogg"},
        {key = "jimbowild", path = "assets/sounds/jimbowild.ogg"},
        {key = "jimbiesta", path = "assets/sounds/jimbiesta.ogg"},
        {key = "balatrybait1", path = "assets/sounds/balatrybait1.ogg"},
        {key = "balatrybait2", path = "assets/sounds/balatrybait2.ogg"},
        {key = "balatrybait3", path = "assets/sounds/balatrybait3.ogg"},
        {key = "balatrybait4", path = "assets/sounds/balatrybait4.ogg"},
        {key = "balatrente", path = "assets/sounds/balatrente.ogg"},
        {key = "balatrorecio", path = "assets/sounds/balatrorecio.ogg"},
        {key = "balatrorajoy1", path = "assets/sounds/balatrorajoy1.ogg"},
        {key = "balatrorajoy2", path = "assets/sounds/balatrorajoy2.ogg"},
        {key = "eljimbomc", path = "assets/sounds/eljimbomc.ogg"},
        {key = "balatropa", path = "assets/sounds/balatropa.ogg"},
        {key = "alexelbalatro", path = "assets/sounds/alexelbalatro.ogg"},
        {key = "balatrez360", path = "assets/sounds/balatrez360.ogg"},
        {key = "balatrica", path = "assets/sounds/balatrica.ogg"}
    )

    --Create and register jokers
    for k, v in pairs(jokers) do
        local joker = SMODS.Joker:new(v.name, k, v.config, v.pos, { name = v.name, text = v.text }, v.rarity, v.cost,
            v.unlocked, v.discovered, v.blueprint_compat, v.eternal_compat, v.effect, v.atlas, v.soul_pos)
        joker:register()

        if not v.atlas then --if atlas=nil then use single sprites. In this case you have to save your sprite as slug.png (for example j_examplejoker.png)
            SMODS.Sprite:new("j_" .. k, SMODS.findModByID("Espalatro").path, "j_" .. k .. ".png", 71, 95, "asset_atli")
                :register()
        end

        --add jokers calculate function:
        SMODS.Jokers[joker.slug].calculate = v.calculate
        --add jokers loc_def:
        SMODS.Jokers[joker.slug].loc_def = v.loc_def
        --Para Trancas y Barrancas
        if v.calculate_end_of_hand then
            SMODS.Jokers[joker.slug].calculate_end_of_hand = v.calculate_end_of_hand
        end

        --if tooltip is present, add jokers tooltip
        if (v.tooltip ~= nil) then
            SMODS.Jokers[joker.slug].tooltip = v.tooltip
        end
    end
    --Create sprite atlas

end

----------------------------------------------
------------MOD CODE END----------------------
