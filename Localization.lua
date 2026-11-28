-- Localization.lua | 2026-11-28 17:42
-- Hooligan Numer Jeden by Tomasz Ortyl
-- CENTRALNA LOKALIZACJA PL / EN
-- POLSKI BEZ ZNAKOW DIAKRYTYCZNYCH - FONT VCROSDMono

Localization = {
    currentLanguage = "PL",

    strings = {
        PL = {
            start = "START",
            options = "OPCJE",
            language = "JEZYK",
            polish = "POLSKI",
            english = "ANGIELSKI",
            back = "WSTECZ",

            choose_team = "WYBIERZ TEAM",
            choose_team_card = "WYBIERZ KARTY TEAMU",
            choose_20_26 = "WYBIERZ OD 20 DO 26 HERO",
            max_6_copies = "MAX 6 KOPII JEDNEGO HERO",
            your_team = "TWOJ TEAM:",
            go = "GO",

            tactic_card_activated = "KARTA AKTYWOWANA!",
            tactic_defense_call = "OBRONA!",
            tactic_tempo_call = "TEMPO!",
            tactic_respect_call = "RESPEKT!",
            tactic_second_shift_call = "DO ATAKU!",
            tactic_franco_call = "W KUPIE SILA!",
            tactic_backline_call = "W TYCH Z TYLU!",
            tactic_alberto_call = "JAZDA!",
            tactic_used = "UZYTA",

            tactic_maria_name = "MARIA SP. Z O.O.",
            tactic_maria_bonus = "+25HP",
            tactic_maria_info_1 = "DLA WSZYSTKICH",
            tactic_maria_info_2 = "HERO NA ARENIE",

            tactic_sasha_name = "BRON BAZE!",
            tactic_sasha_bonus = "OBRONA",
            tactic_sasha_info_1 = "TRZYMAJ LINIE",
            tactic_sasha_info_2 = "DO KONCA FALI",

            gate = "BRAMA",

            defeat_dead = "TO KONIEC, TRUP.",
            back_to_team = "KONIEC",

            stage_clear = "WYGRANA!",
            stage_clear_subtitle = "GDYBY NIE JA, TO... NIE WIEM?!",
            continue = "KONTYNUUJ",
            active = "AKTYWNY",

            team_break_them = "WAL W NICH!",
            team_stand_strong = "TRZYMAJ FASON!",
            team_press_on = "NAPIERAJ!",
            team_make_bleed = "NIECH KRWAWI!",
            team_hold_line = "TRZYMAJ POZYCJE!",
            team_open_fire = "DESZCZ BUTELEK I CEGIEL!",
            team_go_wild = "ZASZALEJ!",
            team_stay_close = "WSZYSCY RAZEM!",
            team_no_one_left = "ALE PUSTKI!",
            team_get_him = "NA NICH!",

            stun = "STUN",
            exposed = "EXPOSED",
            rage = "RAGE",
            cute = "CUTE",
            dead = "DEAD",
            pain = "PAIN",
            bang = "BANG",
            take_it = "TAKE IT",
        },

        EN = {
            start = "START",
            options = "OPTIONS",
            language = "LANGUAGE",
            polish = "POLISH",
            english = "ENGLISH",
            back = "BACK",

            choose_team = "CHOOSE TEAM",
            choose_team_card = "CHOOSE TEAM CARDS",
            choose_20_26 = "CHOOSE FROM 20 TO 26 HERO",
            max_6_copies = "MAX 6 COPIES OF ONE HERO",
            your_team = "YOUR TEAM:",
            go = "GO",

            tactic_card_activated = "CARD ACTIVATED!",
            tactic_defense_call = "DEFENSE!",
            tactic_tempo_call = "FAST!",
            tactic_respect_call = "RESPECT!",
            tactic_second_shift_call = "CHARGE!",
            tactic_franco_call = "STRENGTH IN NUMBERS!",
            tactic_backline_call = "GET THE BACKLINE!",
            tactic_alberto_call = "GO!",
            tactic_used = "USED",

            tactic_maria_name = "MARIA MEDICAL LTD.",
            tactic_maria_bonus = "+25HP",
            tactic_maria_info_1 = "FOR ALL HEROES",
            tactic_maria_info_2 = "IN THE ARENA",

            tactic_sasha_name = "DEFEND THE BASE!",
            tactic_sasha_bonus = "DEFENSE",
            tactic_sasha_info_1 = "HOLD THE LINE",
            tactic_sasha_info_2 = "UNTIL WAVE ENDS",

            gate = "GATE",

            defeat_dead = "YOU'RE DEAD!",
            back_to_team = "END",

            stage_clear = "STAGE CLEAR!",
            stage_clear_subtitle = "WITHOUT ME? YOU\'D STILL BE AT THE GATE.",
            continue = "CONTINUE",
            active = "ACTIVE!",

            team_break_them = "BREAK THEM!",
            team_stand_strong = "STAND STRONG!",
            team_press_on = "PRESS ON!",
            team_make_bleed = "MAKE 'EM BLEED!",
            team_hold_line = "HOLD THE LINE!",
            team_open_fire = "OPEN FIRE!",
            team_go_wild = "GO WILD!",
            team_stay_close = "STAY CLOSE!",
            team_no_one_left = "NO ONE LEFT!",
            team_get_him = "GET HIM!",

            stun = "STUN",
            exposed = "EXPOSED",
            rage = "RAGE",
            cute = "CUTE",
            dead = "DEAD",
            pain = "PAIN",
            bang = "BANG",
            take_it = "TAKE IT",
        }
    }

}

function Localization:load()
    local saved = readLocalData("language", "PL")

    if saved ~= "PL" and saved ~= "EN" then
        saved = "PL"
    end

    self.currentLanguage = saved
end

function Localization:setLanguage(lang)
    if lang ~= "PL" and lang ~= "EN" then
        return false
    end

    self.currentLanguage = lang
    saveLocalData("language", lang)
    return true
end

function Localization:get(key)
    local lang = self.strings[self.currentLanguage] or self.strings.EN
    return lang[key] or self.strings.EN[key] or key
end

function L(key)
    return Localization:get(key)
end

function SetLanguage(lang)
    return Localization:setLanguage(lang)
end
