-- Lang.lua | 2026-12-14
-- KierO by Tomasz Ortyl / Kreatywny Tomek
-- Języki i waluty. Klucze tłumaczeń to polskie napisy z Main.lua, a tabele
-- TR.<kod> są w zakładkach Lang_<kod>. Napisy rysowane przez text() i
-- mierzone przez textSize() są tłumaczone automatycznie; PDF, podpisy
-- zdjęć, Kalendarz i komunikaty wołają T()/TF()/TD() jawnie.

LANGS = {
    {code="pl",name="Polski",currency="PLN"},
    {code="en",name="English",currency="GBP"},
    {code="de",name="Deutsch",currency="EUR"},
    {code="fr",name="Français",currency="EUR"},
    {code="es",name="Español",currency="EUR"},
    {code="pt",name="Português",currency="EUR"},
    {code="it",name="Italiano",currency="EUR"},
    {code="ro",name="Română",currency="RON"},
    {code="lt",name="Lietuvių",currency="EUR"},
    {code="lv",name="Latviešu",currency="EUR"},
    {code="sr",name="Srpski",currency="RSD"},
    {code="tr",name="Türkçe",currency="TRY"},
    {code="uk",name="Українська",currency="UAH"},
    {code="ru",name="Русский",currency="RUB"},
}

-- symbol, symbol przed kwotą, separator dziesiętny
CURRENCIES = {
    {code="PLN",symbol="zł",dec=","},
    {code="EUR",symbol="€",dec=","},
    {code="GBP",symbol="£",dec=","},
    {code="CHF",symbol="CHF",dec=","},
    {code="CZK",symbol="Kč",dec=","},
    {code="HUF",symbol="Ft",dec=","},
    {code="RON",symbol="lei",dec=","},
    {code="BGN",symbol="лв",dec=","},
    {code="RSD",symbol="RSD",dec=","},
    {code="TRY",symbol="₺",dec=","},
    {code="UAH",symbol="₴",dec=","},
    {code="RUB",symbol="₽",dec=","},
    {code="NOK",symbol="kr",dec=","},
    {code="SEK",symbol="kr",dec=","},
    {code="DKK",symbol="kr.",dec=","},
}

TR = TR or {}
LANG = "pl"
local dict
local currency = CURRENCIES[1]

local function find(list,code)
    for _,item in ipairs(list) do if item.code==code then return item end end
end

function setLanguage(code)
    if not find(LANGS,code) then code="pl" end
    LANG=code
    dict=code~="pl" and TR[code] or nil
end

function setCurrency(code)
    currency=find(CURRENCIES,code) or CURRENCIES[1]
end

function currentCurrency() return currency end
function languageName(code) local l=find(LANGS,code or LANG) return l and l.name or code end
function defaultCurrency(code) local l=find(LANGS,code or LANG) return l and l.currency or "PLN" end

function T(s)
    if dict and type(s)=="string" then
        local t=dict[s]
        if t then return t end
    end
    return s
end

function TF(key,...) return string.format(T(key),...) end
function TD(fmt,date) return os.date(T(fmt),date) end

-- Polska odmiana liczebników: 1, 2–4 (bez 12–14), reszta.
function TP(n,one,few,many)
    local d,t=n%10,n%100
    if n==1 then return TF(one,n) end
    if d>=2 and d<=4 and (t<12 or t>14) then return TF(few,n) end
    return TF(many,n)
end

-- Kwota z groszy, np. "1250,00 zł", "12,50 £", "12,50 CHF" (CT: wspólny zapis – kwota, przecinek, symbol).
function moneyText(cents)
    local sign=cents<0 and "−" or ""
    cents=math.abs(cents)
    local value=string.format("%d%s%02d",math.floor(cents/100),currency.dec,cents%100)
    if currency.before then return sign..currency.symbol..value end
    return sign..value.." "..currency.symbol
end

-- Wpisywana kwota (cyfry z przecinkiem) z symbolem waluty.
function moneyInput(raw)
    if currency.dec=="." then raw=raw:gsub(",",".") end
    if currency.before then return currency.symbol..raw end
    return raw.." "..currency.symbol
end

-- Kwota bez zer po przecinku ("12 zł" zamiast "12,00 zł").
function moneyShort(cents)
    if cents%100~=0 then return moneyText(cents) end
    local sign=cents<0 and "−" or ""
    local value=tostring(math.floor(math.abs(cents)/100))
    if currency.before then return sign..currency.symbol..value end
    return sign..value.." "..currency.symbol
end

local rawText, rawTextSize = text, textSize
function text(s,...) return rawText(T(s),...) end
function textSize(s,...) return rawTextSize(T(s),...) end

-- Komunikaty viewer.alert(treść, tytuł) też po przetłumaczeniu.
pcall(function()
    local rawAlert = viewer.alert
    viewer.alert = function(message, title, ...)
        return rawAlert(T(message), T(title), ...)
    end
end)
