-- TODO ANDROID | Lista kontrolna przed wydaniem aplikacji
-- Android = LÖVE 11.5 (KierO/love + KierO/android). Gałęzie "if LOVE_BRIDGE" w openCapture,
-- "Z galerii", exportReceipt i calendarReminder; na iPadzie (Codea) LOVE_BRIDGE = nil.
-- Poniższe punkty są już zrobione w kodzie, ale nadal trzeba je sprawdzić na telefonie.
-- [ ] Skaner CMR jest już w aplikacji. W openCapture zastąpić Apple VisionKit
--     skanerem na Androida. Sprawdzić skany jednej i wielu stron oraz anulowanie.
-- [ ] Aparat i galeria (openCapture, pick.photo) – sprawdzić uprawnienia,
--     obrót zdjęć oraz wybór kilku załączników na fizycznym telefonie.
-- [ ] Sprawdzić wszystkie miejsca zapisu i odczytu danych (storage.project,
--     persistTrips, saveMemos, profil). Po ponownym uruchomieniu zweryfikować
--     trasy, rozliczenia, raty, notatki i ustawienia.
-- [ ] Android: utworzyć przy pierwszym zapisie trwały katalog danych aplikacji
--     KIERO/{CMR,loading,unloading} (docFolder). Zachować nazwy niezależnie od języka:
--     typ_RRRRMMDD_GGMMSS_zestaw_strona.jpg lub .png. Przenieść indeks kiero-documents.
--     Sprawdzić ponowne uruchomienie, brak miejsca, eksport przez FileProvider,
--     usuwanie wielu zestawów i zachowanie oryginałów w galerii oraz rozliczeń.
-- [ ] Paragony i podsumowania PDF (exportReceipt) – zastąpić mechanizmy iOS.
--     Sprawdzić pliki tymczasowe, wybór folderu, zapis i otwieranie PDF.
-- [ ] WhatsApp na Androidzie (shareImages, caption) – sprawdzić wysyłkę CMR,
--     załadunku i rozładunku. U odbiorcy potwierdzić komplet i kolejność zdjęć
--     oraz podpis z rodzajem działania, imieniem, nazwiskiem, datą i godziną.
--     Sprawdzić też anulowanie i udostępnianie bez zainstalowanego WhatsAppa.

-- Pierwszy ekran planera kierowcy dla Codea Modern. Wklej do zakładki Main w Codea.
-- Zgodność Lua 5.4 (Codea na iPadzie/iPhonie): string.format("%d", 3.5) w Lua 5.4 rzuca błąd,
-- a w LuaJIT (Android) obcina. Tu w Lua 5.3+ liczby niecałkowite dla %d/%i/%x/%X/%o/%c są zaokrąglane w dół.
if math.type and not KIERO_FORMAT_SHIM then
    KIERO_FORMAT_SHIM=true
    local rawFormat=string.format
    string.format=function(fmt,...)
        local n=select("#",...)
        if n==0 or type(fmt)~="string" or not fmt:find("%%") then return rawFormat(fmt,...) end
        local args={...}
        local i=0
        for spec in fmt:gmatch("%%[-+ #0]*%d*%.?%d*([%a%%])") do
            if spec~="%" then
                i=i+1
                local v=args[i]
                if (spec=="d" or spec=="i" or spec=="x" or spec=="X" or spec=="o" or spec=="c")
                    and type(v)=="number" and math.type(v)=="float" then
                    args[i]=(v==v and v~=math.huge and v~=-math.huge) and math.floor(v) or 0
                end
            end
        end
        return rawFormat(fmt,table.unpack(args,1,n))
    end
end

local ink, card, blue, orange, white, muted, yellow, lime
local monthView=false
local hits, selected, weekOffset, menu, screen
local days = {"Poniedziałek", "Wtorek", "Środa", "Czwartek", "Piątek", "Sobota", "Niedziela"}
local months = {"Styczeń","Luty","Marzec","Kwiecień","Maj","Czerwiec",
    "Lipiec","Sierpień","Wrzesień","Październik","Listopad","Grudzień"}
local weekdays = {"Pn","Wt","Śr","Cz","Pt","So","Nd"}
local activeTrip, receiptTrip, tripHistory, flow, tripDraft
local flowError, entryDraft
local entryIcons = {}
local bonusKind = {
    key="bonuses",marker="★",title="Bonusy ★",dayTitle="Bonusy w tym dniu",
    legend="★ Dzień z zapisanym bonusem",add="Dodaj bonus",save="Zapisz bonus",
    remove="Usuń bonus",confirm="Usunąć ten bonus?",note="Za co ten bonus?:"
}
local advanceKind = {
    key="advances",marker="−",title="Zaliczki −",dayTitle="Zaliczki w tym dniu",
    legend="− Dzień z zapisaną zaliczką",add="Wzięta zaliczka",save="Zapisz zaliczkę",
    remove="Usuń zaliczkę",confirm="Usunąć tę zaliczkę?",note="Notatka do zaliczki"
}
local green = {21,132,79}
local credit = {125,232,164}
-- Koszty: do zwrotu (dolicza się do wypłaty, nie do zarobku), twój koszt (tylko zapis),
-- potrącenie (zmniejsza zarobek i wypłatę). Klucze extrasPlus/extrasMinus zostają ze starych danych.
local K={}
-- U2: notatki bez tematu – stary temat trafia na początek treści.
function K.migrateMemos(list)
    for _,item in ipairs(list or {}) do
        if item.title and item.title~="" then
            local body=item.body or ""
            item.body=body~="" and (item.title.."\n"..body) or item.title
        end
        item.title=nil
    end
    return list
end
local costPlus = {key="extrasPlus",marker="+",add="Koszt do zwrotu",save="Zapisz koszt",
    note="Opis kosztu",dayTitle="Koszt do zwrotu",remove="Usuń wpis",confirm="Usunąć ten wpis?",
    sub="firma oddaje",hint="Kwotę doliczymy do „Do wypłaty”. Zarobek się nie zmienia.",stripe={125,232,164}}
local costMinus = {key="extrasMinus",marker="−",add="Potrącenie",save="Zapisz koszt",
    note="Opis kosztu",dayTitle="Potrącenie",remove="Usuń wpis",confirm="Usunąć ten wpis?",
    sub="firma odejmuje od pensji",hint="Kwotę odejmiemy od zarobku i od „Do wypłaty”.",stripe={176,120,240}}
K.costOwn = {key="costsOwn",marker="·",add="Twój koszt",save="Zapisz koszt",
    note="Opis kosztu",dayTitle="Twój koszt",remove="Usuń wpis",confirm="Usunąć ten wpis?",
    sub="nikt nie oddaje",hint="Tylko zapis Twoich wydatków. Wypłata i zarobek się nie zmieniają.",stripe={150,156,170}}
local allKinds = {bonusKind,advanceKind,costPlus,costMinus,K.costOwn}
K.costKinds = {costPlus,K.costOwn,costMinus}
-- Wpływ wpisu na kwotę do wypłaty.
function K.paySign(kind)
    if kind==K.costOwn then return 0 end
    return (kind==advanceKind or kind==costMinus) and -1 or 1
end
local settlementPage = 1
local removal
local historyScroll = {offset=0,limit=0,step=139}
local routeRed = {244,77,77}
local routeGold = {247,224,164}
local routeBlue = {199,229,251}
local routeEnd = {144,0,0}
local routeWhite = {255,255,255}
local documentShade, contactShade = {42,57,82}, {56,73,101}
local welcome
local settingsShade={73,91,122}
local profile,profileDraft,profileField={first="",last=""},nil,nil
-- Język i waluta (Lang.lua): {lang="pl",currency="PLN"}; picker = otwarta lista wyboru.
local settings,picker
-- K: nowe funkcje i stany (Lua pozwala na 200 zmiennych lokalnych w jednym pliku).
local function driverName()
    -- Tryb pracodawcy: imię i nazwisko oglądanego kierowcy.
    if profile.role=="employer" then return K.driver and K.driverLabel(K.driver) or "" end
    return ((profile.first or "").." "..(profile.last or "")):match("^%s*(.-)%s*$")
end
local uiScale, left, bottom, designHeight

local documents,docs
local memos,memo
function setup()
    -- iOS (aplikacja z Xcode): licencja i zakupy przez KierOStore.swift; w samej Codea brak tej klasy.
    if not LOVE_LICENSE and objc and objc.getclass and objc.getclass("KierOStore") then LOVE_LICENSE=K.iosLicense() end
    documents,docs={},nil
    memos,memo={},nil
    viewer.mode = FULLSCREEN
    for marker,name in pairs({["★"]="bonus",["−"]="zaliczka",["±"]="inne",white="biala",memo="notatki",logo="logo"}) do
        local ok,icon = pcall(function()
            return image.read(asset[name])
        end)
        entryIcons[marker] = ok and icon or nil
    end
    ink, card = {24,33,50}, {31,42,61}
    blue, orange = {21,142,242}, {255,161,76}
    white, muted, yellow = {250,249,255}, {189,202,224}, {255,213,78}
    lime = {226,247,148}
    weekOffset, menu, screen = 0, false, "Pulpit"
    selected = (tonumber(os.date("%w")) + 6) % 7 + 1
    removal = nil
    profile,profileDraft,profileField={first="",last=""},nil,nil
    local notes,migrated={},false
    tripHistory={}
    K.pending=nil
    settings,picker=nil,nil
    activeTrip, receiptTrip, flow, tripDraft, flowError = nil, nil, nil, nil, nil
    for _, key in ipairs(storage.project:keys()) do
        local date = key:match("^note%-(%d%d%d%d%-%d%d%-%d%d)$")
        if key == "driver-trips" then
            local state = storage.project[key]
            activeTrip, tripHistory = state.active, state.history or {}
            K.pending=state.pending
        elseif key=="kiero-documents" then documents=storage.project[key] or {}
        elseif key=="kiro-memos" then
            memos=K.migrateMemos(storage.project[key] or {})
        elseif key=="driver-profile" then
            profile=storage.project[key]
        elseif key=="kiero-settings" then
            settings=storage.project[key]
        elseif key=="kiro-memo-import" then migrated=storage.project[key]
        elseif date then
            notes[date] = storage.project[key]
        end
    end
    if not migrated and next(notes) then
        for iso,body in pairs(notes) do
            local y,m,d=iso:match("^(%d+)%-(%d+)%-(%d+)$")
            if body:find("%S") then
                table.insert(memos,{date=os.time{year=tonumber(y),month=tonumber(m),day=tonumber(d),hour=12},body=body})
            end
        end
        storage.project["kiro-memos"]=memos
        storage.project["kiro-memo-import"]=true
        storage.project:flush()
    end
    -- AW: po uruchomieniu zawsze kalendarz miesięczny (kierowca i pulpit firmy).
    monthView=true
    if activeTrip then activeTrip.monthView=true end
    K.firmMonth=true
    if activeTrip and activeTrip.routeWeek then
        selected=(tonumber(os.date("%w"))-tonumber(os.date("%w",activeTrip.start)))%7+1
    end
    setLanguage(settings and settings.lang or "pl")
    setCurrency(settings and settings.currency or defaultCurrency())
    welcome=nil
    K.checkData,K.showBefore=nil,not activeTrip
    K.idCache,K.idLaunch=nil,true
    if not K.pinBooted then
        K.pinBooted=true
        if K.pinOn() then K.pinMode="unlock" end
    end
    K.carsCache,K.empCache,K.driver,K.drvDraft,K.rep=nil,nil,nil,nil,nil
    profile.first,profile.last=profile.first or "",profile.last or ""
    K.installWords()
    local missing=profile.welcomeDone~=true
    if profile.role=="employer" then
        missing=missing or not K.empData().company:find("%S")
        if not missing then
            K.loadDriver(nil)
            K.showBefore=false
            screen="Pulpit firmy"
        end
    else
        missing=missing or not profile.first:find("%S") or not profile.last:find("%S")
    end
    if missing then
        welcome=settings and "role" or "lang"
        screen="Witaj"
    end
    -- T: licencja liczy próbę trybu, w którym jesteśmy; z ekranu zakupu można przejść do drugiego trybu.
    if LOVE_LICENSE and LOVE_LICENSE.setMode then
        LOVE_LICENSE.setMode(profile.role)
        LOVE_LICENSE.onSwitch=function(role)
            if role=="employer" and not K.empData().company:find("%S") then
                profile.role="driver" welcome,screen="employer","Witaj"
            else
                K.switchRole(role)
                -- bez imienia kierowcy: od razu formularz kierowcy, nie wybór trybu
                if role=="driver" and welcome=="role" then welcome="driver" end
            end
        end
    end
end

-- CS: okna powiększone (skala) – obszary dotyku przeliczane na ekran.
function K.xf(x,y,w,h)
    local f=K.popXf
    if not f then return x,y,w,h end
    return f.tx+(x-f.ox)*f.s,f.ty+(y-f.oy)*f.s,(w or 0)*f.s,(h or 0)*f.s
end
local function box(x,y,w,h,c,r)
    style.fill(table.unpack(c))
    rect(x,y,w,h,r or 14)
    local cap=K.cap
    if cap then
        x,y,w,h=K.xf(x,y,w,h)
        cap.x1,cap.y1=math.min(cap.x1 or x,x),math.min(cap.y1 or y,y)
        cap.x2,cap.y2=math.max(cap.x2 or x+w,x+w),math.max(cap.y2 or y+h,y+h)
    end
end

-- Zamykanie okienek dotknięciem tła: podczas rysowania okna zapamiętujemy jego obszar
-- (box) i przycisk Anuluj/Wróć; dotknięcie poza oknem działa jak ten przycisk.
K.backTitles={["Anuluj"]=1,["Wróć"]=2,["Nie teraz"]=3}
function K.overlayBegin() K.cap={} end
function K.captureBack(title,action)
    local cap=K.cap
    local rank=cap and K.backTitles[title]
    if rank and (not cap.rank or rank<cap.rank) then cap.rank,cap.back=rank,action end
end
function K.overlayEnd(fallback,dirty)
    local cap=K.cap
    K.cap=nil
    local back=cap and cap.back or fallback
    if not cap or not back then return end
    if cap.x1 then
        table.insert(hits,1,{x=cap.x1,y=cap.y1,w=cap.x2-cap.x1,h=cap.y2-cap.y1,action=function() end})
    end
    table.insert(hits,1,{x=0,y=0,w=390,h=designHeight,action=function()
        local save=dirty and dirty()
        if save and K.askLeave then
            K.askLeave(save,nil,back)
        else
            back()
        end
    end})
end

local function dot(x,y,c,size)
    style.shapeMode(CENTER)
    style.fill(table.unpack(c))
    ellipse(x,y,size,size)
    style.shapeMode(CORNER)
end

-- Linia (kreska trasy, ikony): grubość w punktach projektu.
function K.strokeLine(x1,y1,x2,y2,width,c)
    style.stroke(table.unpack(c))
    style.strokeWidth(width)
    line(x1,y1,x2,y2)
    style.noStroke()
end

-- Okrąg bez wypełnienia (globus).
function K.ring(x,y,w,h,width,c)
    style.shapeMode(CENTER)
    style.fill(0,0,0,0)
    style.stroke(table.unpack(c))
    style.strokeWidth(width)
    ellipse(x,y,w,h)
    style.noStroke()
    style.shapeMode(CORNER)
end

-- Ikona domku (powrót na Pulpit), środek w (x,y).
function K.homeIcon(x,y,c)
    K.strokeLine(x-10,y+1,x,y+10,2.4,c)
    K.strokeLine(x,y+10,x+10,y+1,2.4,c)
    style.fill(table.unpack(c))
    rect(x-7,y-10,14,2.4)
    rect(x-7,y-10,2.4,11)
    rect(x+4.6,y-10,2.4,11)
    rect(x-2,y-10,4,6,1)
    dot(x,y+10,c,2.4)
end

-- Ikona globusa (język), środek w (x,y), średnica d.
function K.globeIcon(x,y,d,c)
    K.ring(x,y,d,d,1.6,c)
    K.ring(x,y,d*0.45,d,1.4,c)
    K.strokeLine(x-d/2,y,x+d/2,y,1.4,c)
    K.strokeLine(x-d*0.42,y+d*0.25,x+d*0.42,y+d*0.25,1.2,c)
    K.strokeLine(x-d*0.42,y-d*0.25,x+d*0.42,y-d*0.25,1.2,c)
end

-- UTF-8: kod znaku i znak z kodu (nazwiska w różnych alfabetach).
function K.utfCode(ch)
    local b1,b2,b3=ch:byte(1,3)
    if b1<128 then return b1 end
    if b1<224 then return (b1-192)*64+(b2-128) end
    return (b1-224)*4096+(b2-128)*64+(b3-128)
end
function K.utfChar(cp)
    if cp<128 then return string.char(cp) end
    if cp<2048 then return string.char(192+math.floor(cp/64),128+cp%64) end
    return string.char(224+math.floor(cp/4096),128+math.floor(cp/64)%64,128+cp%64)
end

-- WIELKIE litery także dla polskich, bałtyckich, tureckich i cyrylicy.
function K.upperText(value)
    local out={}
    for ch in (value or ""):gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        local cp=K.utfCode(ch)
        if cp>=97 and cp<=122 then cp=cp-32
        elseif cp>=0xE0 and cp<=0xFE and cp~=0xF7 then cp=cp-32
        elseif (cp>=0x100 and cp<=0x137) or (cp>=0x14A and cp<=0x177) then
            if cp%2==1 then cp=cp-1 end
        elseif (cp>=0x139 and cp<=0x148) or (cp>=0x179 and cp<=0x17E) then
            if cp%2==0 then cp=cp-1 end
        elseif cp==0x131 then cp=73
        elseif cp>=0x430 and cp<=0x44F then cp=cp-32
        elseif cp>=0x450 and cp<=0x45F then cp=cp-80
        elseif cp==0x491 then cp=0x490 end
        out[#out+1]=K.utfChar(cp)
    end
    return table.concat(out)
end

local function label(value,x,y,size,c,bold)
    value = tostring(value)
    style.font(bold and "HelveticaNeue-Bold" or "HelveticaNeue")
    style.fontSize(size)
    style.fill(table.unpack(c or white))
    local width, height = textSize(value)
    text(value,x,y,math.ceil(width)+4,math.ceil(height)+2)
    return width
end

-- Napis zmniejszany, aż zmieści się w maxWidth (dłuższe słowa w innych językach).
local function fitLabel(value,x,y,size,c,bold,maxWidth)
    local fitted=size
    style.font(bold and "HelveticaNeue-Bold" or "HelveticaNeue")
    style.fontSize(fitted)
    while fitted>7 and textSize(value)>maxWidth do
        fitted=fitted-0.5
        style.fontSize(fitted)
    end
    return label(value,x,y+(size-fitted)/2,fitted,c,bold)
end

local function drawEntryIcon(marker,x,y,size,foreground)
    local icon = entryIcons[marker]
    if icon then
        style.spriteMode(CENTER)
        sprite(icon,x+size/2,y+size/2,size,size)
    else
        label(marker,x,y,math.min(11,size),foreground,true)
    end
end

local function target(x,y,w,h,action)
    x,y,w,h=K.xf(x,y,w,h)
    hits[#hits+1] = {x=x,y=y,w=w,h=h,action=action,key=K.keyMark}
end

local function weekdayIndex(date)
    return (tonumber(os.date("%w",date))+6)%7+1
end

local function firstWeekday()
    return activeTrip and activeTrip.routeWeek and weekdayIndex(activeTrip.start) or 1
end

local function dayDate(day)
    local today = os.date("*t")
    local weekday = (today.wday + 6 - firstWeekday()) % 7
    return os.time({year=today.year, month=today.month,
        day=today.day-weekday+day-1+weekOffset*7, hour=12})
end

local function focusDate(date)
    selected=(weekdayIndex(date)-firstWeekday())%7+1
    weekOffset=0
    weekOffset=math.floor((date-dayDate(selected))/604800+0.5)
end

local function dayKey()
    return os.date("%Y-%m-%d",dayDate(selected))
end

local memoScreen="Przegląd"
local function memoColor(item)
    return item.color=="red" and {255,94,94} or item.color=="yellow" and yellow or white
end
-- Kategorie notatek: kolor (zapisany w notatce) → nazwa i ikona kropki.
K.memoCategories={
    {color="red",name="Auto",icon="−"},
    {color="yellow",name="Notka",icon="★"},
    {color="white",name="Inne",icon="white"},
}
function K.memoCategory(item)
    for _,cat in ipairs(K.memoCategories) do
        if cat.color==(item.color or "white") then return cat end
    end
    return K.memoCategories[3]
end
local function memoDraft(date,item)
    return {date=date,title="",color=item and item.color or "white",body=item and item.body or ""}
end
local function beginNote(date,item)
    memo={scroll={limit=0,offset=0,step=108},fromDashboard=true,original=item,draft=memoDraft(date,item)}
    screen=memoScreen
end

local function noon(year,month,day)
    return os.time({year=year,month=month,day=day,hour=12})
end

local function todayNoon()
    local today = os.date("*t")
    return noon(today.year,today.month,today.day)
end

local function tripColors(trip,date,endDate)
    if date<trip.start or date>endDate then return nil end
    if trip.finish==date then return routeEnd,routeWhite end
    if trip.start==date then return routeRed,routeWhite end
    return routeBlue,routeRed
end

-- Miejsce dnia w zakończonej trasie: "start", "mid", "end", "single" albo nil.
K.routeLine={91,183,201}
function K.finishedTripRole(date)
    for _,trip in ipairs(tripHistory) do
        if trip.finish and date>=trip.start and date<=trip.finish then
            if trip.start==trip.finish then return "single" end
            if date==trip.start then return "start" end
            if date==trip.finish then return "end" end
            return "mid"
        end
    end
end

local function calendarRouteColors(date,today,showHistory)
    if date==today then return blue,routeWhite end
    if activeTrip then
        local background,foreground = tripColors(activeTrip,date,math.max(today,activeTrip.start))
        if background then return background,foreground end
    end
    if not showHistory then return end
    return K.historyColors(date)
end

function K.historyColors(date)
    for index=#tripHistory,1,-1 do
        local trip = tripHistory[index]
        if date>trip.start and date<trip.finish then return routeGold,ink end
        local background,foreground = tripColors(trip,date,trip.finish)
        if background then return background,foreground end
    end
end

function K.rawCents(c) return c and (tostring(math.floor(c/100))..(c%100~=0 and string.format(",%02d",c%100) or "")) or "" end
function K.basePrompt() return T("Wpisz sumę podstawy").." · "..currentCurrency().symbol end
-- CB/CC: podstawa miesięczna – liczy się od dnia wypłaty (trip.baseDay). Podstawa za miesiąc trafia
-- raz: do trasy trwającej w dniu wypłaty, a gdy wtedy nie ma trasy – do najbliższej następnej.
-- CI: trasy kierowcy mają listę potwierdzonych podstaw trip.baseMonths {y,m,amount,date};
-- trip.baseNo – kierowca nie dolicza podstawy do tej trasy; trip.baseAdd – lista do utworzenia.
function K.monthKey(y,m) return string.format("%04d-%02d",y,m) end
function K.payDate(y,m,day)
    local dim=os.date("*t",os.time{year=y,month=m+1,day=0,hour=12}).day
    return os.time{year=y,month=m,day=math.min(day,dim),hour=12}
end
function K.tripBase(trip,untilDate)
    if trip.summary or trip.baseNo then return 0,{} end
    local orig=trip._orig or trip
    if trip.baseAdd and not trip.baseMonths then
        if trip.finish or orig==activeTrip then
            local _,l=K.baseLegacy(trip,trip.finish or todayNoon())
            trip.baseMonths,trip.baseAdd=l,nil
        end
    end
    if trip.baseMonths then
        -- CP: każda podstawa z listy liczy się od razu (bez dnia wypłaty).
        local list,total={},0
        for _,e in ipairs(trip.baseMonths) do list[#list+1]=e total=total+e.amount end
        return total,list
    end
    return K.baseLegacy(trip,untilDate)
end
function K.baseLegacy(trip,untilDate)
    local list,total={},0
    if not trip.base or trip.base<=0 or trip.summary then return 0,list end
    local last=math.min(untilDate,trip.finish or untilDate)
    if last<trip.start then return 0,list end
    local day=trip.baseDay or 1
    local t,lt=os.date("*t",trip.start),os.date("*t",last)
    local y,m=t.year,t.month-1
    if m<1 then m,y=12,y-1 end
    local function add(yy,mm)
        if trip.baseSkip and trip.baseSkip[K.monthKey(yy,mm)] then return end
        list[#list+1]={y=yy,m=mm,amount=trip.base,date=K.payDate(yy,mm,trip.baseDay or 1)}
        total=total+trip.base
    end
    while y<lt.year or (y==lt.year and m<=lt.month) do
        local pay=K.payDate(y,m,day)
        if pay>=trip.start and pay<=last then
            add(y,m)
        elseif pay<trip.start then
            -- Ostatni dzień wypłaty przed startem: tylko gdy żadna inna trasa go nie zabrała.
            local nt=os.date("*t",trip.start)
            local nextPay=K.payDate(m==12 and y+1 or y,m==12 and 1 or m+1,day)
            local earlier=false
            for _,o in ipairs(K.allTrips()) do
                if o~=(trip._orig or trip) and not o.summary and o.start and o.start<trip.start then earlier=true break end
            end
            if nextPay>=trip.start and earlier then
                local free=true
                local self=trip._orig or trip
                for _,o in ipairs(K.allTrips()) do
                    if o~=self and not o.summary and o.start then
                        local of=o.finish or todayNoon()
                        if (o.start<=pay and of>=pay) or (o.start>pay and o.start<trip.start) then free=false break end
                    end
                end
                if free then add(y,m) end
            end
        end
        m=m+1
        if m>12 then m,y=1,y+1 end
    end
    return total,list
end
local function tripTotals(trip,untilDate)
    if trip.summary then return trip.days,trip.earned,trip.base or 0 end
    -- Round the difference between local noons to absorb DST shifts.
    local count = math.max(0,math.floor((untilDate-trip.start)/86400+0.5)+1)
    local earned = count>0 and trip.firstRate+(count-1)*trip.rate or 0
    if count>0 and trip.lastRate and untilDate==trip.finish then
        earned = count==1 and trip.lastRate or earned-trip.rate+trip.lastRate
    end
    local base=K.tripBase(trip,untilDate)
    return count,earned+base,base
end

local function money(cents)
    return moneyText(cents)
end

-- CC: wpis w rozliczeniu = waluta główna (bez e.cur) i nie oznaczony e.off.
-- DG: e.myOnly – „Tylko w Mój Paragon” (nie do rozliczenia z firmą).
function K.inSettle(e) return not e.myOnly and (not e.cur or e.cur==currentCurrency().code) end
local function entryTotal(trip,key)
    local total = key=="bonuses" and (trip.bonus or 0) or 0
    for _,entry in ipairs(trip[key] or {}) do if K.inSettle(entry) then total=total+entry.amount end end
    return total
end
function K.settleCount(trip,key)
    local n=0
    for _,e in ipairs(trip[key] or {}) do if K.inSettle(e) then n=n+1 end end
    return n
end
-- CK: własne linijki Mojego Paragonu (e.my) – w paragonie osobno, poza zbiorczymi wierszami.
function K.noMy(trip,key)
    local t=key=="bonuses" and (trip.bonus or 0) or 0
    for _,e in ipairs(trip[key] or {}) do if K.inSettle(e) and not e.my then t=t+e.amount end end
    return t
end
function K.noMyCount(trip,key)
    local n=0
    for _,e in ipairs(trip[key] or {}) do if K.inSettle(e) and not e.my then n=n+1 end end
    return n
end
function K.myLines(trip)
    local out={}
    for _,key in ipairs({"extrasPlus","extrasMinus"}) do
        for _,e in ipairs(trip[key] or {}) do
            if e.my then
                local minus=key=="extrasMinus"
                local name=(minus and T("Potrącenie") or T("Do zwrotu"))..": "..((e.note or "")~="" and e.note or T("Własna linijka"))
                out[#out+1]={name=name,value=(minus and "−" or "+")..K.curMoney(e.amount,e.cur),minus=minus}
            end
        end
    end
    return out
end
-- Kwota w podanej walucie (EUR/GBP/CHF) albo w walucie użytkownika.
function K.curMoney(cents,code)
    if not code then return money(cents) end
    local old=currentCurrency().code
    setCurrency(code)
    local text=moneyText(cents)
    setCurrency(old)
    return text
end
K.extraCurs={"EUR","GBP","CHF"}
-- Bloki obcych walut trasy: {code,bonuses,plus,minus,total}; mine=true liczy też wpisy poza rozliczeniem.
function K.foreignBlocks(trip,mine)
    local out={}
    for _,code in ipairs(K.extraCurs) do
        local b={code=code,bonuses=0,plus=0,minus=0,n=0}
        for key,field in pairs({bonuses="bonuses",extrasPlus="plus",extrasMinus="minus"}) do
            for _,e in ipairs(trip[key] or {}) do
                if e.cur==code and not e.myOnly then b[field]=b[field]+e.amount b.n=b.n+1 end
            end
        end
        b.total=b.bonuses+b.plus-b.minus
        if b.n>0 and code~=currentCurrency().code then out[#out+1]=b end
    end
    return out
end

local function addDailyEntries(totals,trip,key)
    for _,entry in ipairs(trip[key] or {}) do
        totals[entry.date] = (totals[entry.date] or 0) + entry.amount
    end
end

local function openEntryCalendar(returnFlow)
    local today = os.date("*t")
    entryDraft = {year=today.year,month=today.month,selected=todayNoon(),
        returnFlow=returnFlow}
    flow,flowError="entryCalendar",nil
end

-- Wpisy z dni poza trasą (gdy nie ma trwającej trasy) czekają w K.pending
-- i przechodzą do następnej trasy przy jej starcie.
function K.mergePending()
    local p=K.pending
    if not (activeTrip and p) then return end
    for _,key in ipairs({"bonuses","advances","extrasPlus","extrasMinus","costsOwn"}) do
        for _,entry in ipairs(p[key] or {}) do
            activeTrip[key]=activeTrip[key] or {}
            table.insert(activeTrip[key],entry)
        end
    end
    K.pending=nil
end

local function persistTrips()
    if profile.role=="employer" and not K.driver then return end
    K.mergePending()
    local state = {active=activeTrip,history=tripHistory,pending=K.pending}
    storage.project[K.tripsKey()] = state
    storage.project:flush()
end

-- Wszystkie miejsca z wpisami: trwająca trasa, historia i wpisy oczekujące.
-- Czy po dniu `date` zaczyna się inna trasa (pomijając `skip`)?
function K.tripAfter(date,skip)
    for _,trip in ipairs(K.allTrips()) do
        if trip~=skip and trip.start and trip.start>date then return true end
    end
    return false
end
function K.allTrips()
    local list={}
    if activeTrip then list[#list+1]=activeTrip end
    for _,trip in ipairs(tripHistory) do list[#list+1]=trip end
    if K.pending then list[#list+1]=K.pending end
    return list
end

-- Gdzie zapisać wpis z danego dnia: zakończona trasa obejmująca dzień,
-- inaczej trwająca trasa, a bez trasy – wpisy oczekujące na następną trasę.
function K.tripForDate(date)
    for _,trip in ipairs(tripHistory) do
        if date>=trip.start and date<=trip.finish then return trip end
    end
    if activeTrip then return activeTrip end
    K.pending=K.pending or {}
    return K.pending
end

local function fullWeeksLabel(weeks)
    return TP(weeks,"(%d pełny tydzień)","(%d pełne tygodnie)","(%d pełnych tygodni)")
end

local function stat(x,y,title,value,accent,trip,kind,sub)
    box(x,y,171,76,card)
    local titleColor = accent or muted
    local width = label(title,x+14,y+50,12,titleColor,true)
    local count = trip and #(trip[kind.key] or {}) or 0
    if count>0 then
        local iconX = x+19+width
        drawEntryIcon(kind.marker,iconX,y+48,17,titleColor)
        if count>1 then
            label("X"..count,iconX+20,y+50,12,titleColor,true)
        end
    end
    local size = sub and 22 or 26
    style.fontSize(size)
    while size>12 and textSize(value)>145 do
        size=size-1
        style.fontSize(size)
    end
    label(value,x+14,sub and y+23 or y+12,size,accent or white,true)
    if type(sub)=="table" then
        -- AN: napis „Do wypłaty:” zostaje w kolorze, kwota ujemna na czerwono.
        local w=label(sub[1],x+14,y+7,11,lime,true)
        fitLabel(sub[2],x+18+w,y+7,11,sub[3] and {255,90,90} or lime,true,142-w)
    elseif sub then fitLabel(sub,x+14,y+7,11,lime,true,146) end
end

local function button(x,y,w,h,title,background,action,foreground)
    box(x,y,w,h,background,9)
    target(x,y,w,h,action)
    fitLabel(title,x+10,y+(h-15)/2,13,foreground or white,true,w-16)
    K.captureBack(title,action)
end

local function openTripFlow()
    if K.readOnly() then viewer.alert(T("Kierowca jest wygaszony – tylko podgląd.")) return end
    flowError = nil
    if activeTrip then
        K.baseAskChain(function()
            local today = os.date("*t")
            tripDraft = {year=today.year,month=today.month,selected=todayNoon()}
            flow = "finishDate"
        end)
    else
        K.beginStart()
    end
end

-- AO: starsza trasa dopisywana w czasie trwającej trasy (kończy się przed jej startem).
function K.startOld()
    if K.readOnly() or not activeTrip then return end
    local last=activeTrip.start-86400
    local t=os.date("*t",last)
    tripDraft={year=t.year,month=t.month,selected=nil,rate="",firstRate="",full=true,
        ticks={},scroll={offset=0},old=true}
    flowError=nil
    flow="date"
end

local function drawTrip(top)
    local y = top-152
    box(18,y,354,83,ink)
    label("DNI W TRASIE",32,y+59,12,muted,true)
    if not activeTrip then
        fitLabel("Brak aktywnej trasy",32,y+24,17,white,true,164)
        if K.noTripButton then
        elseif K.readOnly() then box(232,y+21,126,41,{0.35,0.37,0.42,1}) fitLabel("Wygaszony",244,y+31,15,white,true,102) else
        box(204,y+16,158,51,blue,9)
        target(204,y+16,158,51,openTripFlow)
        local st=K.upperText(T("Start trasy"))
        style.font("HelveticaNeue-Bold") style.fontSize(16)
        fitLabel(st,283-math.min(textSize(st),142)/2,y+33,16,white,true,142) end
        return
    end
    local today = todayNoon()
    local count = tripTotals(activeTrip,today)
    label(count,32,y+23,30,white,true)
    label(fullWeeksLabel(math.floor(count/7)),32,y+8,11,muted)
    for index=0,2 do dot(201,y+27+index*14,muted,3) end
    fitLabel("Start",220,y+49,12,white,true,47)
    label(os.date("%d.%m.%Y",activeTrip.start),270,y+48,14,white,true)
    fitLabel("Dzisiaj",220,y+22,12,lime,true,47)
    label(os.date("%d.%m.%Y",today),270,y+21,14,lime,true)
end

local function netPay(trip,earned)
    return earned+entryTotal(trip,"bonuses")-entryTotal(trip,"advances")
        +entryTotal(trip,"extrasPlus")-entryTotal(trip,"extrasMinus")
end
-- Suma zarobiona: dniówki + bonusy − potrącenia (zaliczki i zwroty kosztów to nie zarobek).
function K.earnedTotal(trip,earned)
    return earned+entryTotal(trip,"bonuses")-entryTotal(trip,"extrasMinus")
end
K.gold={240,186,52}
K.rateLimit=100000
function K.rateWarn() return TF("Stawka ponad %s dziennie? Naciśnij jeszcze raz, by potwierdzić.",money(K.rateLimit)) end
K.red={255,90,90}

local black = {0,0,0}
local function dayLine(title,x,y,width,size,foreground,tile,marker,count,hasOther)
    local suffix = count>1 and "X"..count or ""
    style.font("HelveticaNeue-Bold")
    style.fontSize(10)
    local badgeWidth = suffix=="" and 0 or textSize(suffix)+6
    local available = width-14-(hasOther and 16 or 0)-(count>0 and 18+badgeWidth or 0)
    while size>8 do
        style.fontSize(size)
        if textSize(title)<=available then break end
        size=size-1
    end
    local titleWidth = label(title,x+8,y,size,foreground,true)
    local iconX = x+11+titleWidth
    if hasOther then
        drawEntryIcon("±",iconX,y-1,14,foreground)
        iconX=iconX+16
    end
    if count==0 then return end
    if marker=="−" then iconX=math.max(iconX,x+width/2) end
    drawEntryIcon(marker,iconX,y-1,14,foreground)
    if count>1 then
        if tile==card or tile==routeEnd then
            box(iconX+15,y-1,badgeWidth,14,white,4)
        end
        label(suffix,iconX+18,y,10,black,true)
    end
end

local noteScroll = {offset=0,limit=0}

local function appendAmounts(rows,date,kind,title,color)
    local amounts = {}
    local function collect(trip)
        for _,entry in ipairs(trip[kind.key] or {}) do
            if entry.date==date then
                local value = entry.cur and K.curMoney(entry.amount,entry.cur) or moneyShort(entry.amount)
                amounts[#amounts+1] = value
            end
        end
    end
    for _,trip in ipairs(K.allTrips()) do collect(trip) end
    if #amounts==0 then return end
    style.font("HelveticaNeue-Bold")
    style.fontSize(14)
    local line = title.." · "..amounts[1]
    local marker = kind.marker
    if kind==costPlus or kind==costMinus or kind==K.costOwn then marker="±" end
    for i=2,#amounts do
        local nextAmount = " + "..amounts[i]
        if textSize(line..nextAmount)>300 then
            rows[#rows+1]={value=line,color=color,marker=marker}
            line,marker = "+ "..amounts[i],nil
        else
            line = line..nextAmount
        end
    end
    rows[#rows+1]={value=line,color=color,marker=marker}
end

-- Match a leading byte and its continuation bytes as one character.
local characterPattern = "[%z\1-\127\194-\244][\128-\191]*"

local function shortenedNote(value,maxWidth,size,bold)
    style.font(bold and "HelveticaNeue-Bold" or "HelveticaNeue")
    style.fontSize(size or 13)
    local summary = (value or ""):gsub("%s+"," ")
    if textSize(summary)<=maxWidth then return summary end
    while summary~="" and textSize(summary.."…")>maxWidth do
        local trimmed,removed = summary:gsub(characterPattern.."$","")
        if removed==0 then break end
        summary = trimmed
    end
    return summary.."…"
end

local function drawDailyNotes(top)
    local date = dayDate(selected)
    local rows = {}
    appendAmounts(rows,date,bonusKind,"Bonus",lime)
    appendAmounts(rows,date,advanceKind,"Zaliczka",muted)
    appendAmounts(rows,date,costPlus,"Koszt do zwrotu",credit)
    appendAmounts(rows,date,costMinus,"Potrącenie",orange)
    appendAmounts(rows,date,K.costOwn,"Twój koszt",muted)
    -- BT: pauza tygodniowa w tym dniu (kierowca).
    if not K.isEmployer() then
        for _,line in ipairs(K.restDayLines(date)) do rows[#rows+1]={rest=true,value=line} end
    end
    for _,item in ipairs(memos) do
        if item.date==date then
            local title=item.title and item.title~="" and item.title or item.body
            rows[#rows+1]={editable=true,item=item,value=shortenedNote(title,298)}
        end
    end
    local panelTop = top-523
    local room = math.floor((panelTop-40-math.max(8,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+6))/25)
    local visible = math.min(4,#rows,math.max(1,room))
    local height = 40+visible*25
    local scroll = noteScroll
    if scroll.date~=date then
        scroll.date,scroll.offset,scroll.drag = date,0,nil
    end
    scroll.limit = #rows-visible
    scroll.offset = math.min(scroll.limit,scroll.offset)
    scroll.low,scroll.high = panelTop-height,panelTop
    box(18,scroll.low,354,height,ink)
    local dayTitle=T(days[weekdayIndex(date)]).." · "..os.date("%d.%m",date)
    local dt,ongoing=K.dayTrip(date)
    if dt and not (ongoing and date>todayNoon()) then
        dayTitle=dayTitle.." · "..TF("Dzień trasy: %d",math.floor((date-dt.start)/86400+0.5)+1)
    elseif activeTrip and date>todayNoon() and date>=activeTrip.start and activeTrip.start<=todayNoon() then
        dayTitle=dayTitle.." · "..TF("Będzie dzień trasy: %d",math.floor((date-activeTrip.start)/86400+0.5)+1)
    end
    fitLabel(dayTitle,30,top-548,13,muted,true,330)
    for i=1,visible do
        local row = rows[scroll.offset+i]
        local y = top-574-(i-1)*25
        if row.editable then
            if row.item then
                if entryIcons.memo then drawEntryIcon("memo",30,y-2,18,white) else dot(37,y+7,blue,8) end
            end
            label(row.value,row.item and 54 or 30,y,13,row.item and memoColor(row.item) or white)
            target(18,y-7,354,25,function() beginNote(date,row.item) end)
        elseif row.rest then
            dot(38,y+7,K.restRed,12)
            dot(38,y+7,K.restMark,6)
            fitLabel(row.value,54,y,13,white,true,306)
        else
            if row.marker then drawEntryIcon(row.marker,30,y-2,18,row.color) end
            label(row.value,54,y,14,row.color,true)
        end
    end
    if scroll.limit>0 then
        local track = visible*25
        local thumb = math.max(10,track*visible/#rows)
        local shift = (track-thumb)*scroll.offset/scroll.limit
        box(362,panelTop-30-thumb-shift,3,thumb,muted,1)
    end
end

local function saveMemos()
    if profile.role=="employer" and not K.driver then return end
    storage.project[K.memosKey()]=memos
    storage.project:flush()
end

local selectEntryDay
local function dashboardDay(date)
    entryDraft={fromWeek=true}
    flowError=nil
    selectEntryDay(date)
end

local function dashboardMonth(top,date,today,bonuses,advances,others,marked,restMode)
    local t=os.date("*t",date)
    local offset=weekdayIndex(noon(t.year,t.month,1))-1
    local last=os.date("*t",noon(t.year,t.month+1,0)).day
    local rows=math.ceil((last+offset)/7)
    local step=math.floor(203/rows)
    local w=47
    for i,name in ipairs(weekdays) do
        label(name,33+(i-1)*51,top-302,11,white,true)
    end
    for day=1,last do
        local current=noon(t.year,t.month,day)
        local index=offset+day-1
        local col=index%7
        local x=18+col*51
        local y=top-309-(math.floor(index/7)+1)*step
        local h=step-4
        local bg,fg
        local rests,ds,de
        if restMode then
            -- Widok pauz: dni pauzy jasnoczerwone, bez tras i wpisów.
            rests,ds,de=K.restsOnDay(current)
            if current==today then bg,fg=blue,routeWhite
            elseif #rests>0 then bg,fg=K.restRed,white end
        else
            bg,fg=calendarRouteColors(current,today,true)
        end
        if not bg then
            bg=col>=5 and orange or card
            fg=col>=5 and ink or white
        end
        if current==date then box(x-3,y-3,w+6,h+6,credit,8) end
        box(x,y,w,h,bg,6)
        label(day,x+5,y+(h-14)/2,12,fg,true)
        local cy=y+h/2
        if restMode and #rests>0 then
            local hasStart,hasEnd=false,false
            for _,r in ipairs(rests) do
                if r.start>=ds then hasStart=true end
                if r.finish and r.finish<de then hasEnd=true end
            end
            local x1,x2=x+(day>=10 and 23 or 19),x+w-6
            if not hasEnd then x2=x+w end
            if hasStart then dot(x1+5,cy,K.restMark,10) x1=x1+8 end
            if hasEnd then box(x2-3,cy-7,3,14,K.restMark,1.5) x2=x2-3 end
            if x2>x1 then box(x1,cy-1.5,x2-x1,3,K.restMark,1.5) end
        end
        -- Kreska zakończonej trasy: start ●─, środek ─, koniec ─┤, jeden dzień ●┤.
        local role=not restMode and K.finishedTripRole(current)
        if role then
            local x1=x+(day>=10 and 23 or 19)
            local x2=x+w-6
            if role=="start" or role=="single" then
                dot(x1+5,cy,K.routeLine,10)
                x1=x1+8
            end
            if role=="end" or role=="single" then
                box(x2-3,cy-7,3,14,K.routeLine,1.5)
                x2=x2-3
            end
            box(x1,cy-1.5,x2-x1,3,K.routeLine,1.5)
        end
        -- Kropki wpisów w jednym rzędzie w prawym górnym rogu.
        local marks={}
        if restMode then marked,bonuses,others,advances={},{},{},{} end
        if marked[current] then marks[#marks+1]="memo" end
        if bonuses[current] then marks[#marks+1]="★" end
        if others[current] then marks[#marks+1]="±" end
        if advances[current] then marks[#marks+1]="−" end
        for i,mark in ipairs(marks) do
            local mx,my=x+w-6-(i-1)*8,y+h-6
            if mark=="memo" then
                dot(mx,my,white,8)
                dot(mx,my,{36,101,197},6.5)
            else
                drawEntryIcon(mark,mx-4,my-4,8,fg)
            end
        end
        -- Pierwsze dotknięcie zaznacza dzień, drugie (na zaznaczonym) otwiera okno dnia.
        target(x-2,y-2,51,step,function()
            if current==date then dashboardDay(current) else focusDate(current) end
        end)
    end
    if restMode then
        K.restPaths({first=noon(t.year,t.month,1),offset=offset,rows=rows,days=last,w=w,h=step-4,
            x=function(col) return 18+col*51 end,y=function(row) return top-309-(row+1)*step end})
    end
end

-- CC: strony kafelka Zarobione (przesuwanie w lewo/prawo); aplikacja pamięta ostatnią.
function K.earnPages()
    local pages={"hidden","main"}
    for _,b in ipairs(K.foreignBlocks(activeTrip)) do pages[#pages+1]=b.code end
    return pages
end
function K.earnPageIndex(pages)
    local want=storage.project["kiero-earn-page"] or "main"
    for i,p in ipairs(pages) do if p==want then return i end end
    for i,p in ipairs(pages) do if p=="main" then return i end end
    return 1
end
function K.earnTurn(step)
    local pages=K.earnPages()
    local i=math.max(1,math.min(#pages,K.earnPageIndex(pages)+step))
    storage.project["kiero-earn-page"]=pages[i]
    storage.project:flush()
end
function K.drawEarnTile(x,y)
    local pages=K.earnPages()
    local idx=K.earnPageIndex(pages)
    local page=pages[idx]
    box(x,y,171,76,card)
    K.earnRect={x=x,y=y,w=171,h=76}
    local today=todayNoon()
    local function big(v,color,yy,size)
        size=size or 22
        style.font("HelveticaNeue-Bold") style.fontSize(size)
        while size>12 and textSize(v)>145 do size=size-1 style.fontSize(size) end
        label(v,x+14,yy,size,color,true)
    end
    if page=="hidden" then
        -- Ukryte kwoty: zamiast napisu „UKRYTE” logo KierO na środku kafelka.
        if entryIcons.logo then
            local lw=126
            style.spriteMode(CENTER)
            sprite(entryIcons.logo,x+85.5,y+38,lw,lw*69/239)
        else
            big(T("UKRYTE"),white,y+18,26)
        end
    elseif page=="main" then
        local count,earned,base=tripTotals(activeTrip,today)
        local net=netPay(activeTrip,earned)
        fitLabel("DO WYPŁATY",x+14,y+55,12,K.gold,true,145)
        big(money(net),net<0 and K.red or white,y+26,22)
        fitLabel(T("Z dniówek")..": "..money(earned-(base or 0)),x+14,y+8,11,muted,true,145)
    else
        local b
        for _,f in ipairs(K.foreignBlocks(activeTrip)) do if f.code==page then b=f end end
        b=b or {total=0,bonuses=0,plus=0,minus=0}
        fitLabel(T("DO WYPŁATY").." · "..page,x+14,y+57,12,K.gold,true,145)
        big(K.curMoney(b.total,page),b.total<0 and K.red or K.gold,y+30,21)
        fitLabel(T("Bonusy").." "..K.curMoney(b.bonuses,page),x+14,y+17,10,white,true,145)
        fitLabel(T("Koszty").." "..K.curMoney(b.plus-b.minus,page),x+14,y+4,10,muted,true,145)
    end
    -- Kropki stron pod kafelkiem.
    local n=#pages
    local start=x+85.5-(n-1)*6
    for i=1,n do dot(start+(i-1)*12,y-9,i==idx and white or {120,128,150},i==idx and 7 or 5) end
    target(x,y,171,76,function()
        flow="earnings"
    end)
end

local function drawDashboard(top)
  K.dashTop=top
  local function topPart(top)
    top=top-K.drawCarBar(top)
    if K.isEmployer() and K.driver then top=top-K.drawCardBar(top) end
    drawTrip(top)
    local y = top-237
    -- AZ: u pracodawcy chodzi o pracownika.
    local payout = (K.isEmployer() and K.driver) and "NIE ZARABIA" or "NIE ZARABIASZ"
    local toPay
    if activeTrip then
        local _,earned = tripTotals(activeTrip,todayNoon())
        payout = money(K.earnedTotal(activeTrip,earned))
        local net=netPay(activeTrip,earned)
        toPay = {T("Do wypłaty")..":",money(net),net<0}
    end
    target(201,y,171,76,function() openEntryCalendar() end)
    if activeTrip then K.drawEarnTile(18,y) else stat(18,y,"ZAROBIONE",payout,nil,nil,nil,toPay) end
    box(201,y,171,76,card)
    local function counter(title,marker,rowY,count,color)
        fitLabel(title,215,rowY,12,color,true,76)
        drawEntryIcon(marker,295,rowY-2,18,white)
        label("X"..count,321,rowY,12,white,true)
    end
    local trip = activeTrip or {}
    -- DG: bez wpisów „Tylko w Mój Paragon”.
    local function n(key) local c=0 for _,e in ipairs(trip[key] or {}) do if not e.myOnly then c=c+1 end end return c end
    counter("BONUS","★",y+53,n("bonuses"),lime)
    counter("KOSZTY","±",y+31,n("extrasPlus")+n("extrasMinus")+n("costsOwn"),credit)
    counter("ZALICZKI","−",y+9,n("advances"),white)
    return top
  end
  top=topPart(top)
  local function calendarPart() K.dashPagePart(top,function() K.dashCalendar(top) end) end
  -- Panel szybkich zdjęć: przesunięcie palcem w górę chowa kalendarz (tylko kierowca).
  if K.isEmployer() then calendarPart() return end
  local split=top-264
  top=top-35
  K.quickSplit=split
  local anim=K.quickAnim()
  if anim<=0 then
      calendarPart()
  else
      local mark=#hits
      local shift=split+60
      if anim<1 then
          matrix.push() matrix.translate(0,anim*shift,0) calendarPart() matrix.pop()
          matrix.push() matrix.translate(0,-(1-anim)*shift,0) K.drawQuick(split) matrix.pop()
          for i=#hits,mark+1,-1 do hits[i]=nil end
          K.paintBg(split)
          if K.headerTop and entryIcons.logo then K.drawHeader(K.headerTop) K.drawHeaderName(K.headerTop,K.headerTitleW) end
          topPart(K.dashTop)
      else
          K.drawQuick(split)
      end
  end
  K.drawDivider(split)
  if K.pageDots then K.pageDots() end
end
-- Kalendarz pulpitu (tydzień / miesiąc) dla wczytanego kierowcy; `top` jak na Pulpicie.
function K.dashCalendar(top)
    local short={"pn.","wt.","śr.","czw.","pt.","sob.","nd."}
    local first=firstWeekday()
    local heading=T(activeTrip and activeTrip.routeWeek and "Tydzień trasy" or "Kalendarz").." "
        ..T(short[first]).."–"..T(short[(first+5)%7+1])
    local chosen=dayDate(selected)
    local t=os.date("*t",chosen)
    if monthView then heading=T(months[t.month]).." "..t.year end
    -- Czwarty widok Pulpitu: kalendarz pauz (tylko kierowca).
    if not K.restAllowed() then K.dashRests=nil end
    if monthView and K.dashRests then heading=TF("Pauzy · %s",T(months[t.month])) end
    local nowT=os.date("*t")
    local away=monthView and (t.month~=nowT.month or t.year~=nowT.year) or (not monthView and weekOffset~=0)
    local headW=182
    style.font("HelveticaNeue-Bold")
    local titleSize=20
    style.fontSize(titleSize)
    while titleSize>14 and textSize(heading)>headW do
        titleSize=titleSize-1
        style.fontSize(titleSize)
    end
    label(heading,18,top-280,titleSize,white,true)
    target(18,top-(monthView and 286 or 312),headW+4,monthView and 44 or 60,function()
        if monthView and not K.dashRests and K.restAllowed() then
            K.dashRests=true
        elseif monthView then
            K.dashRests=nil
            monthView=false
        elseif activeTrip and not activeTrip.routeWeek then
            activeTrip.routeWeek=true
        else
            monthView=true
        end
        if activeTrip then
            activeTrip.monthView=monthView
            if monthView then activeTrip.routeWeek=false end
            persistTrips()
        end
        focusDate(chosen)
    end)
    if not monthView then
        label(os.date("%d.%m",dayDate(1)).." – "..os.date("%d.%m",dayDate(7)),18,top-304,13)
    end
    do
        -- „Dziś”: powrót do bieżącego tygodnia lub miesiąca i zaznaczenie dzisiejszego dnia.
        local y=top-(monthView and 287 or 312)
        box(206,y,58,44,away and blue or ink)
        fitLabel("Dziś",214,y+14,14,white,true,44)
        target(206,y,58,44,function() focusDate(todayNoon()) end)
    end
    for _,option in ipairs({{270,"‹",-1},{325,"›",1}}) do
        local x,glyph,delta=table.unpack(option)
        local y=top-(monthView and 287 or 312)
        box(x,y,47,44,ink)
        label(glyph,x+17,y+2,27)
        target(x,y,47,44,function()
            if monthView then
                local last=os.date("*t",noon(t.year,t.month+delta+1,0)).day
                focusDate(noon(t.year,t.month+delta,math.min(t.day,last)))
            else
                weekOffset=weekOffset+delta
            end
        end)
    end

    local today = todayNoon()
    local memoDates={}
    for _,item in ipairs(memos) do memoDates[item.date]=true end
    local bonusCounts,advanceCounts,otherDays = {},{},{}
    local function collectMarkers(trip)
        for _,entry in ipairs(trip.bonuses or {}) do
            bonusCounts[entry.date]=(bonusCounts[entry.date] or 0)+1
        end
        for _,entry in ipairs(trip.advances or {}) do
            advanceCounts[entry.date]=(advanceCounts[entry.date] or 0)+1
        end
        addDailyEntries(otherDays,trip,"extrasPlus")
        addDailyEntries(otherDays,trip,"extrasMinus")
        addDailyEntries(otherDays,trip,"costsOwn")
    end
    for _,trip in ipairs(K.allTrips()) do collectMarkers(trip) end
    if monthView then
        dashboardMonth(top,chosen,today,bonusCounts,advanceCounts,otherDays,memoDates,K.dashRests)
        drawDailyNotes(top)
        return
    end
    local day = 0
    for row, columns in ipairs({3,2,2}) do
        local tileWidth = (354-(columns-1)*8)/columns
        for column=1,columns do
            day = day+1
            local index = day
            local x = 18+(column-1)*(tileWidth+8)
            local y = top-383-(row-1)*62
            local date = dayDate(day)
            local weekday=weekdayIndex(date)
            local tile = weekday>=6 and orange or card
            local foreground = weekday>=6 and ink or white
            local routeTile,routeInk = calendarRouteColors(date,today,true)
            if routeTile then tile,foreground = routeTile,routeInk end
            if selected==day then box(x-3,y-3,tileWidth+6,60,credit) end
            box(x,y,tileWidth,54,tile)
            dayLine(T(days[weekday]),x,y+31,tileWidth-(memoDates[date] and 14 or 0),12,foreground,tile,"★",bonusCounts[date] or 0)
            dayLine(os.date("%d.%m",date),x,y+9,tileWidth-10,16,foreground,tile,"−",advanceCounts[date] or 0,otherDays[date])
            if memoDates[date] then
                dot(x+tileWidth-11,y+43,white,10)
                dot(x+tileWidth-11,y+43,{36,101,197},8)
            end
            target(x,y,tileWidth,54,function()
                if selected==index then dashboardDay(date) else selected=index end
            end)
        end
    end

    drawDailyNotes(top)
end

local function monthShift(calendar,delta)
    local date = os.date("*t",noon(calendar.year,calendar.month+delta,1))
    calendar.year,calendar.month = date.year,date.month
    if calendar==entryDraft then
        calendar.selected=noon(date.year,date.month,1)
        if tripDraft and tripDraft.origin then
            local range=tripDraft.preview
            calendar.selected=math.max(range.start,math.min(range.finish,calendar.selected))
            local t=os.date("*t",calendar.selected)
            calendar.year,calendar.month=t.year,t.month
        end
    end
end

local function drawMonth(x,top,w,calendar,title,selectDay,bonuses,advances,costs)
    label(title,x+12,top-37,20,white,true)
    button(x+10,top-90,37,37,"‹",card,function() monthShift(calendar,-1) end)
    button(x+w-47,top-90,37,37,"›",card,function() monthShift(calendar,1) end)
    -- „Dziś”: powrót kalendarza do bieżącego miesiąca i dzisiejszego dnia.
    local nowT=os.date("*t")
    local away=calendar.year~=nowT.year or calendar.month~=nowT.month
    button(x+w-117,top-90,64,37,"Dziś",away and blue or card,function()
        calendar.year,calendar.month=nowT.year,nowT.month
        if calendar~=entryDraft and selectDay then selectDay(todayNoon()) end
    end)
    local mlabel=T(months[calendar.month]).." "..calendar.year
    fitLabel(mlabel,x+54,top-79,14,white,true,w-196)
    if calendar.plain then
        -- BE: dotknięcie „Miesiąc Rok” – szybki wybór roku (daty ważności bywają za wiele lat).
        style.font("HelveticaNeue-Bold") style.fontSize(14)
        local cx=math.min(x+54+textSize(T(mlabel))+10,x+w-130)
        if calendar.yearPick then
            K.strokeLine(cx-4,top-75,cx,top-71,2,lime) K.strokeLine(cx,top-71,cx+4,top-75,2,lime)
        else
            K.strokeLine(cx-4,top-71,cx,top-75,2,lime) K.strokeLine(cx,top-75,cx+4,top-71,2,lime)
        end
        target(x+50,top-90,w-170,37,function() calendar.yearPick=not calendar.yearPick end)
        if calendar.yearPick then
            local y0=nowT.year-2
            local cw=(w-20)/4
            for i=0,23 do
                local yr=y0+i
                local tx,ty=x+10+(i%4)*cw,top-140-math.floor(i/4)*38
                local cur=yr==calendar.year
                button(tx,ty,cw-6,32,tostring(yr),cur and blue or (yr==nowT.year and settingsShade or card),function()
                    calendar.year,calendar.yearPick=yr,nil
                end)
            end
            return
        end
    end

    local first = noon(calendar.year,calendar.month,1)
    local offset = (tonumber(os.date("%w",first))+6)%7
    local last = tonumber(os.date("%d",noon(calendar.year,calendar.month+1,0)))
    local cell = (w-20)/7
    for index,name in ipairs(weekdays) do
        label(name,x+14+(index-1)*cell,top-116,10,muted,true)
    end
    local today = todayNoon()
    for day=1,last do
        local date = noon(calendar.year,calendar.month,day)
        local index = offset+day-1
        local tx = x+10+(index%7)*cell
        local ty = top-155-math.floor(index/7)*36
        local picked = calendar.selected==date
        if picked then box(tx-1,ty-1,cell-1,34,lime,7) end
        local routeTile,routeInk = calendarRouteColors(date,today,calendar==tripDraft)
        -- AH: kalendarze przeglądów, ważności, notatek, raportów – bez tras.
        if calendar.plain then routeTile,routeInk=date==today and blue or nil,date==today and routeWhite or nil end
        local restDay
        if calendar.restMarks then
            local rl,ds,de=K.restsOnDay(date)
            if #rl>0 then
                restDay={start=false,finish=false}
                for _,r in ipairs(rl) do
                    if r.start>=ds then restDay.start=true end
                    if r.finish and r.finish<de then restDay.finish=true end
                end
                if date~=today then routeTile,routeInk=K.restRed,white end
            end
        end
        local range=tripDraft and tripDraft.origin and calendar==entryDraft and tripDraft.preview
        local blocked=range and (date<range.start or date>range.finish)
        -- V: start trasy najpóźniej dziś – przyszłe dni wygaszone.
        local future=calendar.maxDate and date>calendar.maxDate
        if future then blocked=true end
        if calendar.routePreview then
            local route=calendar.routePreview
            -- Poza podglądem tej trasy zostają kolory innych tras z historii.
            if date==route.start then
                routeTile,routeInk=routeRed,routeWhite
            elseif route.finish and date>route.start and date<=route.finish then
                routeTile,routeInk=tripColors(route,date,route.finish)
            else
                routeTile,routeInk=K.historyColors(date)
            end
        elseif future and not routeTile then
            routeTile,routeInk=ink,muted
        elseif range then
            if blocked then routeTile,routeInk=ink,muted
            else routeTile,routeInk=tripColors(range,date,range.finish) end
        end
        box(tx,ty,cell-3,32,routeTile or (date==today and blue or card),6)
        local hasBonus = bonuses and bonuses[date]
        local hasAdvance = advances and advances[date]
        local hasOther = costs and costs[date]
        local hasEntries = hasBonus or hasAdvance or hasOther
        label(day,tx+(hasEntries and 3 or 7),ty+(hasEntries and 16 or 8),hasEntries and 11 or 12,routeInk or white,true)
        if calendar.memoDates and calendar.memoDates[date] and not calendar.plain then
            local cx,cy=tx+cell-13,ty+17
            if entryIcons.memo then
                drawEntryIcon("memo",cx-7,cy-7,14,white)
            else
                dot(cx,cy,{7,36,98},13)
                dot(cx,cy,{44,107,190},11)
            end
        end
        if restDay then
            local cy=ty+16
            local x1,x2=tx+(day>=10 and 22 or 16),tx+cell-3-5
            if not restDay.finish then x2=tx+cell-3 end
            if restDay.start then dot(x1+5,cy,K.restMark,9) x1=x1+7 end
            if restDay.finish then box(x2-3,cy-6,3,12,K.restMark,1.5) x2=x2-3 end
            if x2>x1 then box(x1,cy-1.5,x2-x1,3,K.restMark,1.5) end
        end
        if picked and not hasEntries then
            style.fill(table.unpack(lime))
            rect(tx+4,ty+6,cell-11,2,1)
        end
        if hasBonus then drawEntryIcon("★",tx+18,ty+17,13,routeInk or white) end
        if hasOther then drawEntryIcon("±",tx+3,ty+2,13,routeInk or white) end
        if hasAdvance then drawEntryIcon("−",tx+18,ty+2,13,routeInk or white) end
        if not blocked then target(tx,ty,cell-3,32,function() selectDay(date) end) end
    end
    if calendar.restMarks then
        local rows=math.ceil((last+offset)/7)
        K.restPaths({first=first,offset=offset,rows=rows,days=last,w=cell-3,h=32,
            x=function(col) return x+10+col*cell end,y=function(row) return top-155-row*36 end})
    end
end

function K.oldDraft()
    local d=tripDraft
    return activeTrip and d and (d.old or (d.origin and d.origin.old)) and true or false
end
local function startConflict(date,endDate)
    if not date then return nil end
    local finish = endDate or math.max(date,todayNoon())
    for _,trip in ipairs(tripHistory) do
        if date<=trip.finish and finish>=trip.start then return trip end
    end
    if K.oldDraft() and finish>=activeTrip.start then
        return {start=activeTrip.start,finish=todayNoon()}
    end
end

local function drawStartDate(x,top,w)
    tripDraft.maxDate=tripDraft.old and activeTrip and activeTrip.start-86400 or todayNoon()
    if tripDraft.selected and tripDraft.selected>tripDraft.maxDate then tripDraft.selected=nil end
    drawMonth(x,top,w,tripDraft,tripDraft.old and "Dodaj starszą trasę" or "Dzień startu trasy",function(date)
        if tripDraft.selected==date then tripDraft.selected=nil
        else tripDraft.selected=date end
    end)
    local date = tripDraft.selected
    label(date and TD("Start · %d.%m.%Y",date) or "Wybierz dzień",x+12,top-361,13,lime,true)
    button(x+10,top-416,82,43,"Anuluj",card,function() flow=nil end)
    local conflict = startConflict(date,date)
    if conflict then
        label("W tych dniach byłeś już w trasie.",x+12,top-442,13,orange,true)
        label(os.date("%d.%m.%Y",conflict.start).." – "..os.date("%d.%m.%Y",conflict.finish),
            x+12,top-467,13,white,true)
    elseif date then
        button(x+102,top-416,w-112,43,"Potwierdź datę",blue,function() K.afterDate() end)
    end
end

local function parseRate(raw)
    local whole,fraction = raw:match("^(%d+),(%d*)$")
    if not whole then
        whole,fraction = raw:match("^(%d+)$"),""
    end
    if not whole or #fraction>2 then return nil end
    return tonumber(whole)*100+tonumber((fraction.."00"):sub(1,2))
end

local function activateTrip(ongoing)
    if (activeTrip and not (tripDraft and tripDraft.old)) or not tripDraft or not tripDraft.selected then return end
    if startConflict(tripDraft.selected,tripDraft.selected) then
        flow="date"
        return
    end
    local rate = parseRate(tripDraft.rate)
    if not rate or rate==0 then flowError="Wpisz stawkę większą od zera." return end
    -- CH: duża stawka – pewnie wpisana podstawa albo kwota miesięczna.
    if rate>K.rateLimit and tripDraft.rateOk~=rate then
        tripDraft.rateOk=rate
        flowError=K.rateWarn()
        return
    end
    local firstRate = tripDraft.full and rate or parseRate(tripDraft.firstRate)
    if not firstRate or firstRate>rate then
        flowError = "Pierwsza dniówka: od 0 do pełnej stawki."
        return
    end
    local trip={start=tripDraft.selected,rate=rate,firstRate=firstRate,bonus=0,documents=0}
    -- CB: podstawa miesięczna.
    if tripDraft.hasBase then
        local base=parseRate(tripDraft.base or "")
        if not base or base==0 then flowError="Wpisz kwotę podstawy." tripDraft.baseDone=nil tripDraft.field="base" return end
        -- CP: bez dnia wypłaty – podstawa za miesiąc startu (albo pusta lista przy „Nie”).
        trip.base=base
        local t=os.date("*t",trip.start)
        trip.baseMonths=tripDraft.baseAdd==false and {} or {{y=t.year,m=t.month,amount=base}}
    end
    if tripDraft.car then
        trip.cars={{reg=tripDraft.car,from=trip.start}}
        if not tripDraft.old then
            K.carData().last=tripDraft.car
            K.saveCars()
        end
    end
    if tripDraft.old then
        -- Starsza trasa: od razu wybór końca (zawsze zakończona).
        local t=os.date("*t",trip.start)
        tripDraft={pending=trip,origin=tripDraft,selected=trip.start,year=t.year,month=t.month}
        flow,flowError="finishDate",nil
        return
    end
    if trip.start<=todayNoon() and not ongoing then
        tripDraft.pending,tripDraft.field,flow,flowError=trip,nil,"ongoing",nil
        return
    end
    if startConflict(trip.start) then return end
    activeTrip=trip
    persistTrips()
    -- Lista „Przed wyjazdem” znika po starcie prawdziwej trasy (notatki zostają).
    if tripDraft.preTrip then
        storage.project["kiero-before-trip"]={}
        storage.project:flush()
    end
    flow,tripDraft,flowError,menu,screen = nil,nil,nil,false,"Pulpit"
end

-- CX: pole kwoty z wyraźnym „czuciem”: aktywne = niebieska ramka, jaśniejsze tło i migający kursor;
-- puste – szara podpowiedź; dotknięcie świeci jak klawisz i czyści wartość (wpisujesz od nowa).
function K.amountField(x,y,w,h,raw,shown,active,onTap)
    if active then
        box(x,y,w,h,{64,156,255},10)
        box(x+2,y+2,w-4,h-4,{22,42,76},8)
    else
        box(x,y,w,h,card,10)
    end
    local empty=raw==nil or raw==""
    local size=empty and 15 or 18
    style.font(empty and "HelveticaNeue" or "HelveticaNeue-Bold") style.fontSize(size)
    while size>11 and textSize(shown)>w-34 do size=size-1 style.fontSize(size) end
    local ty=y+h/2-size*0.62
    local tx=(active and empty) and x+24 or x+14
    local tw=label(shown,tx,ty,size,empty and muted or white,not empty)
    if active then
        local t=K.now and K.now() or os.clock()
        if t%1<0.55 then
            style.fill(120,190,255)
            -- kursor zaraz za cyframi (przed „zł”), gdy napis zaczyna się od wpisanych cyfr
            local cw=tw or textSize(shown)
            if not empty and shown:sub(1,#raw)==raw then cw=textSize(raw) end
            rect(empty and x+14 or x+16+cw,y+h/2-11,2,22)
        end
    end
    K.keyMark=true
    target(x,y,w,h,onTap)
    K.keyMark=nil
end
local function drawAmountKeys(x,top,w,rawValue,onChange)
    local keys = {"1","2","3","4","5","6","7","8","9",",","0","⌫"}
    local column = (w-32)/3
    K.keyMark=true
    for index,key in ipairs(keys) do
        local kx,ky=x+10+((index-1)%3)*(column+6),top-279-math.floor((index-1)/3)*42
        box(kx,ky,column,37,card,9)
        style.font("HelveticaNeue-Bold") style.fontSize(19)
        label(key,kx+column/2-textSize(key)/2,ky+8,19,white,true)
        target(kx,ky,column,37,function()
                local raw = rawValue
                if key=="⌫" then
                    raw = raw:sub(1,-2)
                elseif key=="," then
                    if not raw:find(",",1,true) then raw=(raw=="" and "0" or raw).."," end
                else
                    local fraction = raw:match("^%d*,(%d*)$")
                    if fraction then
                        if #fraction<2 then raw=raw..key end
                    elseif #raw<5 then
                        raw=raw..key
                    end
                end
                onChange(raw)
            end)
    end
    K.keyMark=nil
end

local function drawOngoing(x,top,w)
    local d=tripDraft
    local trip=d.pending
    label("Czy trasa trwa nadal?",x+12,top-43,19,white,true)
    label(TD("Start · %d.%m.%Y",trip.start),x+12,top-83,14,lime,true)
    label(T("Stawka dzienna").." · "..money(trip.rate),x+12,top-111,13,white,true)
    label(T("Pierwszy dzień").." · "..money(trip.firstRate),x+12,top-136,13,white,true)
    if (trip.base or 0)>0 then
        local t=T("Podstawa miesięczna").." · "..money(trip.base)
        fitLabel(t,x+12,top-158,13,white,true,w-24)
    end
    local conflict=startConflict(trip.start)
    button(x+10,top-210,w-20,46,"Tak, trwa nadal",conflict and card or blue,function()
        if not conflict then activateTrip(true) end
    end,conflict and muted or white)
    button(x+10,top-268,w-20,46,"Nie, wybierz koniec trasy",blue,function()
        local t=os.date("*t",trip.start)
        tripDraft={pending=trip,origin=d,selected=trip.start,year=t.year,month=t.month}
        flow,flowError="finishDate",nil
    end)
    if conflict then
        label("Kolejna trasa już istnieje.",x+12,top-306,13,orange,true)
        label(TD("Wybierz koniec przed %d.%m.%Y",conflict.start),x+12,top-333,12,white,true)
    end
    button(x+10,top-481,w-20,42,"Wróć",card,function() flow="rate" end)
end

-- CI: klawiatura liczbowa w oknie: pole (dotknięcie czyści), klawisze, OK.
function K.keypadView(x,top,w,title,raw,shown,onChange,onOk,isDay)
    label(title,x+12,top-141,13,white,true)
    K.amountField(x+10,top-187,w-20,39,raw,T(shown),true,function() onChange("") end)
    drawAmountKeys(x,top,w,raw,function(v)
        if isDay then
            if v:find(",") then return end
            local n=tonumber(v)
            if v~="" and (#v>2 or not n or n>31) then return end
        end
        flowError=nil
        onChange(v)
    end)
    if flowError then fitLabel(flowError,x+10,top-428,10,orange,true,w-20) end
    button(x+10,top-481,w-20,42,"OK",blue,onOk)
end
function K.dayShown(v) return v~="" and TF("%s. dnia miesiąca",v) or T("Wpisz dzień (1–31)") end

-- CI: start trasy – osobne okno „Podstawa miesięczna” przed stawką dzienną.
function K.drawBaseStart(x,top,w)
    local d=tripDraft
    if d.hasBase==nil then
        local last
        for i=#tripHistory,1,-1 do if (tripHistory[i].base or 0)>0 then last=tripHistory[i] break end end
        if activeTrip and (activeTrip.base or 0)>0 then last=activeTrip end
        d.hasBase=last~=nil
        d.base=last and K.rawCents(last.base) or ""
        d.baseAdd=true
    end
    if d.field=="base" then
        K.keypadView(x,top,w,T("Podstawa miesięczna"),d.base,d.base=="" and K.basePrompt() or moneyInput(d.base),
            function(v) d.base=v end,function() d.field=nil end)
        return
    end
    local half=(w-28)/2
    label(d.old and "Dodaj starszą trasę" or "Start trasy",x+12,top-37,20,white,true)
    label(os.date("%d.%m.%Y",d.selected),x+12,top-61,12,muted,true)
    label("Masz podstawę miesięczną?",x+12,top-100,14,white,true)
    button(x+10,top-148,half,40,"Tak",d.hasBase and blue or card,function()
        d.hasBase,flowError=true,nil
        if d.base=="" then d.field="base" end
    end)
    button(x+18+half,top-148,half,40,"Nie",not d.hasBase and blue or card,function() d.hasBase,flowError=false,nil end)
    if d.hasBase then
        label("Kwota podstawy",x+12,top-172,12,muted,true)
        button(x+10,top-214,w-20,38,d.base=="" and K.basePrompt() or moneyInput(d.base),card,function() d.field="base" end)
        fitLabel("Dodać podstawę do tej trasy?",x+12,top-238,13,white,true,w-24)
        button(x+10,top-282,half,38,"Tak",d.baseAdd and blue or card,function() d.baseAdd=true end)
        button(x+18+half,top-282,half,38,"Nie",not d.baseAdd and blue or card,function() d.baseAdd=false end)
        if d.baseAdd then
            fitLabel(T("Podstawa").." ("..T(months[os.date("*t",d.selected).month])..")",x+12,top-306,13,lime,true,w-24)
            fitLabel("Kolejną podstawę (następny miesiąc) dodasz w „Edytuj trasę”.",x+12,top-326,11,muted,true,w-24)
        end
    end
    if flowError then fitLabel(flowError,x+10,top-420,10,orange,true,w-20) end
    button(x+10,top-481,72,42,"Wróć",card,function()
        flowError=nil
        if K.carStep then K.carStep() else flow="date" end
    end)
    button(x+92,top-481,w-102,42,"Dalej",blue,function()
        if d.hasBase then
            local base=parseRate(d.base or "")
            if not base or base==0 then flowError="Wpisz kwotę podstawy." return end
        end
        d.baseDone,d.field,flowError=true,nil,nil
    end)
end

-- CI: kolejna podstawa w trakcie trasy – pytanie po dniu wypłaty (przy uruchomieniu i przy „Koniec trasy”).
function K.baseMigrate(trip)
    if not trip or trip.baseMonths or trip.baseNo or trip.baseAdd or (trip.base or 0)<=0 then return end
    if trip.baseIn==false then trip.baseNo=true
    else
        local _,l=K.baseLegacy(trip,todayNoon())
        trip.baseMonths=l
    end
    trip.baseIn=nil
end
function K.basePending(trip,untilDate)
    if not trip or trip.summary or trip.baseNo or not trip.baseMonths or not trip.baseDay or (trip.base or 0)<=0 then return end
    local have={}
    for _,e in ipairs(trip.baseMonths) do have[K.monthKey(e.y,e.m)]=true end
    local asked=trip.baseAsked or {}
    local t,u=os.date("*t",trip.start),os.date("*t",untilDate)
    local y,m=t.year,t.month
    while y<u.year or (y==u.year and m<=u.month) do
        local pay=K.payDate(y,m,trip.baseDay)
        local key=K.monthKey(y,m)
        if pay>trip.start and pay<=untilDate and not have[key] and not asked[key] then return y,m,pay end
        m=m+1
        if m>12 then m,y=1,y+1 end
    end
end
function K.baseAskChain(nxt)
    local t=activeTrip
    if not t or K.isEmployer() then nxt() return end
    K.tripBase(t,todayNoon())
    K.baseMigrate(t)
    -- CP: bez pytań o kolejne podstawy – kolejną dodaje się w „Edytuj trasę”.
    local y,m,pay
    if not y then persistTrips() nxt() return end
    K.baseQ={trip=t,y=y,m=m,pay=pay,raw=K.rawCents(t.base),next=function() K.baseAskChain(nxt) end}
    flow,flowError="baseAsk",nil
end
function K.drawBaseAsk(x,top,w)
    local q=K.baseQ
    if not q then flow=nil return end
    local function done()
        persistTrips()
        flow,K.baseQ,flowError=nil,nil,nil
        q.next()
    end
    if q.field then
        K.keypadView(x,top,w,T("Podstawa miesięczna"),q.raw,q.raw=="" and K.basePrompt() or moneyInput(q.raw),
            function(v) q.raw=v end,function() q.field=nil end)
        return
    end
    label("Podstawa miesięczna",x+12,top-37,20,white,true)
    label(TD("Dzień wypłaty · %d.%m.%Y",q.pay),x+12,top-65,13,lime,true)
    fitLabel(TF("Podstawa za %s",T(months[q.m]).." "..q.y),x+12,top-108,17,white,true,w-24)
    fitLabel("Dodać ją do tej trasy?",x+12,top-134,15,white,true,w-24)
    box(x+10,top-220,w-20,62,card,10)
    local amount=parseRate(q.raw) or 0
    fitLabel(money(amount),x+24,top-202,28,K.gold,true,w-48)
    button(x+10,top-272,w-20,42,"Zmień kwotę",settingsShade,function() q.field=true end)
    fitLabel("Każdą podstawę możesz później poprawić w „Edytuj trasę”.",x+12,top-300,11,muted,true,w-24)
    if flowError then fitLabel(flowError,x+10,top-420,10,orange,true,w-20) end
    local half=(w-28)/2
    button(x+10,top-481,half,42,"Nie",card,function()
        q.trip.baseAsked=q.trip.baseAsked or {}
        q.trip.baseAsked[K.monthKey(q.y,q.m)]=true
        done()
    end)
    button(x+18+half,top-481,half,42,"Tak, dodaj",green,function()
        local a=parseRate(q.raw)
        if not a or a==0 then flowError="Wpisz kwotę podstawy." return end
        local l=q.trip.baseMonths
        l[#l+1]={y=q.y,m=q.m,amount=a,date=q.pay}
        table.sort(l,function(a1,b1) return a1.date<b1.date end)
        done()
    end)
end

local function drawRates(x,top,w)
    label(tripDraft.old and "Dodaj starszą trasę" or "Start trasy",x+12,top-37,20,white,true)
    label(os.date("%d.%m.%Y",tripDraft.selected),x+12,top-61,12,muted,true)
    local lastTrip=tripHistory[#tripHistory]
    if lastTrip then
        local hint=T("Ostatnio").." "..money(lastTrip.rate)
        style.font("HelveticaNeue-Bold")
        style.fontSize(12)
        local hw=textSize(hint)
        label(hint,x+w-12-hw,top-61,12,K.isEmployer() and lime or muted,true)
        -- Pracodawca: kliknięcie podpowiedzi wstawia ostatnią stawkę.
        if K.isEmployer() then
            target(x+w-20-hw,top-70,hw+16,26,function()
                local r=lastTrip.rate
                tripDraft.rate=tostring(math.floor(r/100))..(r%100~=0 and string.format(",%02d",r%100) or "")
                tripDraft.field,flowError=nil,nil
            end)
        end
    end
    K.amountField(x+10,top-112,w-20,41,tripDraft.rate,tripDraft.rate=="" and T("Wpisz stawkę dzienną") or moneyInput(tripDraft.rate),
        tripDraft.field=="rate",function()
            -- Dotknięcie pola: zaznacza je, a dotknięcie zaznaczonego czyści wartość (wpisujesz od nowa).
            if tripDraft.field=="rate" then tripDraft.rate="" end
            tripDraft.field,flowError="rate",nil
        end)
    local half = (w-28)/2
    label("Pierwszy dzień: pełna stawka?",x+12,top-141,13,white,true)
    button(x+10,top-187,half,36,"Tak",tripDraft.full and blue or card,function()
        tripDraft.full,tripDraft.field,flowError=true,nil,nil
    end)
    button(x+18+half,top-187,half,36,"Nie",not tripDraft.full and blue or card,function()
        tripDraft.full,tripDraft.field,flowError=false,nil,nil
    end)
    if not tripDraft.full then
        local title = tripDraft.firstRate=="" and T("Kwota pierwszej dniówki") or moneyInput(tripDraft.firstRate)
        K.amountField(x+10,top-234,w-20,39,tripDraft.firstRate,title,tripDraft.field=="firstRate",
            function()
                if tripDraft.field=="firstRate" then tripDraft.firstRate="" end
                tripDraft.field="firstRate"
            end)
    end
    if tripDraft.field then
        local field=tripDraft.field
        drawAmountKeys(x,top,w,tripDraft[field],function(raw)
            tripDraft[field],flowError=raw,nil
        end)
    end
    if flowError then label(flowError,x+10,top-432,10,orange,true) end
    button(x+10,top-481,72,42,"Wróć",card,function()
        flowError,tripDraft.field=nil,nil
        tripDraft.baseDone=nil
    end)
    button(x+92,top-481,w-102,42,tripDraft.selected>todayNoon() and "Zaplanuj trasę" or "Dalej",blue,function()
        -- CG: klawiatura zasłania pytania (pierwszy dzień, podstawa) – pierwsze „Dalej” tylko ją chowa.
        if tripDraft.field and not tripDraft.asked then
            tripDraft.field,tripDraft.asked,flowError=nil,true,nil
            return
        end
        activateTrip(false)
    end)
end

local function finishProblem(date)
    local activeTrip=tripDraft.pending or activeTrip
    if todayNoon()<activeTrip.start then return "Trasa jeszcze się nie rozpoczęła." end
    if date<activeTrip.start then return "Wybierz dzień od daty startu." end
    if date>todayNoon() then return "Wybierz dziś lub wcześniejszy dzień." end
    if startConflict(activeTrip.start,date) then return "W tych dniach byłeś już w trasie." end
    local latest=date
    for _,kind in ipairs(allKinds) do
        for _,entry in ipairs(activeTrip[kind.key] or {}) do
            latest=math.max(latest,entry.date)
        end
    end
    if latest>date then return TD("Późniejszy wpis w rozliczeniu · %d.%m.%Y",latest) end
end

local function cancelFinish()
    flow,menu,tripDraft,flowError,entryDraft=nil,false,nil,nil,nil
end

local function drawFinishDate(x,top,w)
    local activeTrip=tripDraft.pending or activeTrip
    local d=tripDraft
    d.maxDate=nil
    local problem=finishProblem(d.selected)
    d.routePreview={start=activeTrip.start,finish=not problem and d.selected or nil}
    drawMonth(x,top,w,d,"Koniec trasy",function(date)
        d.selected=date
        d.full,d.focused=nil,false
    end)
    label(TD("Start · %d.%m.%Y",activeTrip.start),x+12,top-362,12,muted,true)
    label(TD("Ostatni dzień · %d.%m.%Y",d.selected),x+12,top-388,14,white,true)
    if problem then
        label(problem,x+12,top-417,11,orange,true)
    else
        local count=tripTotals(activeTrip,d.selected)
        label(TF("Liczba dni: %d",count),x+12,top-415,14,lime,true)
    end
    local canGoBack=d.origin
    for _,kind in ipairs(allKinds) do
        if #(activeTrip[kind.key] or {})>0 then canGoBack=false end
    end
    button(x+10,top-478,80,46,canGoBack and "Wróć" or "Anuluj",card,function()
        if canGoBack then tripDraft,flow=d.origin,(d.origin.old and "rate" or "ongoing") else cancelFinish() end
    end)
    button(x+98,top-478,w-108,46,"Zakończ trasę",problem and card or blue,function()
        if finishProblem(d.selected) then return end
        if d.full==nil then
            local rate=d.selected==activeTrip.start and activeTrip.firstRate or activeTrip.rate
            d.full=rate==activeTrip.rate
            d.raw=d.full and "" or string.format("%.2f",rate/100):gsub("%.",",")
        end
        flow,flowError="finishRate",nil
    end,problem and muted or white)
end

local function drawFinishRate(x,top,w)
    local activeTrip=tripDraft.pending or activeTrip
    local d=tripDraft
    label("Ostatnia dniówka",x+12,top-37,20,white,true)
    label(TD("Koniec · %d.%m.%Y",d.selected),x+12,top-62,12,muted,true)
    label(T("Pełna stawka").." · "..money(activeTrip.rate),x+12,top-88,13,white,true)
    if d.selected==activeTrip.start then
        label("To jedyna dniówka tej trasy.",x+12,top-112,12,orange,true)
    end
    label("Ostatni dzień: pełna stawka?",x+12,top-141,13,white,true)
    local half=(w-28)/2
    button(x+10,top-187,half,36,"Tak",d.full and blue or card,function()
        d.full,d.focused,flowError=true,false,nil
    end)
    button(x+18+half,top-187,half,36,"Nie",not d.full and blue or card,function()
        d.full,flowError=false,nil
    end)
    if not d.full then
        local title=d.raw=="" and T("Kwota ostatniej dniówki") or moneyInput(d.raw)
        K.amountField(x+10,top-234,w-20,39,d.raw,title,d.focused,function()
            if d.focused then d.raw="" end
            d.focused,flowError=true,nil
        end)
        if d.focused then
            drawAmountKeys(x,top,w,d.raw,function(raw) d.raw,flowError=raw,nil end)
        end
    end
    if flowError then label(flowError,x+10,top-428,11,orange,true) end
    button(x+10,top-481,72,42,"Wróć",card,function() flow,flowError="finishDate",nil end)
    button(x+92,top-481,w-102,42,d.origin and "Dalej" or "Podsumowanie",blue,function()
        local amount=d.full and activeTrip.rate or parseRate(d.raw)
        if not amount or amount>activeTrip.rate then
            flowError=TF("Wpisz kwotę od 0 do %s",money(activeTrip.rate))
            return
        end
        local preview={}
        for key,value in pairs(activeTrip) do preview[key]=value end
        preview.finish,preview.lastRate=d.selected,amount
        if d.selected==preview.start then preview.firstRate=amount end
        d.preview,flow=preview,"finish"
        if d.origin then
            for _,kind in ipairs(allKinds) do
                activeTrip[kind.key]=activeTrip[kind.key] or {}
                preview[kind.key]=activeTrip[kind.key]
            end
            openEntryCalendar("finish")
            local t=os.date("*t",preview.start)
            entryDraft.year,entryDraft.month,entryDraft.selected=t.year,t.month,preview.start
        end
    end)
end

local function closeTrip()
    local closing={finish=true,tripNotesAsk=true,tripNotes=true}
    if not closing[flow] or not tripDraft or not tripDraft.preview then return end
    if finishProblem(tripDraft.selected) then flow="finishDate" return end
    settlementPage = 1
    -- Trasa dopisana od razu jako zakończona: lista „Przed wyjazdem” znika, jeśli była pokazana.
    if tripDraft.origin and tripDraft.origin.preTrip then
        storage.project["kiero-before-trip"]={}
        storage.project:flush()
    end
    tripHistory[#tripHistory+1] = tripDraft.preview
    table.sort(tripHistory,function(a,b) return a.start<b.start end)
    receiptTrip = nil
    if not (tripDraft.origin and tripDraft.origin.old) then activeTrip = nil end
    persistTrips()
    historyScroll.offset,historyScroll.drag = 0,nil
    weekOffset,selected = 0,(tonumber(os.date("%w"))+6)%7+1
    noteScroll.offset,noteScroll.drag = 0,nil
    entryDraft,tripDraft = nil,nil
    flow,menu,screen = nil,false,"Historia tras"
end

local function historicalDraft()
    return tripDraft and tripDraft.origin and tripDraft.preview
end

local memoKind={dayTitle="Notatka w tym dniu",remove="Usuń notatkę",confirm="Usunąć tę notatkę?"}
local function entriesOn(date)
    local entries = {}
    local trips=historicalDraft() and {historicalDraft()} or K.allTrips()
    if not historicalDraft() then
        for index,item in ipairs(memos) do
            if item.date==date then
                entries[#entries+1]={kind=memoKind,index=index,entry=item}
            end
        end
    end
    for _,kind in ipairs(allKinds) do
        for _,trip in ipairs(trips) do
            for index,entry in ipairs(trip[kind.key] or {}) do
                if entry.date==date then
                    entries[#entries+1]={kind=kind,index=index,entry=entry,trip=trip}
                end
            end
        end
    end
    return entries
end

local function openEntryForm()
    entryDraft.amount,entryDraft.note = "",""
    entryDraft.cur,entryDraft.inSettle,entryDraft.optsDone,entryDraft.myOnly=nil,nil,nil,nil
    flow,flowError = "entryForm",nil
end

selectEntryDay=function(date)
    entryDraft.selected,entryDraft.page = date,1
    entryDraft.picked = flow=="costDate" or flow=="entryDate"
    if flow=="noteDate" then
        flow,entryDraft,flowError=nil,nil,nil
        beginNote(date)
    elseif flow=="costDate" then
        flow="costSign"
    elseif flow=="entryDate" then
        openEntryForm()
    elseif #entriesOn(date)>0 then
        flow="entryList"
    else
        flow="entryDay"
    end
end

local function centeredButton(x,y,w,title,background,action,foreground)
    box(x,y,w,43,background,9)
    local size=14
    style.font("HelveticaNeue-Bold")
    style.fontSize(size)
    while size>8 and textSize(title)>w-14 do
        size=size-0.5
        style.fontSize(size)
    end
    label(title,x+(w-textSize(title))/2,y+13+(14-size)/2,size,foreground or white,true)
    target(x,y,w,43,action)
    K.captureBack(title,action)
end

-- Przycisk kategorii notatki: kropka + nazwa; wybrany ma niebieską ramkę.
function K.categoryButton(x,y,w,h,cat,picked,action)
    if picked then box(x-3,y-3,w+6,h+6,blue,11) end
    box(x,y,w,h,card,9)
    style.font("HelveticaNeue-Bold")
    local size=13
    style.fontSize(size)
    while size>8 and textSize(cat.name)>w-36 do
        size=size-0.5
        style.fontSize(size)
    end
    local width=textSize(cat.name)
    local start=x+(w-width-24)/2
    drawEntryIcon(cat.icon,start,y+h/2-9,18,white)
    label(cat.name,start+24,y+h/2-7+(13-size)/2,size,white,true)
    target(x,y,w,h,action)
end

local function returnFromEntryForm()
    flowError=nil
    if entryDraft.picked then
        if entryDraft.returnAfter then flow,entryDraft=entryDraft.returnAfter,nil
        else flow="entryCalendar" end
    else
        flow=#entriesOn(entryDraft.selected)>0 and "entryList" or "entryDay"
    end
end

local function drawCostSign(x,top,w)
    label("Dodatkowe koszty",x+12,top-42,20,white,true)
    label(os.date("%d.%m.%Y",entryDraft.selected),x+12,top-76,14,lime,true)
    label("Czyje to pieniądze?",x+12,top-110,14,white,true)
    local kinds=K.isEmployer() and {costPlus,costMinus} or K.costKinds
    local y=top-130
    for _,kind in ipairs(kinds) do
        local title,sub=kind.add,kind.sub
        if K.isEmployer() then
            if kind==costPlus then title,sub="Zwrot dla kierowcy","firma oddaje"
            else sub="odejmujesz od pensji" end
        end
        box(x+10,y-62,w-20,62,card,10)
        box(x+10,y-62,8,62,kind.stripe,4)
        fitLabel(title,x+28,y-28,16,white,true,w-50)
        fitLabel(sub,x+28,y-50,12,muted,true,w-50)
        local chosen=kind
        target(x+10,y-62,w-20,62,function()
            entryDraft.kind=chosen
            openEntryForm()
        end)
        y=y-70
    end
    centeredButton(x+10,y-50,w-20,"Wróć",card,returnFromEntryForm)
end

local function entryButtons(x,y,w,chooseDate,gap)
    local half = (w-28)/2
    for i,kind in ipairs({bonusKind,advanceKind}) do
        local bx = x+10+(i-1)*(half+8)
        button(bx,y,half,43,kind.add,i==1 and yellow or routeRed,function()
            entryDraft.kind=kind
            if chooseDate then flow="entryDate" else openEntryForm() end
        end,i==1 and black or white)
    end
    if chooseDate and not historicalDraft() then
        centeredButton(x+10,y-51,half,"Dodatkowe koszty",green,function() flow="costDate" end)
        centeredButton(x+18+half,y-51,half,"Notatka",blue,function() flow="noteDate" end)
        return
    end
    centeredButton(x+10,y-51-(gap or 0),w-20,"Dodatkowe koszty",green,function()
        flow=chooseDate and "costDate" or "costSign"
    end)
end

local function backToEntries()
    if entryDraft.fromWeek then
        flow,entryDraft,flowError=nil,nil,nil
        return
    end
    if entryDraft.returnAfter then
        flow,entryDraft,flowError=entryDraft.returnAfter,nil,nil
        return
    end
    flow,flowError="entryCalendar",nil
end

local function drawEntryCalendar(x,top,w)
    local trips=historicalDraft() and {historicalDraft()} or K.allTrips()
    local bonuses,advances,costs = {},{},{}
    for _,trip in ipairs(trips) do
        addDailyEntries(bonuses,trip,"bonuses")
        addDailyEntries(advances,trip,"advances")
        addDailyEntries(costs,trip,"extrasPlus")
        addDailyEntries(costs,trip,"extrasMinus")
        addDailyEntries(costs,trip,"costsOwn")
    end
    local picking = flow=="entryDate" or flow=="costDate" or flow=="noteDate"
    local title = flow=="costDate" and "Dodatkowe koszty" or flow=="noteDate" and "Dodaj notatkę"
        or (picking and entryDraft.kind.add or "Bonusy, zaliczki i inne")
    drawMonth(x,top,w,entryDraft,title,selectEntryDay,bonuses,advances,costs)
    if picking then
        label("Wybierz dzień",x+12,top-366,14,lime,true)
        button(x+10,top-425,w-20,43,"Wróć",card,backToEntries)
        return
    end
    for i,item in ipairs({{"★","Bonusy"},{"±","Inne"},{"−","Zaliczki"}}) do
        local bx = x+10+(i-1)*(w-20)/3
        drawEntryIcon(item[1],bx+2,top-363,18,white)
        label(item[2],bx+23,top-361,12,white,true)
    end
    if not K.readOnly() then entryButtons(x,top-420,w,true) end
    if historicalDraft() then
        centeredButton(x+10,top-522,78,"Wróć",card,function() flow,entryDraft="finishRate",nil end)
        centeredButton(x+96,top-522,w-106,"Podsumowanie",blue,function() flow="finish" end)
        return
    end
    centeredButton(x+10,top-522,w-20,"Zamknij",card,function()
        flow,entryDraft=entryDraft.returnFlow,nil
    end)
end

local function saveEntry()
    local activeTrip=historicalDraft() or K.tripForDate(entryDraft.selected)
    if historicalDraft() and (entryDraft.selected<activeTrip.start or entryDraft.selected>activeTrip.finish) then
        flowError="Wybierz dzień w zakresie trasy."
        return
    end
    local amount = parseRate(entryDraft.amount)
    if not amount or amount==0 then flowError="Wpisz kwotę większą od zera." return end
    -- CC: bonus / koszt do zwrotu / potrącenie – najpierw wybór waluty.
    local k=entryDraft.kind
    if (k==bonusKind or k==costPlus or k==costMinus) and not entryDraft.optsDone then
        flow,flowError="entryOpts",nil
        return
    end
    activeTrip[entryDraft.kind.key] = activeTrip[entryDraft.kind.key] or {}
    local entry = {date=entryDraft.selected,amount=amount,note=entryDraft.note}
    if entryDraft.optsDone then
        if entryDraft.cur and entryDraft.cur~=currentCurrency().code then entry.cur=entryDraft.cur end
        if entryDraft.myOnly and not K.isEmployer() then entry.myOnly=true end
    end
    activeTrip[entryDraft.kind.key][#activeTrip[entryDraft.kind.key]+1]=entry
    if historicalDraft() then flow,flowError="entryCalendar",nil return end
    persistTrips()
    focusDate(entry.date)
    if entryDraft.picked and entryDraft.returnAfter then
        flow,entryDraft,flowError=entryDraft.returnAfter,nil,nil
        return
    end
    if not entryDraft.picked then
        for page,item in ipairs(entriesOn(entry.date)) do
            if item.entry==entry then entryDraft.page=page break end
        end
        entryDraft.justAdded=true
        flow,flowError="entryList",nil
        return
    end
    flow,flowError = "entryCalendar",nil
end

function K.drawEntryOpts(x,top,w)
    local kind=entryDraft.kind
    fitLabel(kind.add,x+12,top-37,20,white,true,w-24)
    label(os.date("%d.%m.%Y",entryDraft.selected),x+12,top-65,13,lime,true)
    local amount=parseRate(entryDraft.amount) or 0
    local cur=entryDraft.cur or currentCurrency().code
    box(x+10,top-132,w-20,52,card)
    fitLabel(K.curMoney(amount,cur~=currentCurrency().code and cur or nil),x+22,top-116,24,lime,true,w-44)
    label("Waluta",x+12,top-162,13,white,true)
    local codes={currentCurrency().code}
    for _,c in ipairs(K.extraCurs) do if c~=codes[1] then codes[#codes+1]=c end end
    local bw=(w-20-(#codes-1)*8)/#codes
    for i,c in ipairs(codes) do
        button(x+10+(i-1)*(bw+8),top-210,bw,40,c,cur==c and blue or card,function() entryDraft.cur=c end)
    end
    if cur~=currentCurrency().code then
        fitLabel(TF("Kwoty w %s liczone osobno – bez przeliczania.",cur),x+12,top-246,12,orange,true,w-24)
    end
    if not K.isEmployer() then
        -- DG: wpis tylko dla siebie – liczy się wyłącznie w Mój Paragon.
        local on=entryDraft.myOnly
        button(x+10,top-322,w-20,52,"",on and blue or card,function() entryDraft.myOnly=not on or nil end)
        K.checkCircle(x+32,top-296,on)
        fitLabel("✎ "..T("Tylko w Mój Paragon"),x+52,top-292,15,white,true,w-72)
        fitLabel("Nie do rozliczenia z firmą.",x+52,top-312,11,on and white or muted,true,w-72)
    end
    button(x+10,top-481,76,42,"Wróć",card,function() flow,flowError="entryForm",nil end)
    button(x+96,top-481,w-106,42,kind.save,blue,function()
        entryDraft.optsDone=true
        saveEntry()
        if entryDraft then entryDraft.optsDone=nil end
    end)
end

local function drawEntryForm(x,top,w)
    local kind=entryDraft.kind
    local title=kind.add
    if K.isEmployer() and kind==costPlus then title="Zwrot dla kierowcy" end
    fitLabel(title,x+12,top-37,20,white,true,w-24)
    label(os.date("%d.%m.%Y",entryDraft.selected),x+12,top-65,13,lime,true)
    if kind.hint then
        -- Wyjaśnienie, co ten rodzaj kosztu robi z wypłatą (2 linie w wolnym miejscu nad klawiaturą).
        box(x+10,top-240,6,30,kind.stripe,3)
        style.font("HelveticaNeue-Bold")
        style.fontSize(11)
        style.fill(table.unpack(white))
        style.textAlign(LEFT | TOP)
        text(T(kind.hint),x+22,top-241,w-34,30)
        style.textAlign(LEFT | BOTTOM)
    end
    K.amountField(x+10,top-127,w-20,45,entryDraft.amount,entryDraft.amount=="" and T("Wpisz kwotę") or moneyInput(entryDraft.amount),true,
        function() entryDraft.amount,flowError="",nil end)
    label(entryDraft.kind.note,x+12,top-153,13,white,true)
    local preview = entryDraft.note=="" and "Dodaj notatkę" or shortenedNote(entryDraft.note,w-44)
    button(x+10,top-206,w-20,41,preview,card,function()
        flow="entryNote"
        keyboard.show()
        keyboard.text=entryDraft.note
    end)
    drawAmountKeys(x,top,w,entryDraft.amount,function(raw) entryDraft.amount,flowError=raw,nil end)
    if flowError then label(flowError,x+10,top-428,11,orange,true) end
    button(x+10,top-481,76,42,"Wróć",card,returnFromEntryForm)
    button(x+96,top-481,w-106,42,entryDraft.kind.save,blue,saveEntry)
end

local function drawEntryNote(x,top,w)
    label(entryDraft.kind.note,x+12,top-38,17,white,true)
    K.textArea(x+10,top-150,w-20,92,keyboard.text,"Wpisz notatkę…")
    button(x+10,top-201,85,41,"Anuluj",card,function() keyboard.hide() flow="entryForm" end)
    button(x+105,top-201,w-115,41,"Zapisz notatkę",blue,function()
        entryDraft.note=(keyboard.text or ""):match("^%s*(.-)%s*$")
        keyboard.hide()
        flow="entryForm"
    end)
end

local function dayActions(x,y,w)
    if K.readOnly() then
        centeredButton(x+10,y,w-20,"Wróć",card,backToEntries)
        return
    end
    -- Rozpocznij / Zakończ pauzę zaraz pod Bonus / Zaliczka (zapis do Kalendarza pauz).
    local restRow=not historicalDraft() and K.restAllowed() and entryDraft.selected<=todayNoon()
    entryButtons(x,y,w,false,restRow and 51 or 0)
    if restRow then K.restDayButton(x+10,y-51,w-20,entryDraft.selected) y=y-51 end
    y=y-102
    if not historicalDraft() then
        centeredButton(x+10,y,w-20,"Dodaj notatkę",blue,function()
            local date=entryDraft.selected
            flow,entryDraft,flowError=nil,nil,nil
            beginNote(date)
        end)
        y=y-51
    end
    -- CD: po dodaniu wpisu „Zapisz” (wpis już jest zapisany) zamiast mylącego „Wróć”.
    if entryDraft.justAdded then
        centeredButton(x+10,y,w-20,"Zapisz",green,backToEntries)
    else
        centeredButton(x+10,y,w-20,"Wróć",card,backToEntries)
    end
end

local function drawEntryList(x,top,w)
    local activeTrip=historicalDraft() or activeTrip
    local indexes = entriesOn(entryDraft.selected)
    local page = math.min(entryDraft.page,#indexes)
    local item = indexes[page]
    entryDraft.kind = item.kind
    local index,entry = item.index,item.entry
    label(entryDraft.kind.dayTitle,x+12,top-37,19,white,true)
    label(os.date("%d.%m.%Y",entryDraft.selected),x+12,top-64,13,lime,true)
    box(x+10,top-210,w-20,131,card)
    if item.kind==memoKind then
        label("Notatka",x+22,top-108,13,memoColor(entry),true)
        style.font("HelveticaNeue")
        style.fontSize(13)
        style.fill(table.unpack(white))
        style.textAlign(LEFT | TOP)
        text(entry.body or "",x+22,top-176,w-44,60)
        style.textAlign(LEFT | BOTTOM)
        label("Dotknij, aby edytować",x+22,top-200,11,muted)
        if flow~="entryDelete" then
            target(x+10,top-210,w-20,131,function()
                backToEntries()
                beginNote(entry.date,entry)
            end)
        end
    else
    if entryDraft.kind.stripe then box(x+10,top-210,8,131,entryDraft.kind.stripe,4) end
    local shown=K.paySign(entryDraft.kind)<0 and -entry.amount or entry.amount
    local aw=label(K.curMoney(shown,entry.cur),x+22,top-113,23,entryDraft.kind==K.costOwn and white or lime,true)
    label(entryDraft.kind.note,x+22,top-142,12,muted,true)
    if entry.myOnly then
        local ax=x+34+(aw or 120)
        fitLabel("✎ "..T("Tylko w Mój Paragon"),ax,top-106,11,K.gold,true,x+w-14-ax)
    end
    style.font("HelveticaNeue")
    style.fontSize(13)
    style.fill(table.unpack(white))
    style.textAlign(LEFT | TOP)
    text((not entry.note or entry.note=="") and "Brak opisu" or entry.note,x+22,top-201,w-44,50)
    style.textAlign(LEFT | BOTTOM)
    end
    if #indexes>1 and flow~="entryDelete" then
        label(page.." / "..#indexes,x+109,top-244,13,muted,true)
        if page>1 then
            button(x+10,top-256,57,39,"‹",card,function() entryDraft.page=page-1 end)
        end
        if page<#indexes then
            button(x+w-67,top-256,57,39,"›",card,function() entryDraft.page=page+1 end)
        end
    end
    if flow=="entryDelete" then
        if item.kind==memoKind and entry.calendar then
            label("Wydarzenie w Kalendarzu pozostanie.",x+12,top-259,11,orange)
        end
        label(entryDraft.kind.confirm,x+12,top-289,14,white,true)
        button(x+10,top-343,83,43,"Anuluj",card,function() flow="entryList" end)
        button(x+103,top-343,w-113,43,"Potwierdź usunięcie",orange,function()
            if item.kind==memoKind then
                if memos[index]~=entry then return end
                table.remove(memos,index)
                saveMemos()
            else
                local trip=item.trip or activeTrip
                if trip[entryDraft.kind.key][index]~=entry then return end
                table.remove(trip[entryDraft.kind.key],index)
                if not historicalDraft() then persistTrips() end
            end
            entryDraft.page=math.max(1,math.min(page,#indexes-1))
            flow=#indexes>1 and "entryList" or "entryDay"
        end,ink)
    else
        if K.readOnly() then dayActions(x,top-316,w) return end
        button(x+10,top-316,w-20,43,entryDraft.kind.remove,orange,function() flow="entryDelete" end,ink)
        dayActions(x,top-372,w)
    end
end

-- DL: „Z dniówek (21 × 360,00 zł)” – dni × dniówka we wszystkich podglądach (przy różnych stawkach tylko liczba dni).
function K.dailyText(trip,count,title)
    local rl=trip and (trip._orig or trip)
    if not rl or trip.summary or not rl.rate then return T(title) end
    local same=(not rl.firstRate or rl.firstRate==rl.rate) and (not rl.lastRate or rl.lastRate==rl.rate)
    if same then return T(title).." ("..count.." × "..money(rl.rate)..")" end
    return T(title).." ("..count..")"
end
local function earningsRow(x,y,w,title,amount,color,size)
    local value = money(amount)
    style.font("HelveticaNeue-Bold")
    style.fontSize(size)
    local available = w-36-textSize(title)
    while textSize(value)>available and size>10 do
        size=size-1
        style.fontSize(size)
    end
    local right = x+w-16
    local valueX = right-textSize(value)
    label(title,x+16,y,size,color,true)
    label(value,valueX,y,size,color,true)
end

-- CC: bloki walut: kreska, potem na każdą walutę apla z „Razem =” i rozbiciem. Zwraca zajętą wysokość.
function K.foreignHeight(blocks) return #blocks>0 and (10+#blocks*46) or 0 end
function K.drawForeignBlocks(x,y,w,blocks)
    if #blocks==0 then return 0 end
    style.fill(table.unpack(contactShade))
    rect(x+16,y-4,w-32,1)
    y=y-10
    for _,b in ipairs(blocks) do
        box(x+10,y-42,w-20,40,card,9)
        label(b.code,x+20,y-20,13,K.gold,true)
        local tot=T("Razem").." = "..K.curMoney(b.total,b.code)
        style.font("HelveticaNeue-Bold") style.fontSize(13)
        label(tot,x+w-20-textSize(tot),y-20,13,b.total<0 and K.red or lime,true)
        local parts=T("Bonusy").." "..K.curMoney(b.bonuses,b.code).." · "..T("Zwroty").." "..K.curMoney(b.plus,b.code)
            .." · "..T("Potrącenia").." "..K.curMoney(b.minus,b.code)
        fitLabel(parts,x+20,y-36,10,muted,true,w-40)
        y=y-46
    end
    return K.foreignHeight(blocks)
end

local function drawEarnings(x,top,w)
    local count,earned,base = tripTotals(activeTrip,todayNoon())
    base=base or 0
    local bonuses = entryTotal(activeTrip,"bonuses")
    local advances = entryTotal(activeTrip,"advances")
    local total = K.earnedTotal(activeTrip,earned)
    local payout = netPay(activeTrip,earned)
    local half = (w-28)/2
    label("Zarobione",x+12,top-72,20,white,true)
    box(x+10,top-167,half,73,card)
    box(x+18+half,top-167,half,73,card)
    label("DNI W TRASIE",x+19,top-119,10,muted,true)
    local cw=label(count,x+19,top-154,20,white,true)
    if count>0 then fitLabel("× "..money(activeTrip.rate),x+25+(cw or 24),top-153,14,K.red,true,half-(cw or 24)-20) end
    fitLabel("SUMA ZAROBIONA",x+27+half,top-119,10,muted,true,half-16)
    local value = money(total)
    style.font("HelveticaNeue-Bold")
    local size = 15
    style.fontSize(size)
    while textSize(value)>half-16 and size>9 do
        size=size-1
        style.fontSize(size)
    end
    label(value,x+w-19-textSize(value),top-154,size,lime,true)

    -- CB: z podstawą wiersze ciaśniej, podstawa na samej górze.
    local ys=base>0 and {190,210,230,250,258,278,298,317} or {nil,192,214,236,245,268,291,312}
    if base>0 then earningsRow(x,top-ys[1],w,"Podstawa",base,white,14) end
    earningsRow(x,top-ys[2],w,K.dailyText(activeTrip,count,"Z dniówek"),earned-base,white,14)
    earningsRow(x,top-ys[3],w,"+ Bonusy",bonuses,white,14)
    earningsRow(x,top-ys[4],w,"− Potrącenia",entryTotal(activeTrip,"extrasMinus"),orange,13)
    style.fill(table.unpack(contactShade))
    rect(x+16,top-ys[5],w-32,1)
    earningsRow(x,top-ys[6],w,"= Suma zarobiona",total,white,15)
    earningsRow(x,top-ys[7],w,"− Zaliczki",advances,orange,14)
    earningsRow(x,top-ys[8],w,"+ Koszty do zwrotu",entryTotal(activeTrip,"extrasPlus"),credit,13)
    box(x+10,top-366,w-20,45,card,9)
    earningsRow(x,top-355,w,"Do wypłaty",payout,K.red,20)
    -- CC: obce waluty pod „Do wypłaty” (każda osobno, bez przeliczania).
    local extra=K.drawForeignBlocks(x,top-372,w,K.foreignBlocks(activeTrip))
    top=top-extra

    -- Dodawanie z tego okna: wybór dnia w kalendarzu, potem powrót tutaj.
    local third=(w-36)/3
    for i,item in ipairs(K.readOnly() and {} or {{"Bonus",bonusKind,yellow,black},{"Zaliczka",advanceKind,routeRed,white},{"Koszty",nil,green,white}}) do
        button(x+10+(i-1)*(third+8),top-414,third,44,item[1],item[3],function()
            openEntryCalendar("earnings")
            entryDraft.returnAfter="earnings"
            entryDraft.kind=item[2]
            flow=item[2] and "entryDate" or "costDate"
        end,item[4])
    end
    button(x+10,top-472,87,42,"Wróć",card,function() flow=nil end)
    button(x+105,top-472,w-115,42,"Szczegółowo",blue,function() K.detailTrip=nil K.detailScroll={offset=0} flow="earnDetail" end)
end

-- CI: przewijana lista wierszy w polu pod kreską (wiersz rysowany tylko, gdy cały się mieści).
function K.drawRows(rows,high,low,state)
    local total=0
    for _,r in ipairs(rows) do total=total+r.h end
    state.step=22
    state.limit=math.max(0,math.ceil((total-(high-low))/22))
    state.offset=math.min(state.offset or 0,state.limit)
    state.high,state.low=high,low
    if not flow and not menu then K.dragScroll=state end
    local y=high+state.offset*22
    for _,r in ipairs(rows) do
        local b=y-r.h
        if y<=high+0.5 and b>=low-0.5 then r.draw(b) end
        y=b
    end
    if state.limit>0 then
        local track=high-low
        local thumb=math.max(16,track*(high-low)/total)
        box(376,high-thumb-(track-thumb)*state.offset/state.limit,3,thumb,muted,1)
    end
end
-- Ekran 2: „Zarobione” wbudowane w pulpit.
K.earnScroll={offset=0}
function K.drawEarnPage(high,low)
    local x,w=18,354
    local today=todayNoon()
    local count,earned,base=tripTotals(activeTrip,today)
    base=base or 0
    local total=K.earnedTotal(activeTrip,earned)
    local payout=netPay(activeTrip,earned)
    local half=(w-28)/2
    local rows={}
    local function add(h,fn) rows[#rows+1]={h=h,draw=fn} end
    add(30,function(y) label("Zarobione",x+4,y+6,19,white,true) end)
    -- CK: jeden niski pasek: dni w trasie ⋮ suma dniówek (pod spodem „18 × 350 zł =”).
    add(60,function(y)
        box(x,y+4,w,52,card)
        label("DNI W TRASIE",x+12,y+38,10,muted,true)
        -- CQ: „18 × 360,00 zł” – stawka czerwona zaraz przy liczbie dni.
        local cw=label(count,x+12,y+12,20,white,true)
        if count>0 then
            fitLabel("× "..money(activeTrip.rate),x+20+cw,y+13,17,K.red,true,w-170-cw)
        end
        local v=money(earned-base)
        style.font("HelveticaNeue-Bold") local size=20 style.fontSize(size)
        while textSize(v)>w-140 and size>11 do size=size-1 style.fontSize(size) end
        label(v,x+w-12-textSize(v),y+12,size,lime,true)
    end)
    for _,b in ipairs(select(2,K.tripBase(activeTrip,today))) do
        add(22,function(y) earningsRow(x-10,y+4,w+20,T("Podstawa").." ("..T(months[b.m])..")",b.amount,white,14) end)
    end
    add(22,function(y) earningsRow(x-10,y+4,w+20,K.dailyText(activeTrip,count,"Z dniówek"),earned-base,white,14) end)
    add(22,function(y) earningsRow(x-10,y+4,w+20,"+ Bonusy",entryTotal(activeTrip,"bonuses"),white,14) end)
    add(22,function(y) earningsRow(x-10,y+4,w+20,"− Potrącenia",entryTotal(activeTrip,"extrasMinus"),orange,13) end)
    add(8,function(y) style.fill(table.unpack(contactShade)) rect(x+6,y+4,w-12,1) end)
    add(24,function(y) earningsRow(x-10,y+4,w+20,"= Suma zarobiona",total,white,15) end)
    add(22,function(y) earningsRow(x-10,y+4,w+20,"− Zaliczki",entryTotal(activeTrip,"advances"),orange,14) end)
    add(22,function(y) earningsRow(x-10,y+4,w+20,"+ Koszty do zwrotu",entryTotal(activeTrip,"extrasPlus"),credit,13) end)
    add(52,function(y) box(x,y+3,w,45,card,9) earningsRow(x-10,y+14,w+20,"Do wypłaty",payout,K.red,20) end)
    local blocks=K.foreignBlocks(activeTrip)
    if #blocks>0 then add(K.foreignHeight(blocks),function(y) K.drawForeignBlocks(x-10,y+K.foreignHeight(blocks),w+20,blocks) end) end
    if not K.readOnly() then
        add(52,function(y)
            local third=(w-16)/3
            for i,item in ipairs({{"Bonus",bonusKind,yellow,black},{"Zaliczka",advanceKind,routeRed,white},{"Koszty",nil,green,white}}) do
                button(x+(i-1)*(third+8),y+4,third,44,item[1],item[3],function()
                    openEntryCalendar()
                    entryDraft.kind=item[2]
                    flow=item[2] and "entryDate" or "costDate"
                end,item[4])
            end
        end)
    end
    add(50,function(y)
        -- DJ: „Szczegółowo” na pół z „Eksport do PDF” (jak w Mój Paragon).
        local half=(w-8)/2
        button(x,y+4,half,42,"Eksport do PDF",blue,function() K.exportReceipt(activeTrip) end)
        button(x+half+8,y+4,half,42,"Szczegółowo",settingsShade,function() K.detailTrip=nil K.detailScroll={offset=0} flow="earnDetail" end)
    end)
    K.drawRows(rows,high,low,K.earnScroll)
end

-- „Szczegółowo”: wszystkie wpisy trasy po kolei (data · kropka koloru · opis · kwota), na dole podsumowanie.
function K.openTripDetail(trip)
    K.detailTrip,K.detailScroll=trip,{offset=0}
    flow="earnDetail"
end
function K.tripCarLines(trip)
    local cars=trip.cars or {}
    local finish=trip.finish or math.max(todayNoon(),trip.start)
    local out={}
    for i,c in ipairs(cars) do
        local from=math.max(c.from or trip.start,trip.start)
        local to=cars[i+1] and math.max(from,cars[i+1].from or from) or finish
        local reg=c.reg~="" and c.reg or T("Brak auta")
        out[#out+1]=reg..": "..os.date("%d.%m",from).." – "..os.date("%d.%m",to)
    end
    -- Najwyżej 4 wiersze (ostatnie auta), żeby lista wpisów się zmieściła.
    while #out>4 do table.remove(out,1) end
    return out
end
function K.drawEarnDetail(x,top,w)
    local trip=K.detailTrip or activeTrip
    if not trip then flow=nil return end
    local count,earned,base=tripTotals(trip,trip.finish or math.max(todayNoon(),trip.start))
    base=base or 0
    label("Szczegóły trasy",x+16,top-40,20,white,true)
    local info=os.date("%d.%m.%Y",trip.start).." – "..(trip.finish and os.date("%d.%m.%Y",trip.finish) or T("teraz")).." · "..TP(count,"%d dzień","%d dni","%d dni")
    label(shortenedNote(info,w-32,13,true),x+16,top-64,13,muted,true)
    label(shortenedNote(T("Stawka dzienna")..": "..money(trip.rate),w-32,13,true),x+16,top-84,13,muted,true)
    -- AM: auta w trasie z datami; dzień zmiany auta w obu wierszach.
    local carLines=K.tripCarLines(trip)
    for i,line in ipairs(carLines) do
        label(shortenedNote(line,w-32,13,true),x+16,top-84-i*20,13,muted,true)
    end
    -- Wpisy ze wszystkich rodzajów, posortowane po dacie.
    local kinds={
        {bonusKind,"Bonus",1,"★"},
        {advanceKind,"Zaliczka",-1,"−"},
        {costPlus,"Koszt do zwrotu",1,nil,costPlus.stripe},
        {costMinus,"Potrącenie",-1,nil,costMinus.stripe},
        {K.costOwn,"Twój koszt",0,nil,K.costOwn.stripe},
    }
    local rows={}
    for _,k in ipairs(kinds) do
        for _,e in ipairs(trip[k[1].key] or {}) do rows[#rows+1]={e=e,k=k} end
    end
    table.sort(rows,function(a,b) if a.e.date~=b.e.date then return a.e.date<b.e.date end return false end)
    local paidLine=trip.settled or (trip.received or 0)>0
    local fblocks=K.foreignBlocks(trip)
    local sumH=(paidLine and 220 or 196)+(base>0 and 20 or 0)+(#fblocks>0 and #fblocks*16+6 or 0)
    local low=K.flowBottom+64+sumH
    local high=top-100-#carLines*20
    if #rows==0 then label("Brak wpisów w tej trasie.",x+16,high-30,14,muted) end
    K.detailScroll=K.detailScroll or {offset=0}
    local visible=K.listScroll(K.detailScroll,#rows,40,high,low)
    for i=1,math.min(visible,#rows-K.detailScroll.offset) do
        local r=rows[K.detailScroll.offset+i]
        local y=high-i*40
        box(x+10,y+3,w-20,36,card,9)
        label(os.date("%d.%m",r.e.date),x+20,y+15,13,white,true)
        if r.k[4] then drawEntryIcon(r.k[4],x+66,y+12,14,white)
        else dot(x+73,y+19,r.k[5],12) end
        local amount=K.curMoney(r.e.amount,r.e.cur)
        if r.k[3]>0 then amount="+"..amount elseif r.k[3]<0 then amount="−"..amount end
        style.font("HelveticaNeue-Bold") style.fontSize(13)
        local aw=textSize(amount)
        -- Notatka wpisu pod nazwą, mniejsza i jasnoszara.
        local note=r.e.note or ""
        local mine=r.e.myOnly
        local name=(mine and "✎ " or "")..T(r.k[2])
        -- DK: wpis „Tylko w Mój Paragon” – szary, z dopiskiem (nie liczy się w podsumowaniu poniżej).
        if mine then note=T("Tylko w Mój Paragon")..(note~="" and " · "..note or "") end
        if note~="" then
            label(shortenedNote(name,w-130-aw,12,true),x+92,y+22,12,mine and muted or white,true)
            label(shortenedNote(note,w-130-aw,10),x+92,y+8,10,mine and K.gold or {178,186,202})
        else
            label(shortenedNote(name,w-130-aw,12,true),x+92,y+15,12,white,true)
        end
        style.font("HelveticaNeue-Bold") style.fontSize(13)
        label(amount,x+w-20-textSize(amount),y+15,13,mine and muted or r.k[3]<0 and orange or (r.k[3]>0 and lime or muted),true)
    end
    -- Podsumowanie szczegółowe.
    local y=K.flowBottom+64+sumH-12
    style.fill(table.unpack(contactShade))
    rect(x+16,y,w-32,1)
    if base>0 then
        earningsRow(x,y-20,w,"Podstawa",base,white,13)
        y=y-20
    end
    earningsRow(x,y-20,w,K.dailyText(trip,count,"Z dniówek"),earned-base,white,13)
    earningsRow(x,y-40,w,"+ Bonusy",entryTotal(trip,"bonuses"),white,13)
    earningsRow(x,y-60,w,"− Potrącenia",entryTotal(trip,"extrasMinus"),orange,13)
    earningsRow(x,y-82,w,"= Suma zarobiona",K.earnedTotal(trip,earned),white,14)
    earningsRow(x,y-104,w,"− Zaliczki",entryTotal(trip,"advances"),orange,13)
    earningsRow(x,y-124,w,"+ Koszty do zwrotu",entryTotal(trip,"extrasPlus"),credit,13)
    earningsRow(x,y-144,w,"Twój koszt",entryTotal(trip,"costsOwn"),muted,13)
    box(x+10,y-186,w-20,34,card,9)
    earningsRow(x,y-175,w,"Do wypłaty",netPay(trip,earned),lime,15)
    if paidLine then
        local paid=trip.settled and T("Wypłacono") or T("Wypłacono")..": "..money(trip.received)
        if trip.settled and trip.paidDate then paid=paid.." · "..os.date("%d.%m.%Y",trip.paidDate) end
        label(shortenedNote(paid,w-40,12,true),x+20,y-206,12,credit,true)
    end
    -- Inne waluty pod „Do wypłaty”, małymi.
    local fy=y-(paidLine and 224 or 202)
    for _,b in ipairs(fblocks) do
        local v=T("Razem").." "..b.code.." = "..K.curMoney(b.total,b.code)
        style.font("HelveticaNeue-Bold") style.fontSize(12)
        label(v,x+w-20-textSize(v),fy,12,K.gold,true)
        fy=fy-16
    end
    centeredButton(x+10,K.flowBottom+12,w-20,"Wróć",card,function()
        if K.detailTrip then K.detailTrip,flow=nil,nil else flow="earnings" end
    end)
end

local function receiptRule(x,y,w)
    for dx=16,w-16,6 do dot(x+dx,y,muted,1.6) end
end

local function receiptText(x,y,w,title,value,size)
    label(title,x+16,y,size or 13,muted,true)
    label(value,x+w-16-textSize(value),y,size or 13,white,true)
end

local function receiptRates(trip)
    if trip.summary then
        return {{"Liczba tras",tostring(trip.trips)}}
    end
    local rows={{"Stawka dzienna",trip.rate}}
    local single=trip.finish==trip.start
    if trip.firstRate~=trip.rate then
        rows[#rows+1]={single and "Jedyna dniówka" or "Pierwsza dniówka",trip.firstRate}
    end
    if not single and trip.lastRate and trip.lastRate~=trip.rate then
        rows[#rows+1]={"Ostatnia dniówka",trip.lastRate}
    end
    return rows
end

local payment
-- AU: kwoty po wypłacie (całość lub częściowo): łącznie, wypłacono, zostało.
function K.paidInfo(trip,earned)
    local total=netPay(trip,earned)
    local paid=trip.settled and total or (trip.received or 0)
    return total,paid,total-paid
end
function K.isPaidAny(trip)
    return not trip.summary and trip.finish and (trip.settled or (trip.received or 0)>0)
end
-- Karta listy (Historia tras, Rozliczenia firmy) po wypłacie: trzy informacje.
function K.drawPaidCard(bx,by,bw,trip,earned)
    local total,paid,left=K.paidInfo(trip,earned)
    label("ZOSTAŁO DO WYPŁATY",bx+12,by+37,11,white,true)
    local p=T("Wypłacono")..": "..moneyShort(paid)
    if trip.settled and trip.paidDate then p=p.." · "..os.date("%d.%m",trip.paidDate) end
    fitLabel(T("Wypłata łączna")..": "..moneyShort(total),bx+12,by+20,11,white,true,bw-150)
    fitLabel(p,bx+12,by+5,11,white,true,bw-150)
    local amount=money(left)
    local size=23
    style.font("HelveticaNeue-Bold")
    style.fontSize(size)
    while size>11 and textSize(amount)>130 do size=size-1 style.fontSize(size) end
    label(amount,bx+bw-12-textSize(amount),by+8,size,white,true)
end
local function paymentStatus(trip)
    if trip.settled then
        return trip.paidDate and TF("Wypłacono %s",os.date("%d.%m.%Y",trip.paidDate)) or "Rozliczone"
    end
    if (trip.received or 0)>0 then return "Częściowo rozliczone" end
    return "Nierozliczone"
end

local function openPayment(trip,total)
    payment={total=total,raw="",edit=trip.settled or false}
    flow="payment"
end

local function drawPayment(x,top,w)
    local p=payment
    local received=receiptTrip.settled and p.total or receiptTrip.received or 0
    local function back() flow,payment=nil,nil end
    label("Rozliczenie w ratach",x+12,top-40,19,white,true)
    receiptText(x,top-72,w,"Należność",money(p.total))
    receiptText(x,top-98,w,"Otrzymano",money(received))
    receiptText(x,top-124,w,"Pozostało",money(p.total-received))
    local function switch(edit) p.edit,p.raw,p.error=edit,"",nil end
    if not receiptTrip.settled then
        button(x+10,top-174,121,36,"Dodaj ratę",not p.edit and blue or card,function() switch(false) end)
    end
    button(x+138,top-174,w-148,36,"Popraw sumę",p.edit and blue or card,function() switch(true) end)
    K.amountField(x+10,top-232,w-20,46,p.raw,p.raw=="" and T(p.edit and "Łącznie otrzymano" or "Kwota nowej raty") or moneyInput(p.raw),true,
        function() p.raw,p.error="",nil end)
    drawAmountKeys(x,top,w,p.raw,function(value) p.raw,p.error=value,nil end)
    if p.error then label(p.error,x+12,top-426,12,orange,true) end
    button(x+10,top-481,80,42,"Wróć",card,back)
    button(x+98,top-481,w-108,42,"Zapisz",green,function()
        if not payment then return end
        local amount=parseRate(p.raw)
        if not amount or (not p.edit and amount==0) then p.error="Wpisz kwotę raty." return end
        local sum=p.edit and amount or received+amount
        if sum>p.total then p.error="Kwota przekracza należność." return end
        receiptTrip.received=sum
        receiptTrip.settled=sum==p.total
        receiptTrip.paidDate=receiptTrip.settled and todayNoon() or nil
        persistTrips()
        back()
    end)
end

-- CC: obce waluty pod paragonem – jedna linia na walutę.
function K.foreignLine(b)
    return b.code.." · "..T("Razem").." = "..K.curMoney(b.total,b.code).."  ("..T("Bonusy").." "..K.curMoney(b.bonuses,b.code)
        .." · "..T("Zwroty").." "..K.curMoney(b.plus,b.code).." · "..T("Potrącenia").." "..K.curMoney(b.minus,b.code)..")"
end
K.finishCap,K.finishScroll=150,{offset=0}
function K.receiptExtra(trip)
    if not trip.summary then
        local closing=trip==(tripDraft and tripDraft.preview)
        local _,_,h=K.receiptBuild(trip,closing)
        if closing then return math.min(h-361,K.finishCap) end
        return h-361
    end
    local n=#K.foreignBlocks(trip)
    local m=#K.myLines(trip)
    return (n>0 and (n*30+10+(trip._orig and n*18 or 0)) or 0)+(m>0 and m*18+8 or 0)
end
function K.drawForeignSlim(x,y,w,blocks)
    if #blocks==0 then return 0 end
    box(x,y-6-#blocks*18,w,6+#blocks*18+4,ink)
    for i,b in ipairs(blocks) do
        fitLabel(K.foreignLine(b),x+16,y-i*18,11,K.gold,true,w-32)
    end
    return 6+#blocks*18
end

-- CN: wiersze paragonu z modelu: {h, draw(yDół)}. opt.bg – tło każdego wiersza (lista przewijana);
-- opt.paid – {linie wypłaty}; opt.status – tekst statusu w niebieskim polu.
function K.modelRows(m,x,w,opt)
    opt=opt or {}
    local rows={}
    local function add(hh,fn) rows[#rows+1]={h=hh,draw=function(y) if opt.bg then box(x,y-1,w,hh+2,ink,0) end fn(y) end} end
    local function lr(y,l,r,size,cl,cr)
        style.font("HelveticaNeue-Bold") style.fontSize(size)
        local rw=textSize(r)
        fitLabel(l,x+16,y,size,cl,true,w-40-rw)
        label(r,x+w-16-rw,y,size,cr or cl,true)
    end
    add(28,function(y) lr(y+6,m.reg,m.name,14,white,lime) end)
    add(18,function(y) fitLabel(m.dates,x+16,y+3,13,muted,true,w-32) end)
    add(20,function(y) fitLabel(m.days,x+16,y+4,13,white,true,w-32) end)
    for _,r in ipairs(m.rates) do add(17,function(y) lr(y+3,r[1],r[2],12,muted) end) end
    for _,sc in ipairs(m.secs) do
        add(12,function(y) receiptRule(x,y+6,w) end)
        add(19,function(y) fitLabel(T(sc.title),x+16,y+3,11,K.gold,true,w-32) end)
        for _,r in ipairs(sc.rows) do
            add(19,function(y) lr(y+3,r[1],r[2],13,K.myCol(r[3])) end)
        end
        if sc.total then
            add(24,function(y)
                style.fill(table.unpack(contactShade)) rect(x+16,y+20,w-32,1)
                lr(y+4,T(sc.total[1]),sc.total[2],14,white)
            end)
        end
    end
    local fh=#m.foreign*18
    add(10,function(y) receiptRule(x,y+5,w) end)
    if opt.paid then
        local ph=#opt.paid*21
        add(ph+22,function(y)
            box(x+10,y+4,w-20,ph+14,blue,10)
            for i,l in ipairs(opt.paid) do
                local ly=y+ph+12-i*21+4
                lr(ly,T(l[1]),l[2],l[3],white)
            end
        end)
        if m.note then rows[#rows+1]=K.myNoteRow(m.note,x,w) end
        return rows
    end
    add(66+fh,function(y)
        box(x+10,y+4,w-20,58+fh,blue,10)
        label("DO WYPŁATY",x+24,y+40+fh,13,white,true)
        local avail=w-48
        if opt.status then avail=avail-label(opt.status,x+24,y+15+fh,12,white,true)-12 end
        local v=money(m.pay)
        local size=24
        style.font("HelveticaNeue-Bold") style.fontSize(size)
        while size>12 and textSize(v)>avail do size=size-1 style.fontSize(size) end
        label(v,x+w-24-textSize(v),y+14+fh,size,white,true)
        for i,f in ipairs(m.foreign) do
            style.fontSize(14)
            label(f,x+w-24-textSize(f),y+14+fh-i*18,14,white,true)
        end
    end)
    if m.note then rows[#rows+1]=K.myNoteRow(m.note,x,w) end
    return rows
end
-- CN: zwykły paragon z modelu; przy wielu pozycjach – zbiorczo, żeby zmieścić przyciski.
function K.receiptBuild(trip,closing)
    local asOf=trip.finish or todayNoon()
    local m=K.receiptModel(trip,asOf,{closing=closing})
    local opt={}
    if K.isPaidAny(trip) and not closing then
        local total,paid,left=K.paidInfo(trip,m.earned)
        local pl=T("Wypłacono")
        if trip.settled and trip.paidDate then pl=pl.." · "..os.date("%d.%m.%Y",trip.paidDate)
        elseif not trip.settled then pl=pl.." ("..T("częściowo")..")" end
        opt.paid={{"Wypłata łączna",money(total),13},{pl,money(paid),13},{"Zostało do wypłaty",money(left),16}}
        for _,f in ipairs(m.foreign) do opt.paid[#opt.paid+1]={"",f,14} end
    elseif trip.finish and not closing then opt.status=T(paymentStatus(trip)) end
    local rows=K.modelRows(m,0,354,opt)
    local h=8 for _,r in ipairs(rows) do h=h+r.h end
    return m,opt,h
end
local function drawReceipt(x,top,w,trip,closing)
    if not trip.summary then
        local m,opt=K.receiptBuild(trip,closing)
        local rows=K.modelRows(m,x,w,opt)
        local h=8 for _,r in ipairs(rows) do h=h+r.h end
        if closing and h>361+K.finishCap then
            -- DI: koniec trasy – każda pozycja osobno, paragon przewijany.
            local H=361+K.finishCap
            box(x,top-H,w,H,ink)
            local st=K.finishScroll
            if st.key~=trip.start then st.offset,st.key=0,trip.start end
            local high,low=top-4,top-H+4
            st.limit=math.max(0,math.ceil((h-8-(high-low))/22))
            st.offset=math.min(st.offset or 0,st.limit)
            local _,yh=K.xf(0,high) local _,yl=K.xf(0,low)
            st.step=22*(K.popXf and K.popXf.s or 1)
            st.high,st.low=yh,yl
            K.dragScroll=st
            local y=high+st.offset*22
            for _,r in ipairs(rows) do
                local b=y-r.h
                if y<=high+0.5 and b>=low-0.5 then r.draw(b) end
                y=b
            end
            local track=high-low
            local thumb=math.max(16,track*track/(h-8))
            box(x+w-6,high-thumb-(track-thumb)*st.offset/math.max(1,st.limit),3,thumb,muted,1)
            return
        end
        box(x,top-h,w,h,ink)
        local y=top-4
        for _,r in ipairs(rows) do y=y-r.h r.draw(y) end
        return
    end
    local finish = trip.finish or todayNoon()
    local count,earned,base = tripTotals(trip,finish)
    local blocks=K.foreignBlocks(trip)
    local fh=#blocks>0 and #blocks*30+10 or 0
    local ml=K.myLines(trip)
    local myh=#ml>0 and #ml*18+8 or 0
    local mh=K.receiptExtra(trip)-fh-myh
    box(x,top-361-fh-mh-myh,w,361+fh+mh+myh,ink)
    local rates=receiptRates(trip)
    local regs=not trip.summary and K.tripRegs(trip) or ""
    -- AQ: pracodawca widzi na górze rozliczenia imię i nazwisko kierowcy.
    local who=K.isEmployer() and K.driver and not K.driver.firm and K.driverLabel(K.driver) or nil
    local extra=(regs~="" and 1 or 0)+(who and 1 or 0)
    local step=math.floor(108/(3+extra+#rates))
    local fs=step<16 and 12 or 13
    local y=top-21
    if who then
        fitLabel(who,x+16,y-1,fs+2,lime,true,w-32)
        y=y-step
    end
    if regs~="" then
        label("Rejestracja",x+16,y,fs,muted,true)
        local value=shortenedNote(regs,w-150,fs,true)
        style.font("HelveticaNeue-Bold")
        style.fontSize(fs)
        label(value,x+w-16-textSize(value),y,fs,white,true)
        y=y-step
    end
    receiptText(x,y,w,trip.summary and "Od" or "Start",os.date("%d.%m.%Y",trip.start),fs)
    local endTitle = (trip.finish or closing) and "Koniec" or "Dzisiaj"
    if trip.summary then endTitle="Do" end
    if count==0 and not trip.summary then
        receiptText(x,y-step,w,"Status","Zaplanowana",fs)
    else
        receiptText(x,y-step,w,endTitle,os.date("%d.%m.%Y",finish),fs)
    end
    receiptText(x,y-2*step,w,"Dni w trasie",tostring(count),fs)
    for index,rate in ipairs(rates) do
        receiptText(x,y-(index+2)*step,w,rate[1],trip.summary and rate[2] or money(rate[2]),fs)
    end
    receiptRule(x,top-122,w)
    local red = {255,104,104}
    local function n(kind) return " ("..K.noMyCount(trip,kind.key)..")" end
    local rows = {}
    -- CB: podstawa zawsze na samej górze.
    if trip.summary then
        if (base or 0)>0 then rows[1]={"Podstawa",base,white} end
    else
        for _,b in ipairs(select(2,K.tripBase(trip,finish))) do
            rows[#rows+1]={T("Podstawa").." ("..T(months[b.m])..")",b.amount,white}
        end
    end
    for _,row in ipairs({
        {K.dailyText(trip,count,"Dniówki"),earned-(base or 0),white},
        {T("+ Bonusy")..n(bonusKind),entryTotal(trip,"bonuses"),yellow},
        {T("− Potrącenia")..n(costMinus),K.noMy(trip,"extrasMinus"),red},
        {"= Suma zarobiona",earned+K.noMy(trip,"bonuses")-K.noMy(trip,"extrasMinus"),white,true},
        {T("− Zaliczki")..n(advanceKind),entryTotal(trip,"advances"),red},
        {T("+ Koszty do zwrotu")..n(costPlus),K.noMy(trip,"extrasPlus"),credit},
    }) do rows[#rows+1]=row end
    if entryTotal(trip,"costsOwn")>0 then
        rows[#rows+1]={T("Twój koszt (info)")..n(K.costOwn),entryTotal(trip,"costsOwn"),muted}
    end
    local rowStep = math.floor(124/#rows)
    for i,row in ipairs(rows) do
        local ry = top-140-(i-1)*rowStep
        if row[4] then
            style.fill(table.unpack(contactShade))
            rect(x+16,ry+rowStep-5,w-32,1)
        end
        earningsRow(x,ry,w,row[1],row[2],row[3],row[4] and 14 or 13)
    end
    receiptRule(x,top-263,w)
    -- CK: własne linijki Mojego Paragonu – każda osobno, z opisem i walutą.
    if myh>0 then
        for i,l in ipairs(ml) do
            local ly=top-263-i*18
            style.font("HelveticaNeue-Bold") style.fontSize(13)
            local vw=textSize(l.value)
            fitLabel(l.name,x+16,ly,13,l.minus and red or credit,true,w-48-vw)
            label(l.value,x+w-16-vw,ly,13,l.minus and red or credit,true)
        end
        receiptRule(x,top-263-myh,w)
        top=top-myh
    end
    -- CE: obce waluty w paragonie, nad niebieskim polem; waluty oddzielone linią.
    for i,b in ipairs(blocks) do
        local by=top-266-(i-1)*30
        if i>1 then
            style.fill(table.unpack(contactShade))
            rect(x+16,by,w-32,1)
        end
        label(b.code,x+16,by-16,13,K.gold,true)
        local tot=T("Razem").." = "..K.curMoney(b.total,b.code)
        style.font("HelveticaNeue-Bold") style.fontSize(13)
        label(tot,x+w-16-textSize(tot),by-16,13,b.total<0 and K.red or K.gold,true)
        fitLabel(T("Bonusy").." "..K.curMoney(b.bonuses,b.code).." · "..T("Zwroty").." "..K.curMoney(b.plus,b.code)
            .." · "..T("Potrącenia").." "..K.curMoney(b.minus,b.code),x+16,by-28,10,muted,true,w-32)
    end
    if fh>0 then receiptRule(x,top-263-fh,w) end
    top=top-fh
    box(x+10,top-351-mh,w-20,77+mh,blue,10)
    -- CG: „Podsumowanie moje” – kwoty innych walut pod sumą, o połowę mniejsze, białe.
    if mh>0 then
        style.font("HelveticaNeue-Bold") style.fontSize(14)
        for i,b in ipairs(blocks) do
            local v=K.curMoney(b.total,b.code)
            label(v,x+w-22-textSize(v),top-339-i*18,14,white,true)
        end
    end
    if trip.summary or (K.isPaidAny(trip) and not closing) then
        -- AR/AU: Wypłata łączna · Wypłacono · Zostało do wypłaty.
        local total,paid,left
        if trip.summary then total,paid,left=netPay(trip,earned),trip.paid or 0,trip.unpaid or 0
        else total,paid,left=K.paidInfo(trip,earned) end
        local pl=T("Wypłacono")
        if not trip.summary and trip.settled and trip.paidDate then pl=pl.." · "..os.date("%d.%m.%Y",trip.paidDate)
        elseif not trip.summary and not trip.settled then pl=pl.." ("..T("częściowo")..")" end
        local lines={{"Wypłata łączna",money(total),13},{pl,money(paid),13},
            {"Zostało do wypłaty",money(left),16}}
        for i,l in ipairs(lines) do
            local ly=top-296-(i-1)*21
            label(l[1],x+22,ly,l[3],white,true)
            style.font("HelveticaNeue-Bold") style.fontSize(l[3])
            label(l[2],x+w-22-textSize(l[2]),ly,l[3],white,true)
        end
        return
    end
    label("SUMA DO WYPŁATY",x+22,top-298,13,white,true)
    local payout = money(netPay(trip,earned))
    local available = w-44
    if trip.finish and not closing and not trip.summary then
        local status = paymentStatus(trip)
        local width = label(status,x+22,top-334,12,white,true)
        available = available-width-12
    end
    local size = 28
    style.fontSize(size)
    while size>12 and textSize(payout)>available do
        size=size-1
        style.fontSize(size)
    end
    label(payout,x+w-22-textSize(payout),top-339,size,white,true)
end

local function drawFinish(x,top,w)
    drawReceipt(x,top-14,w,tripDraft.preview,true)
    top=top-K.receiptExtra(tripDraft.preview)
    label("Potwierdź zakończenie trasy.",x+14,top-411,14,white,true)
    button(x+10,top-478,72,46,"Anuluj",card,cancelFinish)
    button(x+87,top-478,58,46,"Wróć",card,function() flow=tripDraft.origin and "entryCalendar" or "finishRate" end)
    button(x+150,top-478,w-160,46,tripDraft.origin and "Zapisz trasę" or "Zakończ trasę",orange,function()
        if tripDraft.notesAsked or K.isEmployer() or K.isBackfill(tripDraft.selected)
            or (tripDraft.origin and K.tripAfter(tripDraft.selected,tripDraft.pending)) then closeTrip() else flow="tripNotesAsk" end
    end,ink)
end

-- ===== Lista kontrolna, „Przed wyjazdem”, notatki na następną trasę =====
-- Domyślne pozycje listy kontrolnej (klucze tłumaczeń); id są stałe.
K.checkDefaults={
    {id="d1",name="Prawo jazdy"},
    {id="d2",name="Dowód osobisty"},
    {id="d3",name="Paszport (wjazd do UK)"},
    {id="d4",name="Karta kierowcy (tachograf)"},
    {id="d5",name="Karta EKUZ"},
    {id="d6",name="Dowód rejestracyjny (ciągnik i naczepa)"},
    {id="d7",name="Ubezpieczenie OC / Zielona Karta"},
    {id="d8",name="Licencja transportowa (wypis)"},
    {id="d9",name="Świadectwo kwalifikacji (kod 95)"},
    {id="d10",name="Zaświadczenie A1 / delegowanie"},
    {id="d11",name="Karty paliwowe"},
    {id="d12",name="Karty płatnicze i gotówka"},
    {id="d13",name="Telefon i ładowarka"},
    {id="d14",name="Leki"},
    {id="d15",name="Okulary (jeśli wpisane w prawo jazdy)"},
}

-- Zapis: {order={id...}, hidden={id=true}, custom={id=nazwa}}
function K.checklist()
    if not K.checkData then
        local data=storage.project["kiero-checklist"] or {}
        data.order=data.order or {}
        data.hidden=data.hidden or {}
        data.custom=data.custom or {}
        local known={}
        for _,id in ipairs(data.order) do known[id]=true end
        for _,item in ipairs(K.checkDefaults) do
            if not known[item.id] then data.order[#data.order+1]=item.id end
        end
        K.checkData=data
    end
    return K.checkData
end

function K.saveChecklist()
    storage.project["kiero-checklist"]=K.checkData
    storage.project:flush()
end

function K.checkName(id)
    local data=K.checklist()
    if data.custom[id] then return data.custom[id],true end
    for _,item in ipairs(K.checkDefaults) do
        if item.id==id then return T(item.name),false end
    end
end

-- Pozycje w kolejności; visibleOnly pomija ukryte domyślne.
function K.checkItems(visibleOnly)
    local data=K.checklist()
    local list={}
    for _,id in ipairs(data.order) do
        local name,custom=K.checkName(id)
        if name and not (visibleOnly and data.hidden[id]) then
            list[#list+1]={id=id,name=name,custom=custom,hidden=data.hidden[id]}
        end
    end
    return list
end

-- Notatki mają stały identyfikator (lista „Przed wyjazdem” przetrwa restart).
function K.memoId(item)
    if not item.id then
        K.idSeq=(K.idSeq or 0)+1
        item.id=os.time().."-"..K.idSeq
    end
    return item.id
end

function K.beforeIds()
    return storage.project["kiero-before-trip"] or {}
end

function K.beforeMemos()
    local byId={}
    for _,item in ipairs(memos) do if item.id then byId[item.id]=item end end
    local list={}
    -- Odhaczone (załatwione) notatki znikają z listy „Przed wyjazdem”.
    for _,id in ipairs(K.beforeIds()) do
        if byId[id] and not byId[id].done then list[#list+1]=byId[id] end
    end
    return list
end

function K.setBefore(ids)
    storage.project["kiero-before-trip"]=ids
    storage.project:flush()
end

-- Kółko do zaznaczania (lista kontrolna, notatki).
function K.checkCircle(x,y,on)
    dot(x,y,on and green or white,22)
    dot(x,y,on and green or ink,18)
    if on then
        K.strokeLine(x-5,y,x-1.5,y-4,2.4,white)
        K.strokeLine(x-1.5,y-4,x+6,y+5,2.4,white)
    end
end

-- Przewijanie list w oknach (przeciąganie palcem obsługuje touched()).
function K.listScroll(state,count,rowHeight,high,low)
    local visible=math.max(1,math.floor((high-low)/rowHeight))
    state.limit=math.max(0,count-visible)
    state.offset=math.min(state.offset or 0,state.limit)
    local _,yh=K.xf(0,high) local _,yl=K.xf(0,low)
    state.step=rowHeight*(K.popXf and K.popXf.s or 1)
    state.high,state.low=yh,yl
    K.dragScroll=state
    if state.limit>0 then
        local track=high-low
        local thumb=math.max(16,track*visible/count)
        box(K.flowX+K.flowW-8,high-thumb-(track-thumb)*state.offset/state.limit,3,thumb,muted,1)
    end
    return visible
end

-- Start trasy: data → („Przed wyjazdem” → lista kontrolna, tylko przy prawdziwym wyjeździe)
-- → auto → stawka. Bezpiecznik: trasy dopisywane wstecz (start wcześniej niż 3 dni przed dziś)
-- pomijają „Przed wyjazdem” i listę kontrolną.
K.backfillDays=3
function K.isBackfill(date)
    return date and date<todayNoon()-K.backfillDays*86400
end
function K.beginStart()
    if not K.isEmployer() then K.idWarnChain({},K.startNow) else K.startNow() end
end
function K.startNow()
    local today=os.date("*t")
    tripDraft={year=today.year,month=today.month,selected=todayNoon(),rate="",firstRate="",full=true,
        ticks={},scroll={offset=0}}
    flowError=nil
    flow="date"
end
function K.afterDate()
    local d=tripDraft
    -- CU: trwająca pauza przy starcie nowej trasy – pytamy, czy ją zakończyć.
    if not d.old and not d.restAsked and K.restAllowed() and K.restOngoing() then
        flow="restOngoingStart" return
    end
    d.preTrip=not K.isEmployer() and not d.old and not K.isBackfill(d.selected)
    if d.preTrip then
        if #K.beforeMemos()>0 and K.alertOn("notes") then flow="beforeTrip" else flow="checklist" end
    else
        K.afterChecklist()
    end
end
function K.carBack()
    if tripDraft and tripDraft.preTrip then flow="checklist" else flow="date" end
end

function K.afterChecklist()
    if K.carStep then K.carStep() else flow="rate" end
end

-- Lista notatek z kółkami (Przed wyjazdem i wybór przy końcu trasy).
function K.memoRows(x,top,w,list,high,low,state,isOn,toggle)
    local visible=K.listScroll(state,#list,44,high,low)
    for i=1,math.min(visible,#list-state.offset) do
        local item=list[state.offset+i]
        local y=high-i*44
        box(x+10,y+3,w-20,40,card,9)
        K.checkCircle(x+32,y+23,isOn(item))
        drawEntryIcon(K.memoCategory(item).icon,x+50,y+16,14,white)
        local title=item.title and item.title~="" and item.title or item.body
        label(shortenedNote(title,w-110),x+72,y+15,14,white,true)
        target(x+10,y+3,w-20,40,function() toggle(item) end)
    end
end

function K.drawBeforeTrip(x,top,w,launch)
    local d=tripDraft or {}
    label("Przed wyjazdem",x+16,top-44,20,white,true)
    label("Notatki zapisane po ostatniej trasie:",x+16,top-72,13,muted)
    local list=K.beforeMemos()
    K.beforeScroll=K.beforeScroll or {offset=0}
    -- Dotknięcie tylko zaznacza; zaznaczone znikają (zrobione) dopiero po OK / Dalej.
    K.beforePick=K.beforePick or {}
    local pick=K.beforePick
    local function commit()
        local any=false
        for item in pairs(pick) do item.done=true any=true end
        if any then saveMemos() end
        K.beforePick=nil
    end
    K.memoRows(x,top,w,list,top-84,K.flowBottom+70,K.beforeScroll,
        function(item) return pick[item] end,
        function(item) pick[item]=not pick[item] or nil end)
    if launch then
        centeredButton(x+10,K.flowBottom+12,w-20,"OK",blue,function() commit() K.showBefore=false end)
    else
        centeredButton(x+10,K.flowBottom+12,100,"Wróć",card,function() flow="date" end)
        centeredButton(x+120,K.flowBottom+12,w-130,"Dalej",blue,function() commit() flow="checklist" end)
    end
end

-- Pomarańczowa ramka informacyjna (jak sobota i niedziela): ciemny, pogrubiony, wyśrodkowany tekst.
function K.noticeBox(x,yTop,w,text)
    style.font("HelveticaNeue-Bold")
    style.fontSize(12)
    local lines,line={},""
    for word in T(text):gmatch("%S+") do
        local try=line=="" and word or line.." "..word
        if textSize(try)<=w-28 then line=try else
            if line~="" then lines[#lines+1]=line end
            line=word
        end
    end
    if line~="" then lines[#lines+1]=line end
    local h=#lines*16+16
    box(x,yTop-h,w,h,orange,10)
    for i,l in ipairs(lines) do
        style.font("HelveticaNeue-Bold")
        style.fontSize(12)
        label(l,x+(w-textSize(l))/2,yTop-8-i*16+2,12,ink,true)
    end
    return h
end
function K.drawChecklist(x,top,w)
    local d=tripDraft
    label("Lista kontrolna",x+16,top-44,20,white,true)
    local nh=K.noticeBox(x+10,top-56,w-20,"Listę kontrolną edytujesz w Menu → Ustawienia")
    local top=top-nh-10
    label("Sprawdź:",x+16,top-72,14,lime,true)
    local items=K.checkItems(true)
    local visible=K.listScroll(d.scroll,#items,40,top-84,K.flowBottom+70)
    for i=1,math.min(visible,#items-d.scroll.offset) do
        local item=items[d.scroll.offset+i]
        local y=top-84-i*40
        K.checkCircle(x+30,y+20,d.ticks[item.id])
        label(shortenedNote(item.name,w-80,14,true),x+50,y+12,14,white,true)
        target(x+10,y,w-20,40,function() d.ticks[item.id]=not d.ticks[item.id] or nil end)
    end
    if #items==0 then label("Lista jest pusta – edytujesz ją w Profilu.",x+16,top-110,13,muted) end
    local missing={}
    for _,item in ipairs(items) do if not d.ticks[item.id] then missing[#missing+1]=item.name end end
    centeredButton(x+10,K.flowBottom+12,100,"Wróć",card,function()
        if #K.beforeMemos()>0 and K.alertOn("notes") then flow="beforeTrip" else flow="date" end
    end)
    centeredButton(x+120,K.flowBottom+12,w-130,"Dalej",blue,function()
        if #missing>0 then d.missing=missing flow="checkWarn" else K.afterChecklist() end
    end)
end

function K.drawCheckWarn(x,top,w)
    local d=tripDraft
    label("Lista kontrolna",x+16,top-44,20,white,true)
    label(TP(#d.missing,"Nie zaznaczono %d pozycji:","Nie zaznaczono %d pozycji:","Nie zaznaczono %d pozycji:"),x+16,top-80,15,orange,true)
    local y=top-110
    for i,name in ipairs(d.missing) do
        if y<K.flowBottom+80 then label("…",x+16,y,14,white,true) break end
        label("• "..shortenedNote(name,w-50,14),x+16,y,14,white)
        y=y-24
    end
    centeredButton(x+10,K.flowBottom+12,(w-30)/2,"Wróć",card,function() flow="checklist" end)
    centeredButton(x+20+(w-30)/2,K.flowBottom+12,(w-30)/2,"Dalej",blue,K.afterChecklist)
end

-- Koniec trasy: „Coś na następną trasę?” → wybór notatek → zamknięcie trasy.
function K.drawTripNotesAsk(x,top,w)
    label("Coś na następną trasę?",x+16,top-44,20,white,true)
    local lines={"Wybierz notatki, które KierO pokaże Ci","przed kolejnym wyjazdem, np. „weź CMR-ki","i długopisy”, „kup żarówki”."}
    for i,l in ipairs(lines) do label(l,x+16,top-80-(i-1)*21,14,muted) end
    local function prepare()
        tripDraft.noteIds,tripDraft.noteScroll={},{offset=0}
        for _,id in ipairs(K.beforeIds()) do tripDraft.noteIds[id]=true end
    end
    -- Dodaj wpis: nowa notatka od razu zaznaczona „Przed wyjazdem”.
    centeredButton(x+10,top-200,w-20,"Dodaj wpis",{255,236,140},function()
        prepare()
        local draftFlow=tripDraft
        flow=nil
        memo={scroll={limit=0,offset=0,step=108},original=nil,draft=memoDraft(todayNoon())}
        memo.onSaved=function(item) draftFlow.noteIds[K.memoId(item)]=true end
        memo.onClose=function() screen=K.returnScreen or "Pulpit" memo=nil flow="tripNotes" end
        K.returnScreen=screen
        screen=memoScreen
    end,ink)
    centeredButton(x+10,top-252,w-20,"Wybierz notatki",blue,function()
        prepare()
        flow="tripNotes"
    end)
    centeredButton(x+10,top-304,w-20,"Nie, zakończ trasę",card,function()
        tripDraft.notesAsked=true
        closeTrip()
    end)
    centeredButton(x+10,K.flowBottom+12,w-20,"Wróć",card,function() flow="finish" end)
end

function K.drawTripNotes(x,top,w)
    local d=tripDraft
    label("Na następną trasę",x+16,top-44,20,white,true)
    for i,cat in ipairs(K.memoCategories) do
        local key=cat.color
        K.categoryButton(x+10+(i-1)*((w-20)/3+0),top-100,(w-20)/3-8,36,cat,d.category==key,function()
            d.category=d.category~=key and key or nil
            d.noteScroll.offset=0
        end)
    end
    centeredButton(x+10,top-152,w-20,"+ Nowa notatka",green,function()
        local draftFlow=tripDraft
        flow=nil
        memo={scroll={limit=0,offset=0,step=108},original=nil,draft=memoDraft(todayNoon())}
        memo.onSaved=function(item) draftFlow.noteIds[K.memoId(item)]=true end
        memo.onClose=function() screen=K.returnScreen or "Pulpit" memo=nil flow="tripNotes" end
        K.returnScreen=screen
        screen=memoScreen
    end)
    local list={}
    for _,item in ipairs(memos) do
        if not item.done and (not d.category or (item.color or "white")==d.category) then list[#list+1]=item end
    end
    if #list==0 then label("Brak niezałatwionych notatek.",x+16,top-190,14,muted) end
    K.memoRows(x,top,w,list,top-160,K.flowBottom+70,d.noteScroll,
        function(item) return item.id and d.noteIds[item.id] end,
        function(item)
            local id=K.memoId(item)
            d.noteIds[id]=not d.noteIds[id] or nil
        end)
    centeredButton(x+10,K.flowBottom+12,90,"Wróć",card,function() flow="tripNotesAsk" end)
    centeredButton(x+110,K.flowBottom+12,w-120,"Zapisz i zakończ trasę",orange,function()
        local ids={}
        for _,item in ipairs(memos) do
            if item.id and d.noteIds[item.id] then ids[#ids+1]=item.id end
        end
        saveMemos()
        K.setBefore(ids)
        d.notesAsked=true
        closeTrip()
    end)
end

-- Edytor listy kontrolnej (Profil → Lista kontrolna).
-- Kopia zapasowa: wszystkie dane aplikacji (bez zdjęć dokumentów) w jednym pliku JSON.
K.openBackup=function()
    K.backup={}
    menu,screen=false,"Kopia zapasowa"
end
function K.backupData()
    local data={}
    for _,key in ipairs(storage.project:keys()) do
        if key~="kiero-pin" then data[key]=storage.project[key] end
    end
    return json.encode({app="KierO",version=1,created=os.time(),data=data})
end
function K.restoreBackup(data)
    local pin=storage.project["kiero-pin"]
    for _,key in ipairs(storage.project:keys()) do storage.project[key]=nil end
    K.rests=nil
    for key,value in pairs(data) do storage.project[key]=value end
    storage.project["kiero-pin"]=pin
    storage.project:flush()
    K.carsCache,K.checkData,K.backup,K.empCache=nil,nil,nil,nil
    setup()
    screen="Pulpit"
end
function K.drawBackup(top)
    local b=K.backup or {}
    K.backup=b
    hits=hits or {}
    box(18,top-236,354,176,ink)
    label("Zapisz kopię",34,top-88,17,white,true)
    local lines={"Trasy, rozliczenia, notatki, auta i ustawienia","w jednym pliku. Zapisz go np. na Dysku Google","albo wyślij sobie e-mailem.","Zdjęcia dokumentów nie wchodzą do kopii."}
    for i,l in ipairs(lines) do label(l,34,top-88-i*21,13,i==4 and orange or muted) end
    centeredButton(34,top-228,322,"Utwórz kopię",blue,function()
        K.shareData("KierO_backup_"..os.date("%d%m%y_%H%M")..".json",K.backupData,"application/json")
    end)
    box(18,top-400,354,148,ink)
    label("Przywróć z kopii",34,top-284,17,white,true)
    label("Obecne dane w telefonie zostaną zastąpione",34,top-309,13,muted)
    label("danymi z pliku kopii.",34,top-330,13,muted)
    if b.error then label(b.error,34,top-351,13,orange,true) end
    centeredButton(34,top-392,322,"Wybierz plik kopii",card,function()
        b.error=nil
        if not LOVE_BRIDGE or not LOVE_BRIDGE.openFile then b.error=T("Niedostępne na tym urządzeniu.") return end
        LOVE_BRIDGE.openFile(function(bytes,err,cancelled)
            if cancelled then return end
            local ok,backup=pcall(json.decode,bytes or "")
            if not ok or type(backup)~="table" or backup.app~="KierO" or type(backup.data)~="table" then
                b.error=T("To nie jest plik kopii KierO.")
                return
            end
            b.pending=backup
        end)
    end)
    if b.pending then
        hits={}
        K.overlayBegin()
        style.fill(0,0,0,155)
        rect(0,0,390,designHeight)
        local data=b.pending.data
        local trips=data["driver-trips"] or {}
        local count=#(trips.history or {})+(trips.active and 1 or 0)
        local y=top-420
        box(18,y,354,200,ink)
        label("Przywrócić kopię?",34,y+160,19,white,true)
        label(TF("Kopia z %s",os.date("%d.%m.%Y · %H:%M",b.pending.created or 0)),34,y+128,14,white,true)
        label(TP(count,"%d trasa","%d trasy","%d tras"),34,y+104,14,muted)
        label("Obecne dane zostaną zastąpione.",34,y+78,13,orange,true)
        centeredButton(32,y+15,158,"Wróć",card,function() b.pending=nil end)
        centeredButton(200,y+15,158,"Przywróć",{187,35,57},function() K.restoreBackup(data) end)
        K.overlayEnd()
    end
end

K.openChecklistEditor=function()
    K.editor={scroll={offset=0}}
    menu,screen=false,"Lista kontrolna"
end

function K.drawChecklistEditor(top)
    local e=K.editor or {scroll={offset=0}}
    K.editor=e
    local data=K.checklist()
    local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
    if e.typing then
        hits={}
        e.text=keyboard.text or e.text
        box(18,top-200,354,140,ink)
        label(e.typing=="new" and "Nowa pozycja" or "Zmień nazwę",32,top-94,16,white,true)
        K.textArea(30,top-150,330,40,e.text,"Nazwa pozycji",true,{single=true})
        local function close() keyboard.hide() e.typing=nil end
        centeredButton(30,top-198+0,150,"Anuluj",card,close)
        centeredButton(190,top-198+0,170,"Gotowe",blue,function()
            local name=(e.text or ""):gsub("%s+"," "):match("^%s*(.-)%s*$")
            if name~="" then
                if e.typing=="new" then
                    K.idSeq=(K.idSeq or 0)+1
                    local id="c"..os.time()..K.idSeq
                    data.custom[id]=name
                    data.order[#data.order+1]=id
                else
                    data.custom[e.typing]=name
                end
                K.saveChecklist()
            end
            close()
        end)
        return
    end
    label("Kolejność ▲▼, domyślne można ukryć.",18,top-84,13,muted)
    local items=K.checkItems(false)
    K.flowX,K.flowW=18,354
    local visible=K.listScroll(e.scroll,#items,46,top-96,footer+56)
    for i=1,math.min(visible,#items-e.scroll.offset) do
        local index=e.scroll.offset+i
        local item=items[index]
        local y=top-96-i*46
        box(18,y+3,354,42,item.hidden and {33,40,55} or ink,9)
        label(shortenedNote(item.name,186,13,true),30,y+16,13,item.hidden and muted or white,true)
        local function move(delta)
            local order=data.order
            local a,b
            for k,id in ipairs(order) do
                if id==item.id then a=k end
            end
            local target=items[index+delta]
            if not target then return end
            for k,id in ipairs(order) do if id==target.id then b=k end end
            order[a],order[b]=order[b],order[a]
            K.saveChecklist()
        end
        button(222,y+7,34,34,"▲",card,function() move(-1) end)
        button(260,y+7,34,34,"▼",card,function() move(1) end)
        if item.custom then
            button(298,y+7,34,34,"✎",card,function()
                e.typing,e.text=item.id,data.custom[item.id]
                keyboard.show()
                keyboard.text=e.text
            end)
            button(336,y+7,30,34,"×",deleteRed,function()
                data.custom[item.id]=nil
                for k,id in ipairs(data.order) do if id==item.id then table.remove(data.order,k) break end end
                K.saveChecklist()
            end)
        else
            button(298,y+7,68,34,item.hidden and "Pokaż" or "Ukryj",item.hidden and blue or settingsShade,function()
                data.hidden[item.id]=not data.hidden[item.id] or nil
                K.saveChecklist()
            end)
        end
    end
    centeredButton(18,footer,354,"+ Dodaj",blue,function()
        e.typing,e.text="new",""
        keyboard.show()
        keyboard.text=""
    end)
end

-- ===== Auta (kierowca) =====
-- kiero-cars: {list={{reg,note,inspection,ignored,snooze,used}},last=rejestracja}
-- trip.cars: {{reg=,from=data}}; zmiana auta w trakcie trasy dopisuje kolejny wpis.
function K.carKey(reg)
    local key=K.upperText(reg or ""):gsub("[%s%-%.]","")
    return key
end
function K.carName(reg)
    local name=K.upperText((reg or ""):gsub("%s+"," ")):match("^%s*(.-)%s*$")
    return name
end
function K.carData()
    if not K.carsCache then
        local data=storage.project[K.carsKey()]
        if type(data)~="table" then data={} end
        data.list=data.list or {}
        K.carsCache=data
    end
    return K.carsCache
end
function K.saveCars()
    storage.project[K.carsKey()]=K.carData()
    storage.project:flush()
end
function K.findCar(reg)
    local key=K.carKey(reg)
    if key=="" then return nil end
    for _,car in ipairs(K.carData().list) do
        if K.carKey(car.reg)==key then return car end
    end
end
function K.addCar(reg)
    local car=K.findCar(reg)
    if car then return car,false end
    car={reg=K.carName(reg),note="",used=os.time()}
    local list=K.carData().list
    list[#list+1]=car
    return car,true
end
-- Auto bieżącej trasy (ostatni wpis) albo ostatnio wybrane między trasami.
function K.tripCar(trip)
    local cars=trip and trip.cars
    local reg=cars and #cars>0 and cars[#cars].reg or nil
    -- „Brak auta” w trakcie trasy = pusta rejestracja.
    if reg=="" then return nil end
    return reg
end
function K.currentCarName()
    if K.isEmployer() then
        local reg=K.tripCar(activeTrip) or (K.driver and K.driver.reg)
        return reg~="" and reg or nil
    end
    return K.tripCar(activeTrip) or (not activeTrip and K.carData().last) or nil
end
function K.tripRegs(trip)
    local out,seen={},{}
    for _,c in ipairs(trip.cars or {}) do
        local key=K.carKey(c.reg)
        if key~="" and not seen[key] then seen[key]=true out[#out+1]=c.reg end
    end
    return table.concat(out," · ")
end
function K.carsSorted()
    local list={}
    for _,car in ipairs(K.carData().list) do list[#list+1]=car end
    local current=K.carKey(K.tripCar(activeTrip) or "")
    table.sort(list,function(a,b)
        -- Auto bieżącej trasy na górze, reszta alfabetycznie po rejestracji.
        local ca,cb=K.carKey(a.reg)==current,K.carKey(b.reg)==current
        if ca~=cb then return ca end
        return K.carKey(a.reg)<K.carKey(b.reg)
    end)
    return list
end
-- Odcinki tras przejechane danym autem (trasa może mieć kilka aut).
function K.carSegments(reg)
    local keys={[K.carKey(reg)]=true}
    local car=K.findCar(reg)
    for _,old in ipairs(car and car.aliases or {}) do keys[K.carKey(old)]=true end
    local out={}
    local function scan(trip,active,driver)
        local cars=trip.cars or {}
        local finish=trip.finish or math.max(todayNoon(),trip.start)
        local total=tripTotals(trip,finish)
        for i,c in ipairs(cars) do
            if keys[K.carKey(c.reg)] then
                local from=math.max(c.from or trip.start,trip.start)
                local to=cars[i+1] and cars[i+1].from-86400 or finish
                local prev=out[#out]
                if prev and prev.trip==trip and math.abs(prev.to+86400-from)<7200 then
                    from=prev.from
                    out[#out]=nil
                end
                local days=math.max(0,math.floor((to-from)/86400+0.5)+1)
                out[#out+1]={trip=trip,from=from,to=to,days=days,total=total,
                    active=active and not cars[i+1],partial=days<total,driver=driver}
            end
        end
    end
    if K.isEmployer() then
        -- Auta firmy: trasy wszystkich kierowców.
        for _,d in ipairs(K.sortedDrivers(true)) do
            local st=storage.project[K.tripsKey(d)]
            if K.driver==d then st={active=activeTrip,history=tripHistory} end
            if type(st)=="table" then
                if st.active then scan(st.active,true,d) end
                local h=st.history or {}
                for i=#h,1,-1 do scan(h[i],false,d) end
            end
        end
        table.sort(out,function(a,b) return a.from>b.from end)
        return out
    end
    if activeTrip then scan(activeTrip,true) end
    for i=#tripHistory,1,-1 do scan(tripHistory[i],false) end
    return out
end

-- Zmiana rejestracji: stare trasy zostają ze starą, trwająca trasa od dziś ma nową.
function K.renameCar(car,reg)
    local name=K.carName(reg)
    local old=car.reg
    if K.carKey(name)=="" or K.carKey(name)==K.carKey(old) then return end
    if K.findCar(name) then
        viewer.alert(T("Takie auto już jest na liście."))
        return
    end
    car.aliases=car.aliases or {}
    table.insert(car.aliases,old)
    car.reg=name
    local data=K.carData()
    if data.last and K.carKey(data.last)==K.carKey(old) then data.last=name end
    local cars=activeTrip and activeTrip.cars
    if cars and #cars>0 and K.carKey(cars[#cars].reg)==K.carKey(old) then
        local today=math.max(todayNoon(),activeTrip.start)
        if (cars[#cars].from or activeTrip.start)>=today then cars[#cars].reg=name
        else cars[#cars+1]={reg=name,from=today} end
        persistTrips()
    end
    K.saveCars()
    K.carView=name
end
-- Usunięcie auta z listy; rozliczenia tras zachowują rejestrację.
function K.deleteCar(car)
    local data=K.carData()
    for i,c in ipairs(data.list) do
        if c==car then table.remove(data.list,i) break end
    end
    if data.last and K.carKey(data.last)==K.carKey(car.reg) then data.last=nil end
    K.saveCars()
    K.carView,K.carDelete=nil,nil
end

-- Przegląd: ostrzeżenie 30 dni wcześniej (BA, jak dokumenty i karty) i po terminie.
-- raw=true: spisy (Auta, Karty, Dokumenty) – ramka świeci też po „Usuń ostrzeżenie”, aż do zmiany daty.
function K.carWarning(car,raw)
    if not car or not car.inspection then return nil end
    if not raw and (car.ignored==car.inspection or car.snooze==os.date("%Y-%m-%d")) then return nil end
    local days=math.floor((car.inspection-todayNoon())/86400+0.5)
    if days<0 then return "expired",days end
    if days<=30 then return "soon",days end
end
function K.warningText(state,days)
    if state=="expired" then return T("UWAGA! BRAK PRZEGLĄDU!") end
    if days==0 then return T("UWAGA! PRZEGLĄD KOŃCZY SIĘ DZIŚ!") end
    return TP(days,"UWAGA! KONIECZNY PRZEGLĄD ZA %d DZIEŃ","UWAGA! KONIECZNY PRZEGLĄD ZA %d DNI","UWAGA! KONIECZNY PRZEGLĄD ZA %d DNI")
end
-- Krótki napis (listy aut): „Przegląd za X dni” / „Przegląd dziś!” / „BRAK PRZEGLĄDU!”.
function K.warningShort(state,days)
    if state=="expired" then return T("BRAK PRZEGLĄDU!") end
    if days==0 then return T("Przegląd kończy się dziś!") end
    return TP(days,"Przegląd kończy się za %d dzień","Przegląd kończy się za %d dni","Przegląd kończy się za %d dni")
end
function K.inspectReminder(car)
    if not K.calendarReminder or not car.inspection then return end
    local t=os.date("*t",math.max(todayNoon(),car.inspection-30*86400))
    K.calendarReminder({date=noon(t.year,t.month,t.day),title=TF("Przegląd %s",car.reg),
        body=TF("Przegląd auta %s ważny do %s",car.reg,os.date("%d.%m.%Y",car.inspection))})
end

-- Tekst: zawijanie, koniec wpisywanego tekstu.
function K.wrapText(text,width,size,maxLines)
    style.font("HelveticaNeue")
    style.fontSize(size)
    local lines,line={},""
    for word in (text or ""):gmatch("%S+") do
        local try=line=="" and word or line.." "..word
        if textSize(try)<=width then line=try
        else
            if line~="" then lines[#lines+1]=line end
            line=textSize(word)<=width and word or shortenedNote(word,width,size)
        end
    end
    if line~="" then lines[#lines+1]=line end
    if maxLines and #lines>maxLines then
        for i=#lines,maxLines+1,-1 do lines[i]=nil end
        lines[maxLines]=shortenedNote(lines[maxLines].." …",width,size)
    end
    return lines
end
function K.tailText(text,width,size)
    style.font("HelveticaNeue")
    style.fontSize(size)
    local s=text or ""
    while s~="" and textSize(s)>width do s=(s:gsub("^"..characterPattern,"")) end
    return s
end

-- Okno wpisywania tekstu z klawiaturą.
function K.ask(title,text,done)
    K.input={title=title,text=text or "",done=done}
    -- keyboard.atTop istnieje tylko w wersji LÖVE; w Codea pole jest tylko do odczytu.
    pcall(function() keyboard.atTop=true end)
    keyboard.show()
    pcall(function() keyboard.text=text or "" end)
end
function K.closeInput()
    if K.input then keyboard.hide() end
    K.input=nil
end
function K.drawInput(x,top,w)
    local e=K.input
    if not e then return false end
    hits={}
    e.text=keyboard.text or e.text
    box(x,top-160,w,150,ink)
    label(e.title,x+14,top-44,16,white,true)
    K.textArea(x+12,top-104,w-24,42,e.text,"Wpisz…",true,{single=true,size=15})
    local half=(w-34)/2
    centeredButton(x+12,top-158,half,"Anuluj",card,K.closeInput)
    centeredButton(x+22+half,top-158,half,"Gotowe",blue,function()
        local text=(e.text or ""):gsub("%s+"," "):match("^%s*(.-)%s*$")
        K.closeInput()
        e.done(text)
    end)
    return true
end

-- Po wyborze auta: nowe → „Przegląd do”, przegląd po terminie → pytanie.
function K.afterCar(car,isNew,continue)
    if isNew then K.inspectAsk(car,continue) return end
    -- BB: kończący się (30 dni) albo miniony przegląd → okno ostrzeżenia / ALARM.
    if K.carWarning(car) then
        K.carCtx={car=car,next=continue,chain=true}
        flow="carWarn"
        return
    end
    continue()
end
-- DH: przy nowym aucie / karcie data jest dobrowolna – najpierw pytanie Tak / Nie teraz.
function K.inspectAsk(car,continue)
    K.optAsk={title="Data przeglądu auta",name=car.reg,
        yes=function() K.inspectFor(car,continue) end,no=continue}
    flow="optAsk"
end
function K.drawOptAsk(x,top,w)
    local a=K.optAsk
    if not a then flow=nil return end
    label(T(a.title),x+12,top-40,20,white,true)
    fitLabel(a.name or "",x+12,top-72,16,lime,true,w-24)
    local ls=K.wrapText(T("Chcesz teraz dodać datę? Możesz to zrobić też później."),w-24,14,3)
    for i,l in ipairs(ls) do label(l,x+12,top-106-(i-1)*19,14,white) end
    local half=(w-30)/2
    centeredButton(x+10,K.flowBottom+12,half,"Nie teraz",card,function() K.optAsk=nil a.no() end)
    centeredButton(x+20+half,K.flowBottom+12,half,"Tak, dodaj",blue,function() K.optAsk=nil a.yes() end)
end
function K.inspectFor(car,continue,back)
    local base=car.inspection or todayNoon()
    local t=os.date("*t",base)
    K.carCtx={car=car,next=continue,back=back,remind=false,
        cal={year=t.year,month=t.month,selected=car.inspection}}
    flow="carInspect"
end

-- Krok „Auto” przy starcie trasy.
function K.carStep()
    local d=tripDraft
    local data=K.carData()
    if d.carText==nil then
        d.carText=(K.isEmployer() and K.driver and K.driver.reg) or data.last or ""
        local car=K.findCar(d.carText)
        d.carNote=car and car.note or ""
    end
    d.carScroll=d.carScroll or {offset=0}
    flow="car"
end
-- AB: auto innego kierowcy (pracodawca). Zwraca kierowcę i czy jest nim teraz w trasie.
function K.carOwner(reg)
    if not K.isEmployer() then return nil end
    local key=K.carKey(reg or "")
    if key=="" then return nil end
    local assigned
    for _,d in ipairs(K.empData().drivers) do
        local me=K.carSelfDriver() or K.driver
        if d.state~="deleted" and not (me and d.id==me.id) then
            local st=storage.project[K.tripsKey(d)]
            local a=type(st)=="table" and st.active or nil
            if a and K.carKey(K.tripCar(a) or "")==key then return d,true end
            if not assigned and K.carKey(d.reg or "")==key then assigned=d end
        end
    end
    return assigned,false
end
-- W formularzu kierowcy „ja” = edytowany kierowca (nowy: nikt).
function K.carSelfDriver()
    if flow=="drvCar" and K.drvDraft then return K.drvDraft.driver or {id=-1} end
end
-- Wybór auta przez pracodawcę: zajęte auto → okno z blokadą albo „Przenieś”.
function K.carGuard(reg,proceed)
    local o,inTrip=K.carOwner(reg)
    -- Zamiana możliwa tylko przy „Zmień auto” w trasie, gdy ten kierowca ma auto.
    local mine=flow=="carPick" and activeTrip and K.tripCar(activeTrip)
    if o then K.carAsk={reg=K.carName(reg),owner=o,inTrip=inTrip,proceed=proceed,form=flow=="drvCar",swap=inTrip and mine or nil}
    else proceed() end
end
function K.drawCarAsk(x,w)
    local a=K.carAsk
    if not a then return end
    hits={}
    K.overlayBegin()
    style.fill(0,0,0,120)
    rect(0,0,390,designHeight)
    local by=K.flowBottom+150
    box(x+10,by,w-20,200,{40,48,66})
    fitLabel(T("AUTO UŻYWA INNY KIEROWCA"),x+24,by+168,13,orange,true,w-48)
    label(shortenedNote(a.reg,w-48,17,true),x+24,by+138,17,white,true)
    local who=K.driverLabel(a.owner)..(a.inTrip and " · "..T("w trasie") or "")
    label(shortenedNote(who,w-48,14,true),x+24,by+112,14,muted,true)
    if a.inTrip and a.swap then
        centeredButton(x+22,by+64,w-44,"Zamienić kierowców autami?",blue,function()
            local car=K.findCar(a.reg) or {reg=a.reg}
            local today=todayNoon()
            local t=os.date("*t",today)
            K.carAsk=nil
            K.carCtx={car=car,swap={other=a.owner,mine=a.swap},cal={year=t.year,month=t.month,selected=math.max(today,activeTrip.start)}}
            flow="carFrom"
        end)
    elseif a.inTrip then
        local lines=K.wrapText(T("Najpierw zakończ jego trasę, zmień mu auto lub ustaw auto na „Brak auta”."),w-64,12,3)
        for i,l in ipairs(lines) do label(l,x+24,by+88-(i-1)*16,12,orange,true) end
    else
        centeredButton(x+22,by+64,w-44,"Przenieś do tego kierowcy",blue,function()
            -- W formularzu kierowcy zmiana zapisze się dopiero przy „Zapisz”.
            if not a.form then
                a.owner.reg=nil
                if K.driver then K.driver.reg=a.reg end
                K.saveEmp()
            end
            K.toast={text=TF("%s zostaje bez auta.",K.driverLabel(a.owner))}
            K.carAsk=nil
            a.proceed()
        end)
    end
    centeredButton(x+22,by+12,w-44,"Wróć",card,function() K.carAsk=nil end)
    K.overlayEnd()
end
function K.carRow(x,y,w,car,picked,action)
    local state,days=K.carWarning(car)
    local owner,inTrip=K.carOwner(car.reg)
    -- Kończący się / miniony przegląd: czerwona ramka wokół pola.
    K.alertFrame(x+7,y,w-14,46,11,state)
    box(x+10,y+3,w-20,40,picked and blue or card,9)
    if owner then
        label(car.reg,x+24,y+21,15,white,true)
        local who=T("Kierowca")..": "..K.driverLabel(owner)..(inTrip and " · "..T("w trasie") or "")
        label(shortenedNote(who,w-60,10,true),x+24,y+7,10,picked and white or orange,true)
    else
        label(car.reg,x+24,y+15,16,white,true)
    end
    if state then
        style.font("HelveticaNeue-Bold")
        style.fontSize(16)
        local text=shortenedNote(K.warningText(state,days),w-64-textSize(car.reg),10,true)
        style.font("HelveticaNeue-Bold")
        style.fontSize(10)
        label(text,x+w-24-textSize(text),y+17,10,picked and white or {255,120,120},true)
    end
    target(x+10,y+3,w-20,40,action)
end
function K.lastTripBox(x,y,w)
    local last=tripHistory[#tripHistory]
    if not last then return y end
    box(x+10,y-80,w-20,74,card,9)
    label("Ostatnia trasa",x+24,y-26,12,muted,true)
    local days=tripTotals(last,last.finish)
    label(os.date("%d.%m.%Y",last.start).." – "..os.date("%d.%m.%Y",last.finish).." · "
        ..TP(days,"%d dzień","%d dni","%d dni"),x+24,y-48,14,white,true)
    local line=T("Stawka")..": "..money(last.rate)
    local regs=K.tripRegs(last)
    if regs~="" then line=line.." · "..T("Auto")..": "..regs end
    label(shortenedNote(line,w-48,13),x+24,y-70,13,lime,true)
    return y-88
end
function K.drawCarStep(x,top,w)
    local d=tripDraft
    if K.drawInput(x,top,w) then return end
    label("Auto",x+16,top-44,20,white,true)
    label("Rejestracja auta",x+16,top-72,13,muted,true)
    local reg=K.carName(d.carText or "")
    box(x+10,top-124,w-20,44,card,9)
    if reg=="" then label("Wpisz rejestrację",x+24,top-110,15,muted)
    else label(reg,x+24,top-112,20,white,true) end
    target(x+10,top-124,w-20,44,function()
        K.ask("Rejestracja auta",d.carText or "",function(text)
            d.carText=K.carName(text)
            local car=K.findCar(text)
            if car then d.carNote=car.note or "" end
        end)
    end)
    label("Notatka do auta",x+16,top-146,13,muted,true)
    box(x+10,top-194,w-20,40,card,9)
    if (d.carNote or "")~="" then label(shortenedNote(d.carNote,w-48,14),x+24,top-181,14,white)
    else label("Dodaj notatkę (opcjonalnie)",x+24,top-181,14,muted) end
    target(x+10,top-194,w-20,40,function()
        K.ask("Notatka do auta",d.carNote or "",function(text) d.carNote=text end)
    end)
    local y=K.lastTripBox(x,top-200,w)
    local list=K.carsSorted()
    if #list>0 then
        label("Twoje auta:",x+16,y-20,13,muted,true)
        local high=y-28
        local visible=K.listScroll(d.carScroll,#list,44,high,K.flowBottom+64)
        for i=1,math.min(visible,#list-d.carScroll.offset) do
            local car=list[d.carScroll.offset+i]
            K.carRow(x,high-i*44,w,car,K.carKey(car.reg)==K.carKey(reg),function()
                if d.old then d.carText,d.carNote=car.reg,car.note or ""
                else K.carGuard(car.reg,function() d.carText,d.carNote=car.reg,car.note or "" end) end
            end)
        end
    end
    local third=(w-40)/3
    centeredButton(x+10,K.flowBottom+12,third,"Wróć",card,K.carBack)
    centeredButton(x+20+third,K.flowBottom+12,third,"Pomiń",card,function()
        d.car=nil
        flow="rate"
    end)
    centeredButton(x+30+2*third,K.flowBottom+12,third,"Dalej",blue,function()
        if reg=="" then d.car=nil flow="rate" return end
        if d.old then
            local car=K.addCar(reg)
            car.note=d.carNote or car.note
            d.car=car.reg
            K.saveCars()
            flow="rate"
            return
        end
        K.carGuard(reg,function()
            local car,isNew=K.addCar(reg)
            car.note=d.carNote or car.note
            d.car=car.reg
            K.saveCars()
            K.afterCar(car,isNew,function() flow="rate" end)
        end)
    end)
    K.drawCarAsk(x,w)
end

-- „Przegląd do”: kalendarz, przypomnienie, OK / Pomiń.
function K.drawCarInspect(x,top,w)
    local c=K.carCtx
    c.cal.plain=true
    drawMonth(x,top,w,c.cal,T("Przegląd do").." · "..c.car.reg,function(date)
        if c.cal.selected==date then c.cal.selected=nil else c.cal.selected=date end
    end)
    local date=c.cal.selected
    label(date and TF("Przegląd do %s",os.date("%d.%m.%Y",date)) or T("Wybierz dzień"),x+14,top-372,14,lime,true)
    K.checkCircle(x+30,top-410,c.remind)
    label("Dodaj przypomnienie do kalendarza",x+50,top-418,14,white,true)
    target(x+10,top-432,w-20,44,function() c.remind=not c.remind end)
    local half=(w-30)/2
    centeredButton(x+10,K.flowBottom+12,half,"Pomiń",card,function() c.next() end)
    centeredButton(x+20+half,K.flowBottom+12,half,"OK",date and blue or card,function()
        if not date then return end
        c.car.inspection,c.car.ignored,c.car.snooze=date,nil,nil
        K.saveCars()
        K.alertCheck("cars")
        if c.remind then K.inspectReminder(c.car) end
        c.next()
    end)
end
function K.drawCarExpired(x,top,w)
    local c=K.carCtx
    label(c.car.reg,x+16,top-44,20,white,true)
    label("UWAGA! BRAK PRZEGLĄDU!",x+16,top-82,17,{255,104,104},true)
    if c.car.inspection then
        label(TF("Przegląd był ważny do %s.",os.date("%d.%m.%Y",c.car.inspection)),x+16,top-110,14,white)
    end
    centeredButton(x+10,top-170,w-20,"Edytuj przegląd",blue,function() K.inspectFor(c.car,c.next) end)
    centeredButton(x+10,top-222,w-20,"Pomiń",card,function() c.next() end)
end
-- Ostrzeżenie o przeglądzie: Edytuj / Ignoruj / Przypominaj.
function K.openCarWarn(car,next)
    K.carCtx={car=car,next=next or function() flow=nil end}
    flow="carWarn"
end
-- Przy uruchomieniu: każde auto z listy z kończącym się / minionym przeglądem, po kolei.
function K.carWarnChain(skip,continue)
    for _,car in ipairs(K.carData().list) do
        if not skip[car] and K.carWarning(car) then
            skip[car]=true
            K.openCarWarn(car,function() K.carWarnChain(skip,continue) end)
            K.carCtx.chain=true
            return
        end
    end
    flow=nil
    continue()
end
function K.drawCarWarn(x,top,w)
    local c=K.carCtx
    local state,days=K.carWarning(c.car,true)
    K.drawAlert(x,top,w,{obj=c.car,car=true,state=state or "soon",days=days or 0,name=c.car.reg,
        date=c.car.inspection and TF("Przegląd do %s",os.date("%d.%m.%Y",c.car.inspection))})
    K.alertButtons(x,w,"Edytuj datę przeglądu",function() K.inspectFor(c.car,c.next) end,
        function() c.next() end,
        function() c.car.ignored=c.car.inspection K.saveCars() c.next() end,
        "Ostrzeżenie zniknie do zmiany daty przeglądu.",c.chain)
end
-- BD: okno ostrzeżenia (≤30 dni) i ALARMU (po terminie) – WIELKIE litery, wyśrodkowane.
-- a={obj,car=true|nil,state,days,name,sub,date}
function K.pulse() return (math.sin(K.now()*math.pi*2)+1)/2 end
-- Czerwona ramka ostrzeżenia; po terminie pulsuje (grubieje i jaśnieje raz na sekundę).
function K.alertFrame(x,y,w,h,r,state)
    if not state then return end
    if state=="expired" then
        local p=K.pulse()
        local e=4*p
        box(x-e,y-e,w+2*e,h+2*e,{235,64,64,150+105*p},r+e)
    else box(x,y,w,h,{235,64,64},r) end
end
function K.alertText(text,y,size,color,cx,w)
    style.font("HelveticaNeue-Bold")
    style.fontSize(size)
    while size>9 and textSize(text)>w-30 do size=size-1 style.fontSize(size) end
    label(text,cx-textSize(text)/2,y,size,color,true)
end
function K.drawAlert(x,top,w,a)
    local cx=x+w/2
    local red={255,104,104}
    local up=function(key) return K.upperText(T(key)) end
    local expired=a.state=="expired"
    local y=top-20
    if expired then
        box(x+12,y-42,w-24,42,{214,40,40},10)
        K.alertText("⚠ "..up("Alarm"),y-30,20,white,cx,w)
        y=y-56
        -- krótka wibracja przy pierwszym pokazaniu ALARMU
        if K.buzzed~=a.obj then
            K.buzzed=a.obj
            if love and love.system and love.system.vibrate then pcall(love.system.vibrate,0.4) end
        end
    end
    K.alertText(up("Uwaga!"),y-30,26,red,cx,w)
    y=y-40
    style.font("HelveticaNeue-Bold") style.fontSize(64)
    label("⚠",cx-textSize("⚠")/2,y-72,64,expired and red or yellow,true)
    y=y-86
    local lines={}
    local function add(t,size,color) if t and t~="" then lines[#lines+1]={t,size,color} end end
    if a.car then add(up(expired and "Brak przeglądu" or "Konieczny przegląd"),20,white)
    elseif expired then add(up("Koniec daty ważności"),20,white)
    else add(up("Kończy się"),20,white) add(up("Termin ważności"),20,white) end
    add(K.upperText(a.name or ""),22,lime)
    if a.sub then add(K.upperText(a.sub),13,muted) end
    local n=math.abs(a.days or 0)
    if expired then
        add(up("Po terminie"),15,muted)
        add(K.upperText(TP(n,"%d dzień","%d dni","%d dni")),44,red)
    elseif n==0 then
        add(up("Dziś"),44,yellow)
    else
        add(up("Za"),15,muted)
        add(K.upperText(TP(n,"%d dzień","%d dni","%d dni")),44,yellow)
    end
    if a.date then add(K.upperText(a.date),12,muted) end
    for _,l in ipairs(lines) do
        y=y-l[2]-12
        K.alertText(l[1],y,l[2],l[3],cx,w)
    end
end
-- Przyciski okna ostrzeżenia od dołu: Edytuj datę · Usuń ostrzeżenie (+ opis) · Ignoruj/Wróć.
function K.alertButtons(x,w,editTitle,edit,ignore,dismiss,dismissNote,chain)
    local fb=K.flowBottom
    centeredButton(x+10,fb+12,w-20,chain and "Ignoruj" or "Wróć",card,ignore)
    style.font("HelveticaNeue") style.fontSize(11)
    local note=T(dismissNote)
    label(note,x+w/2-textSize(note)/2,fb+64,11,muted)
    centeredButton(x+10,fb+82,w-20,"Usuń ostrzeżenie",{187,35,57},dismiss)
    centeredButton(x+10,fb+133,w-20,editTitle,blue,edit)
end
-- Wspólne przyciski okna ostrzeżenia: Edytuj datę · Ignoruj · Usuń ostrzeżenie · Wróć.
-- AK: w łańcuchu (start aplikacji / przed trasą) dolny przycisk to „Ignoruj”, z listy – „Wróć”.
function K.warnButtons(x,top,w,editTitle,edit,ignore,dismiss,dismissNote,chain)
    centeredButton(x+10,top-170,w-20,editTitle,blue,edit)
    centeredButton(x+10,top-222,w-20,"Usuń ostrzeżenie",{187,35,57},dismiss)
    label(dismissNote,x+16,top-244,11,muted)
    centeredButton(x+10,K.flowBottom+12,w-20,chain and "Ignoruj" or "Wróć",card,ignore)
end

-- Zmiana auta (Pulpit): lista aut, + Dodaj auto, dzień zmiany w trakcie trasy.
function K.openCarPick()
    K.pick={scroll={offset=0}}
    flow="carPick"
end
function K.chooseCar(car)
    car.used=os.time()
    local data=K.carData()
    if not activeTrip and K.isEmployer() and K.driver then
        -- AI: auto zapisuje się u tego kierowcy (nie jako „ostatnio wybrane”).
        K.driver.reg=car.reg
        K.saveEmp()
        K.saveCars()
        K.afterCar(car,false,function() flow=nil end)
        return
    end
    if not activeTrip then
        data.last=car.reg
        K.saveCars()
        K.afterCar(car,false,function() flow=nil end)
        return
    end
    if K.carKey(K.tripCar(activeTrip) or "")==K.carKey(car.reg) then flow=nil return end
    K.saveCars()
    K.afterCar(car,false,function()
        local today=todayNoon()
        local t=os.date("*t",today)
        K.carCtx={car=car,cal={year=t.year,month=t.month,selected=math.max(today,activeTrip.start)}}
        flow="carFrom"
    end)
end
function K.drawCarPick(x,top,w)
    if K.drawInput(x,top,w) then return end
    label(activeTrip and "Zmień auto" or "Auto",x+16,top-44,20,white,true)
    local list=K.carsSorted()
    local current=K.carKey(K.currentCarName() or "")
    local high=top-60
    -- AI: u pracodawcy na górze „Brak auta” (zwalnia auto).
    if K.isEmployer() and K.driver then
        box(x+10,high-41,w-20,40,current=="" and blue or card,9)
        label("Brak auta",x+24,high-29,16,white,true)
        target(x+10,high-41,w-20,40,function()
            if current=="" then flow=nil return end
            if not activeTrip then
                K.driver.reg=nil
                K.saveEmp()
                flow=nil
                return
            end
            local today=todayNoon()
            local t=os.date("*t",today)
            K.carCtx={car={reg=""},none=true,cal={year=t.year,month=t.month,selected=math.max(today,activeTrip.start)}}
            flow="carFrom"
        end)
        high=high-46
    end
    if #list==0 then label("Brak aut. Dodaj pierwsze auto.",x+16,high-24,14,muted) end
    local visible=K.listScroll(K.pick.scroll,#list,44,high,K.flowBottom+116)
    for i=1,math.min(visible,#list-K.pick.scroll.offset) do
        local car=list[K.pick.scroll.offset+i]
        K.carRow(x,high-i*44,w,car,K.carKey(car.reg)==current,function() K.carGuard(car.reg,function() K.chooseCar(car) end) end)
    end
    centeredButton(x+10,K.flowBottom+64,w-20,"+ Dodaj auto",blue,function()
        K.ask("Rejestracja auta","",function(text)
            if K.carName(text)=="" then return end
            local car,isNew=K.addCar(text)
            K.saveCars()
            if isNew then K.inspectAsk(car,function() K.chooseCar(car) end)
            else K.carGuard(car.reg,function() K.chooseCar(car) end) end
        end)
    end)
    centeredButton(x+10,K.flowBottom+12,w-20,"Anuluj",card,function() flow=nil end)
    K.drawCarAsk(x,w)
end
function K.drawCarFrom(x,top,w)
    local c=K.carCtx
    drawMonth(x,top,w,c.cal,"Od kiedy tym autem?",function(date) c.cal.selected=date end)
    local date=c.cal.selected
    local ok=date and activeTrip and date>=activeTrip.start and date<=math.max(todayNoon(),activeTrip.start)
    local what=c.none and T("Brak auta") or c.car.reg
    if c.swap then what=c.swap.mine.." / "..c.car.reg end
    label(shortenedNote(T(c.swap and "Zamiana aut" or "Zmiana auta").." · "..what,w-28,14,true),x+14,top-372,14,lime,true)
    if date and not ok then
        label(TF("Wybierz dzień od %s do dziś.",os.date("%d.%m.%Y",activeTrip.start)),x+14,top-398,13,orange,true)
    elseif date then
        label(os.date("%d.%m.%Y",date),x+14,top-398,14,white,true)
    end
    local half=(w-30)/2
    centeredButton(x+10,K.flowBottom+12,half,"Wróć",card,function() flow="carPick" end)
    centeredButton(x+20+half,K.flowBottom+12,half,"Zmień auto",ok and blue or card,function()
        if not ok then return end
        local kept={}
        for _,entry in ipairs(activeTrip.cars or {}) do
            if entry.from<date then kept[#kept+1]=entry end
        end
        kept[#kept+1]={reg=c.car.reg,from=date}
        activeTrip.cars=kept
        if c.car.reg~="" then K.carData().last=c.car.reg end
        if K.isEmployer() and K.driver then K.driver.reg=c.car.reg~="" and c.car.reg or nil K.saveEmp() end
        -- AI: zamiana aut – drugi kierowca od tego dnia jedzie moim autem.
        if c.swap then
            local o=c.swap.other
            local key=K.tripsKey(o)
            local st=storage.project[key]
            if type(st)=="table" and st.active then
                local okept={}
                for _,entry in ipairs(st.active.cars or {}) do
                    if entry.from<date then okept[#okept+1]=entry end
                end
                okept[#okept+1]={reg=c.swap.mine,from=date}
                st.active.cars=okept
                storage.project[key]=st
            end
            o.reg=c.swap.mine
            K.saveEmp()
        end
        K.saveCars()
        persistTrips()
        flow=nil
    end)
end

-- Pasek z rejestracją na Pulpicie (nad „DNI W TRASIE”); zwraca przesunięcie w dół.
function K.drawCarBar(top)
    local reg=K.currentCarName()
    local car=reg and K.findCar(reg)
    local state,days=K.carWarning(car)
    local h=state and 54 or 38
    local y=top-58-h
    K.alertFrame(15,y-3,360,h+6,16,state)
    box(18,y,354,h,ink)
    local row=y+h-27
    local rx=math.max(80,32+label("AUTO",32,row+3,11,muted,true)+10)
    if reg then
        fitLabel(K.upperText(reg),rx,row-1,18,activeTrip and lime or white,true,300-rx)
    else
        fitLabel("Wybierz auto",rx,row+1,15,muted,true,300-rx)
    end
    style.font("HelveticaNeue-Bold")
    style.fontSize(13)
    local change=T(reg and "Zmień" or "Dodaj").."  ›"
    if not K.readOnly() then label(change,358-textSize(change),row+1,13,muted,true) end
    if not K.readOnly() then target(18,y+(state and 22 or 0),354,h-(state and 22 or 0),K.openCarPick) end
    if state then
        label(shortenedNote(K.warningText(state,days),326,12,true),32,y+8,12,{255,104,104},true)
        target(18,y,354,24,function() K.openCarWarn(car) end)
    end
    return h-3
end

-- Ekran „Auta”: lista aut i szczegóły auta (notatka, przegląd, trasy).
function K.drawCarsScreen(top)
    K.flowX,K.flowW=18,354
    if K.drawInput(18,top-50,354) then return end
    local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
    local car=K.carView and K.findCar(K.carView)
    if car then return K.drawCarView(top,car,footer) end
    K.carView=nil
    if K.isEmployer() then footer=K.backFooter(footer)
    elseif not K.carBulk then footer=K.homeBack(footer) end
    local list=K.carsSorted()
    local current=K.carKey(K.tripCar(activeTrip) or "")
    K.carsScroll=K.carsScroll or {offset=0}
    if #list==0 then
        label("Brak aut.",18,top-90,17,white,true)
        label("Rejestrację wpiszesz przy starcie trasy",18,top-116,13,muted)
        label("albo przyciskiem poniżej.",18,top-134,13,muted)
    end
    local high=top-56
    local bulk=K.carBulk
    local visible=K.listScroll(K.carsScroll,#list,64,high,footer+(#list>0 and 108 or 56))
    for i=1,math.min(visible,#list-K.carsScroll.offset) do
        local c=list[K.carsScroll.offset+i]
        local y=high-i*64
        local isCurrent=K.carKey(c.reg)==current
        local state,days=K.carWarning(c,true)
        K.alertFrame(15,y+1,360,64,16,state)
        box(18,y+4,354,58,isCurrent and blue or ink)
        local lx=32
        if bulk then
            K.checkCircle(42,y+33,bulk[c])
            lx=64
        end
        label(c.reg,lx,y+33,18,white,true)
        local segments=K.carSegments(c.reg)
        local info=TP(#segments,"%d trasa","%d trasy","%d tras")
        if isCurrent then info=info.." · "..T("w trasie") end
        label(info,lx,y+13,12,isCurrent and white or muted,true)
        if state then
            -- Ostrzeżenie o przeglądzie obok rejestracji.
            style.font("HelveticaNeue-Bold")
            style.fontSize(18)
            local rx=lx+textSize(c.reg)+10
            local text=shortenedNote(K.warningShort(state,days),330-rx,11,true)
            -- AL: napis na czerwonym tle, w kolorze ramki.
            style.fontSize(11)
            local tw=textSize(text)
            box(rx-5,y+29,tw+10,20,{235,64,64},6)
            label(text,rx,y+34,11,white,true)
        end
        if not bulk then label("›",352,y+32,22,white,true) end
        target(18,y+4,354,58,function()
            if bulk then bulk[c]=not bulk[c] or nil return end
            K.carView,K.carViewScroll=c.reg,{offset=0}
        end)
    end
    if bulk then return K.drawCarsBulk(top,list,footer) end
    if #list>0 then
        centeredButton(18,footer,354,"Usuń auta",{187,35,57},function() K.carBulk={} end)
        footer=footer+52
    end
    centeredButton(18,footer,354,"+ Dodaj auto",blue,function()
        K.ask("Rejestracja auta","",function(text)
            if K.carName(text)=="" then return end
            local c,isNew=K.addCar(text)
            K.saveCars()
            K.carView,K.carViewScroll=c.reg,{offset=0}
            -- BC: nowe auto – na dole „Zapisz” (wraca do listy aut).
            if isNew then K.carNew=c.reg K.inspectAsk(c,function() flow=nil end) end
        end)
    end)
end
-- Hurtowe usuwanie aut (jak w Notatkach). Trasy zachowują rejestrację.
function K.drawCarsBulk(top,list,footer)
    local bulk=K.carBulk
    local count=0
    for _ in pairs(bulk) do count=count+1 end
    local all=#list>0
    for _,c in ipairs(list) do if not bulk[c] then all=false end end
    local red={187,35,57}
    centeredButton(18,footer,100,"Anuluj",ink,function() K.carBulk=nil end)
    centeredButton(126,footer,122,all and "Odznacz" or "Zaznacz wszystkie",card,function()
        if all then K.carBulk={} else for _,c in ipairs(list) do bulk[c]=true end end
    end)
    centeredButton(256,footer,116,TF("Usuń (%d)",count),count>0 and red or card,function()
        if count>0 then K.carBulkConfirm=count end
    end)
    if K.carBulkConfirm then
        hits={}
        K.overlayBegin()
        style.fill(0,0,0,155)
        rect(0,0,390,designHeight)
        local py=top-400
        box(18,py,354,170,ink)
        label(TP(K.carBulkConfirm,"Usunąć %d auto?","Usunąć %d auta?","Usunąć %d aut?"),34,py+128,19,white,true)
        local lines=K.wrapText(T("Auta znikną z listy. Rozliczenia tras zachowają rejestrację."),322,13,3)
        for i,line in ipairs(lines) do label(line,34,py+100-(i-1)*18,13,muted) end
        centeredButton(32,py+15,158,"Wróć",card,function() K.carBulkConfirm=nil end)
        centeredButton(200,py+15,158,"Usuń",red,function()
            local data=K.carData()
            for i=#data.list,1,-1 do
                local c=data.list[i]
                if bulk[c] then
                    table.remove(data.list,i)
                    if data.last and K.carKey(data.last)==K.carKey(c.reg) then data.last=nil end
                end
            end
            K.saveCars()
            K.carBulk,K.carBulkConfirm=nil,nil
            K.carsScroll.offset=0
        end)
        K.overlayEnd()
    end
end
function K.drawCarView(top,car,footer)
    -- Notatka (dowolny tekst, bez kategorii).
    -- Notatka (węższa) i obok „Przejechane dni:” – suma dni w trasie tym autem.
    local lines=K.wrapText(car.note,222,14,3)
    local noteH=math.max(2,#lines)*19+40
    box(18,top-56-noteH,250,noteH,ink)
    label("Notatka",32,top-80,12,muted,true)
    if #lines==0 then label("Dodaj notatkę",32,top-102,14,muted) end
    for i,line in ipairs(lines) do label(line,32,top-83-i*19,14,white) end
    local driven=0
    for _,seg in ipairs(K.carSegments(car.reg)) do driven=driven+seg.days end
    box(276,top-56-noteH,96,noteH,ink)
    fitLabel("Przejechane dni:",284,top-80,11,muted,true,82)
    local num=tostring(driven)
    style.font("HelveticaNeue-Bold") style.fontSize(30)
    label(num,324-textSize(num)/2,top-56-noteH/2-22,30,lime,true)
    target(18,top-56-noteH,250,noteH,function()
        K.ask("Notatka do auta",car.note or "",function(text)
            car.note=text
            K.saveCars()
        end)
    end)
    local y=top-64-noteH
    -- Edycja i usunięcie auta.
    local half=(354-8)/2
    centeredButton(18,y-43,half,"Edytuj auto",card,function()
        K.ask("Rejestracja auta",car.reg,function(text) K.renameCar(car,text) end)
    end)
    centeredButton(26+half,y-43,half,"Usuń auto",{187,35,57},function() K.carDelete=car end)
    y=y-51
    if K.isEmployer() then
        -- Auto firmy: przypisany kierowca.
        local who={}
        for _,d in ipairs(K.sortedDrivers(false)) do
            if K.carKey(d.reg)==K.carKey(car.reg) then who[#who+1]=K.driverLabel(d) end
        end
        box(18,y-44,354,44,ink)
        label(T("Kierowca")..": "..(#who>0 and shortenedNote(table.concat(who,", "),240,14,true) or T("brak")),32,y-28,14,white,true)
        label("›",352,y-30,22,white,true)
        target(18,y-44,354,44,function() K.carDriverFor,K.carDrvScroll,flow=car,nil,"carDriver" end)
        y=y-52
    end
    -- Przegląd.
    local state,days=K.carWarning(car,true)
    local h=state and 62 or 44
    box(18,y-h,354,h,ink)
    label(car.inspection and TF("Przegląd do %s",os.date("%d.%m.%Y",car.inspection)) or T("Przegląd: brak daty"),32,y-28,14,white,true)
    style.font("HelveticaNeue-Bold")
    style.fontSize(13)
    local edit=T("Edytuj").."  ›"
    label(edit,358-textSize(edit),y-28,13,muted,true)
    if state then label(shortenedNote(K.warningText(state,days),326,12,true),32,y-50,12,{255,104,104},true) end
    target(18,y-h,354,h,function() K.inspectFor(car,function() flow=nil end) end)
    y=y-h-14
    -- Trasy tym autem; kliknięcie otwiera rozliczenie trasy.
    label("Trasy",18,y-16,16,white,true)
    local segments=K.carSegments(car.reg)
    if #segments==0 then label("Brak tras tym autem.",18,y-44,13,muted) end
    local high=y-24
    local visible=K.listScroll(K.carViewScroll,#segments,58,high,footer+56)
    for i=1,math.min(visible,#segments-K.carViewScroll.offset) do
        local s=segments[K.carViewScroll.offset+i]
        local ry=high-i*58
        box(18,ry+4,354,52,s.active and blue or card)
        local range=os.date("%d.%m.%Y",s.from).." – "..(s.active and T("teraz") or os.date("%d.%m.%Y",s.to))
        label(range,32,ry+30,15,white,true)
        local info=s.partial and TF("%d z %d dni (część trasy)",s.days,s.total) or TP(s.days,"%d dzień","%d dni","%d dni")
        if s.active then info="● "..T("w trasie").." · "..info end
        if s.driver then info=K.driverLabel(s.driver).." · "..info end
        label(info,32,ry+11,12,s.active and white or muted,true)
        label("›",352,ry+20,22,white,true)
        target(18,ry+4,354,52,function()
            local trip,reg=s.trip,car.reg
            if s.driver and s.driver~=K.driver then
                -- Rozliczenie innego kierowcy: najpierw jego dane.
                K.openDriver(s.driver)
                trip=nil
                if activeTrip and activeTrip.start==s.trip.start then trip=activeTrip end
                for _,t in ipairs(tripHistory) do if t.start==s.trip.start then trip=t end end
                if not trip then return end
                K.carView=reg
            end
            K.settleBack="Auta"
            receiptTrip,settlementPage,screen=trip,1,"Rozliczenia"
        end)
    end
    if K.carNew==car.reg then
        centeredButton(18,footer,354,"Zapisz",blue,function() K.carView,K.carNew=nil,nil end)
    else
        centeredButton(18,footer,354,"Wróć",card,function() K.carView=nil end)
    end
    if K.carDelete==car then
        hits={}
        K.overlayBegin()
        style.fill(0,0,0,155)
        rect(0,0,390,designHeight)
        local by=top-330
        box(18,by,354,190,ink)
        label(TF("Usunąć auto %s?",car.reg),34,by+150,18,white,true)
        local lines=K.wrapText(T("Auto zniknie z listy. Rozliczenia tras zachowają rejestrację."),322,13,3)
        for i,line in ipairs(lines) do label(line,34,by+124-(i-1)*18,13,muted) end
        centeredButton(30,by+14,120,"Anuluj",card,function() K.carDelete=nil end)
        centeredButton(158,by+14,202,"Usuń auto",{187,35,57},function() K.deleteCar(car) end)
        K.overlayEnd()
    end
end

-- Dokumenty kierowcy: tylko nazwy i daty ważności (bez numerów), przypomnienie 30 dni wcześniej.
K.idFixed={passport="Paszport",idcard="Dowód osobisty",license="Prawo jazdy",tacho="Karta kierowcy (tachograf)"}
K.idDefaults={visa="Wiza",card="Karta płatnicza",other="Inne"}
function K.idData()
    if not K.idCache then
        local data=storage.project["kiero-iddocs"]
        if type(data)~="table" or type(data.list)~="table" then
            data={seq=2,list={{id=1,kind="passport"},{id=2,kind="idcard"},{id=3,kind="license"},
                {id=4,kind="tacho"},{id=5,kind="visa"},{id=6,kind="card",num=1}}}
            data.seq=6
        end
        K.idCache=data
    end
    return K.idCache
end
function K.saveIds()
    storage.project["kiero-iddocs"]=K.idData()
    storage.project:flush()
end
function K.idName(doc)
    if K.idFixed[doc.kind] then return T(K.idFixed[doc.kind]) end
    if doc.name and doc.name~="" then return doc.name end
    if doc.kind=="card" then return T("Karta płatnicza").." "..(doc.num or 1) end
    return T(K.idDefaults[doc.kind])
end
function K.idAdd(kind)
    local data=K.idData()
    data.seq=(data.seq or #data.list)+1
    local doc={id=data.seq,kind=kind}
    if kind=="card" then
        local n=0
        for _,d in ipairs(data.list) do if d.kind=="card" then n=math.max(n,d.num or 1) end end
        doc.num=n+1
    end
    data.list[#data.list+1]=doc
    K.saveIds()
    return doc
end
function K.idWarning(doc,raw)
    if not doc.expiry or (not raw and doc.ignored==doc.expiry) then return nil end
    local days=math.floor((doc.expiry-todayNoon())/86400+0.5)
    if days<0 then return "expired",days end
    if days<=30 then return "soon",days end
end
function K.idWarnText(doc,state,days)
    if state=="expired" then return T("Ważność minęła!") end
    if days==0 then return T("Ważność kończy się dziś!") end
    return TP(days,"Ważność kończy się za %d dzień","Ważność kończy się za %d dni","Ważność kończy się za %d dni")
end
-- Ostrzeżenia po kolei; „Ignoruj” pomija dokument do następnego uruchomienia lub trasy.
function K.idWarnChain(skip,continue)
    for _,doc in ipairs(K.idData().list) do
        if not skip[doc.id] and K.idWarning(doc) then
            skip[doc.id]=true
            K.idCtx={doc=doc,skip=skip,chain=true,next=function() K.idWarnChain(skip,continue) end}
            flow="idWarn"
            return
        end
    end
    flow=nil
    continue()
end
function K.drawIdWarn(x,top,w)
    local c=K.idCtx
    local doc=c.doc
    local state,days=K.idWarning(doc,true)
    K.drawAlert(x,top,w,{obj=doc,state=state or "soon",days=days or 0,name=c.name or K.idName(doc),sub=c.sub,
        date=doc.expiry and TD(c.valid or "Ważny do %d.%m.%Y",doc.expiry)})
    local save=c.save or K.saveIds
    K.alertButtons(x,w,"Edytuj datę ważności",function()
            if c.edit then c.edit() else K.idDateFor(doc,c.next,true) end
        end,
        function() if c.skip then c.skip[doc.id or doc]=true end c.next() end,
        function() doc.ignored=doc.expiry save() c.next() end,
        "Ostrzeżenie zniknie do zmiany daty ważności.",c.chain)
end
-- Usunięcie: stałe pozycje tracą tylko datę, własne znikają z listy.
function K.idRemove(doc)
    local data=K.idData()
    if K.idFixed[doc.kind] then doc.expiry=nil else
        for i,d in ipairs(data.list) do if d==doc then table.remove(data.list,i) break end end
    end
    K.saveIds()
end
function K.idDateFor(doc,continue,fromWarn)
    local t=os.date("*t",doc.expiry or todayNoon())
    K.idCtx={doc=doc,next=continue,remind=false,fromWarn=fromWarn,cal={year=t.year,month=t.month,selected=doc.expiry}}
    flow="idDate"
end
function K.drawIdDate(x,top,w)
    local c=K.idCtx
    local name=c.name or K.idName(c.doc)
    local save=c.save or K.saveIds
    c.cal.plain=true
    drawMonth(x,top,w,c.cal,T(c.valid and "Ważna do" or "Ważny do").." · "..name,function(date)
        if c.cal.selected==date then c.cal.selected=nil else c.cal.selected=date end
    end)
    local date=c.cal.selected
    label(date and TD(c.valid or "Ważny do %d.%m.%Y",date) or T("Wybierz dzień"),x+14,top-372,14,lime,true)
    K.checkCircle(x+30,top-410,c.remind)
    label("Dodaj przypomnienie do kalendarza",x+50,top-418,14,white,true)
    target(x+10,top-432,w-20,44,function() c.remind=not c.remind end)
    local third=(w-40)/3
    local okX,okW=x+30+2*third,third
    if c.fromWarn then
        -- Z okna ostrzeżenia: jak „Przegląd do” przy aucie – Pomiń / OK.
        okW=(w-30)/2
        okX=x+20+okW
        centeredButton(x+10,K.flowBottom+12,okW,"Pomiń",card,function() c.next() end)
    else
        centeredButton(x+10,K.flowBottom+12,third,"Anuluj",card,function() c.next() end)
        centeredButton(x+20+third,K.flowBottom+12,third,"Bez daty",card,function()
            c.doc.expiry=nil
            save()
            c.next()
        end)
    end
    centeredButton(okX,K.flowBottom+12,okW,"OK",date and blue or card,function()
        if not date then return end
        c.doc.expiry,c.doc.ignored=date,nil
        save()
        K.alertCheck(K.isEmployer() and "cards" or "docs")
        if c.remind and K.calendarReminder then
            local t=os.date("*t",math.max(todayNoon(),date-30*86400))
            K.calendarReminder({date=noon(t.year,t.month,t.day),title=name,
                body=TF("%s – ważny do %s",name,os.date("%d.%m.%Y",date))})
        end
        c.next()
    end)
end
function K.drawIdDocs(top)
    K.flowX,K.flowW=18,354
    if K.drawInput(18,top-50,354) then return end
    local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
    -- Na samym dole „Wróć” do Pulpitu, nad nim „+ Dodaj dokument”.
    footer=K.homeBack(footer)
    local infoH=K.noticeBox(18,top-56,354,"Nie wpisuj tu numerów dokumentów, PESEL ani innych danych, które mogą Cię zidentyfikować. Wpisz tylko datę ważności – KierO przypomni Ci, zanim dokument straci ważność.")
    local list=K.idData().list
    K.idScroll=K.idScroll or {offset=0}
    local high=top-64-infoH
    local visible=K.listScroll(K.idScroll,#list,58,high,footer+56)
    for i=1,math.min(visible,#list-K.idScroll.offset) do
        local doc=list[K.idScroll.offset+i]
        local y=high-i*58
        local state,days=K.idWarning(doc,true)
        K.alertFrame(15,y+1,360,58,16,state)
        box(18,y+4,354,52,ink)
        local name=K.idName(doc)
        label(shortenedNote(name,200,15,true),32,y+30,15,white,true)
        if doc.expiry then
            label(TD("Ważny do %d.%m.%Y",doc.expiry),32,y+11,12,state and {255,120,120} or muted,true)
        else label("Bez daty ważności",32,y+11,12,muted) end
        if state then
            local t=shortenedNote(K.idWarnText(doc,state,days),150,10,true)
            style.font("HelveticaNeue-Bold") style.fontSize(10)
            label(t,350-textSize(t),y+32,10,{255,120,120},true)
        end
        label("›",352,y+12,22,white,true)
        target(18,y+4,354,52,function() K.idCtx={doc=doc} flow="idEdit" end)
    end
    -- Jeden przycisk: nazwa dokumentu, potem data ważności.
    centeredButton(18,footer,354,"+ Dodaj dokument",blue,function()
        K.ask("Nazwa dokumentu","",function(text)
            if text=="" then return end
            local doc=K.idAdd("other")
            doc.name=text
            K.saveIds()
            K.idDateFor(doc,function() flow=nil end)
        end)
    end)
end
function K.drawIdEdit(x,top,w)
    local doc=K.idCtx.doc
    if K.drawInput(x,top,w) then return end
    label(shortenedNote(K.idName(doc),w-32,20,true),x+16,top-44,20,white,true)
    label(doc.expiry and TD("Ważny do %d.%m.%Y",doc.expiry) or T("Bez daty ważności"),x+16,top-74,14,muted)
    local y=top-140
    centeredButton(x+10,y,w-20,"Data ważności",blue,function() K.idDateFor(doc,function() flow=nil end) end)
    if not K.idFixed[doc.kind] then
        y=y-52
        centeredButton(x+10,y,w-20,"Zmień nazwę",card,function()
            K.ask("Nazwa dokumentu",K.idName(doc),function(text)
                if text~="" then doc.name=text K.saveIds() end
            end)
        end)
        y=y-52
        centeredButton(x+10,y,w-20,K.idDelAsk==doc and "Na pewno? Usuń" or "Usuń",{187,35,57},function()
            if K.idDelAsk~=doc then K.idDelAsk=doc return end
            K.idDelAsk=nil
            K.idRemove(doc)
            flow=nil
        end)
    end
    centeredButton(x+10,K.flowBottom+12,w-20,"Wróć",card,function() flow=nil end)
end

K.wideFlows={
    car=function(x,top,w) K.drawCarStep(x,top,w) end,
    carInspect=function(x,top,w) K.drawCarInspect(x,top,w) end,
    carExpired=function(x,top,w) K.drawCarExpired(x,top,w) end,
    carWarn=function(x,top,w) K.drawCarWarn(x,top,w) end,
    earnDetail=function(x,top,w) K.drawEarnDetail(x,top,w) end,
    idWarn=function(x,top,w) K.drawIdWarn(x,top,w) end,
    idDate=function(x,top,w) K.drawIdDate(x,top,w) end,
    idEdit=function(x,top,w) K.drawIdEdit(x,top,w) end,
    carPick=function(x,top,w) K.drawCarPick(x,top,w) end,
    carFrom=function(x,top,w) K.drawCarFrom(x,top,w) end,
    beforeTrip=function(x,top,w) K.drawBeforeTrip(x,top,w,false) end,
    checklist=function(x,top,w) K.drawChecklist(x,top,w) end,
    checkWarn=function(x,top,w) K.drawCheckWarn(x,top,w) end,
    tripNotesAsk=function(x,top,w) K.drawTripNotesAsk(x,top,w) end,
    tripNotes=function(x,top,w) K.drawTripNotes(x,top,w) end,
}
K.wideFlows.optAsk=function(x,top,w) K.drawOptAsk(x,top,w) end

-- Nagłówek okna dnia (z kalendarza na Pulpicie): trasa zakończona / trwa / dzień wolny.
-- Zwraca wysokość; kliknięcie nagłówka trasy otwiera jej rozliczenie.
function K.dayTrip(date)
    for _,trip in ipairs(tripHistory) do
        if date>=trip.start and date<=trip.finish then return trip,false end
    end
    if activeTrip and date>=activeTrip.start then return activeTrip,true end
end
function K.dayHeaderHeight(date)
    if K.driver and K.driver.firm then return 30 end
    local extra=(K.isEmployer() and K.driver) and 26 or 0
    return (K.dayTrip(date) and 88 or 52)+extra
end
function K.drawDayHeader(x,top,w,date)
    -- Z: u pracodawcy nad nagłówkiem nazwisko kierowcy (albo nazwa firmy w kalendarzu firmy).
    if K.isEmployer() and K.driver then
        local name=K.upperText(K.driver.firm and (K.empData().company or "") or K.driverLabel(K.driver))
        fitLabel(name,x+14,top-18,15,K.driver.firm and routeRed or lime,true,w-28)
        if K.driver.firm then return end
        top=top-26
    end
    local trip,ongoing=K.dayTrip(date)
    if not trip then
        box(x+10,top-34,w-20,34,card,9)
        label("Dzień wolny",x+22,top-24,15,muted,true)
        return
    end
    box(x+10,top-70,w-20,70,card,9)
    label(ongoing and "Trasa trwa" or "Trasa zakończona",x+22,top-25,15,ongoing and lime or white,true)
    local range=os.date("%d.%m.%Y",trip.start).." – "..(ongoing and "" or os.date("%d.%m.%Y",trip.finish))
    label(range,x+22,top-45,13,white,true)
    local count=tripTotals(trip,ongoing and math.max(todayNoon(),trip.start) or trip.finish)
    label(TF("Dni w trasie: %d",count),x+22,top-63,13,muted,true)
    label("›",x+w-30,top-46,22,white,true)
    target(x+10,top-70,w-20,70,function()
        flow,entryDraft,flowError=nil,nil,nil
        K.settleBack="Pulpit"
        receiptTrip,settlementPage,screen=trip,1,"Rozliczenia"
    end)
end

local function drawTripFlow(top)
    hits = {}
    K.overlayBegin()
    style.fill(0,0,0,120)
    rect(0,0,390,designHeight)
    local x,w = 94,278
    local height = flow=="entryCalendar" and 530 or 495
    if flow=="earnings" and activeTrip then height=height+K.foreignHeight(K.foreignBlocks(activeTrip)) end
    if flow=="finish" and tripDraft and tripDraft.preview then height=height+K.receiptExtra(tripDraft.preview) end
    if (flow=="entryList" or flow=="entryDelete") and not historicalDraft() then height=580 end
    if K.wideFlows[flow] then
        -- Szerokie okna z listami (lista kontrolna, notatki, auta).
        local footer=math.max(28,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+4)
        x,w=18,354
        height=top-10-footer
        K.flowBottom=footer
        -- BD: okno ostrzeżenia w czerwonej ramce (ALARM – pulsującej).
        local st
        if flow=="carWarn" and K.carCtx then st=K.carWarning(K.carCtx.car,true) or "soon"
        elseif flow=="idWarn" and K.idCtx then st=K.idWarning(K.idCtx.doc,true) or "soon"
        elseif flow=="restWarn" and K.restWarn and K.restWarn.items[K.restWarn.i] then st=K.restWarn.items[K.restWarn.i].state end
        if st then K.alertFrame(x-4,top-10-height-4,w+8,height+8,18,st) end
    end
    K.flowX,K.flowW=x,w
    -- CS: zwykłe okno (278 szer.) powiększone na całą szerokość ekranu, tło na cały ekran.
    if not K.wideFlows[flow] then
        local footer=math.max(28,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+4)
        local dayH=(entryDraft and entryDraft.fromWeek and (flow=="entryDay" or flow=="entryList" or flow=="entryDelete")) and K.dayHeaderHeight(entryDraft.selected) or 0
        local lift=36
        local sc=math.min(372/w,(top+lift-footer)/(height+dayH+10))
        if sc>1.02 then
            style.fill(table.unpack(ink)) rect(0,0,390,designHeight)
            K.popXf={ox=x-2,oy=top,tx=9,ty=top+lift,s=sc}
            matrix.push()
            matrix.translate(K.popXf.tx,K.popXf.ty,0)
            matrix.scale(sc,sc,1)
            matrix.translate(-K.popXf.ox,-K.popXf.oy,0)
        end
    end
    local dayView=entryDraft and entryDraft.fromWeek and (flow=="entryDay" or flow=="entryList" or flow=="entryDelete")
    if dayView then
        local hh=K.dayHeaderHeight(entryDraft.selected)
        height=height+hh
        box(x,top-10-height,w,height,ink)
        K.drawDayHeader(x,top-18,w,entryDraft.selected)
        top=top-hh
    else
        box(x,top-10-height,w,height,ink)
    end
    if K.wideFlows[flow] then K.wideFlows[flow](x,top-10,w)
    elseif flow=="payment" then drawPayment(x,top,w)
    elseif flow=="date" then drawStartDate(x,top,w)
    elseif flow=="finishDate" then drawFinishDate(x,top,w)
    elseif flow=="finishRate" then drawFinishRate(x,top,w)
    elseif flow=="ongoing" then drawOngoing(x,top,w)
    elseif flow=="rate" then
        if tripDraft and not tripDraft.baseDone then K.drawBaseStart(x,top,w) else drawRates(x,top,w) end
    elseif flow=="baseAsk" then K.drawBaseAsk(x,top,w)
    elseif flow=="myEdit" then K.drawMyEdit(x,top,w)
    elseif flow=="earnings" then drawEarnings(x,top,w)
    elseif flow=="costSign" then drawCostSign(x,top,w)
    elseif flow=="entryCalendar" or flow=="entryDate" or flow=="costDate" or flow=="noteDate" then drawEntryCalendar(x,top,w)
    elseif flow=="entryDay" then
        label(os.date("%d.%m.%Y",entryDraft.selected),x+12,top-48,20,white,true)
        dayActions(x,top-126,w)
    elseif flow=="entryForm" then drawEntryForm(x,top,w)
    elseif flow=="entryOpts" then K.drawEntryOpts(x,top,w)
    elseif flow=="tripEdit" then K.drawTripEdit(x,top,w)
    elseif flow=="entryNote" then drawEntryNote(x,top,w)
    elseif flow=="entryList" or flow=="entryDelete" then drawEntryList(x,top,w)
    else drawFinish(x,top,w) end
    if K.popXf then matrix.pop() K.popXf=nil end
    K.overlayEnd(nil,function()
        if flow=="entryForm" and entryDraft and ((entryDraft.amount or "")~="" or (entryDraft.note or "")~="") then
            return function() saveEntry() return false end
        end
    end)
end

-- PDF 1.4 z osadzonym fontem (PdfFont.lua: Liberation Sans, Type0 / Identity-H),
-- żeby rozliczenie działało we wszystkich językach (cyrylica, litery bałtyckie, tureckie).
-- Pogrubienie: obrys glifu (tryb renderowania 2) zamiast drugiego fontu.
local pdfGlyphs,pdfFontData
local pdfReplace={["₺"]="TL",["₽"]="RUB",["★"]="*",["✓"]="v"}

local function pdfMetrics()
    if not pdfGlyphs then
        pdfGlyphs={}
        for cp,gid,w in PDF_FONT.metrics:gmatch("(%x+):(%x+):(%x+)") do
            pdfGlyphs[tonumber(cp,16)]={tonumber(gid,16),tonumber(w,16)}
        end
    end
    return pdfGlyphs
end

local function base64Decode(text)
    local map={}
    local abc="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    for i=1,64 do map[abc:byte(i)]=i-1 end
    local out={}
    for i=1,#text,4 do
        local a,b,c,d=text:byte(i,i+3)
        local n=map[a]*262144+map[b]*4096+(map[c] or 0)*64+(map[d] or 0)
        local x,y,z=math.floor(n/65536),math.floor(n/256)%256,n%256
        if c==61 then out[#out+1]=string.char(x)
        elseif d==61 then out[#out+1]=string.char(x,y)
        else out[#out+1]=string.char(x,y,z) end
    end
    return table.concat(out)
end

local function codepoint(ch)
    local b1,b2,b3,b4=ch:byte(1,4)
    if #ch==1 then return b1
    elseif #ch==2 then return (b1-192)*64+(b2-128)
    elseif #ch==3 then return ((b1-224)*64+(b2-128))*64+(b3-128) end
    return (((b1-240)*64+(b2-128))*64+(b3-128))*64+(b4-128)
end

-- Tekst jako glify szesnastkowo + szerokość w 1/1000 em.
local function pdfRun(value,used)
    local glyphs=pdfMetrics()
    local hex,width={},0
    for ch in tostring(value):gmatch(characterPattern) do
        for c in (pdfReplace[ch] or ch):gmatch(characterPattern) do
            local cp=codepoint(c)
            local g=glyphs[cp] or glyphs[63]
            if not glyphs[cp] then cp=63 end
            hex[#hex+1]=string.format("%04X",g[1])
            width=width+g[2]
            if used then used[g[1]]={cp,g[2]} end
        end
    end
    return table.concat(hex),width
end

local function receiptPDF(trip,asOf)
    local count,earned,base = tripTotals(trip,asOf)
    local status = paymentStatus(trip)
    if not trip.finish then status=count==0 and "Zaplanowana" or "W trasie" end
    if trip.summary then status=trip.period end
    if trip._orig then status=T("Mój Paragon").." · "..T(status) end
    local navy,grey = "0.10 0.14 0.22","0.30 0.36 0.45"
    local azure,plum = "0.04 0.38 0.76","0.43 0.19 0.76"
    local red,positive = "0.74 0.13 0.16","0.02 0.42 0.28"
    local commands = {}
    local used = {}
    local function emit(command) commands[#commands+1]=command end
    local function write(x,y,value,size,fontName,color)
        local hex=pdfRun(T(value),used)
        color=color or navy
        local mode=(fontName=="F2" or fontName=="F3")
            and string.format("%s RG %.2f w 2 Tr",color,size*0.035) or "0 Tr"
        emit(string.format("BT %s rg %s /F1 %d Tf %d %d Td <%s> Tj ET",color,mode,size,x,y,hex))
    end
    local function right(y,value,size,color)
        local _,units = pdfRun(T(value))
        local width = units*size/1000+size*0.035
        write(math.floor(494-width+0.5),y,value,size,"F3",color)
    end
    local function rule(y)
        emit("0.58 0.64 0.73 RG 1 w [2 4] 0 d 101 "..y.." m 494 "..y.." l S")
    end
    local function row(y,name,value,color)
        write(101,y,name,13,"F1",color)
        right(y,value,13,color)
    end
    emit("0.95 0.96 0.98 rg 0 0 595 842 re f")
    emit("1 1 1 rg 72 55 451 732 re f")
    emit(plum.." rg 72 779 451 8 re f")
    local name=driverName()
    if name=="" then
        write(101,699,trip.summary and "Podsumowanie" or "Rozliczenie trasy",26,"F2")
    else
        write(101,743,trip.summary and "Podsumowanie:" or "Rozliczenie trasy:",13,"F2",plum)
        local function nameSize(value)
            local _,units=pdfRun(value)
            return math.min(26,math.floor(380*1000/math.max(1,units)))
        end
        if nameSize(name)<16 and profile.first~="" and profile.last~="" then
            local size=math.min(18,nameSize(profile.first),nameSize(profile.last))
            write(101,718,profile.first,size,"F2")
            write(101,696,profile.last,size,"F2")
        else
            write(101,699,name,nameSize(name),"F2")
        end
    end
    local regs=not trip.summary and K.tripRegs(trip) or ""
    if regs~="" then
        write(101,676,regs,12,"F2",grey)
        write(101,657,status,13,"F2",azure)
    else
        write(101,672,status,13,"F2",azure)
    end
    rule(649)
    if not trip.summary then
        -- CN: paragon z modelu – każda pozycja osobno (przy bardzo wielu – zbiorczo).
        local m=K.receiptModel(trip,asOf)
        local function lines(mm) local n=3+#mm.rates for _,sc in ipairs(mm.secs) do n=n+1+#sc.rows+(sc.total and 1 or 0) end return n end
        if lines(m)>46 then m=K.receiptModel(trip,asOf,{agg=true}) end
        local pc={white=navy,yellow="0.62 0.45 0.02",red=red,green=positive,muted=grey}
        local paid=K.isPaidAny(trip) and not trip._orig
        local bh=(paid and 82 or 60)+#m.foreign*16
        local n=lines(m)
        local st=math.max(9,math.min(20,math.floor((600-bh-160-#m.secs*6)/n)))
        local fs=st<11 and 8 or st<13 and 10 or st<16 and 11 or 13
        local y=625
        row(y,m.dates,m.days) y=y-st
        for _,r in ipairs(m.rates) do write(101,y,r[1],fs,"F1",grey) right(y,r[2],fs,grey) y=y-st end
        y=y-4
        for _,sc in ipairs(m.secs) do
            write(101,y,T(sc.title),fs-1,"F2",plum) y=y-st
            for _,r in ipairs(sc.rows) do
                write(101,y,(r[1]:gsub("^✎ ","")),fs,"F1",pc[r[3]]) right(y,r[2],fs,pc[r[3]]) y=y-st
            end
            if sc.total then
                emit("0.58 0.64 0.73 RG 0.6 w [] 0 d 101 "..(y+st-4).." m 494 "..(y+st-4).." l S")
                write(101,y,T(sc.total[1]),fs+1,"F2") right(y,sc.total[2],fs+1) y=y-st
            end
            rule(y+st/2) y=y-6
        end
        emit(azure.." rg 88 "..(y-bh).." 419 "..bh.." re f")
        if paid then
            local total,pd,left=K.paidInfo(trip,m.earned)
            local pl=T("Wypłacono")
            if trip.settled and trip.paidDate then pl=pl.." · "..os.date("%d.%m.%Y",trip.paidDate) end
            row(y-22,"Wypłata łączna",money(total),"1 1 1")
            row(y-42,pl,money(pd),"1 1 1")
            write(101,y-70,"ZOSTAŁO DO WYPŁATY",13,"F2","1 1 1")
            right(y-70,money(left),20,"1 1 1")
            for i,f in ipairs(m.foreign) do right(y-70-i*16,f,13,"1 1 1") end
        else
            write(101,y-24,"DO WYPŁATY",13,"F2","1 1 1")
            right(y-48,money(m.pay),22,"1 1 1")
            for i,f in ipairs(m.foreign) do right(y-48-i*16,f,13,"1 1 1") end
        end
        local ry=y-bh-14
        if m.note then
            -- CV: notatka Mój Paragonu – ciemnoszara apla, biały tekst drukowanymi.
            local nl,cur={},""
            for word in K.upperText(m.note):gmatch("%S+") do
                if #cur>0 and select(2,(cur.." "..word):gsub("[^\128-\191]",""))>58 then nl[#nl+1]=cur cur=word
                else cur=#cur>0 and cur.." "..word or word end
            end
            if #cur>0 then nl[#nl+1]=cur end
            while #nl>6 do table.remove(nl) end
            local nh=#nl*15+14
            emit("0.25 0.27 0.31 rg 88 "..(ry-nh+6).." 419 "..nh.." re f")
            for i,l in ipairs(nl) do write(101,ry+6-4-i*15,l,11,"F2","1 1 1") end
            ry=ry-nh-4
        end
        write(101,ry-16,TD("Data eksportu  %d.%m.%Y"),10,"F1",grey)
        right(ry-16,"1 / 1",10,grey)
    else
    row(619,trip.summary and "Od" or "Start",os.date("%d.%m.%Y",trip.start))
    row(590,trip.summary and "Do" or trip.finish and "Koniec" or "Stan na",os.date("%d.%m.%Y",asOf))
    row(561,"Dni w trasie",tostring(count))
    rule(539)
    local rates=receiptRates(trip)
    local spacing=math.floor(80/(#rates+1))
    for index,rate in ipairs(rates) do
        row(535-index*spacing,rate[1],trip.summary and rate[2] or money(rate[2]),grey)
    end
    rule(459)
    local function entryRow(y,kind,title,minus)
        local amount = K.noMy(trip,kind.key)
        local sign = minus and "- " or "+ "
        local color = minus and red or positive
        if amount==0 then sign,color="",grey end
        row(y,T(title).." ("..K.noMyCount(trip,kind.key)..")",sign..money(amount),color)
    end
    local own = entryTotal(trip,"costsOwn")
    local blist={}
    if trip.summary then
        if (base or 0)>0 then blist={{label=T("Podstawa"),amount=base}} end
    else
        for _,b in ipairs(select(2,K.tripBase(trip,asOf))) do blist[#blist+1]={label=T("Podstawa").." ("..T(months[b.m])..")",amount=b.amount} end
    end
    local ps = (own>0 or #blist>0) and 23 or 26
    if #blist>1 then ps=20 end
    local py = 435
    for _,b in ipairs(blist) do row(py,b.label,money(b.amount)) py=py-ps end
    row(py,K.dailyText(trip,count,"Dniówki"),money(earned-(base or 0))) py=py-ps
    entryRow(py,bonusKind,"Bonusy") py=py-ps
    entryRow(py,costMinus,"Potrącenia",true) py=py-ps+8
    emit("0.58 0.64 0.73 RG 0.6 w [] 0 d 101 "..py.." m 494 "..py.." l S")
    py=py-ps+4
    write(101,py,"SUMA ZAROBIONA",13,"F2")
    right(py,money(earned+K.noMy(trip,"bonuses")-K.noMy(trip,"extrasMinus")),14)
    py=py-ps
    entryRow(py,advanceKind,K.isEmployer() and "Wypłacone zaliczki" or "Zaliczki",true) py=py-ps
    entryRow(py,costPlus,"Koszty do zwrotu")
    if own>0 then
        py=py-ps
        row(py,T("Twój koszt (info)").." ("..#(trip.costsOwn or {})..")",money(own),grey)
    end
    rule(268)
    emit(azure.." rg 88 147 419 97 re f")
    if K.isPaidAny(trip) then
        local total,paid,left=K.paidInfo(trip,earned)
        local pl=T("Wypłacono")
        if trip.settled and trip.paidDate then pl=pl.." · "..os.date("%d.%m.%Y",trip.paidDate) end
        row(222,"Wypłata łączna",money(total),"1 1 1")
        row(199,pl,money(paid),"1 1 1")
        write(101,165,"ZOSTAŁO DO WYPŁATY",14,"F2","1 1 1")
        right(165,money(left),22,"1 1 1")
    else
    if trip.summary then
        row(222,"Wypłata łączna",money(netPay(trip,earned)),"1 1 1")
        row(199,"Wypłacono",money(trip.paid or 0),"1 1 1")
        write(101,165,"ZOSTAŁO DO WYPŁATY",14,"F2","1 1 1")
        right(165,money(trip.unpaid or 0),22,"1 1 1")
    else
    write(101,215,"SUMA DO WYPŁATY",13,"F2","1 1 1")
    right(169,money(netPay(trip,earned)),26,"1 1 1")
    end
    end
    local fb=K.foreignBlocks(trip)
    local ry=121
    local fy=149
    for _,b in ipairs(fb) do fy=fy-15 write(101,fy,K.foreignLine(b),10,"F2",azure) ry=fy-12 end
    for _,l in ipairs(K.myLines(trip)) do
        fy=fy-15
        write(101,fy,l.name,10,"F2",l.minus and red or positive)
        right(fy,l.value,10,l.minus and red or positive)
        ry=fy-12
    end
    rule(ry)
    write(101,ry-30,TD("Data eksportu  %d.%m.%Y"),10,"F1",grey)
    right(ry-30,"1 / 1",10,grey)
    end

    local stream = table.concat(commands,"\n").."\n"
    pdfFontData = pdfFontData or base64Decode(PDF_FONT.data)
    local gids,widths,chars = {},{},{}
    for gid in pairs(used) do gids[#gids+1]=gid end
    table.sort(gids)
    for i,gid in ipairs(gids) do
        widths[#widths+1]=gid.." ["..used[gid][2].."]"
        chars[#chars+1]=string.format("<%04X> <%04X>",gid,used[gid][1])
    end
    local cmap = {"/CIDInit /ProcSet findresource begin\n12 dict begin\nbegincmap\n"
        .."/CIDSystemInfo << /Registry (Adobe) /Ordering (UCS) /Supplement 0 >> def\n"
        .."/CMapName /Adobe-Identity-UCS def\n/CMapType 2 def\n"
        .."1 begincodespacerange\n<0000> <FFFF>\nendcodespacerange\n"}
    for i=1,#chars,100 do
        local last=math.min(#chars,i+99)
        cmap[#cmap+1]=(last-i+1).." beginbfchar\n"..table.concat(chars,"\n",i,last).."\nendbfchar\n"
    end
    cmap[#cmap+1]="endcmap\nCMapName currentdict /defineresource pop\nend\nend\n"
    cmap=table.concat(cmap)
    local fontName = "/KIEROA+"..PDF_FONT.name
    local objects = {
        "<< /Type /Catalog /Pages 2 0 R >>",
        "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
        "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 5 0 R >> >> /Contents 4 0 R >>",
        "<< /Length "..#stream.." >>\nstream\n"..stream.."endstream",
        "<< /Type /Font /Subtype /Type0 /BaseFont "..fontName.." /Encoding /Identity-H /DescendantFonts [6 0 R] /ToUnicode 9 0 R >>",
        "<< /Type /Font /Subtype /CIDFontType2 /BaseFont "..fontName
            .." /CIDSystemInfo << /Registry (Adobe) /Ordering (Identity) /Supplement 0 >>"
            .." /FontDescriptor 7 0 R /DW 556 /W ["..table.concat(widths," ").."] /CIDToGIDMap /Identity >>",
        "<< /Type /FontDescriptor /FontName "..fontName.." /Flags 32 /FontBBox ["..PDF_FONT.bbox.."]"
            .." /ItalicAngle 0 /Ascent "..PDF_FONT.ascent.." /Descent "..PDF_FONT.descent
            .." /CapHeight "..PDF_FONT.capHeight.." /StemV 80 /FontFile2 8 0 R >>",
        "<< /Length "..#pdfFontData.." /Length1 "..#pdfFontData.." >>\nstream\n"..pdfFontData.."\nendstream",
        "<< /Length "..#cmap.." >>\nstream\n"..cmap.."endstream"
    }
    local data = "%PDF-1.4\n%\226\227\207\211\n"
    local offsets = {"0000000000 65535 f \n"}
    for index,object in ipairs(objects) do
        offsets[#offsets+1]=string.format("%010d 00000 n \n",#data)
        data=data..index.." 0 obj\n"..object.."\nendobj\n"
    end
    local size = #objects+1
    return data.."xref\n0 "..size.."\n"..table.concat(offsets)
        .."trailer\n<< /Size "..size.." /Root 1 0 R >>\nstartxref\n"..#data.."\n%EOF\n"
end

local polishCaps={["ą"]="Ą",["ć"]="Ć",["ę"]="Ę",["ł"]="Ł",["ń"]="Ń",
    ["ó"]="Ó",["ś"]="Ś",["ź"]="Ź",["ż"]="Ż"}

local function namePrefix(value)
    local letters={}
    for ch in (value or ""):gmatch(characterPattern) do
        if ch:match("%a") or (#ch>1 and ch~="’" and ch~="–" and ch~="‑") then
            letters[#letters+1]=polishCaps[ch] or ch:upper()
            if #letters==3 then break end
        end
    end
    return #letters>0 and table.concat(letters) or "X"
end

local function receiptFilename(trip,asOf)
    return namePrefix(profile.first).."-"..namePrefix(profile.last)
        ..os.date("_%d%m%Y",trip.start)..os.date("_%d%m%Y.pdf",asOf)
end

-- Plik (PDF, CSV, kopia zapasowa) do okna „Udostępnij”; make() tworzy zawartość.
function K.shareData(filename,make,mime)
    if LOVE_BRIDGE then
        -- Android (LÖVE): plik tymczasowy i okno "Udostępnij".
        local ok,err = pcall(function()
            LOVE_BRIDGE.shareFile(filename,make(),mime,function(r)
                if r.status=="error" then viewer.alert(tostring(r.message),"Błąd udostępniania") end
            end)
        end)
        if not ok then viewer.alert(tostring(err),"Błąd eksportu") end
        return
    end
    local ok,err = pcall(function()
        assert(objc and objc.viewer, "Brak dostępu do okna udostępniania iOS.")
        local data = make()
        local path = objc.NSFileManager.defaultManager.temporaryDirectory.path .. "/" .. filename
        local handle = assert(io.open(path,"wb"))
        local written,writeError = handle:write(data)
        local closed,closeError = handle:close()
        if not written or not closed then
            os.remove(path)
            error(writeError or closeError or "Nie udało się zapisać PDF.")
        end

        -- System potrzebuje adresu pliku aż do zakończenia udostępniania.
        objc.async(function()
            local shown,reason = pcall(function()
                local host = objc.viewer
                local url = assert(objc.NSURL:fileURLWithPath_(path))
                local cls = objc.UIActivityViewController
                local allocated,controller = pcall(function() return cls:alloc() end)
                if not allocated or not controller then controller = cls:alloc_() end
                local sheet = assert(controller:initWithActivityItems_applicationActivities_({url},nil))
                local popover = sheet.popoverPresentationController
                if popover then
                    popover.sourceView = host.view
                    popover.sourceRect = host.view.bounds
                    popover.permittedArrowDirections = 0
                end
                host:presentViewController_animated_completion_(sheet,true,nil)
            end)
            if not shown then
                os.remove(path)
                viewer.alert(tostring(reason),"Błąd udostępniania")
            end
        end)
    end)
    if not ok then viewer.alert(tostring(err),"Błąd eksportu") end
end

local exportReceipt
function K.exportReceipt(trip) return exportReceipt(trip) end
function exportReceipt(trip)
    local asOf = trip.finish or todayNoon()
    local filename = (trip.summary and T("Podsumowanie").."_" or "")..receiptFilename(trip,asOf)
    K.shareData(filename,function() return receiptPDF(trip,asOf) end,"application/pdf")
end

-- CC: „Podsumowanie moje” – kopia trasy, w której wszystko jest „w rozliczeniu” (bez wypłat firmy).
function K.mineCopy(trip)
    local c={}
    for k,v in pairs(trip) do c[k]=v end
    c._orig,c.baseIn,c.settled,c.received,c.paidDate=trip,nil,nil,nil,nil
    for _,key in ipairs({"bonuses","extrasPlus","extrasMinus","advances","costsOwn"}) do
        if trip[key] then
            local l={}
            for i,e in ipairs(trip[key]) do
                if e.off or e.myOnly then
                    local ce={}
                    for a,b in pairs(e) do ce[a]=b end
                    ce.off=nil
                    if ce.myOnly then ce.myOnly,ce.mark=nil,true end
                    l[i]=ce
                else l[i]=e end
            end
            c[key]=l
        end
    end
    return c
end
local rawCents=K.rawCents

-- CI: Mój Paragon – rozliczenie trwającej trasy po moich korektach (ukryte pozycje, własne linijki).
K.myItems={{"base","Podstawa"},{"daily","Dniówki"},{"bonuses","Bonusy"},{"costs","Koszty"},{"advances","Zaliczki"}}
function K.myData(trip)
    trip.my=trip.my or {}
    trip.my.hide=trip.my.hide or {}
    trip.my.lines=trip.my.lines or {}
    -- DG: dawne „własne linijki” → zwykłe wpisy oznaczone „Tylko w Mój Paragon”.
    if #trip.my.lines>0 then
        local d=math.max(trip.start,math.min(trip.finish or todayNoon(),todayNoon()))
        for _,l in ipairs(trip.my.lines) do
            trip[l.key]=trip[l.key] or {}
            table.insert(trip[l.key],{date=d,amount=l.amount,note=l.note,cur=l.cur,myOnly=true})
        end
        trip.my.lines={}
        if persistTrips then persistTrips() end
    end
    return trip.my
end
function K.myCopy(trip)
    local my=K.myData(trip)
    local h=my.hide
    local c=K.mineCopy(trip)
    local asOf=trip.finish or todayNoon()
    local main=currentCurrency().code
    local group={bonuses="bonuses",extrasPlus="costs",extrasMinus="costs",costsOwn="costs",advances="advances"}
    for key,g in pairs(group) do
        local l={}
        for _,e in ipairs(c[key] or {}) do
            local foreign=e.cur and e.cur~=main
            if (foreign and not h[e.cur]) or (not foreign and not h[g]) then l[#l+1]=e end
        end
        c[key]=l
    end
    if h.bonuses then c.bonus=0 end
    if h.base then c.baseNo=true
    elseif h.baseMonths and next(h.baseMonths) then
        local _,l=K.tripBase(trip,asOf)
        local f={}
        for _,e in ipairs(l) do if not h.baseMonths[K.monthKey(e.y,e.m)] then f[#f+1]=e end end
        c.baseMonths,c.baseAdd=f,nil
    end
    if h.daily then c.rate,c.firstRate=0,0 if c.lastRate then c.lastRate=0 end end
    for _,line in ipairs(my.lines) do
        c[line.key]=c[line.key] or {}
        table.insert(c[line.key],{date=asOf,amount=line.amount,note=line.note,cur=line.cur,my=true})
    end
    c.myNote=(my.note or "")~="" and my.note or nil
    return c
end
-- CV: notatka Mój Paragonu – ciemnoszara apla pod „Do wypłaty”, biały tekst drukowanymi.
function K.myNoteRow(note,x,w)
    local ls=K.wrapText(K.upperText(note),w-44,15,8)
    local h=#ls*20+20
    return {h=h+6,draw=function(y)
        box(x+10,y+4,w-20,h,{58,62,72},10)
        for i,l in ipairs(ls) do label(l,x+22,y+4+h-10-i*20,14,white,true) end
    end}
end
function K.myCodes()
    local out={}
    for _,code in ipairs(K.extraCurs) do if code~=currentCurrency().code then out[#out+1]=code end end
    return out
end
K.myScroll={offset=0}
function K.drawMyPage(high,low)
    local x,w=18,354
    local c=K.myCopy(activeTrip)
    local today=todayNoon()
    local rows={}
    local function add(hh,fn) rows[#rows+1]={h=hh,draw=fn} end
    add(46,function(y)
        label("Mój Paragon",x+4,y+12,19,white,true)
        button(x+w-110,y+4,110,38,"Edytuj",settingsShade,function() K.openMyEdit() end)
    end)
    -- CN: ten sam układ co paragon (każda pozycja osobno).
    for _,r in ipairs(K.modelRows(K.receiptModel(c,today),x,w,{bg=true})) do rows[#rows+1]=r end
    add(50,function(y)
        local half=(w-8)/2
        button(x,y+4,half,42,"Eksport do PDF",blue,function() K.myExport() end)
        button(x+half+8,y+4,half,42,"Szczegóły",settingsShade,function() screen="Mój Paragon" end)
    end)
    K.drawRows(rows,high,low,K.myScroll)
end
-- CN: wspólny model paragonu (zwykły paragon, Mój Paragon, PDF).
-- Każda pozycja osobno z opisem (lub datą); opt.agg – zbiorczo per rodzaj (mało miejsca).
function K.entryName(prefix,e)
    -- DC: własna linijka Mój Paragonu oznaczona „✎” (odróżnia od wpisów z kalendarza).
    local mark=(e.my or e.mark) and "✎ " or ""
    if (e.note or "")~="" then return mark..T(prefix)..": "..e.note end
    return mark..T(prefix).." ("..os.date("%d.%m",e.date)..")"
end
function K.receiptModel(c,asOf,opt)
    opt=opt or {}
    local main=currentCurrency().code
    local count,earned,base=tripTotals(c,asOf)
    base=base or 0
    local m={secs={},count=count}
    local reg=K.tripRegs(c)
    m.reg=reg~="" and reg or ""
    m.name=K.isEmployer() and K.driver and not K.driver.firm and K.driverLabel(K.driver) or driverName()
    local endDate=c.finish or (opt.closing and asOf)
    m.dates=os.date("%d.%m.%Y",c.start).." – "..(endDate and os.date("%d.%m.%Y",endDate) or T("dziś").." "..os.date("%d.%m.%Y",asOf))
    local rate=(c._orig or c).rate
    if count==0 then m.days=T("Zaplanowana") else m.days=TF("%d dni × %s",count,money(rate)) end
    m.rates={}
    for i,r in ipairs(receiptRates(c._orig or c)) do if i>1 then m.rates[#m.rates+1]={T(r[1]),money(r[2])} end end
    local function sec(title) local x={title=title,rows={}} m.secs[#m.secs+1]=x return x end
    -- Pozycje z kwotą 0 nie są pokazywane.
    local function row(x,name,value,col,amount) if amount~=0 then x.rows[#x.rows+1]={name,value,col} end end
    local function list(key,code)
        local out={}
        for _,e in ipairs(c[key] or {}) do
            if (code==main and K.inSettle(e)) or (code~=main and e.cur==code and not e.myOnly) then out[#out+1]=e end
        end
        table.sort(out,function(p,q) return (p.date or 0)<(q.date or 0) end)
        return out
    end
    -- pozycje danego rodzaju: osobno albo (opt.agg) jedną linią z liczbą
    local function items(x,key,code,prefix,many,sign,col,cm)
        local l=list(key,code)
        if opt.agg and #l>1 then
            local t=0 for _,e in ipairs(l) do t=t+e.amount end
            row(x,T(many).." ("..#l..")",sign..cm(t),col,t)
        else
            for _,e in ipairs(l) do row(x,K.entryName(prefix,e),sign..cm(e.amount),col,e.amount) end
        end
    end
    local function sum(key,code) local t=0 for _,e in ipairs(list(key,code)) do t=t+e.amount end return t end
    -- 1. Zarobek
    local s1=sec("ZAROBEK")
    local daily=earned-base
    local rl=(c._orig or c)
    local same=rl.firstRate==rl.rate and (not rl.lastRate or rl.lastRate==rl.rate)
    row(s1,same and T("Dniówki").." ("..count.." × "..money(rate)..")" or T("Dniówki").." ("..count..")",money(daily),"white",daily)
    for _,b in ipairs(select(2,K.tripBase(c,asOf))) do row(s1,T("Podstawa").." ("..T(months[b.m])..")",money(b.amount),"white",b.amount) end
    row(s1,T("+ Bonusy"),money(c.bonus or 0),"yellow",c.bonus or 0)
    local mm=money
    items(s1,"bonuses",main,"+ Bonus","+ Bonusy","","yellow",mm)
    items(s1,"extrasMinus",main,"− Potrącenie","− Potrącenia","−","red",mm)
    local bon,minus=sum("bonuses",main)+(c.bonus or 0),sum("extrasMinus",main)
    if #s1.rows>1 then s1.total={"= SUMA ZAROBIONA",money(earned+bon-minus)} end
    -- 2. Rozliczenie z firmą
    local s2=sec("ROZLICZENIE Z FIRMĄ")
    items(s2,"advances",main,"− Zaliczka","− Zaliczki","−","red",mm)
    items(s2,"extrasPlus",main,"+ Do zwrotu","+ Koszty do zwrotu","+","green",mm)
    local t2=sum("extrasPlus",main)-sum("advances",main)
    if #s2.rows>1 then s2.total={"= Razem",(t2>=0 and "+" or "−")..money(math.abs(t2))} end
    -- Twój koszt – tylko informacja, nie wpływa na sumy.
    local s3=sec("TWÓJ KOSZT (INFO)")
    items(s3,"costsOwn",main,"Twój koszt","Twój koszt","","muted",mm)
    -- 3. Każda obca waluta osobno
    m.foreign={}
    for _,b in ipairs(K.foreignBlocks(c)) do
        local s4=sec(b.code)
        local function cm(v) return K.curMoney(v,b.code) end
        items(s4,"bonuses",b.code,"+ Bonus","+ Bonusy","","yellow",cm)
        items(s4,"extrasPlus",b.code,"+ Do zwrotu","+ Koszty do zwrotu","+","green",cm)
        items(s4,"extrasMinus",b.code,"− Potrącenie","− Potrącenia","−","red",cm)
        if #s4.rows>1 then s4.total={"= Razem",cm(b.total)} end
        m.foreign[#m.foreign+1]=cm(b.total)
    end
    -- puste bloki znikają
    for i=#m.secs,1,-1 do if #m.secs[i].rows==0 then table.remove(m.secs,i) end end
    m.pay=netPay(c,earned)
    m.earned=earned
    -- CV: notatka (Mój Paragon → Edytuj) – też na zwykłym paragonie.
    local own=(c._orig or c).my
    m.note=c.myNote or (own and (own.note or "")~="" and own.note) or nil
    return m
end
function K.myModel(c,asOf) return K.receiptModel(c,asOf) end
-- Liczba wierszy pozycji (do decyzji: osobno czy zbiorczo).
function K.modelRowCount(m) local n=0 for _,sc in ipairs(m.secs) do n=n+#sc.rows end return n end
function K.myCol(k) return ({white=white,yellow=yellow,red={255,104,104},green=credit,muted=muted})[k] end
K.myFullScroll={offset=0}
function K.myExport(trip)
    trip=trip or activeTrip
    local c=K.myCopy(trip)
    local asOf=trip.finish or todayNoon()
    K.shareData(T("Mój Paragon"):gsub(" ","_").."_"..receiptFilename(c,asOf),function() return receiptPDF(c,asOf) end,"application/pdf")
end
-- „Szczegóły”: Mój Paragon na cały ekran.
function K.drawMyFull(top)
    local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
    if not activeTrip then screen="Pulpit" return end
    local c=K.myCopy(activeTrip)
    local m=K.receiptModel(c,todayNoon())
    local rows=K.modelRows(m,18,354,{bg=true})
    K.drawRows(rows,top-60,footer+108,K.myFullScroll)
    centeredButton(18,footer+52,354,"Eksport do PDF",blue,function() K.myExport() end)
    centeredButton(18,footer,354,"Wróć",card,function() screen="Pulpit" end)
end
-- „Edytuj”: pokaż/ukryj pozycje + własne linijki.
function K.openMyEdit(trip)
    trip=trip or activeTrip
    local my=K.myData(trip)
    local hide,lines={},{}
    for k,v in pairs(my.hide) do hide[k]=v end
    local bm={}
    for k,v in pairs(my.hide.baseMonths or {}) do bm[k]=v end
    hide.baseMonths=bm
    for i,l in ipairs(my.lines) do lines[i]=l end
    K.myEd={hide=hide,lines=lines,note=my.note or "",trip=trip}
    flow,flowError="myEdit",nil
end
function K.drawMyEdit(x,top,w)
    local d=K.myEd
    if not d then flow=nil return end
    if d.line then K.drawMyLine(x,top,w) return end
    if d.noteEdit then
        label("Notatka",x+12,top-38,17,white,true)
        fitLabel("Np. przejechane 239 km",x+12,top-60,12,muted,true,w-24)
        K.textArea(x+10,top-170,w-20,100,keyboard.text,"Wpisz notatkę…")
        button(x+10,top-221,85,41,"Anuluj",card,function() keyboard.hide() d.noteEdit=nil end)
        button(x+105,top-221,w-115,41,"Zapisz notatkę",blue,function()
            d.note=(keyboard.text or ""):match("^%s*(.-)%s*$")
            keyboard.hide()
            d.noteEdit=nil
        end)
        return
    end
    -- CP: podstawy – każdy miesiąc osobno.
    local et=d.trip or activeTrip
    local _,bl=K.tripBase(et,et.finish or todayNoon())
    if d.baseList then
        label("Podstawa",x+12,top-37,20,white,true)
        fitLabel("Odznacz miesiące, których nie liczyć:",x+12,top-62,12,muted,true,w-24)
        for i,e in ipairs(bl) do
            if i>7 then break end
            local key=K.monthKey(e.y,e.m)
            local on=not d.hide.base and not d.hide.baseMonths[key]
            local by=top-108-(i-1)*44
            button(x+10,by,w-20,38,"",on and card or ink,function()
                if d.hide.base then
                    -- z „wszystkie wyłączone” → włącz tylko ten
                    d.hide.base=nil
                    for _,o in ipairs(bl) do d.hide.baseMonths[K.monthKey(o.y,o.m)]=true end
                    d.hide.baseMonths[key]=nil
                else d.hide.baseMonths[key]=on or nil end
            end)
            K.checkCircle(x+28,by+19,on)
            fitLabel(T(months[e.m]).." "..e.y,x+46,by+12,14,on and white or muted,true,w-170)
            style.font("HelveticaNeue-Bold") style.fontSize(14)
            local v=money(e.amount)
            label(v,x+w-24-textSize(v),by+12,14,on and white or muted,true)
        end
        local allOff=d.hide.base
        if not allOff then
            allOff=true
            for _,e in ipairs(bl) do if not d.hide.baseMonths[K.monthKey(e.y,e.m)] then allOff=false end end
        end
        button(x+10,top-430,w-20,40,allOff and "Włącz wszystkie" or "Wyłącz wszystkie",settingsShade,function()
            d.hide.baseMonths={}
            d.hide.base=not allOff or nil
        end)
        button(x+10,top-481,w-20,42,"OK",blue,function() d.baseList=nil end)
        return
    end
    label("Mój Paragon",x+12,top-37,20,white,true)
    fitLabel("Odznacz, czego nie liczyć:",x+12,top-62,12,muted,true,w-24)
    local items={}
    for _,it in ipairs(K.myItems) do items[#items+1]=it end
    for _,code in ipairs(K.myCodes()) do items[#items+1]={code,code} end
    local half=(w-28)/2
    for i,it in ipairs(items) do
        local col,row=(i-1)%2,math.floor((i-1)/2)
        local bx,by=x+10+col*(half+8),top-108-row*44
        local on=not d.hide[it[1]]
        local isBase=it[1]=="base" and #bl>1
        local part=false
        if isBase and on then
            for _,e in ipairs(bl) do if d.hide.baseMonths[K.monthKey(e.y,e.m)] then part=true end end
        end
        button(bx,by,half,38,"",on and card or ink,function()
            if isBase then d.baseList=true else d.hide[it[1]]=on or nil end
        end)
        K.checkCircle(bx+18,by+19,on)
        fitLabel(isBase and T(it[2])..(part and " ½" or "").." ›" or it[2],bx+36,by+12,14,on and white or muted,true,half-44)
    end
    local y=top-108-math.ceil(#items/2)*44
    -- DI: wpisy „Tylko w Mój Paragon” – lista i „+ Dodaj bonus / koszt”.
    local own=K.myOwn(d)
    label("Tylko w Mój Paragon",x+12,y+12,12,muted,true)
    if #own>2 then
        local more=TF("+%d więcej",#own-2)
        style.font("HelveticaNeue-Bold") style.fontSize(12)
        label(more,x+w-12-textSize(more),y+12,12,muted,true)
    end
    for i=1,math.min(#own,2) do
        local o=own[i]
        local ly=y-i*34
        local minus=o.key=="extrasMinus"
        local sign=minus and "−" or o.key=="costsOwn" and "·" or "+"
        fitLabel("✎ "..sign.." "..((o.e.note or "")~="" and o.e.note or T(K.myKindName(o.key))).." · "..K.curMoney(o.e.amount,o.e.cur),
            x+14,ly+10,13,minus and {255,120,120} or white,true,w-90)
        button(x+w-62,ly,52,30,"✕",routeRed,function() K.myRemove(d,o) end)
    end
    local ay=y-math.min(#own,2)*34-40
    button(x+10,ay,w-20,36,"+ Dodaj bonus / koszt",green,function()
        d.line={step="form",note="",raw="",cur=currentCurrency().code}
    end)
    local ny=ay-44
    -- CV: notatka.
    ny=math.max(ny,top-434)
    local function openNote() d.noteEdit=true keyboard.show() keyboard.text=d.note end
    if d.note=="" then
        button(x+10,ny,w-20,36,"+ Dodaj notatkę",settingsShade,openNote)
    else
        button(x+10,ny,w-72,36,"",settingsShade,openNote)
        local nl=K.wrapText("✎ "..d.note,w-110,14,2)
        fitLabel((nl[1] or "")..(#nl>1 and "…" or ""),x+22,ny+11,14,white,true,w-96)
        button(x+w-62,ny,52,36,"✕",routeRed,function() d.note="" end)
    end
    button(x+10,top-481,76,42,"Anuluj",card,function() flow,K.myEd=nil,nil end)
    button(x+96,top-481,w-106,42,"Zapisz",blue,function()
        local my=K.myData(d.trip or activeTrip)
        my.hide=d.hide
        my.note=d.note~="" and d.note or nil
        K.myApply(d)
        persistTrips()
        flow,K.myEd=nil,nil
    end)
end
-- DI: wpisy „Tylko w Mój Paragon” w edycji (dodane i usunięte zapisują się dopiero po „Zapisz”).
K.myKeys={"bonuses","extrasPlus","extrasMinus","costsOwn"}
function K.myKindName(key)
    return ({bonuses="Bonus",extrasPlus="Koszt do zwrotu",extrasMinus="Potrącenie",costsOwn="Twój koszt"})[key] or ""
end
function K.myOwn(d)
    local out={}
    local t=d.trip or activeTrip
    d.adds,d.removed=d.adds or {},d.removed or {}
    for i=#d.adds,1,-1 do out[#out+1]={key=d.adds[i].key,e=d.adds[i].e,add=i} end
    for _,key in ipairs(K.myKeys) do
        for _,e in ipairs(t[key] or {}) do
            if e.myOnly and not d.removed[e] then out[#out+1]={key=key,e=e} end
        end
    end
    return out
end
function K.myRemove(d,o)
    if o.add then table.remove(d.adds,o.add) else d.removed[o.e]=true end
end
function K.myApply(d)
    local t=d.trip or activeTrip
    for _,key in ipairs(K.myKeys) do
        if t[key] then
            local l={}
            for _,e in ipairs(t[key]) do if not (d.removed or {})[e] then l[#l+1]=e end end
            t[key]=l
        end
    end
    for _,a in ipairs(d.adds or {}) do
        t[a.key]=t[a.key] or {}
        table.insert(t[a.key],a.e)
    end
end
-- Formularz: opis → kwota i waluta → rodzaj (bonus / firma oddaje / firma potrąca / nikt nie oddaje).
function K.drawMyLine(x,top,w)
    local d=K.myEd
    local l=d.line
    if l.step=="kind" then
        label("Co to jest?",x+12,top-42,20,white,true)
        fitLabel(((l.note~="" and l.note) or T("Bez opisu")).." · "..K.curMoney(parseRate(l.raw) or 0,l.cur~=currentCurrency().code and l.cur or nil),x+12,top-74,14,lime,true,w-24)
        local y=top-92
        local kinds={{key="bonuses",add="Bonus",sub="dolicza się do zarobku",stripe={255,210,60}},costPlus,costMinus,K.costOwn}
        for _,kind in ipairs(kinds) do
            box(x+10,y-58,w-20,58,card,10)
            box(x+10,y-58,8,58,kind.stripe,4)
            fitLabel(kind.add,x+28,y-26,16,white,true,w-50)
            fitLabel(kind.sub,x+28,y-47,12,muted,true,w-50)
            local key=kind.key
            target(x+10,y-58,w-20,58,function()
                local t=d.trip or activeTrip
                local day=math.max(t.start,math.min(t.finish or todayNoon(),todayNoon()))
                d.adds=d.adds or {}
                d.adds[#d.adds+1]={key=key,e={date=day,amount=parseRate(l.raw),note=l.note,
                    cur=l.cur~=currentCurrency().code and l.cur or nil,myOnly=true}}
                d.line,flowError=nil,nil
            end)
            y=y-64
        end
        button(x+10,top-481,w-20,42,"Wróć",card,function() l.step="form" end)
        return
    end
    if l.step=="note" then
        label("Opis",x+12,top-38,17,white,true)
        K.textArea(x+10,top-150,w-20,92,keyboard.text,"Opis, np. Internet")
        button(x+10,top-201,85,41,"Anuluj",card,function() keyboard.hide() l.step="form" end)
        button(x+105,top-201,w-115,41,"Zapisz opis",blue,function()
            l.note=(keyboard.text or ""):match("^%s*(.-)%s*$")
            keyboard.hide()
            l.step="form"
        end)
        return
    end
    label("Dodaj bonus / koszt",x+12,top-37,20,white,true)
    button(x+10,top-90,w-20,40,l.note=="" and T("Opis, np. Internet") or l.note,card,function()
        l.step="note"
        keyboard.show()
        keyboard.text=l.note
    end)
    K.amountField(x+10,top-140,w-20,42,l.raw,l.raw=="" and T("Wpisz kwotę") or K.curMoney(parseRate(l.raw) or 0,l.cur),true,
        function() l.raw="" end)
    local codes={currentCurrency().code}
    for _,c in ipairs(K.myCodes()) do codes[#codes+1]=c end
    local bw=(w-20-(#codes-1)*8)/#codes
    for i,c in ipairs(codes) do
        button(x+10+(i-1)*(bw+8),top-186,bw,38,c,l.cur==c and blue or card,function() l.cur=c end)
    end
    drawAmountKeys(x,top-20,w,l.raw,function(v) l.raw,flowError=v,nil end)
    if flowError then fitLabel(flowError,x+10,top-432,10,orange,true,w-20) end
    button(x+10,top-481,76,42,"Wróć",card,function() d.line,flowError=nil,nil end)
    button(x+96,top-481,w-106,42,"Dalej",blue,function()
        local a=parseRate(l.raw)
        if not a or a==0 then flowError="Wpisz kwotę większą od zera." return end
        l.step,flowError="kind",nil
    end)
end

-- CI: pole pod kreską przewijane w lewo/prawo: kalendarz · Zarobione · Mój Paragon (bez pracodawcy).
function K.dashPages()
    local p={"cal"}
    if activeTrip then
        p[#p+1]="earn"
        if not K.isEmployer() then p[#p+1]="my" end
    end
    return p
end
function K.pageOffset()
    local sw=K.pageSwipe
    if sw and sw.moved then return sw.dx or 0 end
    local a=K.pageAnim
    if a then
        local p=(K.now()-a.t0)/0.22
        if p>=1 then K.pageAnim=nil return 0 end
        p=1-(1-p)^3
        return a.from*(1-p)
    end
    return 0
end
function K.dashTurn(step)
    local n=#K.dashPages()
    K.dashPage=math.max(1,math.min(n,(K.dashPage or 1)+step))
    K.earnScroll.offset,K.myScroll.offset=0,0
end
function K.dashPagePart(top,calendarPart)
    local pages=K.dashPages()
    K.dashPage=math.min(K.dashPage or 1,#pages)
    local split=top-229
    K.pageArea={high=split-8,low=0}
    local page=pages[K.dashPage]
    local footer=math.max(10,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+6)
    local function drawPage(p)
        if p=="cal" then calendarPart()
        elseif p=="earn" then K.drawEarnPage(split-14,footer)
        else K.drawMyPage(split-14,footer) end
    end
    -- CY: strona jedzie za palcem; obok wjeżdża sąsiednia, po puszczeniu dosuwa się płynnie.
    local off=K.pageOffset()
    if off==0 then drawPage(page)
    else
        local mark=#hits
        -- najpierw sąsiednia, potem bieżąca – przewijanie w pionie zostaje przy bieżącej stronie (DD)
        local nb=pages[K.dashPage+(off<0 and 1 or -1)]
        if nb then matrix.push() matrix.translate(off+(off<0 and 390 or -390),0,0) drawPage(nb) matrix.pop() end
        matrix.push() matrix.translate(off,0,0) drawPage(page) matrix.pop()
        for i=#hits,mark+1,-1 do hits[i]=nil end
        -- na tablecie zasłaniamy to, co wyjeżdża poza kolumnę telefonu
        local side=left/uiScale+2
        if side>2 then
            style.fill(120,53,212)
            rect(-side,-bottom/uiScale-2,side,split+bottom/uiScale+2)
            rect(390,-bottom/uiScale-2,side,split+bottom/uiScale+2)
        end
    end
    K.pageDots=nil
    if #pages>1 then
        local n=#pages
        K.pageDots=function()
            local cx=318
            box(cx-n*8-6,split-8,n*16+12,16,ink,8)
            for i=1,n do dot(cx-(n-1)*8+(i-1)*16,split,i==K.dashPage and white or {120,128,150},i==K.dashPage and 9 or 7) end
        end
        if K.isEmployer() then K.pageDots() end
    end
end

-- CH: „Edytuj trasę” – stawka, pierwszy dzień, podstawa, daty startu i końca.
function K.openTripEdit(trip)
    local t=os.date("*t",trip.start)
    K.tripEd={trip=trip,rate=rawCents(trip.rate),full=(trip.firstRate or trip.rate)==trip.rate,
        first=rawCents(trip.firstRate or trip.rate),base=rawCents(trip.base),
        start=trip.start,finish=trip.finish,cal={year=t.year,month=t.month}}
    -- CI/CP: lista podstaw – kopia do edycji.
    K.baseMigrate(trip)
    local _,l=K.tripBase(trip,trip.finish or todayNoon())
    local ms={}
    for _,e in ipairs(l) do ms[#ms+1]={y=e.y,m=e.m,amount=e.amount} end
    K.tripEd.months=ms
    K.tripEd.has=#ms>0
    menu=false
    flow,flowError="tripEdit",nil
end
function K.tripEditProblem(d,trip)
    local finish=d.finish or math.max(d.start,todayNoon())
    if d.finish and d.finish<d.start then return "Koniec trasy przed startem." end
    if d.finish and d.finish>todayNoon() then return "Wybierz dziś lub wcześniejszy dzień." end
    for _,o in ipairs(K.allTrips()) do
        if o~=trip and o.start and not o.summary then
            local of=o.finish or math.max(o.start,todayNoon())
            if d.start<=of and finish>=o.start then
                return T("W tych dniach byłeś już w trasie.").." "..os.date("%d.%m.%Y",o.start).." – "..os.date("%d.%m.%Y",of)
            end
        end
    end
    for _,kind in ipairs(allKinds) do
        for _,e in ipairs(trip[kind.key] or {}) do
            if e.date<d.start then return TD("Wcześniejszy wpis w rozliczeniu · %d.%m.%Y",e.date) end
            if d.finish and e.date>d.finish then return TD("Późniejszy wpis w rozliczeniu · %d.%m.%Y",e.date) end
        end
    end
end
-- CP: pierwsza podstawa w edycji – miesiąc startu trasy + okno z informacją.
function K.monthsSum(l) local t=0 for _,e in ipairs(l) do t=t+e.amount end return t end
function K.editFirstBase(d)
    if #d.months>0 then return end
    local a=parseRate(d.base)
    if not a or a==0 then return end
    local t=os.date("*t",d.start)
    d.months[1]={y=t.year,m=t.month,amount=a}
    d.info=true
end
function K.drawTripEdit(x,top,w)
    local d=K.tripEd
    if not d then flow=nil return end
    local trip=d.trip
    local half=(w-28)/2
    if d.info then
        local e=d.months[1]
        label("Podstawa dodana",x+12,top-40,20,white,true)
        box(x+10,top-128,w-20,72,card,10)
        fitLabel(T(months[e.m]).." "..e.y,x+24,top-80,14,muted,true,w-48)
        fitLabel(money(e.amount),x+24,top-116,24,K.gold,true,w-48)
        local y=top-168
        for i,t in ipairs({"Podstawę możesz wyłączyć z rachunku","w „Mój Paragon” → Edytuj.","",
            "Drugą podstawę (kolejny miesiąc)","dodasz w „Edytuj trasę” →","„Dodaj kolejną podstawę”."}) do
            if t~="" then fitLabel(t,x+14,y,14,(i==2 or i==6) and lime or white,true,w-28) end
            y=y-22
        end
        button(x+10,top-481,w-20,42,"OK",blue,function() d.info=nil end)
        return
    end
    if d.field=="start" or d.field=="finish" then
        local c=d.cal
        c.selected=d[d.field]
        c.maxDate=todayNoon()
        if d.field=="start" and not trip.finish then c.maxDate=nil end
        drawMonth(x,top,w,c,d.field=="start" and "Dzień startu trasy" or "Koniec trasy",function(date)
            d[d.field]=date
            d.field,flowError=nil,nil
        end)
        button(x+10,top-416,w-20,43,"Wróć",card,function() d.field=nil end)
        return
    end
    if d.field=="monthAmt" then
        local e=d.months[d.mi]
        K.keypadView(x,top,w,T(months[e.m]).." "..e.y,d.mraw,d.mraw=="" and K.basePrompt() or moneyInput(d.mraw),
            function(v) d.mraw=v end,function()
                local a=parseRate(d.mraw)
                if not a or a==0 then flowError="Wpisz kwotę podstawy." return end
                d.field="months"
                e.amount=a
            end)
        return
    end
    if d.field=="months" then
        label("Podstawy w trasie",x+12,top-37,20,white,true)
        fitLabel("Wybierz miesiąc i dotknij „Dodaj”. Kwotę zmienisz, dotykając jej.",x+12,top-60,11,muted,true,w-24)
        local ms=d.months
        if #ms==0 then label("Brak podstaw w tej trasie.",x+12,top-80,13,muted,true) end
        for i=1,math.min(#ms,6) do
            local e=ms[i]
            local y=top-60-i*44
            fitLabel(T(months[e.m]).." "..e.y,x+14,y+13,14,white,true,110)
            button(x+128,y,w-196,38,money(e.amount),card,function()
                d.mi,d.mraw,d.field=i,K.rawCents(e.amount),"monthAmt"
            end)
            button(x+w-62,y,52,38,"✕",routeRed,function() table.remove(ms,i) end)
        end
        -- Dodaj miesiąc: ‹ Miesiąc Rok › + „Dodaj”.
        if not d.addY then
            local last=ms[#ms]
            local t=os.date("*t")
            d.addY,d.addM=t.year,t.month
            if last then d.addY,d.addM=last.y,last.m+1 if d.addM>12 then d.addM,d.addY=1,d.addY+1 end end
        end
        local ay=top-380
        button(x+10,ay,40,38,"‹",card,function() d.addM=d.addM-1 if d.addM<1 then d.addM,d.addY=12,d.addY-1 end end)
        fitLabel(T(months[d.addM]).." "..d.addY,x+58,ay+12,14,white,true,110)
        button(x+170,ay,40,38,"›",card,function() d.addM=d.addM+1 if d.addM>12 then d.addM,d.addY=1,d.addY+1 end end)
        button(x+218,ay,w-228,38,"Dodaj",blue,function()
            for _,e in ipairs(ms) do if e.y==d.addY and e.m==d.addM then flowError="Ten miesiąc już jest." return end end
            local a=(ms[#ms] and ms[#ms].amount) or parseRate(d.base) or trip.base or 0
            if a==0 then flowError="Wpisz kwotę podstawy." return end
            ms[#ms+1]={y=d.addY,m=d.addM,amount=a}
            table.sort(ms,function(a1,b1) return a1.y*12+a1.m<b1.y*12+b1.m end)
            flowError=nil
        end)
        if flowError then fitLabel(flowError,x+10,top-410,10,orange,true,w-20) end
        button(x+10,top-481,w-20,42,"OK",blue,function() d.field,flowError=nil,nil end)
        return
    end
    if d.field then
        local f=d.field
        local isDay=false
        local titles={rate="Stawka dzienna",first="Pierwsza dniówka",base="Podstawa miesięczna"}
        label(titles[f],x+12,top-141,13,white,true)
        local v
        if f=="base" then v=d.base~="" and moneyInput(d.base) or K.basePrompt()
        else v=d[f]~="" and moneyInput(d[f]) or T("Wpisz kwotę") end
        K.amountField(x+10,top-187,w-20,39,d[f],v,true,function() d[f]="" end)
        drawAmountKeys(x,top,w,d[f],function(raw)
            if isDay then
                if raw:find(",") then return end
                local n=tonumber(raw)
                if raw~="" and (#raw>2 or not n or n>31) then return end
            end
            d[f]=raw
            flowError=nil
        end)
        if flowError then fitLabel(flowError,x+10,top-428,10,orange,true,w-20) end
        button(x+10,top-481,w-20,42,"OK",blue,function()
            d.field=nil
            if f=="base" then K.editFirstBase(d) end
        end)
        return
    end
    label("Edytuj trasę",x+12,top-37,20,white,true)
    button(x+10,top-86,trip.finish and half or w-20,38,TD("Start · %d.%m.%Y",d.start),card,function()
        local t=os.date("*t",d.start) d.cal.year,d.cal.month=t.year,t.month d.field="start"
    end)
    if trip.finish then
        button(x+18+half,top-86,half,38,TD("Koniec · %d.%m.%Y",d.finish),card,function()
            local t=os.date("*t",d.finish) d.cal.year,d.cal.month=t.year,t.month d.field="finish"
        end)
    end
    label("Stawka dzienna",x+12,top-108,12,muted,true)
    button(x+10,top-150,w-20,38,moneyInput(d.rate),card,function() d.field="rate" end)
    label("Pierwszy dzień",x+12,top-172,12,muted,true)
    button(x+10,top-214,half,38,"Pełna stawka",d.full and blue or card,function() d.full=true end)
    button(x+18+half,top-214,half,38,d.full and T("Inna kwota") or moneyInput(d.first),not d.full and blue or card,function()
        d.full=false d.field="first"
    end)
    label("Podstawa miesięczna",x+12,top-236,12,muted,true)
    button(x+10,top-278,half,38,"Tak",d.has and blue or card,function()
        d.has=true
        if d.base=="" then d.field="base" else K.editFirstBase(d) end
    end)
    button(x+18+half,top-278,half,38,"Nie",not d.has and blue or card,function() d.has=false end)
    if d.has then
        -- CP: lista podstaw (miesiące) + „Dodaj kolejną podstawę”.
        local names={}
        for _,e in ipairs(d.months) do names[#names+1]=T(months[e.m]) end
        button(x+10,top-322,w-20,38,#names>0 and table.concat(names,", ").." · "..money(K.monthsSum(d.months)).." ›" or T("Brak – dodaj").." ›",card,function()
            d.field,d.addY,flowError="months",nil,nil
        end)
        button(x+10,top-366,w-20,38,"+ Dodaj kolejną podstawę",green,function()
            if #d.months==0 then
                if d.base=="" then d.field="base" else K.editFirstBase(d) end
                return
            end
            d.field,d.addY,flowError="months",nil,nil
        end)
    end
    if flowError then fitLabel(flowError,x+10,top-400,10,orange,true,w-20) end
    button(x+10,top-481,76,42,"Anuluj",card,function() flow,K.tripEd,flowError=nil,nil,nil end)
    button(x+96,top-481,w-106,42,"Zapisz",blue,function()
        local rate=parseRate(d.rate)
        if not rate or rate==0 then flowError="Wpisz stawkę większą od zera." return end
        if rate>K.rateLimit and d.rateOk~=rate then d.rateOk=rate flowError=K.rateWarn() return end
        local first=d.full and rate or parseRate(d.first)
        if not first or first>rate then flowError="Pierwsza dniówka: od 0 do pełnej stawki." return end
        local base
        if d.has then
            base=parseRate(d.base)
            if #d.months>0 then base=base or d.months[1].amount end
            if not base or base==0 then flowError="Wpisz kwotę podstawy." d.field="base" return end
        end
        local problem=K.tripEditProblem(d,trip)
        if problem then flowError=problem return end
        if trip.lastRate==trip.rate then trip.lastRate=rate end
        trip.rate,trip.firstRate=rate,first
        if trip.cars and trip.cars[1] and trip.cars[1].from==trip.start then trip.cars[1].from=d.start end
        trip.start,trip.finish=d.start,d.finish
        if d.has then
            -- CP: podstawy to lista miesięcy (bez dnia wypłaty).
            if #d.months==0 then local t=os.date("*t",d.start) d.months[1]={y=t.year,m=t.month,amount=base} end
            trip.base,trip.baseDay=base,nil
            trip.baseIn,trip.baseSkip,trip.baseAdd,trip.baseNo,trip.baseAsked=nil,nil,nil,nil,nil
            trip.baseMonths=d.months
        else
            trip.baseDay,trip.baseIn,trip.baseSkip,trip.baseAdd,trip.baseNo,trip.baseAsked=nil,nil,nil,nil,nil,nil
            trip.baseMonths={}
        end
        table.sort(tripHistory,function(a,b) return a.start<b.start end)
        persistTrips()
        flow,K.tripEd,flowError=nil,nil,nil
    end)
end

-- CZ: Rozliczenia – przełącznik [Rozliczenie | Mój Paragon] (kierowca; nie dla podsumowania).
K.settleMy={}
function K.settleHasTabs(trip)
    return trip and not trip.summary and not K.isEmployer()
end
function K.settleMyOn(trip)
    return K.settleHasTabs(trip) and K.settleMy[trip.start]==true
end
function K.settleTabs(top,trip)
    if not K.settleHasTabs(trip) then return false end
    local my=K.settleMy[trip.start]==true
    local half=(354-8)/2
    button(18,top-96,half,36,"Rozliczenie",not my and blue or card,function() K.settleMy[trip.start]=nil end)
    button(26+half,top-96,half,36,"Mój Paragon",my and blue or card,function() K.settleMy[trip.start]=true end)
    return true
end
local function drawSettlement(top,trip)
    if not trip then
        label("Brak rozliczeń",18,top-108,17,white,true)
        return
    end
    if trip.summary then
        drawReceipt(18,top-60,354,trip,false)
        top=top-K.receiptExtra(trip)
    elseif K.settleMyOn(trip) then
        -- CZ: zakładka „Mój Paragon” w Rozliczeniach (także po końcu trasy).
        K.settleTabs(top,trip)
        local c=K.myCopy(trip)
        local m=K.receiptModel(c,trip.finish or todayNoon())
        local rows=K.modelRows(m,18,354,{})
        local h=8 for _,r in ipairs(rows) do h=h+r.h end
        local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
        local H=math.min(h,math.max(200,(top-104)-(footer+52)-51))
        box(18,top-104-H,354,H,ink)
        K.settleScroll=K.settleScroll or {offset=0}
        if K.settleScroll.key~=trip.start.."my" then K.settleScroll={offset=0,key=trip.start.."my"} end
        K.drawRows(rows,top-108,top-100-H,K.settleScroll)
        local by=top-104-H-51
        if not K.readOnly() then
            centeredButton(18,by,173,"Edytuj",settingsShade,function() K.openMyEdit(trip) end)
            centeredButton(199,by,173,"Eksport do PDF",blue,function() K.myExport(trip) end)
        else
            centeredButton(18,by,354,"Eksport do PDF",blue,function() K.myExport(trip) end)
        end
        return
    else
        -- CN: paragon przewijany, przyciski zawsze widoczne pod nim.
        local tabs=K.settleTabs(top,trip)
        if tabs then top=top-44 end
        local m,opt,h=K.receiptBuild(trip,false)
        local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
        local need=trip.finish and 153 or (K.readOnly() and 51 or 102)
        local H=math.min(h,math.max(200,(top-60)-(footer+52)-need))
        box(18,top-60-H,354,H,ink)
        K.settleScroll=K.settleScroll or {offset=0}
        if K.settleScroll.key~=trip.start then K.settleScroll={offset=0,key=trip.start} end
        K.drawRows(K.modelRows(m,18,354,opt),top-64,top-56-H,K.settleScroll)
        top=top-(H-361)
    end
    if trip.finish then
        local _,earned=tripTotals(trip,trip.finish)
        local total=netPay(trip,earned)
        local action=trip.settled and "Oznacz jako niewypłacone" or "Wypłacono…"
        centeredButton(18,top-472,232,action,trip.settled and ink or green,function()
            if trip.settled then
                trip.settled,trip.received,trip.paidDate=false,nil,nil
                persistTrips()
                return
            end
            local t=os.date("*t")
            K.paid={trip=trip,cal={year=t.year,month=t.month,selected=todayNoon()}}
            flow="paidDate"
        end)
        centeredButton(18,top-523,232,"Częściowo rozliczone",total>0 and {158,86,17} or card,function()
            if total>0 then openPayment(trip,total)
            else viewer.alert("Brak dodatniej kwoty do wypłaty.","Rozliczenie") end
        end)
        box(258,top-523,114,94,blue,9)
        style.font("HelveticaNeue-Bold")
        style.fontSize(17)
        label("Eksport",315-textSize("Eksport")/2,top-472,17,white,true)
        label("do PDF",315-textSize("do PDF")/2,top-495,17,white,true)
        target(258,top-523,114,94,function() exportReceipt(trip) end)
        if K.readOnly() then
            centeredButton(18,top-574,354,"Szczegółowo",settingsShade,function() K.openTripDetail(trip) end)
        else
            centeredButton(18,top-574,173,"Szczegółowo",settingsShade,function() K.openTripDetail(trip) end)
            centeredButton(199,top-574,173,"Edytuj trasę",settingsShade,function() K.openTripEdit(trip) end)
        end
        top=top-102
    else
        centeredButton(18,top-472,232,"Eksport do PDF",blue,function() exportReceipt(trip) end)
        centeredButton(258,top-472,114,"Szczegółowo",settingsShade,function() K.openTripDetail(trip) end)
        if not K.readOnly() then
            centeredButton(18,top-523,354,"Edytuj trasę",settingsShade,function() K.openTripEdit(trip) end)
            top=top-51
        end
    end
    local advances = trip.advances or {}
    -- Zakończona trasa: zaliczki są w „Szczegółowo” (miejsce na „Wróć” na dole).
    if #advances==0 or trip.finish then return end
    local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
    if top-606<footer+48 then return end
    local pages = math.ceil(#advances/2)
    settlementPage = math.min(settlementPage,pages)
    box(18,top-606,354,126,card)
    label("Pobrane zaliczki",32,top-506,16,white,true)
    if pages>1 then
        label(settlementPage.." / "..pages,32,top-524,12,muted)
        if settlementPage>1 then
            button(254,top-527,44,42,"‹",ink,function() settlementPage=settlementPage-1 end)
        end
        if settlementPage<pages then
            button(312,top-527,44,42,"›",ink,function() settlementPage=settlementPage+1 end)
        end
    end
    for row=1,2 do
        local entry = advances[(settlementPage-1)*2+row]
        if not entry then break end
        local y = top-511-row*33
        earningsRow(18,y,354,os.date("%d.%m.%Y",entry.date),entry.amount,white,13)
        if entry.note and entry.note~="" then
            label(shortenedNote(entry.note,315),34,y-16,12,muted)
        end
    end
end

local function drawHistoryCard(y,trip,today)
    local finish = trip.finish or today
    local count,earned = tripTotals(trip,finish)
    local dates = os.date("%d.%m.%Y",trip.start).." – "..os.date("%d.%m.%Y",finish)
    local status = paymentStatus(trip)
    if not trip.finish then
        status = count==0 and "Zaplanowana" or "W trasie"
        if count==0 then dates=TD("Start %d.%m.%Y",trip.start) end
    end
    local picked = removal and removal.selected[trip]
    box(18,y,354,129,picked and {133,36,61} or ink)
    if removal then
        if trip.finish then
            dot(343,y+99,white,20)
            dot(343,y+99,picked and {228,49,68} or ink,16)
            if picked then dot(343,y+99,white,8) end
        else
            label("Blokada",289,y+79,12,muted,true)
        end
    end
    label(dates,32,y+99,15,white,true)
    label(TF("Dni w trasie: %d",count)..((not trip.finish and count>0) and " "..T("(W TRAKCIE)") or ""),32,y+76,14,muted,true)
    box(27,y+9,336,59,picked and {181,38,60} or blue,9)
    if K.isPaidAny(trip) then K.drawPaidCard(27,y+9,336,trip,earned) else
    label("SUMA DO WYPŁATY",39,y+45,11,white,true)
    label(status,39,y+20,12,white,true)
    local amount = money(netPay(trip,earned))
    local size = 23
    style.fontSize(size)
    while size>11 and textSize(amount)>199 do
        size=size-1
        style.fontSize(size)
    end
    label(amount,351-textSize(amount),y+16,size,white,true)
    end
    target(18,y,354,129,function()
        if removal then
            if not trip.finish or removal.confirm then return end
            if removal.selected[trip] then
                removal.selected[trip]=nil
                removal.count=removal.count-1
            else
                removal.selected[trip]=true
                removal.count=removal.count+1
            end
            return
        end
        -- DJ: z „Rozliczenia tras” – Wróć wraca do tej listy.
        if screen=="Rozliczenia tras" then K.settleBack="Rozliczenia tras" end
        receiptTrip,settlementPage,screen = trip,1,"Rozliczenia"
    end)
end

local deleteRed={187,35,57}

local function confirmRemoval()
    if not removal or not removal.confirm or removal.count==0 then return end
    for i=#tripHistory,1,-1 do
        local trip=tripHistory[i]
        if trip.finish and removal.selected[trip] then table.remove(tripHistory,i) end
    end
    receiptTrip,removal,historyScroll.drag=nil,nil,nil
    settlementPage=1
    persistTrips()
end

local function drawRemovalPrompt(top)
    hits={}
    K.overlayBegin()
    style.fill(0,0,0,155)
    rect(0,0,390,designHeight)
    local y=top-400
    box(18,y,354,187,ink)
    label("Usunąć wybrane trasy?",34,y+148,19,white,true)
    label(TF("Liczba tras: %d",removal.count),34,y+117,14,white,true)
    label("Usuniesz też powiązane rozliczenia.",34,y+94,13,muted)
    label("Tej operacji nie można cofnąć.",34,y+74,13,orange,true)
    centeredButton(32,y+15,158,"Wróć",card,function() removal.confirm=false end)
    centeredButton(200,y+15,158,"Usuń",deleteRed,confirmRemoval)
    K.overlayEnd()
end

local function drawHistory(top)
    local activeCount = activeTrip and 1 or 0
    local total = #tripHistory+activeCount
    local scroll = historyScroll
    local safeBottom=viewer.safeArea and tonumber(viewer.safeArea.bottom) or 0
    local footer=math.max(38,(safeBottom-bottom)/uiScale+10)
    -- AA: „Wróć” na samym dole, pod „Usuń trasę z historii”.
    if not removal then footer=K.homeBack(footer) end
    -- AV: pracodawca – czarny pasek z nazwiskiem oglądanego kierowcy.
    if K.isEmployer() and K.driver and not K.driver.firm then
        box(18,top-94,354,40,ink)
        fitLabel(K.driverLabel(K.driver),32,top-81,16,white,true,326)
        top=top-46
    end
    local visible = math.min(total,4,math.max(1,math.floor((top-65-footer-53)/scroll.step)))
    scroll.limit = total-visible
    scroll.offset = math.min(scroll.offset,scroll.limit)
    scroll.high = top-65
    scroll.low = scroll.high-visible*scroll.step
    if total==0 then
        label("Brak tras",18,top-100,16,white,true)
        return
    end
    local today = todayNoon()
    for row=1,visible do
        local index = scroll.offset+row
        local trip = index==1 and activeTrip or tripHistory[total-index+1]
        drawHistoryCard(scroll.high-row*scroll.step+10,trip,today)
    end
    if scroll.limit>0 then
        local track = scroll.high-scroll.low
        local thumb = math.max(18,track*visible/total)
        local shift = (track-thumb)*scroll.offset/scroll.limit
        box(378,scroll.high-thumb-shift,3,thumb,muted,1)
    end
    if removal then
        centeredButton(18,footer,144,"Wróć",card,function() removal=nil end)
        centeredButton(172,footer,200,TF("Usuń (%d)",removal.count),
            removal.count>0 and deleteRed or card,function()
                if removal.count>0 then removal.confirm=true scroll.drag=nil end
            end)
    elseif #tripHistory>0 and screen~="Rozliczenia tras" then
        centeredButton(18,footer,354,"Usuń trasę z historii",deleteRed,function()
            removal={selected={},count=0}
        end)
    end
end

local function readProfileField()
    if profileField then
        profileDraft[profileField]=(keyboard.text or ""):gsub("%s+"," ")
    end
end

local function leaveProfile()
    if profileField then keyboard.hide() end
    profileDraft,profileField=nil,nil
end

-- Pytanie przy niezapisanych zmianach: Odrzuć / Zapisz / Wróć.
-- save() zwraca false, gdy zapis się nie udał (wtedy zostajemy na ekranie).

function K.askLeave(save,discard,proceed)
    K.leavePrompt={save=save,discard=discard,proceed=proceed}
end

function K.drawLeavePrompt(top)
    hits={}
    K.overlayBegin()
    style.fill(0,0,0,155)
    rect(0,0,390,designHeight)
    local p=K.leavePrompt
    local y=top-400
    box(18,y,354,172,ink)
    label("Niezapisane zmiany",34,y+133,19,white,true)
    label("Co zrobić ze zmianami?",34,y+103,14,muted)
    centeredButton(32,y+15,102,"Odrzuć",deleteRed,function()
        K.leavePrompt=nil
        if p.discard then p.discard() end
        p.proceed()
    end)
    centeredButton(144,y+15,102,"Zapisz",blue,function()
        K.leavePrompt=nil
        if p.save()~=false then p.proceed() end
    end)
    centeredButton(256,y+15,102,"Wróć",card,function() K.leavePrompt=nil end)
    K.overlayEnd()
end

function K.profileChanged()
    if not profileDraft or welcome then return false end
    readProfileField()
    return profileDraft.first~=profile.first or profileDraft.last~=profile.last
end

function K.saveProfile()
    readProfileField()
    for _,key in ipairs({"first","last"}) do
        local _,n=profileDraft[key]:gsub(characterPattern,"")
        if n>40 or not profileDraft[key]:find("%S") then return false end
        profileDraft[key]=profileDraft[key]:match("^%s*(.-)%s*$")
    end
    local saved={}
    for key,value in pairs(profile) do saved[key]=value end
    saved.first,saved.last=profileDraft.first,profileDraft.last
    saved.role=saved.role or "driver"
    -- X: po pierwszym formularzu – jednorazowy ekran „Witaj”.
    if not profile.welcomeDone then saved.helloPending=true end
    saved.welcomeDone=true
    profile=saved
    storage.project["driver-profile"]=profile
    storage.project:flush()
    welcome=nil
    leaveProfile()
    return true
end

local function saveSettings(lang,currencyCode)
    settings={lang=lang,currency=currencyCode}
    setLanguage(lang)
    setCurrency(currencyCode)
    storage.project["kiero-settings"]=settings
    storage.project:flush()
end

-- Siatka przycisków wyboru (język lub waluta) na przyciemnionym tle.
local function drawChoices(title,items,columns,top,plain)
    if not plain then
        style.fill(0,0,0,150)
        rect(0,0,390,designHeight)
        target(0,0,390,designHeight,function() if K.choicesDismiss then K.choicesDismiss() end end)
    end
    local rows=math.ceil(#items/columns)
    local height=86+rows*51+(items.close and 51 or 0)
    local y=math.min(top-10,designHeight/2+height/2)-height
    box(18,y,354,height,ink)
    if not plain then target(18,y,354,height,function() end) end
    label(title,34,y+height-44,20,white,true)
    local w=(322-(columns-1)*10)/columns
    for i,item in ipairs(items) do
        local row,col=math.floor((i-1)/columns),(i-1)%columns
        centeredButton(34+col*(w+10),y+height-106-row*51,w,item.label,
            item.selected and blue or card,item.action)
    end
    if items.close then
        centeredButton(34,y+16,322,"Anuluj",settingsShade,items.close)
    end
end

local function languageChoices(done,close)
    local items={close=close}
    for _,l in ipairs(LANGS) do
        items[#items+1]={label=l.name,selected=settings and settings.lang==l.code,action=function()
            local keep=settings and settings.currency
            saveSettings(l.code,keep or defaultCurrency(l.code))
            done()
        end}
    end
    return items
end

local function currencyChoices(done)
    local items={close=done}
    for _,c in ipairs(CURRENCIES) do
        local name=c.symbol==c.code and c.code or c.code.." "..c.symbol
        items[#items+1]={label=name,selected=currentCurrency()==c,action=function()
            saveSettings(LANG,c.code)
            done()
        end}
    end
    return items
end

-- Przycisk języka: globus + „Language · <nazwa w swoim języku>”, czytelny w każdym języku.
-- Napis „Language” celowo bez tłumaczenia.
function K.languageButton(x,y,w,action,shade)
    box(x,y,w,43,shade or settingsShade,9)
    local value="Language · "..languageName()
    local size=14
    style.font("HelveticaNeue-Bold")
    style.fontSize(size)
    while size>8 and textSize(value)>w-48 do
        size=size-0.5
        style.fontSize(size)
    end
    local width=textSize(value)
    local start=x+(w-width-26)/2
    K.globeIcon(start+9,y+21.5,17,white)
    label(value,start+26,y+13+(14-size)/2,size,white,true)
    target(x,y,w,43,action)
end

local function drawPicker(top)
    K.choicesDismiss=function() picker=nil end
    if picker=="lang" then
        drawChoices("Language",languageChoices(function() picker=nil end,function() picker=nil end),2,top)
    elseif picker=="currency" then
        drawChoices("Waluta",currencyChoices(function() picker=nil end),3,top)
    end
end

local function drawProfile(top)
    if not profileDraft then profileDraft={first=profile.first,last=profile.last} end
    readProfileField()
    if welcome then
        top=profileField and top or designHeight/2+198
        box(18,top-362,354,328,ink)
        label("Profil kierowcy",34,top-70,20,white,true)
    else
        box(18,top-362,354,296,ink)
        if not profileField then
            local c=currentCurrency()
            -- Język zawsze w tym samym miejscu i zawsze z angielskim słowem „Language”.
            K.languageButton(18,top-421,172,function()
                leaveProfile()
                picker="lang"
            end)
            centeredButton(200,top-421,172,"Ustawienia",settingsShade,function() leaveProfile() screen="Ustawienia" end)
            local buttons={
                {"Tryb: Pracodawca",function()
                    leaveProfile()
                    -- T: przed pierwszym wejściem okno o 7 dniach za darmo.
                    if LOVE_LICENSE and LOVE_LICENSE.empStarted and not LOVE_LICENSE.empStarted() then
                        K.empTrialAsk=true
                        return
                    end
                    if K.empData().company:find("%S") then K.switchRole("employer")
                    else welcome,screen="employer","Witaj" end
                end},
                {"O aplikacji",function()
                    leaveProfile()
                    K.aboutOpen=true
                end},
            }
            for i,b in ipairs(buttons) do
                centeredButton(18+((i-1)%2)*182,top-472-math.floor((i-1)/2)*51,172,b[1],b[3] or settingsShade,b[2])
            end
            -- Android (LÖVE): okres próbny i zakup pełnej wersji.
            K.drawLicenseRow(top-625,leaveProfile)
            centeredButton(18,K.footerY(),354,"Wróć",card,K.goHome)
        end
    end
    for i,key in ipairs({"first","last"}) do
        local y=top-151-(i-1)*85
        local focused=profileField==key
        label(i==1 and "Imię" or "Nazwisko",34,y+52,13,muted,true)
        local value=profileDraft[key]
        local hint=i==1 and "Wpisz imię" or "Wpisz nazwisko"
        K.textArea(32,y,326,44,value,hint,focused,{single=true})
        target(32,y,326,44,function()
            readProfileField()
            profileField=key
            keyboard.show()
            keyboard.text=profileDraft[key]
        end)
    end
    local tooLong=false
    for _,key in ipairs({"first","last"}) do
        local _,n=profileDraft[key]:gsub(characterPattern,"")
        if n>40 then tooLong=true end
    end
    local missing=not profileDraft.first:find("%S") or not profileDraft.last:find("%S")
    local hint=missing and "Podaj imię i nazwisko." or "Dane pojawią się na pulpicie i w PDF."
    label(tooLong and "Maksymalnie 40 znaków w każdym polu." or hint,34,top-265,12,tooLong and orange or muted)
    centeredButton(32,top-340,108,welcome and "Wróć" or "Anuluj",card,function()
        if welcome then
            leaveProfile()
            welcome="role"
        elseif K.profileChanged() then
            K.askLeave(K.saveProfile,leaveProfile,function() screen="Pulpit" end)
        else
            leaveProfile()
            screen="Pulpit"
        end
    end)
    centeredButton(150,top-340,208,welcome and "Rozpocznij" or "Zapisz profil",(missing or tooLong) and card or blue,function()
        if K.saveProfile() then screen="Pulpit" end
    end)
end

local function drawWelcome(top)
    if welcome=="driver" then drawProfile(top) return end
    if welcome=="employer" then K.drawEmployerWelcome(top) return end
    if welcome=="langList" then
        if entryIcons.logo then
            style.spriteMode(CENTER)
            sprite(entryIcons.logo,195,top-30,52*239/69,52)
        end
        drawChoices("Language",languageChoices(function() K.langChosen=true welcome=K.langBack or "lang" end),2,top-70,true)
        return
    end
    if welcome=="lang" then return K.drawWelcomeLang(top) end
    if welcome=="info" then return K.drawWelcomeInfo(top) end
    K.drawWelcomeRole(top)
end

local report
local periods={"Od – do","Miesięczne","Kwartalne","Roczne"}

local function periodBounds(mode,date)
    local t=os.date("*t",date)
    local span=({1,1,3,12})[mode]
    local m=1+math.floor((t.month-1)/span)*span
    local title=T(months[m]).." "..t.year
    if mode==3 then title=TF("%s kwartał %d",({"I","II","III","IV"})[1+(m-1)/3],t.year)
    elseif mode==4 then title=tostring(t.year) end
    return noon(t.year,m,1),noon(t.year,m+span,0),title
end

local function aggregate(first,last,today)
    local result={start=first,finish=last,summary=true,days=0,earned=0,trips=0,paid=0,unpaid=0,rows={}}
    for _,kind in ipairs(allKinds) do result[kind.key]={} end
    local function include(trip)
        local a,b=math.max(first,trip.start),math.min(last,trip.finish or today,today)
        if a>b then return end
        local n,pay,bb=tripTotals(trip,b)
        local t=os.date("*t",a)
        local prev,prior,bp=tripTotals(trip,noon(t.year,t.month,t.day-1))
        result.base=(result.base or 0)+bb-bp
        local net=pay-prior
        local sums={}
        result.days=result.days+n-prev
        result.earned=result.earned+net
        result.trips=result.trips+1
        for _,kind in ipairs(allKinds) do
            local entries=result[kind.key]
            for _,entry in ipairs(trip[kind.key] or {}) do
                if entry.date>=a and entry.date<=b then
                    entries[#entries+1]=entry
                    if K.inSettle(entry) then
                        sums[kind.key]=(sums[kind.key] or 0)+entry.amount
                        net=net+K.paySign(kind)*entry.amount
                    end
                end
            end
        end
        -- Starsze trasy przechowywały jeden bonus bez daty.
        if a==trip.start and (trip.bonus or 0)~=0 then
            table.insert(result.bonuses,{date=a,amount=trip.bonus})
            sums.bonuses=(sums.bonuses or 0)+trip.bonus
            net=net+trip.bonus
        end
        local paid=trip.settled and net or 0
        if not trip.settled and (trip.received or 0)>0 then
            -- Rozdział rat według udziału należności w okresie, z zaokrągleniem narastająco.
            local _,earned=tripTotals(trip,trip.finish)
            local total=netPay(trip,earned)
            local before=prior
            if a>trip.start then before=before+(trip.bonus or 0) end
            for _,kind in ipairs(allKinds) do
                for _,entry in ipairs(trip[kind.key] or {}) do
                    if entry.date>=trip.start and entry.date<a and K.inSettle(entry) then
                        before=before+K.paySign(kind)*entry.amount
                    end
                end
            end
            local function share(sum)
                return math.floor(trip.received*(sum/total)+0.5)
            end
            if total>0 then paid=share(before+net)-share(before) end
        end
        result.paid=result.paid+paid
        result.unpaid=result.unpaid+net-paid
        result.rows[#result.rows+1]={trip=trip,a=a,b=b,days=n-prev,earned=pay-prior,base=bb-bp,sums=sums,net=net,paid=paid}
    end
    for _,trip in ipairs(tripHistory) do include(trip) end
    if activeTrip then include(activeTrip) end
    return result
end

local function drawSummary(top)
    local today=todayNoon()
    if not report then
        local first=periodBounds(2,today)
        report={mode=2,anchor=today,first=first,last=today}
    end
    local r=report
    if r.picker then
        local p=r.picker
        box(18,top-482,354,414,ink)
        p.plain=true
        drawMonth(18,top-62,354,p,p.field=="first" and "Data od" or "Data do",function(date)
            r[p.field]=date
            r.picker=nil
        end)
        centeredButton(28,top-467,334,"Anuluj",card,function() r.picker=nil end)
        return
    end
    -- CE: okresy w jednym rzędzie – miejsce na waluty w paragonie.
    local pw=(354-24)/4
    for i,title in ipairs(periods) do
        local mode=i
        centeredButton(18+(i-1)*(pw+8),top-108,pw,title,
            r.mode==i and blue or ink,function() r.mode=mode end)
    end
    top=top+49
    local first,last,title=periodBounds(r.mode,r.anchor)
    if r.mode==1 then
        first,last,title=r.first,r.last,"Zakres własny"
        for i,field in ipairs({"first","last"}) do
            local key=field
            local date=r[key]
            centeredButton(18+(i-1)*181,top-213,173,(i==1 and T("Od") or T("Do")).."  "..os.date("%d.%m.%Y",date),card,function()
                local t=os.date("*t",date)
                r.picker={year=t.year,month=t.month,selected=date,field=key}
            end)
        end
    else
        box(18,top-213,354,43,ink)
        style.font("HelveticaNeue-Bold")
        style.fontSize(16)
        label(title,195-textSize(title)/2,top-201,16,white,true)
        for _,dir in ipairs({-1,1}) do
            local step=dir
            centeredButton(dir<0 and 18 or 325,top-213,47,dir<0 and "‹" or "›",card,function()
                local t=os.date("*t",first)
                r.anchor=noon(t.year,t.month+step*({1,1,3,12})[r.mode],1)
            end)
        end
    end
    if first>last then
        label("Data końcowa jest wcześniejsza niż początek.",22,top-258,14,white,true)
        return
    end
    if first~=r.a or last~=r.b or today~=r.today then
        r.data=aggregate(first,last,today)
        r.a,r.b,r.today=first,last,today
    end
    local data=r.data
    data.period=title
    drawReceipt(18,top-225,354,data,false)
    local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
    centeredButton(114,footer,136,"Eksportuj PDF",blue,function() exportReceipt(data) end)
    centeredButton(258,footer,114,"CSV / Excel",green,function() K.exportCSV(data) end)
    centeredButton(18,footer,88,"Wróć",card,function()
        local back=K.summaryBack
        K.summaryBack=nil
        if back=="Raporty" then K.leaveDriver("Raporty") else screen="Pulpit" end
    end)
end

-- CSV dla Excela: po jednej trasie w wierszu, kwoty bez symbolu waluty.
function K.exportCSV(data)
    local english=LANG=="en"
    local sep=english and "," or ";"
    local function amount(cents)
        local text=string.format("%.2f",(cents or 0)/100)
        if not english then text=(text:gsub("%.",",")) end
        return text
    end
    local function cell(value)
        value=tostring(value or "")
        if value:find('[";,\n]') then value='"'..value:gsub('"','""')..'"' end
        return value
    end
    local header={"Start","Koniec","Dni w trasie","Rejestracja","Stawka dzienna","Podstawa","Dniówki","Bonusy","Potrącenia","Suma zarobiona","Zaliczki","Koszty do zwrotu","Twój koszt","Do wypłaty","Status"}
    local lines={}
    local row={}
    for i,h in ipairs(header) do row[i]=cell(T(h)) end
    lines[1]=table.concat(row,sep)
    for _,r in ipairs(data.rows or {}) do
        local s=r.sums
        local status=r.trip.finish and T(paymentStatus(r.trip)) or T("W trasie")
        lines[#lines+1]=table.concat({
            os.date("%d.%m.%Y",r.a),os.date("%d.%m.%Y",r.b),tostring(r.days),cell(K.tripRegs(r.trip)),
            amount(r.trip.rate),amount(r.base or 0),amount(r.earned-(r.base or 0)),amount(s.bonuses),amount(s.extrasMinus),
            amount(r.earned+(s.bonuses or 0)-(s.extrasMinus or 0)),amount(s.advances),amount(s.extrasPlus),
            amount(s.costsOwn),amount(r.net),cell(status)},sep)
    end
    lines[#lines+1]=table.concat({cell(T("Razem")),"",tostring(data.days),"","",amount(data.base or 0),amount(data.earned-(data.base or 0)),
        amount(entryTotal(data,"bonuses")),amount(entryTotal(data,"extrasMinus")),amount(K.earnedTotal(data,data.earned)),
        amount(entryTotal(data,"advances")),amount(entryTotal(data,"extrasPlus")),amount(entryTotal(data,"costsOwn")),
        amount(data.paid+data.unpaid),""},sep)
    local name=T("Podsumowanie").."_"..receiptFilename(data,data.finish):gsub("%.pdf$",".csv")
    K.shareData(name,function() return "\239\187\191"..table.concat(lines,"\r\n").."\r\n" end,"text/csv")
end

-- „Wypłacono…”: dzień wypłaty trasy.
function K.drawPaidDate(x,top,w)
    local p=K.paid
    p.cal.plain=true
    drawMonth(x,top,w,p.cal,"Kiedy wypłacono?",function(date) p.cal.selected=date end)
    local date=p.cal.selected
    label(date and TF("Wypłacono %s",os.date("%d.%m.%Y",date)) or T("Wybierz dzień"),x+14,top-372,14,lime,true)
    local half=(w-30)/2
    centeredButton(x+10,K.flowBottom+12,half,"Anuluj",card,function() flow,K.paid=nil,nil end)
    centeredButton(x+20+half,K.flowBottom+12,half,"Zapisz",date and green or card,function()
        if not date then return end
        p.trip.settled,p.trip.received,p.trip.paidDate=true,nil,date
        persistTrips()
        flow,K.paid=nil,nil
    end)
end
K.wideFlows.paidDate=function(x,top,w) K.drawPaidDate(x,top,w) end

-- Kalendarz systemowy zapisuje wydarzenie dopiero po potwierdzeniu przez użytkownika.
local calendarSession
local function calendarReminder(item)
    local function failed(reason)
        calendarSession=nil
        viewer.alert(T("Notatka jest zapisana. Nie udało się otworzyć Kalendarza.").." "..tostring(reason),"Przypomnienie")
    end
    if LOVE_BRIDGE then
        -- Android (LÖVE): ekran nowego wydarzenia w aplikacji Kalendarz.
        local t=os.date("*t",item.date)
        local start=os.time{year=t.year,month=t.month,day=t.day,hour=9,min=0,sec=0}
        if item.date==todayNoon() then start=math.max(start,(math.floor(os.time()/900)+1)*900) end
        calendarSession={}
        LOVE_BRIDGE.calendar({
            title="KierO · "..(item.title and item.title~="" and item.title or item.body:match("^[^\n]+") or ""),
            notes=item.body,start=start,finish=start+900
        },function(saved,reason)
            calendarSession=nil
            if saved then
                item.calendar=true
                saveMemos()
            elseif reason then
                failed(reason)
            end
        end)
        return
    end
    if not objc or not objc.async then failed("Brak obsługi iOS.") return end
    objc.async(function()
        local ok,reason=pcall(function()
            for _,name in ipairs({"EventKit","EventKitUI"}) do
                local bundle=objc.NSBundle:bundleWithPath_("/System/Library/Frameworks/"..name..".framework")
                if bundle then pcall(function() bundle:load_() end) end
            end
            local store=objc.EKEventStore()
            local editor=objc.EKEventEditViewController()
            local event=objc.EKEvent:eventWithEventStore_(store)
            local t=os.date("*t",item.date)
            local start=os.time{year=t.year,month=t.month,day=t.day,hour=9,min=0,sec=0}
            if item.date==todayNoon() then start=math.max(start,(math.floor(os.time()/900)+1)*900) end
            event.title="KierO · "..(item.title and item.title~="" and item.title or item.body:match("^[^\n]+") or "")
            event.notes=item.body
            event.startDate=objc.NSDate:dateWithTimeIntervalSince1970_(start)
            event.endDate=objc.NSDate:dateWithTimeIntervalSince1970_(start+900)
            event:addAlarm_(objc.EKAlarm:alarmWithRelativeOffset_(0))
            local Delegate=objc.delegate("EKEventEditViewDelegate")
            function Delegate:eventEditViewController_didCompleteWithAction_(objController,intAction)
                objc.async(function()
                    objController:dismissViewControllerAnimated_completion_(true,nil)
                    calendarSession=nil
                    if intAction==1 then
                        item.calendar=true
                        saveMemos()
                    end
                end)
            end
            calendarSession={delegate=Delegate(),store=store,editor=editor}
            editor.eventStore=store
            editor.event=event
            editor.editViewDelegate=calendarSession.delegate
            objc.viewer:presentViewController_animated_completion_(editor,true,nil)
        end)
        if not ok then failed(reason) end
    end)
end

local function memoPicker(mode,date)
    local t=os.date("*t",date)
    local marked={}
    for _,item in ipairs(memos) do marked[item.date]=true end
    memo.picker={year=t.year,month=t.month,selected=date,mode=mode,memoDates=marked}
    memo.scroll.drag=nil
end
K.calendarReminder=calendarReminder

local function memoLines(body,width)
    style.font("HelveticaNeue")
    style.fontSize(14)
    local lines={}
    for para in (body.."\n"):gmatch("(.-)\n") do
        local line=""
        for ch in para:gmatch(characterPattern) do
            if textSize(line..ch)>width then
                -- Łamanie po ostatniej spacji, słowo przechodzi w całości do nowej linii.
                local head,tail=line:match("^(.*%S)%s+(%S*)$")
                if head and ch~=" " then lines[#lines+1]=head line=tail
                else lines[#lines+1]=line line="" end
                if ch==" " and line=="" then ch="" end
            end
            line=line..ch
        end
        lines[#lines+1]=line
    end
    return lines
end
-- CX: pole tekstowe z „czuciem”: aktywne = niebieska ramka i migający kursor na końcu tekstu,
-- puste – szara podpowiedź; opt.single – jedna linia (widać koniec tekstu).
function K.textArea(x,y,w,h,txt,placeholder,active,opt)
    opt=opt or {}
    txt=txt or ""
    if active~=false then
        box(x,y,w,h,{64,156,255},10)
        box(x+2,y+2,w-4,h-4,{22,42,76},8)
    else
        box(x,y,w,h,card,10)
    end
    local size=opt.size or 14
    local color=opt.color or white
    local empty=txt==""
    local lines
    if opt.single then lines={K.tailText(txt,w-34,size)}
    else lines=memoLines(txt,w-28) end
    local lh=size+5
    local maxN=math.max(1,math.floor((h-12)/lh))
    local first=math.max(1,#lines-maxN+1)
    local ty=opt.single and (y+h/2-size*0.62) or (y+h-8-lh)
    local cx,cy=x+14,ty
    if empty then
        label(T(placeholder or ""),x+(active~=false and 22 or 14),ty,size,muted)
    else
        for k=first,#lines do
            local ly=ty-(k-first)*lh
            local lw=label(lines[k],x+14,ly,size,color)
            cx,cy=x+14+lw,ly
        end
    end
    if active~=false and (K.now and K.now() or os.clock())%1<0.55 then
        style.fill(120,190,255)
        rect(empty and x+14 or cx+2,cy-2,2,size+6)
    end
end

-- Formularz notatki: zamknięcie, wykrycie zmian i zapis (też z pytania Odrzuć / Zapisz / Wróć).
-- Okno po zapisie nowej notatki: dodać do listy „Przed wyjazdem”?
function K.remIds()
    local v=storage.project["kiero-remind"]
    return type(v)=="table" and v or {}
end
function K.setRemIds(v)
    storage.project["kiero-remind"]=v
    storage.project:flush()
end
-- Okno po zapisie nowej notatki (kierowca): kiedy ją pokazać? (można zaznaczyć kilka)
function K.drawBeforeAsk(top)
    hits={}
    local st=K.noteAsk
    if not st or st.id~=K.beforeAsk then
        local t=os.date("*t",todayNoon()+86400)
        st={id=K.beforeAsk,cal={year=t.year,month=t.month,selected=noon(t.year,t.month,t.day),plain=true}}
        K.noteAsk=st
    end
    local function no() K.beforeAsk,K.noteAsk=nil,nil end
    K.overlayBegin()
    style.fill(0,0,0,155)
    rect(0,0,390,designHeight)
    local h=st.day and 650 or 330
    local py=math.max(20,top-40-h)
    local ty=py+h
    box(18,py,354,h,ink)
    label("Przypomnienie",34,ty-38,19,white,true)
    K.noticeBox(30,ty-50,330,T("Kiedy pokazać tę notatkę? Możesz zaznaczyć kilka."))
    local y=ty-106
    local opts={{"before","Przed nową trasą"},{"launch","Po następnym uruchomieniu"},{"day","Danego dnia"}}
    for _,o in ipairs(opts) do
        local key=o[1]
        K.checkCircle(42,y-22,st[key])
        local name=T(o[2])
        if key=="day" and st.day then name=name.." · "..os.date("%d.%m.%Y",st.cal.selected) end
        fitLabel(name,62,y-29,15,white,true,290)
        target(30,y-44,330,44,function() st[key]=not st[key] st.err=nil end)
        y=y-48
    end
    if st.day then
        drawMonth(26,y+40,338,st.cal,"",function(date) st.cal.selected=date st.err=nil end)
        y=y-(st.cal.yearPick and 330 or 290)
    end
    if st.err then label(st.err,34,py+66,13,{255,120,120},true) end
    local half=(330-10)/2
    centeredButton(30,py+15,half,"Pomiń",card,no)
    local any=st.before or st.launch or st.day
    centeredButton(40+half,py+15,half,"Zapisz",any and blue or card,function()
        if not any then no() return end
        if st.day and st.cal.selected<todayNoon() then st.err=T("Wybierz dzisiaj lub późniejszy dzień.") return end
        local id=st.id
        if st.before then
            local ids=K.beforeIds()
            local has=false
            for _,v in ipairs(ids) do if v==id then has=true end end
            if not has then ids[#ids+1]=id end
            K.setBefore(ids)
            K.alertCheck("notes")
        end
        if st.launch or st.day then
            local list=K.remIds()
            if st.launch then list[#list+1]={id=id} end
            if st.day then list[#list+1]={id=id,at=st.cal.selected} end
            K.setRemIds(list)
            K.alertCheck("notes")
        end
        no()
        K.toast={text="✓ Zapisano przypomnienie"}
    end)
    K.overlayEnd(no)
end
-- Przy uruchomieniu (kierowca): notatki „po następnym uruchomieniu” i „danego dnia” (gdy dzień nadszedł).
function K.openDriverRemind()
    flow=nil
    local byId={}
    for _,item in ipairs(memos) do if item.id then byId[item.id]=item end end
    local today=todayNoon()
    local list,seen,keep={},{},{}
    for _,e in ipairs(K.remIds()) do
        local item=byId[e.id]
        if item then
            keep[#keep+1]=e
            if (not e.at or e.at<=today) and not seen[e.id] then seen[e.id]=true list[#list+1]=item end
        end
    end
    if #keep~=#K.remIds() then K.setRemIds(keep) end
    if #list==0 then return end
    K.firmRem={list=list,sel=#list==1 and list[1] or nil,scroll={offset=0},driver=true}
    flow="firmRemind"
end
-- ===== BO: blokada PIN (tylko w aplikacji, bez internetu) =====
function K.pinData()
    local v=storage.project["kiero-pin"]
    return type(v)=="table" and v or nil
end
function K.pinOn() return K.pinData()~=nil end
function K.pinHash(pin,salt)
    local s=salt..":"..pin
    local h=5381
    for _=1,400 do
        for i=1,#s do h=(h*33+s:byte(i))%4294967291 end
    end
    return string.format("%d",h)
end
function K.pinButton(x,y,w,before)
    local on=K.pinOn()
    centeredButton(x,y,w,on and "Wyłącz PIN" or "Włącz PIN",on and settingsShade or blue,function()
        if before then before() end
        if keyboard then pcall(keyboard.hide) end
        K.pinEntry,K.pinErr="",nil
        K.pinMode=on and "off" or "set1"
    end)
end
-- CA: alerty przy uruchomieniu (WŁ/WYŁ) – domyślnie wszystkie włączone.
function K.alertData()
    local d=storage.project["kiero-alerts"]
    return type(d)=="table" and d or {}
end
function K.alertOn(kind) return K.alertData()[kind]~=false end
function K.setAlert(kind,on)
    local d=K.alertData()
    d[kind]=on and nil or false
    storage.project["kiero-alerts"]=d
    storage.project:flush()
end
function K.alertList()
    if K.isEmployer() then
        return {{"cards","Karty paliwowe"},{"cars","Przeglądy aut floty"},{"notes","Przypomnienia firmy"}}
    end
    return {{"docs","Dokumenty kierowcy"},{"cars","Przegląd auta"},{"rests","24/45 – pauzy tygodniowe"},{"notes","Przypomnienia z notatek"}}
end
-- Wpis, którego dotyczy wyłączony alert → pytanie, czy go włączyć.
function K.alertCheck(kind)
    if K.alertOn(kind) then return end
    for _,a in ipairs(K.alertList()) do
        if a[1]==kind then K.alertAsk={kind=kind,title=a[2]} return end
    end
end
function K.drawAlertAsk(top)
    hits={}
    local a=K.alertAsk
    style.fill(0,0,0,170) rect(0,0,390,designHeight)
    target(0,0,390,designHeight,function() end)
    local h=330
    local y0=(designHeight-h)/2
    K.alertFrame(15,y0-3,360,h+6,16,"soon")
    box(18,y0,354,h,ink,14)
    local cx=195
    local function center(t,y,size,color,bold)
        style.font(bold and "HelveticaNeue-Bold" or "HelveticaNeue") style.fontSize(size)
        local w=textSize(t)
        if w>330 then fitLabel(t,30,y,size,color,bold,330) else label(t,cx-w/2,y,size,color,bold) end
    end
    center(K.upperText(T("Uwaga!")),y0+h-46,24,yellow,true)
    center(T("Masz wyłączone powiadomienia:"),y0+h-86,15,white,false)
    center(T(a.title),y0+h-112,17,orange,true)
    center(T("Ten wpis nie pokaże się przy uruchomieniu."),y0+h-146,13,muted,false)
    center(T("Włączyć powiadomienia?"),y0+h-180,16,white,true)
    centeredButton(28,y0+68,334,"Włącz",blue,function() K.setAlert(a.kind,true) K.alertAsk=nil K.toast={text="✓ Powiadomienia włączone"} end)
    centeredButton(28,y0+14,334,"Zostaw wyłączone",card,function() K.alertAsk=nil end)
end
function K.drawSettings(top)
    K.flowX,K.flowW=18,354
    local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
    centeredButton(18,footer,354,"Wróć",card,function() screen="Profil" end)
    local y=top-60
    local function head(t) label(t,22,y-16,12,muted,true) y=y-26 end
    head("OGÓLNE")
    local c=currentCurrency()
    local half=172
    centeredButton(18,y-43,half,T("Waluta").." · "..(c.symbol==c.code and c.code or c.code.." "..c.symbol),settingsShade,function() picker="currency" end)
    if K.isEmployer() then
        centeredButton(200,y-43,half,"Kopia zapasowa",settingsShade,function() K.openBackup() end)
        y=y-51
    else
        centeredButton(200,y-43,half,"Lista kontrolna",settingsShade,function() K.openChecklistEditor() end)
        centeredButton(18,y-94,half,"Kopia zapasowa",settingsShade,function() K.openBackup() end)
        y=y-102
    end
    y=y-8
    head("ALERTY PRZY URUCHOMIENIU")
    for _,a in ipairs(K.alertList()) do
        local on=K.alertOn(a[1])
        box(18,y-42,354,42,ink,10)
        fitLabel(a[2],32,y-28,14,white,true,236)
        box(290,y-34,70,26,on and green or card,13)
        style.font("HelveticaNeue-Bold") style.fontSize(13)
        local t=T(on and "WŁ" or "WYŁ")
        label(t,325-textSize(t)/2,y-27,13,white,true)
        local kind=a[1]
        target(18,y-42,354,42,function() K.setAlert(kind,not on) end)
        y=y-48
    end
    y=y-8
    head("BEZPIECZEŃSTWO")
    if K.pinOn() then
        centeredButton(18,y-43,half,"Zmień PIN",settingsShade,function()
            if keyboard then pcall(keyboard.hide) end
            K.pinEntry,K.pinErr,K.pinMode="",nil,"change"
        end)
        K.pinButton(200,y-43,half)
    else
        K.pinButton(18,y-43,354)
    end
    y=y-51
    if y-51>footer+52 then
        centeredButton(18,footer+52,354,"Resetuj",{187,35,57},function() K.openReset() end)
    end
end
function K.pinDigit(d)
    if K.pinWait and os.time()<K.pinWait then return end
    if d=="del" then K.pinEntry=K.pinEntry:sub(1,-2) return end
    if #K.pinEntry>=4 then return end
    K.pinEntry=K.pinEntry..d
    K.pinErr=nil
    if #K.pinEntry<4 then return end
    local mode,e=K.pinMode,K.pinEntry
    K.pinEntry=""
    if mode=="set1" then
        K.pinFirst,K.pinMode=e,"set2"
    elseif mode=="set2" then
        if e==K.pinFirst then
            local salt=tostring(os.time())..tostring(math.random(100000,999999))
            storage.project["kiero-pin"]={salt=salt,hash=K.pinHash(e,salt)}
            storage.project:flush()
            K.pinMode,K.pinFirst=nil,nil
            K.toast={text="✓ PIN włączony"}
        else
            K.pinMode,K.pinFirst,K.pinErr="set1",nil,"PIN-y się różnią – spróbuj jeszcze raz."
        end
    else
        local d=K.pinData()
        if d and K.pinHash(e,d.salt)==d.hash then
            K.pinFails=0
            if mode=="off" then
                storage.project["kiero-pin"]=nil
                storage.project:flush()
                K.toast={text="PIN wyłączony"}
            end
            K.pinMode=nil
            if mode=="change" then K.pinEntry,K.pinMode="","set1" end
        else
            K.pinFails=(K.pinFails or 0)+1
            K.pinErr="Zły PIN."
            if K.pinFails>=5 then K.pinFails=0 K.pinWait=os.time()+30 end
        end
    end
end
function K.drawPin(top)
    hits={}
    K.pinEntry=K.pinEntry or ""
    style.fill(117,54,211)
    rect(0,0,390,designHeight)
    local bh=math.min(designHeight-80,620)
    local by=(designHeight-bh)/2
    local ty=by+bh
    box(26,by,338,bh,ink,22)
    K.welcomeLogo(ty-52)
    local mode=K.pinMode
    local function center(t,y,size,c,bold)
        style.font(bold and "HelveticaNeue-Bold" or "HelveticaNeue") style.fontSize(size)
        local tt=T(t)
        local w=textSize(tt)
        if w>300 then fitLabel(t,45,y,size,c,bold,300) else label(t,195-w/2,y,size,c,bold) end
    end
    if mode=="forgot" or mode=="forgot2" then
        center(mode=="forgot" and "Nie pamiętasz PIN-u?" or "Na pewno?",ty-130,22,white,true)
        local y=ty-170
        local msg=mode=="forgot" and "Bez PIN-u można tylko zresetować aplikację: zostaną usunięte wszystkie dane (trasy, notatki, pauzy, auta) i PIN. Zakup pełnej wersji zostaje."
            or "Wszystkie dane zostaną usunięte na zawsze."
        for _,line in ipairs(K.wrapText(T(msg),290,15,8)) do
            label(line,50,y,15,mode=="forgot2" and {255,120,120} or white,mode=="forgot2") y=y-22
        end
        centeredButton(40,by+70,310,mode=="forgot" and "Usuń wszystko i zacznij od nowa" or "Usuń wszystko",{187,35,57},function()
            if mode=="forgot" then K.pinMode="forgot2" return end
            K.pinMode,K.pinBooted=nil,true
            K.resetAll()
        end)
        centeredButton(40,by+18,310,"Wróć",card,function() K.pinMode="unlock" end)
        return
    end
    local title,sub
    if mode=="set1" then title,sub="Ustaw PIN","Wpisz 4 cyfry"
    elseif mode=="set2" then title,sub="Powtórz PIN","Wpisz ten sam PIN jeszcze raz"
    elseif mode=="off" then title,sub="Wpisz PIN","Aby wyłączyć blokadę"
    elseif mode=="change" then title,sub="Wpisz obecny PIN","Aby ustawić nowy"
    else title,sub="Wpisz PIN","KierO jest zablokowane" end
    center(title,ty-118,24,white,true)
    center(sub,ty-146,14,muted)
    local cy=ty-186
    for i=1,4 do
        local cx=195+(i-2.5)*44
        if i<=#K.pinEntry then dot(cx,cy,white,20) else dot(cx,cy,white,20) dot(cx,cy,ink,15) end
    end
    local errText=K.pinErr and T(K.pinErr)
    if K.pinWait and os.time()<K.pinWait then errText=TF("Za dużo prób – spróbuj za %d s",K.pinWait-os.time()) end
    if errText then
        style.font("HelveticaNeue-Bold") style.fontSize(13)
        label(errText,195-textSize(errText)/2,cy-34,13,{255,120,120},true)
    end
    local keys={"1","2","3","4","5","6","7","8","9","","0","del"}
    local kw,kh,g=84,54,14
    local kx=195-(3*kw+2*g)/2
    local ky=cy-56
    for i,k in ipairs(keys) do
        local x=kx+((i-1)%3)*(kw+g)
        local y=ky-math.floor((i-1)/3)*(kh+g)-kh
        if k=="del" then
            box(x,y,kw,kh,ink,14)
            K.strokeLine(x+kw/2-12,y+kh/2,x+kw/2+12,y+kh/2,2.6,muted)
            K.strokeLine(x+kw/2-12,y+kh/2,x+kw/2-4,y+kh/2+8,2.6,muted)
            K.strokeLine(x+kw/2-12,y+kh/2,x+kw/2-4,y+kh/2-8,2.6,muted)
            target(x,y,kw,kh,function() K.pinDigit("del") end)
        elseif k~="" then
            box(x,y,kw,kh,card,14)
            style.font("HelveticaNeue-Bold") style.fontSize(26)
            label(k,x+kw/2-textSize(k)/2,y+kh/2-13,26,white,true)
            local d=k
            target(x,y,kw,kh,function() K.pinDigit(d) end)
        end
    end
    if mode=="unlock" then
        style.font("HelveticaNeue-Bold") style.fontSize(14)
        local t=T("Nie pamiętam PIN-u")
        label(t,195-textSize(t)/2,by+30,14,muted,true)
        target(40,by+12,310,44,function() K.pinMode,K.pinEntry,K.pinErr="forgot","",nil end)
    else
        centeredButton(40,by+18,310,"Anuluj",card,function() K.pinMode,K.pinEntry,K.pinErr,K.pinFirst=nil,"",nil,nil end)
    end
end
-- AX: wersja aplikacji (plik version.txt dokładany przy budowaniu).
K.authorEmail="crebeam33@gmail.com"
K.privacyURL="https://giloo33.github.io/Tommytv/kiero-privacy.html"
function K.appVersion()
    if K.versionText==nil then
        K.versionText=""
        if love and love.filesystem and love.filesystem.getInfo("version.txt") then
            K.versionText=(love.filesystem.read("version.txt") or ""):match("^%s*(.-)%s*$")
        end
    end
    return K.versionText
end
-- Okno „O aplikacji”: wszystko WIELKIMI, wyśrodkowane.
function K.drawAbout(top)
    hits={}
    local function close() K.aboutOpen=nil end
    K.overlayBegin()
    style.fill(0,0,0,155)
    rect(0,0,390,designHeight)
    local py=top-560
    box(18,py,354,500,ink)
    K.welcomeLogo(py+450)
    local function center(text,y,size,c,bold)
        style.font(bold and "HelveticaNeue-Bold" or "HelveticaNeue") style.fontSize(size)
        local w=textSize(text)
        if w>326 then fitLabel(text,32,y,size,c,bold,326) else label(text,195-w/2,y,size,c,bold) end
    end
    local v=K.appVersion()
    center(K.upperText(T("Wersja"))..(v~="" and " "..v or " 1.0"),py+398,14,muted,true)
    local lines=K.wrapText(K.upperText(T("Aplikacja stworzona przez kierowcę dla kierowców.")),310,15,3)
    for i,l in ipairs(lines) do center(l,py+366-(i-1)*21,15,white,true) end
    local by=py+250
    box(36,by,318,70,blue,14)
    center("KREATYWNY TOMEK GAMES",by+36,20,white,true)
    center("© 2026",by+12,13,white,true)
    center(K.upperText(T("Kontakt i zgłaszanie błędów:")),py+212,12,muted,true)
    center(K.authorEmail,py+188,16,white,true)
    target(36,py+176,318,36,function()
        if love and love.system then pcall(love.system.openURL,"mailto:"..K.authorEmail) end
    end)
    local dl=K.wrapText(K.upperText(T("Twoje dane są zapisane tylko w tym telefonie.")),310,12,2)
    for i,l in ipairs(dl) do center(l,py+150-(i-1)*17,12,muted,true) end
    -- AY: polityka prywatności (strona w przeglądarce).
    centeredButton(36,py+70,318,"Polityka prywatności",settingsShade,function()
        if love and love.system then pcall(love.system.openURL,K.privacyURL) end
    end)
    centeredButton(36,py+18,318,"Wróć",card,close)
    K.overlayEnd(close)
end
-- AS: przypomnienia notatek firmy (pokazywane przy uruchomieniu w trybie pracodawcy).
function K.firmRemindIds()
    local ids=storage.project["kiero-firm-remind"]
    return type(ids)=="table" and ids or {}
end
function K.setFirmRemind(ids)
    storage.project["kiero-firm-remind"]=ids
    storage.project:flush()
end
-- ===== iOS: licencja jak love/license.lua (14 dni kierowca, 7 dni pracodawca, zakup jednorazowy) =====
-- Stan w storage.global "kiero-license" (K.resetAll czyści tylko storage.project, więc próba się nie odnawia).
-- Zakupy: KierOStore.swift (StoreKit 2); :snapshot() daje tekst jak billing.txt na Androidzie.
function K.iosLicense()
    local L={ios=true,visible=false,closable=true,codeEntry=false,onSwitch=nil}
    local TRIAL,EMP=14,7
    local store=objc.KierOStore.shared
    local state=storage.global["kiero-license"] or {}
    local bill={status="idle",price="",price2="",seq=-1}
    local mode,clock="driver",0
    local function save() storage.global["kiero-license"]=state storage.global:flush() end
    local function call(f) local ok=pcall(f) return ok end
    local now=os.time()
    if not state.first then state.first=now end
    state.last=math.max(state.last or now,now)
    save()
    call(function() store:start() end)
    local function poll()
        local ok,text=pcall(function() return store:snapshot() end)
        if not ok or type(text)~="string" then return end
        local seq=tonumber(text:match("seq=(%d+)") or "") or 0
        if seq==bill.seq then return end
        bill.seq=seq
        bill.status=text:match("status=([%w_]+)") or bill.status
        bill.price=text:match("\nprice=([^\n]*)") or bill.price
        bill.price2=text:match("price2=([^\n]*)") or bill.price2
        bill.lang=text:match("lang=(%a+)") or bill.lang
        if text:match("owned=1") and not state.owned then state.owned=true save() end
        if text:match("employer=1") and not state.employer then state.employer=true save() end
    end
    function L.setMode(m) mode=(m=="employer") and "employer" or "driver" end
    function L.mode() return mode end
    function L.ownedMode(m)
        m=m or mode
        if m=="employer" then return state.employer==true end
        return state.owned==true or state.employer==true
    end
    function L.owned() return L.ownedMode(mode) end
    function L.empStarted() return state.empFirst~=nil or state.employer==true end
    function L.startEmployer()
        if state.empFirst then return end
        state.empFirst=math.max(os.time(),state.last or 0)
        save()
    end
    function L.daysLeft(m)
        m=m or mode
        local t=math.max(os.time(),state.last or 0)
        if m=="employer" then
            if not state.empFirst then return EMP end
            return math.max(0,EMP-math.floor((t-state.empFirst)/86400))
        end
        return math.max(0,TRIAL-math.floor((t-state.first)/86400))
    end
    function L.expiredMode(m) return not L.ownedMode(m) and L.daysLeft(m)<=0 end
    function L.expired() return L.expiredMode(mode) end
    function L.label()
        local n=L.daysLeft()
        if mode=="employer" then
            if n<=0 then return T("Kup tryb pracodawcy") end
            return TP(n,"Tryb pracodawcy · próba: %d dzień","Tryb pracodawcy · próba: %d dni","Tryb pracodawcy · próba: %d dni")
        end
        if n<=0 then return T("Kup pełną wersję") end
        return TP(n,"Pełna wersja · próba: %d dzień","Pełna wersja · próba: %d dni","Pełna wersja · próba: %d dni")
    end
    local function counter(m)
        if L.ownedMode(m) then return T("kupione") end
        if m=="employer" and not L.empStarted() then return T("nie rozpoczęta") end
        local n=L.daysLeft(m)
        if n<=0 then return T("próba minęła") end
        return TP(n,"%d dzień próby","%d dni próby","%d dni próby")
    end
    function L.counters() return T("Kierowca")..": "..counter("driver"),T("Pracodawca")..": "..counter("employer") end
    function L.splashNote() return nil end
    function L.open(m)
        if m then L.setMode(m) end
        L.visible=true
        L.closable=not L.expired()
        call(function() store:start() end)
    end
    function L.update()
        local t=os.time()
        if t-clock>=1 or bill.status=="buying" then clock=t poll() end
        if t>(state.last or 0)+60 then state.last=t save() end
        if L.owned() then L.visible=false end
        if L.expired() then L.visible=true L.closable=false end
    end
    function L.systemLanguage() if not bill.lang then poll() end return bill.lang end
    function L.price(m) if m=="employer" then return bill.price2 or "" end return bill.price or "" end
    function L.blocking() return L.visible end
    function L.editing() return false end
    function L.buy()
        bill.status="buying"
        if not call(function() store:buy_(mode=="employer" and "employer_version" or "full_version") end) then bill.status="error" end
    end
    function L.restore()
        bill.status="buying"
        if not call(function() store:restore() end) then bill.status="error" end
    end
    function L.statusText()
        local st=bill.status
        if st=="buying" then return T("Łączenie z App Store…")
        elseif st=="pending" then return T("Płatność oczekuje na potwierdzenie.")
        elseif st=="cancel" then return T("Zakup anulowany.")
        elseif st=="error" then return T("Nie udało się. Sprawdź internet i spróbuj ponownie.")
        elseif st=="unavailable" then return T("App Store jest niedostępny. Spróbuj później.")
        elseif st=="notfound" then return T("Nie znaleziono zakupu na tym koncie Apple.")
        end
        return nil
    end
    poll()
    return L
end
-- iOS: ekran zakupu (wygląd jak na Androidzie). Rysowany zamiast aplikacji, gdy L.blocking().
function K.drawPaywall(top)
    local L=LOVE_LICENSE
    hits={}
    local function center(t,y,size,c,bold)
        style.font(bold and "HelveticaNeue-Bold" or "HelveticaNeue") style.fontSize(size)
        label(t,195-textSize(t)/2,y,size,c,bold)
    end
    local function para(t,y,size,c,bold,w)
        local lines=K.wrapText(t,w or 330,size)
        for i,l in ipairs(lines) do center(l,y-(i-1)*size*1.3,size,c,bold) end
        return #lines*size*1.3
    end
    local y=top-70
    if entryIcons.logo then
        style.spriteMode(CENTER)
        sprite(entryIcons.logo,195,y,62*239/69,62)
        y=y-84
    end
    local emp=L.mode()=="employer"
    local expired=L.expired()
    local title=T(expired and (emp and "Okres próbny trybu pracodawcy minął" or "Okres próbny minął")
        or (emp and "Tryb pracodawcy KierO" or "Pełna wersja KierO"))
    y=y-para(title,y,23,white,true)-10
    local body
    if expired then
        body=T("Twoje trasy, rozliczenia, notatki i dokumenty są bezpiecznie zapisane.").." "
            ..T(emp and "Kup tryb pracodawcy, aby dalej z niego korzystać." or "Kup pełną wersję, aby dalej korzystać z KierO.")
    else
        local d=L.daysLeft()
        if emp then body=TP(d,"Masz jeszcze %d dzień trybu pracodawcy za darmo.","Masz jeszcze %d dni trybu pracodawcy za darmo.","Masz jeszcze %d dni trybu pracodawcy za darmo.")
        else body=TP(d,"Masz jeszcze %d dzień pełnej wersji za darmo.","Masz jeszcze %d dni pełnej wersji za darmo.","Masz jeszcze %d dni pełnej wersji za darmo.") end
        body=body.." "..T("Jednorazowy zakup – bez abonamentu, na zawsze.")
    end
    y=y-para(body,y,15,{236,230,255},false,320)-34
    -- Kup
    local pr=L.price(L.mode())
    local t=T(emp and "Kup tryb pracodawcy" or "Kup pełną wersję")..(pr~="" and (" · "..pr) or "")
    box(18,y-54,354,54,blue,12)
    center(t,y-34,17,white,true)
    target(18,y-54,354,54,L.buy)
    y=y-66
    -- Przywróć zakup
    box(18,y-44,354,44,{24,33,50,140},12)
    center(T("Przywróć zakup"),y-28,14,white,true)
    target(18,y-44,354,44,L.restore)
    y=y-62
    local st=L.statusText()
    if st then y=y-para(st,y,13,{255,255,255,205})-10 end
    -- przejście do drugiego trybu, gdy ten jest zablokowany, a drugi działa
    local other=emp and "driver" or "employer"
    if expired and L.onSwitch and not L.expiredMode(other) and (other=="driver" or L.empStarted()) then
        box(18,y-44,354,44,{255,255,255,41},12)
        center(T(emp and "Przejdź do trybu kierowcy" or "Przejdź do trybu pracodawcy"),y-28,14,white,true)
        target(18,y-44,354,44,function() L.visible=false L.onSwitch(other) end)
        y=y-62
    end
    -- Nie teraz (tylko w okresie próbnym)
    if L.closable and not expired then
        local sb=viewer.safeArea and tonumber(viewer.safeArea.bottom) or 0
        local zy=math.max(24,(sb-bottom)/uiScale+24)
        center(T("Nie teraz"),zy+14,15,{255,255,255,217},true)
        target(18,zy,354,44,function() L.visible=false end)
    end
end
-- T: licencja w Profilu – przycisk zakupu bieżącego trybu i oba liczniki pod nim.
function K.drawLicenseRow(y,before)
    local L=LOVE_LICENSE
    if not (L and L.counters) then return end
    -- jeden baton 43 px: u góry zakup bieżącego trybu, pod spodem oba liczniki
    local a,b=L.counters()
    local t=a.."  ·  "..b
    local buy=not L.owned()
    box(18,y,354,43,buy and blue or settingsShade,9)
    local title=buy and L.label() or T("Licencja")
    style.font("HelveticaNeue-Bold") style.fontSize(13)
    label(title,195-textSize(title)/2,y+23,13,white,true)
    style.font("HelveticaNeue") style.fontSize(10.5)
    label(t,195-textSize(t)/2,y+7,10.5,white)
    if buy then
        target(18,y,354,43,function()
            if before then before() end
            L.open()
        end)
    end
end
-- T: pierwsze dotknięcie „Tryb: Pracodawca” – 7 dni za darmo.
function K.drawEmpTrialAsk(top)
    hits={}
    local function no() K.empTrialAsk=nil end
    K.overlayBegin()
    style.fill(0,0,0,155)
    rect(0,0,390,designHeight)
    local py=top-430
    box(18,py,354,196,ink)
    label("Tryb pracodawcy",34,py+160,19,white,true)
    local price=LOVE_LICENSE.price("employer")
    if price=="" then price="19,99 zł" end
    K.noticeBox(30,py+148,330,TF("Dostajesz 7 dni trybu pracodawcy za darmo. Potem tryb zostanie zablokowany – możesz go kupić za %s.",price))
    local half=(330-10)/2
    centeredButton(30,py+15,half,"Wróć",card,no)
    centeredButton(40+half,py+15,half,"Rozpocznij 7 dni",blue,function()
        K.empTrialAsk=nil
        if K.empData().company:find("%S") then K.switchRole("employer")
        else
            LOVE_LICENSE.startEmployer()
            welcome,screen="employer","Witaj"
        end
    end)
    K.overlayEnd(no)
end
function K.drawFirmAsk(top)
    hits={}
    local function no() K.firmAsk=nil end
    K.overlayBegin()
    style.fill(0,0,0,155)
    rect(0,0,390,designHeight)
    local py=top-400
    box(18,py,354,166,ink)
    label("Przypomnienie",34,py+130,19,white,true)
    K.noticeBox(30,py+118,330,T("Przypomnieć tę notatkę przy następnym uruchomieniu?"))
    local half=(330-10)/2
    centeredButton(30,py+15,half,"Nie",card,no)
    centeredButton(40+half,py+15,half,"Tak, przypomnij",blue,function()
        local ids=K.firmRemindIds()
        local has=false
        for _,id in ipairs(ids) do if id==K.firmAsk then has=true end end
        if not has then ids[#ids+1]=K.firmAsk end
        K.setFirmRemind(ids)
        K.firmAsk=nil
        K.toast={text="✓ Przypomnimy przy uruchomieniu"}
        K.alertCheck("notes")
    end)
    K.overlayEnd(no)
end
function K.openFirmRemind()
    flow=nil
    local saved=storage.project["emp-firm-memos"]
    local byId={}
    for _,item in ipairs(type(saved)=="table" and saved or {}) do if item.id then byId[item.id]=item end end
    local list,keep={},{}
    for _,id in ipairs(K.firmRemindIds()) do
        if byId[id] then list[#list+1]=byId[id] keep[#keep+1]=id end
    end
    -- Usunięte notatki znikają też z przypomnień.
    if #keep~=#K.firmRemindIds() then K.setFirmRemind(keep) end
    if #list==0 then return end
    K.firmRem={list=list,sel=#list==1 and list[1] or nil,scroll={offset=0}}
    flow="firmRemind"
end
function K.firmRemDone(item,remove)
    local r=K.firmRem
    for i,it in ipairs(r.list) do if it==item then table.remove(r.list,i) break end end
    if remove and r.driver then
        -- Usuwamy tylko przypomnienia, które już nadeszły (te na późniejszy dzień zostają).
        local today,keep=todayNoon(),{}
        for _,e in ipairs(K.remIds()) do
            if not (e.id==item.id and (not e.at or e.at<=today)) then keep[#keep+1]=e end
        end
        K.setRemIds(keep)
    elseif remove then
        local ids={}
        for _,id in ipairs(K.firmRemindIds()) do if id~=item.id then ids[#ids+1]=id end end
        K.setFirmRemind(ids)
    end
    r.sel=#r.list==1 and r.list[1] or nil
    if #r.list==0 then flow,K.firmRem=nil,nil end
end
function K.drawFirmRemind(x,top,w)
    local r=K.firmRem
    if not r then flow=nil return end
    label("Przypomnienia",x+16,top-40,20,white,true)
    local item=r.sel
    if item then
        label(os.date("%d.%m.%Y",item.date or os.time()),x+16,top-70,13,memoColor(item),true)
        local lines=K.wrapText(item.body or "",w-32,15,16)
        for i,l in ipairs(lines) do label(l,x+16,top-80-i*20,15,white) end
        centeredButton(x+10,K.flowBottom+64,w-20,"Usuń przypomnienie",{187,35,57},function() K.firmRemDone(item,true) end)
        label("Notatka zostaje w Notatkach.",x+16,K.flowBottom+112,11,muted)
        centeredButton(x+10,K.flowBottom+12,w-20,"Ignoruj",card,function() K.firmRemDone(item,false) end)
        return
    end
    label(TP(#r.list,"%d notatka","%d notatki","%d notatek"),x+16,top-64,13,muted,true)
    local high=top-76
    local visible=K.listScroll(r.scroll,#r.list,58,high,K.flowBottom+64)
    for i=1,math.min(visible,#r.list-r.scroll.offset) do
        local it=r.list[r.scroll.offset+i]
        local y=high-i*58
        box(x+10,y+4,w-20,52,card,9)
        dot(x+30,y+30,memoColor(it),12)
        label(os.date("%d.%m",it.date or os.time()),x+44,y+33,13,white,true)
        label(shortenedNote(it.body or "",w-80,13),x+44,y+13,13,muted)
        label("›",x+w-28,y+20,20,white,true)
        target(x+10,y+4,w-20,52,function() r.sel=it end)
    end
    centeredButton(x+10,K.flowBottom+12,w-20,"Ignoruj",card,function() flow,K.firmRem=nil,nil end)
end
K.wideFlows.firmRemind=function(x,top,w) K.drawFirmRemind(x,top,w) end
function K.closeMemoForm()
    local m=memo
    if not m then return end
    if m.typing then keyboard.hide() m.typing=nil end
    m.draft,m.original,m.remind=nil,nil,nil
    if m.onClose then
        local done=m.onClose
        m.onClose=nil
        done()
    elseif m.fromDashboard then screen,memo="Pulpit",nil end
end

function K.memoChanged()
    local m=memo
    if not m or not m.draft then return false end
    local d=m.draft
    if m.typing then d[m.typing]=keyboard.text or d[m.typing] end
    local o=m.original
    if not o then return (d.body..d.title):find("%S")~=nil end
    return d.title~=(o.title or "") or d.body~=(o.body or "") or d.color~=(o.color or "white")
end

function K.saveMemoDraft()
    local m=memo
    local d=m.draft
    if m.typing then
        d[m.typing]=keyboard.text or d[m.typing]
        keyboard.hide()
        m.typing=nil
    end
    d.body=d.body:match("^%s*(.-)%s*$")
    d.title=nil
    if d.body=="" then return false end
    local item=m.original or d
    if m.original then
        item.title,item.body,item.color=nil,d.body,d.color
    else
        table.insert(memos,1,d)
        m.filter=nil
    end
    saveMemos()
    local remind=m.remind
    m.scroll.offset=0
    -- Nowa notatka (kierowca): zapytaj, czy dodać ją do „Przed wyjazdem”.
    if not m.original and not m.onSaved and not K.isEmployer() then K.beforeAsk=K.memoId(item) end
    -- AS: notatka firmy – zapytaj o przypomnienie przy następnym uruchomieniu.
    if not m.original and not m.onSaved and K.isEmployer() and K.driver and K.driver.firm then
        K.firmAsk=K.memoId(item)
        saveMemos()
    end
    if m.onSaved then m.onSaved(item) end
    K.closeMemoForm()
    if remind then calendarReminder(item) end
    return true
end

local function drawMemoPage(top)
    local m=memo
    local y=top-165
    local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
    if m.picker then
        local p=m.picker
        box(18,y-415,354,415,ink)
        p.plain=true
        drawMonth(18,y,354,p,p.mode=="filter" and "Wybierz dzień" or "Data notatki",function(date)
            if p.mode=="filter" then m.filter=date
            else m.draft=memoDraft(date) end
            m.picker=nil
            m.scroll.offset=0
        end)
        centeredButton(28,y-397,334,"Wróć",card,function() m.picker=nil end)
        return
    end
    if m.draft then
        hits={}
        local d=m.draft
        local function finishInput()
            d[m.typing]=keyboard.text or d[m.typing]
            if m.typing=="title" then d.title=d.title:gsub("%s+"," ") end
            keyboard.hide()
            m.typing=nil
        end
        if m.typing then
            local key=m.typing
            d[key]=keyboard.text or d[key]
            box(18,y-198,354,198,ink)
            label(key=="title" and "Tytuł notatki" or "Treść notatki",32,y-34,16,white,true)
            centeredButton(238,y-48,122,"Gotowe",blue,finishInput)
            K.textArea(30,y-184,330,124,d[key],key=="title" and "Wpisz tytuł…" or "Wpisz notatkę…",true,
                {color=key=="title" and memoColor(d) or white})
            return
        end
        local function typeIn(key)
            m.typing=key
            keyboard.show()
            keyboard.text=d[key]
        end
        box(18,y-452,354,452,ink)
        label(os.date("%d.%m.%Y",d.date),32,y-33,16,white,true)
        label(m.original and "Edycja notatki" or "Nowa notatka",230,y-33,13,muted,true)
        label("Kategoria",32,y-68,13,muted,true)
        for i,cat in ipairs(K.memoCategories) do
            local key=cat.color
            K.categoryButton(30+(i-1)*113,y-120,104,42,cat,d.color==key,function() d.color=key end)
        end
        box(30,y-293,330,159,card,9)
        local lines=memoLines(d.body,300)
        if d.body=="" then lines={"Wpisz notatkę…"} end
        for i=1,math.min(7,#lines) do
            label(lines[i]..(i==7 and #lines>7 and "…" or ""),42,y-160-(i-1)*19,14,d.body=="" and muted or white)
        end
        target(30,y-293,330,159,function() typeIn("body") end)
        if m.original and m.original.calendar then
            label("Zmiany dotyczą tylko notatki w KierO.",32,y-338,13,muted)
        else
            centeredButton(30,y-351,330,m.remind and "Przypomnienie w Kalendarzu  ✓" or "Dodaj przypomnienie",m.remind and green or card,function() m.remind=not m.remind end)
            if m.remind then label("Godzinę ustawisz po zapisie w Kalendarzu.",32,y-376,13,muted) end
        end
        centeredButton(30,y-436,134,"Anuluj",card,function()
            if K.memoChanged() then K.askLeave(K.saveMemoDraft,K.closeMemoForm,function() end)
            else K.closeMemoForm() end
        end)
        centeredButton(172,y-436,188,"Zapisz",d.body:find("%S") and blue or card,K.saveMemoDraft)
        return
    end
    local scroll=m.scroll
    if m.item then
        local item=m.item
        if m.confirm then
            hits={}
            box(18,y-233,354,233,ink)
            label("Usunąć tę notatkę?",34,y-38,19,white,true)
            label(os.date("%d.%m.%Y",item.date),34,y-68,14,muted,true)
            label(shortenedNote(item.title and item.title~="" and item.title or item.body,310),34,y-99,13,white)
            label(item.calendar and "Wydarzenie w Kalendarzu pozostanie." or "Tej operacji nie można cofnąć.",34,y-143,13,orange)
            centeredButton(32,y-212,158,"Anuluj",card,function() m.confirm=nil end)
            centeredButton(200,y-212,158,"Usuń",deleteRed,function()
                for i,entry in ipairs(memos) do
                    if entry==item then
                        table.remove(memos,i)
                        saveMemos()
                        break
                    end
                end
                m.confirm,m.item=nil,nil
                scroll.offset=m.saved
            end)
            return
        end
        local lines=memoLines(item.body,316)
        box(18,footer+110,354,y-footer-110,ink)
        label(os.date("%d.%m.%Y",item.date),34,y-34,16,white,true)
        label(item.done and "Załatwione" or "Do zrobienia",244,y-33,13,item.done and credit or lime,true)
        local hasTitle=item.title and item.title~=""
        if hasTitle then label(shortenedNote(item.title,315),34,y-62,13,memoColor(item)) end
        scroll.high,scroll.low,scroll.step=y-(hasTitle and 74 or 50),footer+232,22
        centeredButton(30,footer+174,330,"Edytuj notatkę",blue,function()
            m.original=item
            m.draft=memoDraft(item.date,item)
        end)
        local visible=math.floor((scroll.high-scroll.low)/22)
        scroll.limit=math.max(0,#lines-visible)
        for i=1,math.min(visible,#lines-scroll.offset) do
            label(lines[scroll.offset+i],34,scroll.high-i*22,14,white)
        end
        if item.calendar then
            label("Dodano do Kalendarza iPada",34,footer+134,13,credit,true)
        else
            centeredButton(30,footer+121,330,"Dodaj przypomnienie",card,function() calendarReminder(item) end)
        end
        centeredButton(18,footer+55,173,item.done and "Przywróć" or "Załatwione",item.done and blue or green,function()
            item.done=not item.done
            saveMemos()
            m.item=nil
            scroll.offset=m.saved
        end)
        centeredButton(199,footer+55,173,"Usuń notatkę",deleteRed,function()
            m.confirm=true
            scroll.drag=nil
        end)
        centeredButton(18,footer,354,"Wróć",ink,function() m.item=nil scroll.offset=m.saved end)
        return
    end
    -- AA: „Wróć” pod „Dodaj / Usuń” (nie w trybie zaznaczania).
    if not m.bulk then footer=K.homeBack(footer) end
    centeredButton(18,y-43,173,"Wszystkie",not m.filter and blue or ink,function() m.filter=nil scroll.offset=0 end)
    centeredButton(199,y-43,173,m.filter and os.date("%d.%m.%Y",m.filter) or "Kalendarz",m.filter and blue or ink,function()
        memoPicker("filter",m.filter or todayNoon())
    end)
    -- Sortowanie po kategorii; drugie kliknięcie tej samej kategorii wyłącza filtr.
    label("Sortuj:",18,y-79,13,white,true)
    for i,cat in ipairs(K.memoCategories) do
        local key=cat.color
        K.categoryButton(86+(i-1)*97,y-92,89,36,cat,m.category==key,function()
            m.category=m.category~=key and key or nil
            scroll.offset=0
        end)
    end
    local list={}
    for _,item in ipairs(memos) do
        if (not m.filter or item.date==m.filter) and (not m.category or (item.color or "white")==m.category) then
            list[#list+1]=item
        end
    end
    scroll.high,scroll.step=y-104,108
    local visible=math.min(#list,math.floor((scroll.high-footer-52)/scroll.step))
    scroll.limit=#list-visible
    scroll.offset=math.min(scroll.offset,scroll.limit)
    scroll.low=scroll.high-visible*scroll.step
    if #list==0 then
        box(18,y-204,354,100,ink)
        label(m.filter and "Brak notatek w tym dniu" or "Brak notatek",34,y-148,17,white,true)
        label("Dotknij „Dodaj”, aby wybrać datę.",34,y-178,14,muted)
    end
    for i=1,visible do
        local item=list[scroll.offset+i]
        local by=scroll.high-i*108+9
        box(18,by,354,99,item.done and {28,66,62} or ink)
        drawEntryIcon(K.memoCategory(item).icon,30,by+67,16,white)
        label(os.date("%d.%m.%Y",item.date),52,by+68,14,white,true)
        if item.calendar then label("Kalendarz",152,by+69,11,credit) end
        label(item.done and "Załatwione" or "Do zrobienia",249,by+69,12,item.done and credit or lime,true)
        local lines=memoLines(item.body,314)
        if item.title and item.title~="" then
            label(shortenedNote(item.title,310),32,by+43,13,memoColor(item))
            label(shortenedNote(item.body,310),32,by+20,13,item.done and muted or white)
        else
        for k=1,math.min(2,#lines) do
            label(lines[k]..(k==2 and #lines>2 and "…" or ""),32,by+42-(k-1)*21,14,item.done and muted or white)
        end
        end
        if m.bulk then
            local on=m.bulk[item]
            if on then
                style.noFill() style.stroke(0,122,255) style.strokeWidth(3)
                rect(18,by,354,99,14)
                style.noStroke()
            end
            K.checkCircle(352,by+74,on)
            target(18,by,354,99,function() m.bulk[item]=not m.bulk[item] or nil end)
        else
            target(18,by,354,99,function() m.item=item m.saved=scroll.offset scroll.offset=0 end)
        end
    end
    if scroll.limit>0 then
        local track=scroll.high-scroll.low
        local thumb=math.max(15,track*visible/#list)
        box(378,scroll.high-thumb-(track-thumb)*scroll.offset/scroll.limit,3,thumb,muted,1)
    end
    if m.bulk then
        -- Hurtowe usuwanie: zaznaczanie kółkami, „Zaznacz wszystkie” działa z filtrami.
        local count=0
        for _ in pairs(m.bulk) do count=count+1 end
        local all=#list>0
        for _,item in ipairs(list) do if not m.bulk[item] then all=false end end
        centeredButton(18,footer,100,"Anuluj",ink,function() m.bulk=nil end)
        centeredButton(126,footer,122,all and "Odznacz" or "Zaznacz wszystkie",card,function()
            if all then m.bulk={} else for _,item in ipairs(list) do m.bulk[item]=true end end
        end)
        centeredButton(256,footer,116,TF("Usuń (%d)",count),count>0 and deleteRed or card,function()
            if count>0 then m.bulkConfirm=count end
        end)
        if m.bulkConfirm then
            hits={}
            K.overlayBegin()
            style.fill(0,0,0,155)
            rect(0,0,390,designHeight)
            local py=top-400
            box(18,py,354,160,ink)
            label(TP(m.bulkConfirm,"Usunąć %d notatkę?","Usunąć %d notatki?","Usunąć %d notatek?"),34,py+118,19,white,true)
            label("Przypomnienia w Kalendarzu pozostaną.",34,py+88,13,muted)
            centeredButton(32,py+15,158,"Wróć",card,function() m.bulkConfirm=nil end)
            centeredButton(200,py+15,158,"Usuń",deleteRed,function()
                for i=#memos,1,-1 do
                    if m.bulk[memos[i]] then table.remove(memos,i) end
                end
                saveMemos()
                m.bulk,m.bulkConfirm=nil,nil
                scroll.offset=0
            end)
            K.overlayEnd()
        end
        return
    end
    centeredButton(18,footer,173,"Dodaj",blue,function() memoPicker("new",m.filter or todayNoon()) end)
    centeredButton(199,footer,173,"Usuń",#memos>0 and deleteRed or card,function()
        if #memos>0 then m.bulk={} end
    end)
end

-- Wspólny podgląd i podpis. Przed zapisem zdjęcia pozostają w pamięci.
local actions={
    CMR={kind="CMR",tag="CMR",title="Skan CMR",scan=true,prefix="CMR"},
    loading={kind="loading",tag="ZAŁADUNEK",title="Fotka Załadunek",prefix="LOAD"},
    unloading={kind="unloading",tag="ROZŁADUNEK",title="Fotka Rozładunek",prefix="UNLOAD"}
}
K.sendOrder={"CMR","loading","unloading"}

-- Nazwy plików bez znaków spoza ASCII: LOAD_T_ORT_111126_1430 (takie same w każdym języku).
K.translit={
    ["ą"]="a",["ć"]="c",["ę"]="e",["ł"]="l",["ń"]="n",["ó"]="o",["ś"]="s",["ź"]="z",["ż"]="z",
    ["ä"]="a",["ö"]="o",["ü"]="u",["ß"]="ss",["ç"]="c",["ğ"]="g",["ı"]="i",["ş"]="s",["ș"]="s",["ţ"]="t",["ț"]="t",
    ["ă"]="a",["â"]="a",["î"]="i",["á"]="a",["à"]="a",["ã"]="a",["é"]="e",["è"]="e",["ê"]="e",["ë"]="e",
    ["í"]="i",["ì"]="i",["ï"]="i",["ñ"]="n",["ò"]="o",["ô"]="o",["õ"]="o",["ú"]="u",["ù"]="u",["û"]="u",["ý"]="y",["ÿ"]="y",
    ["č"]="c",["ď"]="d",["ě"]="e",["ň"]="n",["ř"]="r",["š"]="s",["ť"]="t",["ů"]="u",["ž"]="z",["đ"]="d",
    ["ā"]="a",["ē"]="e",["ģ"]="g",["ī"]="i",["ķ"]="k",["ļ"]="l",["ņ"]="n",["ū"]="u",["ė"]="e",["į"]="i",["ų"]="u",["ő"]="o",["ű"]="u",
    ["а"]="a",["б"]="b",["в"]="v",["г"]="g",["ґ"]="g",["д"]="d",["е"]="e",["ё"]="e",["є"]="ye",["ж"]="zh",["з"]="z",
    ["и"]="i",["і"]="i",["ї"]="yi",["й"]="y",["к"]="k",["л"]="l",["м"]="m",["н"]="n",["о"]="o",["п"]="p",["р"]="r",
    ["с"]="s",["т"]="t",["у"]="u",["ф"]="f",["х"]="kh",["ц"]="ts",["ч"]="ch",["ш"]="sh",["щ"]="shch",["ъ"]="",
    ["ы"]="y",["ь"]="",["э"]="e",["ю"]="yu",["я"]="ya",["ђ"]="dj",["ј"]="j",["љ"]="lj",["њ"]="nj",["ћ"]="c",["џ"]="dz",
}
function K.ascii(text)
    local out={}
    for ch in tostring(text or ""):gmatch(characterPattern) do
        local cp=K.utfCode(ch)
        if cp>=65 and cp<=90 then cp=cp+32
        elseif cp>=0xC0 and cp<=0xDE and cp~=0xD7 then cp=cp+32
        elseif (cp>=0x100 and cp<=0x137) or (cp>=0x14A and cp<=0x177) or (cp>=0x218 and cp<=0x21B) then
            if cp%2==0 then cp=cp+1 end
        elseif (cp>=0x139 and cp<=0x148) or (cp>=0x179 and cp<=0x17E) then
            if cp%2==1 then cp=cp+1 end
        elseif cp==0x130 then cp=105
        elseif cp>=0x410 and cp<=0x42F then cp=cp+32
        elseif cp>=0x400 and cp<=0x40F then cp=cp+80
        elseif cp==0x490 then cp=0x491 end
        local low=K.utfChar(cp)
        local t=K.translit[low]
        if t then out[#out+1]=t
        elseif low:match("^%w$") then out[#out+1]=low end
    end
    return table.concat(out):upper()
end
function K.docBase(action,stamp)
    local first,last=K.ascii(profile.first),K.ascii(profile.last)
    local who=""
    if first~="" and last~="" then who=first:sub(1,1).."_"..last:sub(1,3).."_"
    elseif last~="" then who=last:sub(1,3).."_"
    elseif first~="" then who=first:sub(1,1).."_" end
    local base=action.prefix.."_"..who..os.date("%d%m%y_%H%M",stamp)
    local used={}
    for _,doc in ipairs(documents) do if doc.name then used[doc.name]=true end end
    local name,n=base,1
    while used[name] do n=n+1 name=base.."_"..n end
    return name
end

-- PDF z obrazów JPEG (CMR): każda strona osobno na A4, bez zmiany jakości.
function K.jpegInfo(bytes)
    local i=3
    while i+9<=#bytes do
        if bytes:byte(i)~=255 then return nil end
        local m=bytes:byte(i+1)
        if m==216 or (m>=208 and m<=215) or m==1 then i=i+2
        else
            local len=bytes:byte(i+2)*256+bytes:byte(i+3)
            if m>=192 and m<=207 and m~=196 and m~=200 and m~=204 then
                return bytes:byte(i+7)*256+bytes:byte(i+8),bytes:byte(i+5)*256+bytes:byte(i+6),bytes:byte(i+9)
            end
            i=i+2+len
        end
    end
end
-- BP: okno „Wyślij CMR jako” – podgląd pierwszej strony, JPG albo PDF (ostatni wybór podświetlony).
function K.drawCmrAsk(top)
    hits={}
    local a=K.cmrAsk
    style.fill(0,0,0,170) rect(0,0,390,designHeight)
    target(0,0,390,designHeight,function() end)
    local h=math.min(designHeight-80,620)
    local y0=(designHeight-h)/2
    box(18,y0,354,h,ink,14)
    label("Wyślij CMR jako",34,y0+h-44,20,white,true)
    local ph=h-250
    if a.img and a.img.width then
        local sc=math.min(322/a.img.width,ph/a.img.height)
        local iw,ih=a.img.width*sc,a.img.height*sc
        sprite(a.img,195,y0+h-64-ph/2,iw,ih)
    end
    if a.count>1 then
        local t=TP(a.count,"%d strona","%d strony","%d stron")
        style.font("HelveticaNeue-Bold") style.fontSize(13)
        label(t,195-textSize(t)/2,y0+160,13,muted,true)
    end
    local last=storage.project["kiero-cmr-format"] or "pdf"
    local half=(354-30)/2
    local function pick(fmt)
        storage.project["kiero-cmr-format"]=fmt
        K.cmrAsk=nil
        a.go(fmt)
    end
    centeredButton(28,y0+104,half,"JPG (zdjęcia)",last=="jpg" and blue or card,function() pick("jpg") end)
    centeredButton(38+half,y0+104,half,"PDF (jeden plik)",last=="pdf" and blue or card,function() pick("pdf") end)
    centeredButton(28,y0+14,334,"Anuluj",settingsShade,function() K.cmrAsk=nil end)
    local hint=T("JPG – każda strona osobno · PDF – wszystkie strony w jednym pliku")
    fitLabel(hint,30,y0+76,11,muted,false,330)
end
function K.imagesPDF(images)
    local parts,offsets,size={},{},0
    local function add(text) parts[#parts+1]=text size=size+#text end
    local function obj(num,body)
        offsets[num]=size
        add(num.." 0 obj\n") add(body) add("\nendobj\n")
    end
    add("%PDF-1.4\n%\226\227\207\211\n")
    local kids={}
    for i=1,#images do kids[i]=(3+(i-1)*3).." 0 R" end
    obj(1,"<< /Type /Catalog /Pages 2 0 R >>")
    obj(2,"<< /Type /Pages /Kids ["..table.concat(kids," ").."] /Count "..#images.." >>")
    for i,img in ipairs(images) do
        local bytes=img._bytes
        if not bytes or img._ext~="jpg" then return nil end
        local w,h,c=K.jpegInfo(bytes)
        if not w then return nil end
        local pw,ph=595,842
        if w>h then pw,ph=842,595 end
        local scale=math.min((pw-36)/w,(ph-36)/h)
        local dw,dh=w*scale,h*scale
        local p=3+(i-1)*3
        local content=string.format("q %.2f 0 0 %.2f %.2f %.2f cm /Im%d Do Q",dw,dh,(pw-dw)/2,(ph-dh)/2,i)
        obj(p,string.format("<< /Type /Page /Parent 2 0 R /MediaBox [0 0 %d %d] /Resources << /XObject << /Im%d %d 0 R >> >> /Contents %d 0 R >>",pw,ph,i,p+2,p+1))
        obj(p+1,"<< /Length "..#content.." >>\nstream\n"..content.."\nendstream")
        obj(p+2,string.format("<< /Type /XObject /Subtype /Image /Width %d /Height %d /ColorSpace /%s /BitsPerComponent 8 /Filter /DCTDecode /Length %d >>\nstream\n",
            w,h,c==1 and "DeviceGray" or c==4 and "DeviceCMYK" or "DeviceRGB",#bytes)..bytes.."\nendstream")
    end
    local count=2+3*#images
    local xref=size
    add("xref\n0 "..(count+1).."\n0000000000 65535 f \n")
    for k=1,count do add(string.format("%010d 00000 n \n",offsets[k])) end
    add("trailer\n<< /Size "..(count+1).." /Root 1 0 R >>\nstartxref\n"..xref.."\n%EOF\n")
    return table.concat(parts)
end
local drawAction,drawDocuments,resetDocs,actionPending
do
local batches,capture={},nil

local function photoAdded(batch,img)
    assert(img and img.width and img.height,"Brak obrazu z aparatu.")
    batch.images[#batch.images+1]=img
    batch.saved=nil
    batch.page=#batch.images
    batch.error=nil
end

local function caption(action,stamp)
    return T(action.tag).."\n"..driverName().."\n"..os.date("%d.%m.%Y · %H:%M",stamp)
end

local storeDocs
local function shareImages(batch,signature,kind,name,doc,format)
    -- Po powrocie z okna udostępniania: „✓ Dokument wysłano” i znacznik w spisie.
    local function sent()
        K.toast={text="✓ Dokument wysłano",at=nil}
        if doc then doc.sentAt=os.time() storeDocs() end
    end
    local items={}
    for _,img in ipairs(batch.images) do items[#items+1]=img end
    if #items==0 then return end
    -- BP: CMR na Androidzie – najpierw podgląd i wybór JPG albo PDF.
    if kind=="CMR" and LOVE_BRIDGE and not format then
        local copy={images=items}
        K.cmrAsk={img=items[1],count=#items,go=function(fmt) shareImages(copy,signature,kind,name,doc,fmt) end}
        return
    end
    local ok,err=pcall(function()
        if kind=="CMR" and LOVE_BRIDGE and format=="pdf" then
            local pdf=K.imagesPDF(items)
            if pdf then
                LOVE_BRIDGE.shareFile((name or "CMR")..".pdf",pdf,"application/pdf",function(r)
                    if r and r.status=="ok" then sent() end
                end)
                return
            end
        end
        items[#items+1]=signature
        if LOVE_BRIDGE then
            LOVE_BRIDGE.share(items,function(r) if r and r.status=="ok" then sent() end end,name)
        else viewer.share(items) sent() end
    end)
    if not ok then batch.error="Nie udało się udostępnić zdjęć." print(err) end
end

-- Stałe identyfikatory katalogów i plików są niezależne od języka interfejsu.
local docNames={CMR="CMR",loading="Załadunek",unloading="Rozładunek"}
local function docFolder(kind,create)
    assert(docNames[kind])
    local key=asset.documents
    for _,part in ipairs({"KIERO",kind}) do
        key=key..part
        if create and not file.exists(key) then
            file.mkdir(key)
            assert(file.exists(key),"Nie można utworzyć katalogu "..part)
        end
    end
    return key
end

local function docKey(doc,name)
    assert(name:match("^[%w_%-]+%.%a+$") and name:sub(1,#doc.kind+1)==doc.kind.."_")
    return docFolder(doc.kind,false)..name
end

-- Resetuj: usuwa pliki zdjęć i PDF zapisanych dokumentów.
function K.wipeDocFiles()
    for _,doc in ipairs(documents or {}) do
        for _,name in ipairs(doc.files or {}) do
            pcall(function()
                local key=docKey(doc,name)
                if file.exists(key) then file.remove(key) end
            end)
        end
    end
end
storeDocs=function()
    storage.project["kiero-documents"]=documents
    storage.project:flush()
end

local function archiveBatch(batch,action,signature)
    if #batch.images==0 then return end
    local now=os.time()
    local doc={kind=action.kind,date=now,files={},signature=signature,name=K.docBase(action,now)}
    if activeTrip and activeTrip.start<=todayNoon() then doc.tripStart=activeTrip.start end
    local created={}
    local ok,err=pcall(function()
        local folder=docFolder(doc.kind,true)
        local prefix=doc.kind..os.date("_%Y%m%d_%H%M%S",now)
        local seq=1
        while true do
            local stem=prefix..string.format("_%03d_",seq)
            if not file.exists(folder..(stem.."001.jpg")) and not file.exists(folder..(stem.."001.png")) then
                prefix=stem
                break
            end
            seq=seq+1
        end
        for i,img in ipairs(batch.images) do
            local name=prefix..string.format("%03d",i)
            local saved=false
            for _,ext in ipairs({".jpg",".png"}) do
                local key=folder..(name..ext)
                assert(not file.exists(key),"Plik już istnieje")
                created[#created+1]=key
                local written=pcall(function()
                    image.save(key,img)
                    assert(file.exists(key) and image.read(key))
                end)
                if written then
                    doc.files[i]=name..ext
                    saved=true
                    break
                elseif file.exists(key) then file.remove(key) end
            end
            assert(saved,"Nie zapisano strony "..i)
        end
        table.insert(documents,1,doc)
        storeDocs()
    end)
    if not ok then
        if documents[1]==doc then table.remove(documents,1) end
        for _,key in ipairs(created) do pcall(function() if file.exists(key) then file.remove(key) end end) end
        batch.error="Błąd zapisu. Zdjęcia pozostały w podglądzie."
        print(err)
        return
    end
    return doc
end

resetDocs=function()
    docs={scroll={offset=0,limit=0,step=62},selected={},count=0}
end

local function deleteDocs()
    local failed=false
    for i=#documents,1,-1 do
        local doc=documents[i]
        if docs.selected[doc] then
            local left={}
            for _,name in ipairs(doc.files) do
                local ok=pcall(function()
                    local key=docKey(doc,name)
                    if file.exists(key) then file.remove(key) end
                    assert(not file.exists(key))
                end)
                if not ok then left[#left+1]=name failed=true end
            end
            if #left==0 then table.remove(documents,i) else doc.files=left end
        end
    end
    storeDocs()
    resetDocs()
    if failed then viewer.alert("Pozostałe pliki nadal są na liście.","Niepełne usunięcie") end
end

local function readPage(doc,index)
    local ok,img=pcall(function() return image.read(docKey(doc,doc.files[index])) end)
    if ok then return img end
end

drawDocuments=function(top)
    if not docs then resetDocs() end
    local d=docs
    local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
    if d.confirm then
        hits={}
        local y=top-386
        box(18,y,354,199,ink)
        label("Usunąć dokumenty?",34,y+157,19,white,true)
        label(TF("Wybrano: %d",d.count),34,y+123,14,white,true)
        label("Wszystkie zdjęcia z tych wpisów znikną.",34,y+97,13,muted)
        label("Rozliczenia pozostaną bez zmian.",34,y+76,13,orange)
        centeredButton(32,y+15,158,"Wróć",card,function() d.confirm=nil end)
        centeredButton(200,y+15,158,"Usuń",deleteRed,deleteDocs)
        return
    end
    if d.doc then
        local doc=d.doc
        local n=#doc.files
        local y=top-70
        if d.loaded~=d.page then d.img=readPage(doc,d.page) d.loaded=d.page end
        local low=footer+162
        if d.zoom then low=footer+52 else
            label(docNames[doc.kind],18,y-19,17,white,true)
            label(os.date("%d.%m.%Y · %H:%M",doc.date),211,y-19,14,white)
            y=y-34
        end
        local h=y-low
        box(18,low,354,h,ink)
        if d.img then
            local img=d.img
            local scale=math.min(342/img.width,(h-12)/img.height)
            style.spriteMode(CENTER)
            sprite(img,195,low+h/2,img.width*scale,img.height*scale)
            target(18,low,354,h,function() d.zoom=not d.zoom end)
        else label("Brak pliku zdjęcia",34,low+h/2,14,orange,true) end
        if d.zoom then
            centeredButton(18,footer,354,"Wróć",ink,function() d.zoom=false end)
            return
        end
        centeredButton(18,footer+109,72,"‹",card,function() d.page=math.max(1,d.page-1) end)
        centeredButton(300,footer+109,72,"›",card,function() d.page=math.min(n,d.page+1) end)
        label(TF("Zdjęcie %d / %d",d.page,n),143,footer+122,14,white,true)
        centeredButton(18,footer+54,354,"Wyślij ponownie",blue,function()
            local batch={images={}}
            for i=1,n do
                local img=i==d.page and d.img or readPage(doc,i)
                if not img then viewer.alert(TF("Brak zdjęcia nr %d",i),"Nie można wysłać kompletu") return end
                batch.images[i]=img
            end
            shareImages(batch,doc.signature,doc.kind,doc.name,doc)
            if batch.error then viewer.alert(batch.error,"CMR i fotki") end
        end)
        centeredButton(18,footer,173,"Wróć",ink,function() d.doc,d.img,d.loaded=nil,nil,nil end)
        centeredButton(199,footer,173,"Usuń",deleteRed,function() d.selected={[doc]=true} d.count=1 d.confirm=true end)
        return
    end
    K.noTripButton=true
    drawTrip(top)
    K.noTripButton=nil
    -- Filtr rodzaju: CMR · Załadunek · Rozładunek (drugie dotknięcie wyłącza).
    local kinds={{"CMR","CMR",blue},{"loading","Załadunek",yellow},{"unloading","Rozładunek",credit}}
    for i,k in ipairs(kinds) do
        local bx=18+(i-1)*120
        if d.kind==k[1] then box(bx-3,top-205,120,46,blue,10) end
        box(bx,top-202,114,40,ink,9)
        dot(bx+16,top-182,k[3],9)
        fitLabel(k[2],bx+28,top-189,13,white,true,80)
        target(bx,top-202,114,40,function()
            d.kind=d.kind~=k[1] and k[1] or nil
            d.scroll.offset=0
        end)
    end
    local list={}
    for _,doc in ipairs(documents) do
        if not d.kind or doc.kind==d.kind then list[#list+1]=doc end
    end
    local s=d.scroll
    s.high=top-210
    -- AT: „Wróć” na dole, „Zaznacz” nad nim.
    if not d.selecting then
        centeredButton(18,footer,354,"Wróć",card,K.goHome)
        footer=footer+52
    end
    local visible=math.min(#list,math.floor((s.high-footer-54)/s.step))
    s.low=s.high-visible*s.step
    s.limit=#list-visible
    s.offset=math.min(s.offset,s.limit)
    if #list==0 then
        label("Brak zapisanych dokumentów",22,s.high-36,16,white,true)
        return
    end
    for row=1,visible do
        local doc=list[row+s.offset]
        local y=s.high-row*s.step+7
        local picked=d.selected[doc]
        box(18,y,354,55,picked and deleteRed or ink,10)
        dot(36,y+28,doc.kind=="CMR" and blue or doc.kind=="loading" and yellow or credit,9)
        label(docNames[doc.kind],51,y+30,14,white,true)
        label(os.date("%d.%m.%Y · %H:%M",doc.date),51,y+9,13,muted)
        if doc.sentAt then
            label(TF("Zdjęcia: %d",#doc.files),238,y+30,12,white,true)
            label(TD("Wysłano %d.%m, %H:%M",doc.sentAt),238,y+9,11,lime,true)
        else label(TF("Zdjęcia: %d",#doc.files),238,y+20,13,white,true) end
        if d.selecting then
            dot(348,y+27,white,18)
            dot(348,y+27,picked and deleteRed or ink,14)
            if picked then dot(348,y+27,white,8) end
        else label("›",343,y+15,22,white,true) end
        target(18,y,354,55,function()
            if d.selecting then
                if d.selected[doc] then d.selected[doc]=nil d.count=d.count-1
                else d.selected[doc]=true d.count=d.count+1 end
            else d.doc,d.page,d.loaded=doc,1,nil end
        end)
    end
    if s.limit>0 then
        local h=s.high-s.low
        local bar=math.max(16,h*visible/#list)
        box(378,s.high-bar-(h-bar)*s.offset/s.limit,3,bar,white,1)
    end
    if d.selecting then
        centeredButton(18,footer,150,"Wróć",ink,function() d.selecting=nil d.count=0 d.selected={} end)
        centeredButton(178,footer,194,TF("Usuń (%d)",d.count),d.count>0 and deleteRed or card,function()
            if d.count>0 then d.confirm=true end
        end)
    else
        centeredButton(18,footer,354,"Zaznacz",blue,function() d.selecting=true end)
    end
end


local function openCapture(batch,scan,mode)
    if capture then return end
    batch.error=nil
    if LOVE_BRIDGE then
        -- Android (LÖVE): aparat, skaner dokumentów Google (wiele stron) albo galeria;
        -- skan i „galeria · Skan” wracają jako czarno-biały wydruk.
        capture={}
        LOVE_BRIDGE.capture(mode or (scan and "scan" or "camera"),function(images,err,cancelled)
            capture=nil
            if images then
                for _,img in ipairs(images) do photoAdded(batch,img) end
            elseif not cancelled then
                batch.error=scan and "Skaner niedostępny. Użyj aparatu lub galerii." or "Sprawdź dostęp do aparatu lub wybierz galerię."
                print(tostring(err))
            end
        end)
        return
    end
    if not objc or not objc.async then
        batch.error="Aparat niedostępny. Wybierz zdjęcie z galerii."
        return
    end
    local session={}
    capture=session
    local function fail(reason)
        capture=nil
        batch.error=scan and "Skaner niedostępny. Użyj aparatu lub galerii." or "Sprawdź dostęp do aparatu lub wybierz galerię."
        print(tostring(reason))
    end
    local function finish(readImages)
        if session.done then return end
        session.done=true
        objc.async(function()
            local ok,err=pcall(function()
                if readImages then readImages() end
            end)
            session.controller:dismissViewControllerAnimated_completion_(true,nil)
            capture=nil
            if not ok then fail(err) end
        end)
    end
    objc.async(function()
        local ok,err=pcall(function()
            local controller,delegateType
            if scan then
                local bundle=objc.NSBundle:bundleWithPath_("/System/Library/Frameworks/VisionKit.framework")
                if bundle then pcall(function() bundle:load_() end) end
                local scanner=assert(objc.VNDocumentCameraViewController)
                local known,supported=pcall(function() return scanner.isSupported end)
                if known and (supported==false or supported==0) then error("VisionKit unavailable") end
                controller=scanner()
                delegateType=objc.delegate("VNDocumentCameraViewControllerDelegate")
                function delegateType:documentCameraViewController_didFinishWithScan_(objController,objScan)
                    finish(function()
                        for i=0,objScan.pageCount-1 do photoAdded(batch,objScan:imageOfPageAtIndex_(i)) end
                    end)
                end
                function delegateType:documentCameraViewControllerDidCancel_(objController) finish() end
                function delegateType:documentCameraViewController_didFailWithError_(objController,objError)
                    finish(function() error(tostring(objError)) end)
                end
            else
                local picker=objc.UIImagePickerController
                assert(picker:isSourceTypeAvailable_(1),"Camera unavailable")
                controller=picker()
                controller.sourceType=1
                controller.modalPresentationStyle=0
                delegateType=objc.delegate("UIImagePickerControllerDelegate")
                function delegateType:imagePickerControllerDidCancel_(objPicker) finish() end
                function delegateType:imagePickerController_didFinishPickingMediaWithInfo_(objPicker,objInfo)
                    finish(function()
                        local img
                        if type(objInfo)=="table" then img=objInfo.UIImagePickerControllerOriginalImage end
                        if not img then img=objInfo:objectForKey_("UIImagePickerControllerOriginalImage") end
                        photoAdded(batch,img)
                    end)
                end
            end
            session.delegate=delegateType()
            session.controller=controller
            controller.delegate=session.delegate
            objc.viewer:presentViewController_animated_completion_(controller,true,nil)
        end)
        if not ok then fail(err) end
    end)
end

local function addFromGallery(batch,mode)
    if LOVE_BRIDGE then
        -- Android (LÖVE): systemowy wybór zdjęć, można zaznaczyć kilka naraz.
        openCapture(batch,false,mode)
        return
    end
    local ok,err=pcall(function()
        local img=pick.photo()
        if img then photoAdded(batch,img) end
    end)
    if not ok then batch.error="Nie udało się otworzyć zdjęcia." print(err) end
end

drawAction=function(top,action)
    local batch=batches[action.tag]
    if not batch then
        batch={images={},page=1}
        batches[action.tag]=batch
    end
    local y=top-60
    local now=os.time()
    local signature=caption(action,now)
    box(18,y-90,354,90,ink)
    label(action.title,32,y-30,18,white,true)
    label(os.date("%d.%m.%Y · %H:%M",now),215,y-29,13,muted)
    label(shortenedNote(driverName(),180),32,y-56,13,white)
    label(action.scan and (LOVE_BRIDGE and "JPG / PDF" or "JPG") or T("Zdjęcia z podpisem"),32,y-78,11,muted,true)
    style.font("HelveticaNeue-Bold")
    style.fontSize(11)
    local fileName=K.docBase(action,now)
    label(fileName,358-textSize(fileName),y-78,11,muted,true)
    local base=y-145
    centeredButton(18,base,173,"Zrób zdjęcie",blue,function() openCapture(batch,action.scan) end)
    centeredButton(199,base,173,"Z galerii",card,function()
        if action.scan then batch.galleryAsk=true else addFromGallery(batch,"gallery") end
    end)
    local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
    local count=#batch.images
    local low=footer+143
    local height=base-low-12
    box(18,low,354,height,ink)
    if count>0 then
        local img=batch.images[batch.page]
        local scale=math.min(332/img.width,(height-20)/img.height)
        style.spriteMode(CENTER)
        sprite(img,195,low+height/2,img.width*scale,img.height*scale)
        -- Usuń bieżące zdjęcie (prawy górny róg podglądu).
        box(326,low+height-44,40,38,deleteRed,9)
        label("×",339,low+height-38,22,white,true)
        target(326,low+height-44,40,38,function()
            table.remove(batch.images,batch.page)
            batch.page=math.max(1,math.min(batch.page,#batch.images))
            batch.error=nil
        end)
        local first=math.max(1,math.min(batch.page-2,count-4))
        for i=first,math.min(first+4,count) do
            local index=i
            local x=64+(i-first)*53
            local thumb=batch.images[i]
            local k=40/math.max(thumb.width,thumb.height)
            box(x,footer+89,49,46,i==batch.page and blue or card,7)
            sprite(thumb,x+24,footer+112,thumb.width*k,thumb.height*k)
            target(x,footer+89,49,46,function() batch.page=index end)
        end
        centeredButton(18,footer+90,42,"‹",ink,function() batch.page=math.max(1,batch.page-1) end)
        centeredButton(330,footer+90,42,"›",ink,function() batch.page=math.min(count,batch.page+1) end)
    else
        label(action.scan and "Podgląd skanu" or "Podgląd zdjęć",34,low+height/2+4,16,white,true)
        label(action.scan and (LOVE_BRIDGE and "Kilka stron wyślesz jako JPG albo jeden PDF." or "Możesz zeskanować kilka stron.") or "Możesz dodać kilka zdjęć.",34,low+height/2-21,13,muted)
    end
    if batch.error or batch.saved then label(batch.error or batch.saved,19,footer+59,12,white,true)
    elseif count>0 then label(TF(action.scan and "Strona %d z %d" or "Zdjęcie %d z %d",batch.page,count),18,footer+58,13,white,true) end
    local function save(send)
        local doc=archiveBatch(batch,action,signature)
        if not doc then return end
        batch.error=nil
        if send then shareImages(batch,signature,action.kind,doc.name,doc) end
        batch.images,batch.page={},1
        batch.saved="Zapisano w Dokumentach."
        if batch.error then batch.error="Zapisano. Ponów wysyłkę w Dokumentach." end
        if K.fromQuick and not batch.error then
            batch.saved=nil
            if not send then K.toast={text="✓ Zapisano"} end
            K.backToQuick()
        end
    end
    centeredButton(18,footer,100,"Anuluj",card,function()
        if count==0 then
            batch.saved,batch.error=nil,nil
            if K.fromQuick then K.backToQuick() else K.sendKind=nil end
            return
        end
        K.askLeave(function()
            save(false)
            return #batch.images==0
        end,function() batch.images,batch.page,batch.error={},1,nil end,function()
            batch.saved=nil
            if K.fromQuick then K.backToQuick() else K.sendKind=nil end
        end)
    end)
    centeredButton(126,footer,105,"Zapisz",count>0 and blue or card,function() if count>0 then save(false) end end)
    centeredButton(239,footer,133,TF("Wyślij (%d)",count),count>0 and green or card,function() if count>0 then save(true) end end)
    -- CMR z galerii: oryginał czy skan (czarno-biały wydruk).
    if batch.galleryAsk then
        hits={}
        K.overlayBegin()
        style.fill(0,0,0,140)
        rect(0,0,390,designHeight)
        local py=top-330
        box(18,py,354,230,ink)
        label("CMR z galerii",34,py+190,19,white,true)
        label("Jak dodać zdjęcia?",34,py+162,14,muted)
        centeredButton(34,py+100,322,"Skan (czarno-biały, jak ze skanera)",blue,function()
            batch.galleryAsk=nil
            addFromGallery(batch,"galleryscan")
        end)
        centeredButton(34,py+50,322,"Oryginał (bez zmian)",card,function()
            batch.galleryAsk=nil
            addFromGallery(batch,"gallery")
        end)
        centeredButton(34,py+4,322,"Anuluj",card,function() batch.galleryAsk=nil end)
        K.overlayEnd()
    end
end

-- Niezapisane zdjęcia na ekranie wysyłki: funkcje zapisu i odrzucenia.
actionPending=function(name)
    local action=name=="Wyślij CMR i fotki" and K.sendKind and actions[K.sendKind]
    local batch=action and batches[action.tag]
    if not batch or #batch.images==0 then return end
    local function save()
        local doc=archiveBatch(batch,action,caption(action,os.time()))
        if not doc then return false end
        batch.images,batch.page,batch.saved={},1,"Zapisano w Dokumentach."
        return true
    end
    local function discard() batch.images,batch.page,batch.error={},1,nil end
    return save,discard
end

end -- Aparat i archiwum

-- „Wyślij dokumenty”: wybór rodzaju, potem zdjęcia / skan.
function K.drawSend(top)
    if K.sendKind then drawAction(top,actions[K.sendKind]) return end
    local colors={CMR=blue,loading=yellow,unloading=credit}
    local notes={CMR=LOVE_BRIDGE and "Skaner, JPG lub PDF" or "Skaner, zdjęcia JPG",loading="Zdjęcia z podpisem",unloading="Zdjęcia z podpisem"}
    for i,kind in ipairs(K.sendOrder) do
        local a=actions[kind]
        local y=top-56-i*84
        box(18,y,354,76,ink)
        dot(44,y+38,colors[kind],16)
        label(a.title,66,y+42,19,white,true)
        label(notes[kind],66,y+17,13,muted)
        label("›",346,y+24,26,white,true)
        target(18,y,354,76,function() K.sendKind=kind end)
    end
    centeredButton(18,K.footerY(),354,"Wróć",card,K.goHome)
end
function K.footerY()
    return math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
end

-- Nagłówek Pulpitu: menu, logo i nazwisko (rysowany też ponownie przy animacji panelu).
function K.drawHeader(top)
    box(18,top-46,46,44,ink)
    for i=0,2 do dot(33+i*8,top-24,white,4) end
    -- AZ: pracodawca na pulpicie kierowcy – czerwony przycisk FIRMA zamiast logo (powrót do pulpitu firmy).
    if K.isEmployer() and K.driver and not K.driver.firm and screen=="Pulpit" then
        box(72,top-46,92,44,routeRed)
        style.font("HelveticaNeue-Bold") style.fontSize(17)
        local t=K.upperText(T("Firma"))
        label(t,118-textSize(t)/2,top-35,17,white,true)
        target(72,top-46,92,44,function() K.leaveDriver() end)
        return 92-5
    end
    local logoHeight=24
    local titleWidth=logoHeight*239/69
    style.spriteMode(CENTER)
    sprite(entryIcons.logo,77+titleWidth/2,top-24,titleWidth,logoHeight)
    return titleWidth
end
function K.drawHeaderName(top,titleWidth)
    -- Y: nazwisko WIELKIMI, pogrubione 20 pt; zmniejszane do 12 pt, potem „…”.
    -- Z lewej ten sam odstęp od logo, co logo ma od przycisku •••.
    local name=K.upperText(screen=="Pulpit firmy" and K.empData().company or driverName())
    if name=="" then return end
    local home=0
    local available=372-77-titleWidth-13-home
    local size=20
    style.font("HelveticaNeue-Bold")
    style.fontSize(size)
    while size>12 and textSize(name)>available do
        size=size-0.5
        style.fontSize(size)
    end
    name=shortenedNote(name,available,size,true)
    style.font("HelveticaNeue-Bold") style.fontSize(size)
    label(name,372-home-textSize(name),top-24-size*0.6,size,white,true)
end

-- Pulpit: panel szybkich zdjęć pod kalendarzem.
function K.quickAnim()
    local goal=K.quickPanel and 1 or 0
    local t=K.quickT or 0
    if t~=goal then
        t=goal>t and math.min(goal,t+0.12) or math.max(goal,t-0.12)
        K.quickT=t
    end
    return t
end
function K.setQuick(open)
    K.quickPanel=open and true or false
end
function K.paintBg(fromY)
    local step=designHeight/80
    for i=0,79 do
        local y0,y1=i*step,(i+1)*step+0.5
        if y1>fromY then
            local t=i/79
            style.fill(117+46*t,54+5*t,211+8*t)
            local y=math.max(y0,fromY)
            rect(0,y,390,y1-y)
        end
    end
end
function K.drawDivider(split)
    style.fill(table.unpack(ink))
    for x=18,366,12 do rect(x,split-1,6,3) end
    local open=K.quickPanel
    box(165,split-11,60,22,ink,11)
    -- strzałka: w górę (otwórz panel) albo w dół (wróć do kalendarza)
    local cy=split-1
    local d=open and -1 or 1
    K.strokeLine(185,cy-4*d,195,cy+4*d,2.6,white)
    K.strokeLine(195,cy+4*d,205,cy-4*d,2.6,white)
    target(150,split-22,90,42,function() K.setQuick(not K.quickPanel) end)
end
function K.drawQuick(split)
    local footer=math.max(20,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
    local tiles={{"CMR","SKAN CMR",LOVE_BRIDGE and "Skaner, JPG lub PDF" or "Skaner, zdjęcia JPG",blue,white},
        {"loading","FOTKA ZAŁADUNEK","Zdjęcia z podpisem",yellow,ink},
        {"unloading","FOTKA ROZŁADUNEK","Zdjęcia z podpisem",credit,ink}}
    local gap=12
    local h=math.min(120,(split-24-footer-2*gap)/3)
    for i,tile in ipairs(tiles) do
        local kind,title,sub,bg,fg=table.unpack(tile)
        local y=split-24-i*h-(i-1)*gap
        box(18,y,354,h,bg,14)
        fitLabel(title,36,y+h/2+2,22,fg,true,300)
        label(sub,36,y+h/2-22,13,fg)
        label("›",344,y+h/2-14,28,fg,true)
        target(18,y,354,h,function()
            K.sendKind,K.fromQuick=kind,true
            screen="Wyślij CMR i fotki"
        end)
    end
end
function K.backToQuick()
    K.sendKind,K.fromQuick=nil,nil
    screen="Pulpit"
    K.quickPanel,K.quickT=true,1
end

function K.screenTitle()
    if screen=="Auta" and K.carView then return K.carView end
    if screen=="Rozliczenia firmy" then return "Rozliczenia" end
    if screen==memoScreen and K.driver and K.driver.firm then return "Notatki" end
    return screen
end

-- Powrót na Pulpit; przy niezapisanych zmianach pytanie Odrzuć / Zapisz / Wróć.
function K.goHome()
    local prev=screen
    local function proceed()
        leaveProfile()
        if memo and memo.typing then keyboard.hide() end
        K.closeInput()
        K.carView,K.settleBack,K.fromQuick,K.sendKind=nil,nil,nil,nil
        menu,removal,picker=false,nil,nil
        docs,memo=nil,nil
        screen="Pulpit"
        if K.isEmployer() then K.leaveDriver() end
        K.menuReturn(prev)
    end
    if screen=="Profil" and K.profileChanged() then
        K.askLeave(K.saveProfile,leaveProfile,proceed)
    elseif screen==memoScreen and memo and memo.draft and K.memoChanged() then
        K.askLeave(K.saveMemoDraft,K.closeMemoForm,proceed)
    elseif actionPending and actionPending(screen) then
        local save,discard=actionPending(screen)
        K.askLeave(save,discard,proceed)
    else
        proceed()
    end
end

-- ===================== TRYB PRACODAWCY =====================
-- Pracodawca prowadzi dane każdego kierowcy osobno (bez połączenia z telefonami kierowców).
-- Dane kierowcy: emp-<id>-trips / emp-<id>-memos; auta firmy: kiero-fleet; firma i lista: kiero-employer.
function K.isEmployer() return profile.role=="employer" end
function K.empData()
    if not K.empCache then
        local d=storage.project["kiero-employer"]
        if type(d)~="table" then d={} end
        d.drivers=d.drivers or {}
        d.nextId=d.nextId or 1
        d.company=d.company or ""
        K.empCache=d
    end
    return K.empCache
end
function K.saveEmp()
    storage.project["kiero-employer"]=K.empData()
    storage.project:flush()
end
-- AD: „kierowca” firmy – prywatny kalendarz i notatki właściciela (nie liczy się do wypłat).
function K.firmSelf()
    if not K.firmObj then K.firmObj={id="firm",first="",last="",state="active",firm=true} end
    K.firmObj.first=K.empData().company or ""
    return K.firmObj
end
function K.tripsKey(d)
    d=d or K.driver
    if K.isEmployer() and d then return "emp-"..d.id.."-trips" end
    return "driver-trips"
end
function K.memosKey(d)
    d=d or K.driver
    if K.isEmployer() and d then return "emp-"..d.id.."-memos" end
    return "kiro-memos"
end
function K.carsKey() return K.isEmployer() and "kiero-fleet" or "kiero-cars" end
function K.driverLabel(d)
    local name=((d.first or "").." "..(d.last or "")):match("^%s*(.-)%s*$")
    return name~="" and name or "?"
end
function K.readOnly() return K.isEmployer() and K.driver and K.driver.state~="active" or false end
function K.loadDriver(d)
    K.driver=d
    local state=d and storage.project[K.tripsKey(d)] or {}
    if type(state)~="table" then state={} end
    activeTrip,tripHistory,K.pending=state.active,state.history or {},state.pending
    memos=K.migrateMemos(d and storage.project[K.memosKey(d)] or {})
    receiptTrip,flow,tripDraft,entryDraft,report,memo=nil,nil,nil,nil,nil,nil
    -- AW: domyślnie kalendarz miesięczny (także kierowca bez trasy).
    if activeTrip and activeTrip.monthView~=nil then monthView=activeTrip.monthView else monthView=true end
    weekOffset,selected=0,(tonumber(os.date("%w"))+6)%7+1
    noteScroll.offset,noteScroll.drag=0,nil
    historyScroll.offset,historyScroll.drag=0,nil
end
function K.openDriver(d)
    K.firmMenuOpen=nil
    K.loadDriver(d)
    if K.firmMonth~=nil then monthView=K.firmMonth end
    menu,K.carView,K.settleBack=false,nil,nil
    screen="Pulpit"
end
function K.leaveDriver(target)
    K.loadDriver(nil)
    menu,K.carView,K.settleBack=false,nil,nil
    screen=target or "Pulpit firmy"
end
-- Stan kierowcy bez wczytywania: w trasie?, do wypłaty.
function K.driverState(d)
    local st=storage.project[K.tripsKey(d)]
    if type(st)~="table" then st={} end
    local today,due=todayNoon(),0
    for _,t in ipairs(st.history or {}) do
        if not t.settled then
            local _,e=tripTotals(t,t.finish)
            due=due+netPay(t,e)-(t.received or 0)
        end
    end
    local a=st.active
    if a and a.start<=today then
        local _,e=tripTotals(a,today)
        due=due+netPay(a,e)
    end
    return a~=nil and a.start<=today,due,st
end
-- AE: na kafelku nazwisko + inicjał imienia (np. „Kowalski J.”).
function K.tileName(d)
    local initial=(d.first or ""):match("^[%z\1-\127\194-\244][\128-\191]*")
    local name=((d.last or "")..(initial and " "..K.upperText(initial).."." or "")):match("^%s*(.-)%s*$")
    return name~="" and name or "?"
end
function K.now()
    if love and love.timer then return love.timer.getTime() end
    return ElapsedTime or os.clock()
end
-- Zapis nowej kolejności po puszczeniu kafelka.
function K.firmDrop()
    local drag=K.firmPress
    K.firmPress=nil
    if not (drag and drag.preview) then return end
    local ids={}
    for _,d in ipairs(drag.preview) do ids[#ids+1]=d.id end
    K.empData().order=ids
    K.saveEmp()
end
function K.sortedDrivers(includeDeleted)
    local list={}
    for _,d in ipairs(K.empData().drivers) do
        if includeDeleted or d.state~="deleted" then list[#list+1]=d end
    end
    local order={active=1,expired=2,deleted=3}
    -- AE: ręczna kolejność (przesuwanie kafelków); bez niej alfabetycznie po nazwisku, nowi na końcu.
    local pos={}
    for i,id in ipairs(K.empData().order or {}) do pos[id]=i end
    table.sort(list,function(a,b)
        if a.state~=b.state then return (order[a.state] or 9)<(order[b.state] or 9) end
        local pa,pb=pos[a.id],pos[b.id]
        if pa and pb then return pa<pb end
        if pa or pb then return pa~=nil end
        local la,lb=K.upperText((a.last or "").." "..(a.first or "")),K.upperText((b.last or "").." "..(b.first or ""))
        return la<lb
    end)
    return list
end

-- Słownictwo pracodawcy: zaliczkę wypłaca, a nie bierze.
K.words={["Pobrane zaliczki"]="Wypłacone zaliczki",["Wzięta zaliczka"]="Wypłacona zaliczka"}
function K.installWords()
    if K.rawT then return end
    K.rawT=T
    T=function(s)
        if K.isEmployer() and K.words[s] then s=K.words[s] end
        return K.rawT(s)
    end
end

-- Pulpit firmy: liczby, kafelki kierowców (3 × 5), kalendarz zaznaczonego kierowcy.
-- 1. dotknięcie kafelka zaznacza kierowcę (kalendarz pokazuje jego trasy), 2. otwiera jego pulpit.
function K.tripDays(st)
    local a=st and st.active
    if not a or a.start>todayNoon() then return 0 end
    return math.floor((todayNoon()-a.start)/86400+0.5)+1
end
-- Ekrany menu pracodawcy: duży „Wróć” na samym dole (do Pulpitu firmy); zwraca nowy dół.
-- AA: „Wróć” do Pulpitu (kierowca; pracodawca – Pulpit otwartego kierowcy, w notatkach firmy – Pulpit firmy).
-- DE: ekran otwarty z listy grupy menu – „Wróć” otwiera z powrotem tę listę.
function K.menuReturn(prev)
    local b=K.menuBack
    K.menuBack=nil
    if b and b.screen==prev and not (K.driver and K.driver.firm) then
        menu,K.menuGroup=true,b.group
        return true
    end
end
function K.homeBack(footer)
    centeredButton(18,footer,354,"Wróć",card,function()
        menu=false
        local prev=screen
        if K.driver and K.driver.firm then K.leaveDriver() else screen="Pulpit" end
        K.menuReturn(prev)
    end)
    return footer+52
end
function K.backFooter(footer)
    if not K.isEmployer() then return footer end
    centeredButton(18,footer,354,"Wróć",card,function() K.leaveDriver() end)
    return footer+52
end
function K.drawFirm(top)
    K.flowX,K.flowW=18,354
    local list=K.sortedDrivers(false)
    local inTrip,activeCount,dueAll,info=0,0,0,{}
    for _,d in ipairs(list) do
        local on,due,st=K.driverState(d)
        info[d]={on=on,due=due,days=K.tripDays(st)}
        if d.state=="active" then
            activeCount=activeCount+1
            if on then inTrip=inTrip+1 end
        end
        dueAll=dueAll+due
    end
    local y=top-56
    box(18,y-62,354,62,ink)
    label("KIEROWCY",32,y-24,11,muted,true)
    label(TF("W trasie: %d z %d",inTrip,activeCount),32,y-48,17,white,true)
    style.font("HelveticaNeue-Bold")
    style.fontSize(11)
    local t=T("DO WYPŁATY")
    label(t,358-textSize(t),y-24,11,muted,true)
    local v=money(dueAll)
    style.fontSize(17)
    label(v,358-textSize(v),y-48,17,lime,true)
    target(18,y-62,354,62,function() K.leaveDriver("Kierowcy") end)
    y=y-68
    -- Ostrzeżenia (przeglądy aut, ważność kart): jeden pasek → okno „Ostrzeżenia”.
    local warn=#K.firmWarnings()
    if warn>0 then
        box(18,y-28,354,28,{60,24,40},9)
        fitLabel("⚠ "..TF("UWAGA! Przeglądy i ważność: %d",warn),30,y-20,12,{255,120,120},true,320)
        label("›",352,y-22,18,{255,120,120},true)
        target(18,y-28,354,28,function() K.firmWarnScroll={offset=0} flow="firmWarn" end)
        y=y-34
    end
    -- Zaznaczony kierowca: wczytany (kalendarz rysuje jego trasy).
    local sel
    local firm=K.firmSelf()
    if K.firmSel=="firm" then sel=firm end
    for _,d in ipairs(list) do if d.id==K.firmSel then sel=d end end
    if not sel then
        for _,d in ipairs(list) do if info[d].on and d.state=="active" then sel=d break end end
        sel=sel or list[1] or firm
        K.firmSel=sel.id
    end
    if K.driver~=sel then
        K.loadDriver(sel)
        -- Widok kalendarza (tydzień / miesiąc) wspólny dla wszystkich kierowców na pulpicie firmy.
        if K.firmMonth~=nil then monthView=K.firmMonth end
    end
    -- Kafelki: strony po 9 (3 × 3); lewy górny zawsze FIRMA (AD), więc 8 kierowców na stronę.
    local cols,rows,gap,th=3,3,6,38
    local per=cols*rows-1
    local pages=math.floor(#list/per)+1
    K.firmPages=pages
    K.firmPage=math.max(0,math.min(K.firmPage or 0,pages-1))
    local tw=(354-(cols-1)*8)/cols
    K.firmTilesHigh=y
    -- AE: przesuwanie kafelków – przytrzymanie, przeciąganie, reszta się rozsuwa.
    local press=K.firmPress
    local now=K.now()
    if press and not press.lifted and now-press.t>=0.45 then
        press.lifted,press.fx,press.fy=true,press.x,press.y
        K.firmSwipe=nil
    end
    K.firmGrid={top=y,tw=tw,th=th,gap=gap,cols=cols}
    K.firmTileHits={}
    local drag=press and press.lifted and press or nil
    if drag then
        local col=math.max(0,math.min(cols-1,math.floor((drag.fx-18)/(tw+8))))
        local row=math.max(0,math.min(rows-1,math.floor((y-drag.fy)/(th+gap))))
        local slot=math.max(2,row*cols+col+1)
        -- Krawędź pola: po chwili zmiana strony.
        if (drag.fx<36 or drag.fx>354) and drag.fy<=y and drag.fy>=y-rows*(th+gap) then
            drag.edgeT=drag.edgeT or now
            if now-drag.edgeT>0.7 then
                local dir=drag.fx<36 and -1 or 1
                K.firmPage=math.max(0,math.min(pages-1,K.firmPage+dir))
                drag.edgeT=now
            end
        else drag.edgeT=nil end
        local rest={}
        for _,d in ipairs(list) do if d~=drag.d then rest[#rest+1]=d end end
        local at=math.max(1,math.min(#rest+1,K.firmPage*per+slot-1))
        table.insert(rest,at,drag.d)
        drag.preview=rest
        list=rest
    end
    for i=1,per+1 do
        local x=18+((i-1)%cols)*(tw+8)
        local ty=y-math.floor((i-1)/cols)*(th+gap)-th
        local d=i>1 and list[K.firmPage*per+i-1]
        if d and drag and d==drag.d then
            -- Miejsce, w które wskoczy przesuwany kafelek.
            style.noFill() style.stroke(255,255,255,140) style.strokeWidth(2)
            rect(x+1,ty+1,tw-2,th-2,10)
            style.noStroke()
            d=nil
            if true then goto continue end
        end
        if d then K.firmTileHits[#K.firmTileHits+1]={x=x,y=ty,w=tw,h=th,d=d} end
        if i==1 then
            if sel==firm then box(x-3,ty-3,tw+6,th+6,credit,12) end
            box(x,ty,tw,th,routeRed,10)
            fitLabel(K.upperText(T("Firma")),x+10,ty+18,13,white,true,tw-16)
            fitLabel(T("Kalendarz firmy"),x+10,ty+5,10,white,true,tw-16)
            target(x,ty,tw,th,function()
                if K.firmSel=="firm" then
                    -- Drugie dotknięcie: notatki firmy.
                    K.loadDriver(firm)
                    memo={scroll={limit=0,offset=0,step=108}}
                    screen=memoScreen
                else
                    K.firmSel="firm" K.loadDriver(firm)
                    if K.firmMonth~=nil then monthView=K.firmMonth end
                end
            end)
        elseif not d then
            style.fill(255,255,255,22)
            rect(x,ty,tw,th,10)
            target(x,ty,tw,th,function() K.editDriver(nil) end)
        else
            local off=d.state~="active"
            local on=info[d].on and not off
            if d==sel then box(x-3,ty-3,tw+6,th+6,credit,12) end
            box(x,ty,tw,th,off and {48,52,62} or ink,10)
            box(x,ty,5,th,on and lime or {90,100,120},3)
            local name=K.tileName(d)
            fitLabel(name,x+12,ty+18,13,off and muted or white,true,tw-18)
            local sub=off and T("Wygaszony") or (on and TP(info[d].days,"W trasie · %d dzień","W trasie · %d dni","W trasie · %d dni") or T("W domu"))
            fitLabel(sub,x+12,ty+5,10,on and lime or muted,true,tw-18)
            target(x,ty,tw,th,function()
                if K.firmSel==d.id then K.openDriver(d)
                else K.firmSel=d.id K.loadDriver(d) if K.firmMonth~=nil then monthView=K.firmMonth end end
            end)
        end
        ::continue::
    end
    if drag then
        -- Uniesiony kafelek pod palcem (powiększony, z cieniem).
        local d=drag.d
        local w2,h2=tw*1.12,th*1.12
        local x,ty=drag.fx-w2/2,drag.fy-h2/2
        box(x+3,ty-4,w2,h2,{0,0,0,90},12)
        box(x-2,ty-2,w2+4,h2+4,credit,13)
        box(x,ty,w2,h2,ink,11)
        fitLabel(K.tileName(d),x+12,ty+h2/2-3,14,white,true,w2-18)
    end
    y=y-rows*(th+gap)
    K.firmTilesLow=y-20
    -- Strzałki stron (małe kółka) nad kropkowaną linią.
    local arrows={}
    if K.firmPage>0 then arrows[#arrows+1]=-1 end
    if K.firmPage<pages-1 then arrows[#arrows+1]=1 end
    for k,dir in ipairs(arrows) do
        local cx=#arrows==1 and 195 or (k==1 and 175 or 215)
        dot(cx,y-8,ink,18)
        K.strokeLine(cx-2*dir,y-8+5,cx+3*dir,y-8,2.2,white)
        K.strokeLine(cx+3*dir,y-8,cx-2*dir,y-8-5,2.2,white)
        target(cx-16,y-24,32,32,function() K.firmPage=K.firmPage+dir end)
    end
    if pages>1 then
        local t=(K.firmPage+1).."/"..pages
        style.font("HelveticaNeue-Bold") style.fontSize(10)
        label(t,354-textSize(t)+18,y-13,10,muted,true)
    end
    y=y-20
    style.fill(table.unpack(ink))
    for x=18,366,12 do rect(x,y-1,6,3) end
    y=y-4
    -- Kalendarz: nagłówek ok. 243 pod `top` (jak na Pulpicie).
    if sel then
        K.dashCalendar(y+235)
        K.firmMonth=monthView
    else
        label("Dodaj kierowcę w menu → Kierowcy.",18,y-30,14,muted,true)
    end
end
-- Wszystkie ostrzeżenia firmy: przeglądy aut i ważność kart.
function K.firmWarnings()
    local list={}
    for _,car in ipairs(K.carData().list) do
        local st,days=K.carWarning(car)
        if st then list[#list+1]={car=car,state=st,days=days} end
    end
    for _,c in ipairs(K.cards()) do
        local st,days=K.idWarning(c)
        if st then list[#list+1]={card=c,state=st,days=days} end
    end
    table.sort(list,function(a,b) return (a.state=="expired" and -1 or a.days)<(b.state=="expired" and -1 or b.days) end)
    return list
end
function K.drawFirmWarn(x,top,w)
    label("Ostrzeżenia",x+16,top-40,20,white,true)
    local list=K.firmWarnings()
    local back=function() flow="firmWarn" end
    K.firmWarnScroll=K.firmWarnScroll or {offset=0}
    local high=top-56
    if #list==0 then label("Brak ostrzeżeń.",x+16,high-30,14,muted) end
    local visible=K.listScroll(K.firmWarnScroll,#list,60,high,K.flowBottom+64)
    for i=1,math.min(visible,#list-K.firmWarnScroll.offset) do
        local it=list[K.firmWarnScroll.offset+i]
        local y=high-i*60
        K.alertFrame(x+7,y+1,w-14,58,12,it.state)
        box(x+10,y+4,w-20,52,card,10)
        local title,sub,who
        if it.car then
            title=it.car.reg
            sub=K.warningShort(it.state,it.days)
            local names={}
            for _,d in ipairs(K.sortedDrivers(false)) do
                if K.carKey(d.reg)==K.carKey(it.car.reg) then names[#names+1]=K.driverLabel(d) end
            end
            who=table.concat(names,", ")
        else
            title=T("Karta").." · "..it.card.name
            sub=it.state=="expired" and T("Ważność minęła!") or K.idWarnText(it.card,it.state,it.days)
            local o=K.cardOwner(it.card)
            who=o and K.driverLabel(o) or ""
        end
        label(shortenedNote(title,w-60,15,true),x+24,y+31,15,white,true)
        label(shortenedNote(sub..(who~="" and " · "..who or ""),w-60,11,true),x+24,y+12,11,{255,120,120},true)
        label("›",x+w-28,y+20,20,white,true)
        target(x+10,y+4,w-20,52,function()
            if it.car then K.openCarWarn(it.car,back) else K.openCardWarn(it.card,back) end
        end)
    end
    centeredButton(x+10,K.flowBottom+12,w-20,"Wróć",card,function() flow=nil end)
end
K.wideFlows.firmWarn=function(x,top,w) K.drawFirmWarn(x,top,w) end

-- Lista „Kierowcy”.
function K.drawDrivers(top)
    K.flowX,K.flowW=18,354
    local footer=K.backFooter(math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10))
    local list=K.sortedDrivers(false)
    local inTrip,activeCount,dueAll,info=0,0,0,{}
    for _,d in ipairs(list) do
        local on,due,st=K.driverState(d)
        info[d]={on=on,due=due,days=K.tripDays(st)}
        if d.state=="active" then
            activeCount=activeCount+1
            if on then inTrip=inTrip+1 end
        end
        dueAll=dueAll+due
    end
    local y=top-56
    box(18,y-62,354,62,ink)
    label("KIEROWCY",32,y-24,11,muted,true)
    label(TF("W trasie: %d z %d",inTrip,activeCount),32,y-48,17,white,true)
    style.font("HelveticaNeue-Bold")
    style.fontSize(11)
    local t=T("DO WYPŁATY")
    label(t,358-textSize(t),y-24,11,muted,true)
    local v=money(dueAll)
    style.fontSize(17)
    label(v,358-textSize(v),y-48,17,lime,true)
    y=y-70
    -- Jedno wspólne ostrzeżenie (jak na Pulpicie firmy) → lista „Ostrzeżenia”.
    local warn=#K.firmWarnings()
    if warn>0 then
        box(18,y-28,354,28,{60,24,40},9)
        fitLabel("⚠ "..TF("UWAGA! Przeglądy i ważność: %d",warn),30,y-20,12,{255,120,120},true,320)
        label("›",352,y-22,18,{255,120,120},true)
        target(18,y-28,354,28,function() K.firmWarnScroll={offset=0} flow="firmWarn" end)
        y=y-34
    end
    if #list==0 then
        label("Brak kierowców.",18,y-30,17,white,true)
        label("Dodaj pierwszego kierowcę przyciskiem poniżej.",18,y-54,13,muted)
    end
    K.drvScroll=K.drvScroll or {offset=0}
    local high=y-4
    local visible=K.listScroll(K.drvScroll,#list,72,high,footer+56)
    for i=1,math.min(visible,#list-K.drvScroll.offset) do
        local d=list[K.drvScroll.offset+i]
        local ry=high-i*72
        local off=d.state~="active"
        if K.drvBulk and K.drvBulk[d] then box(15,ry+1,360,72,credit,18) end
        box(18,ry+4,354,66,off and {48,52,62} or ink)
        label(shortenedNote(K.driverLabel(d),190,16,true),32,ry+42,16,off and muted or white,true)
        local sub={}
        if (d.reg or "")~="" then sub[#sub+1]=d.reg end
        if (d.note or "")~="" then sub[#sub+1]=d.note end
        label(shortenedNote(table.concat(sub," · "),190,12),32,ry+18,12,muted)
        local st=off and T("Wygaszony") or (info[d].on and "● "..TP(info[d].days,"W trasie · %d dzień","W trasie · %d dni","W trasie · %d dni") or T("W domu"))
        style.font("HelveticaNeue-Bold")
        style.fontSize(12)
        label(st,316-textSize(st),ry+44,12,(not off and info[d].on) and lime or muted,true)
        local v=money(info[d].due)
        style.fontSize(14)
        label(v,316-textSize(v),ry+18,14,off and muted or white,true)
        if K.drvBulk then
            K.checkCircle(345,ry+37,K.drvBulk[d])
            target(18,ry+4,354,66,function() K.drvBulk[d]=not K.drvBulk[d] or nil end)
        else
            target(18,ry+4,300,66,function() K.openDriver(d) end)
            -- Edycja kierowcy: przycisk z kropkami po prawej.
            box(326,ry+14,38,46,card,9)
            for k=0,2 do dot(345,ry+27+k*10,white,3) end
            target(322,ry+4,50,66,function() K.editDriver(d) end)
        end
    end
    if K.drvBulk then
        local chosen={}
        for _,d in ipairs(list) do if K.drvBulk[d] then chosen[#chosen+1]=d end end
        local all=#list>0 and #chosen==#list
        centeredButton(18,footer,100,"Anuluj",ink,function() K.drvBulk=nil end)
        centeredButton(126,footer,122,all and "Odznacz" or "Zaznacz wszystkie",card,function()
            if all then K.drvBulk={} else for _,d in ipairs(list) do K.drvBulk[d]=true end end
        end)
        centeredButton(256,footer,116,TF("Usuń (%d)",#chosen),#chosen>0 and {187,35,57} or card,function()
            if #chosen>0 then K.askDeleteDrivers(chosen,function() K.drvBulk=nil K.drvScroll.offset=0 end) end
        end)
    else
        centeredButton(18,footer,173,"+ Dodaj kierowcę",blue,function() K.editDriver(nil) end)
        centeredButton(199,footer,173,"Usuń kierowcę",#list>0 and {187,35,57} or card,function()
            if #list>0 then K.drvBulk={} end
        end)
    end
end


-- Ekran „Trasy” (pracodawca): wszystkie trasy kierowców; najpierw trwające, potem od najnowszej.
function K.firmTrips()
    local list={}
    local today=todayNoon()
    -- rank: kolejność kierowców z kafelków (ten sam dzień startu → wyżej ten, kto wyżej na kafelkach).
    for rank,d in ipairs(K.sortedDrivers(true)) do
        local st=storage.project[K.tripsKey(d)]
        if type(st)=="table" then
            if st.active and st.active.start then list[#list+1]={d=d,trip=st.active,active=true,to=today,rank=rank} end
            for _,t in ipairs(st.history or {}) do
                if t.start then list[#list+1]={d=d,trip=t,to=t.finish or today,rank=rank} end
            end
        end
    end
    local regOf=function(r) return K.carKey(K.tripRegs(r.trip)) end
    local nameOf=function(r) return K.upperText((r.d.last or "").." "..(r.d.first or "")) end
    local mode,rev=K.tripSort or "date",K.tripSortRev
    table.sort(list,function(a,b)
        if a.active~=b.active then return a.active==true end
        local ka,kb
        if mode=="driver" then ka,kb=nameOf(a),nameOf(b)
        elseif mode=="reg" then ka,kb=regOf(a),regOf(b) end
        if ka and ka~=kb then if rev then return ka>kb end return ka<kb end
        if a.trip.start==b.trip.start then return a.rank<b.rank end
        if rev and mode=="date" then return a.trip.start<b.trip.start end
        return a.trip.start>b.trip.start
    end)
    return list
end
function K.drawFirmTrips(top)
    if K.driver and not flow then K.loadDriver(nil) end
    local footer=K.backFooter(math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10))
    local list=K.firmTrips()
    local y=top-58
    -- Sortowanie: Data / Kierowca / Rejestracja; drugie dotknięcie odwraca kolejność.
    local sorts={{"date","Data"},{"driver","Kierowca"},{"reg","Rejestracja"}}
    local bw=(354-16)/3
    for i,sdef in ipairs(sorts) do
        local on=(K.tripSort or "date")==sdef[1]
        local title=T(sdef[2])..(on and (K.tripSortRev and " ↑" or " ↓") or "")
        centeredButton(18+(i-1)*(bw+8),y-36,bw,title,on and blue or card,function()
            if (K.tripSort or "date")==sdef[1] then K.tripSortRev=not K.tripSortRev else K.tripSort,K.tripSortRev=sdef[1],false end
            K.firmTripScroll.offset=0
        end)
    end
    y=y-44
    if #list==0 then label("Brak tras.",18,y-30,17,white,true) end
    K.firmTripScroll=K.firmTripScroll or {offset=0}
    local high=y
    local visible=K.listScroll(K.firmTripScroll,#list,66,high,footer+8)
    for i=1,math.min(visible,#list-K.firmTripScroll.offset) do
        local r=list[K.firmTripScroll.offset+i]
        local ry=high-i*66
        local gone=r.d.state=="deleted"
        box(18,ry+4,354,60,r.active and {30,58,52} or ink)
        local name=K.upperText(r.d.last or "").." "..(r.d.first or "")
        name=name:match("^%s*(.-)%s*$")
        if gone then name=name.." ("..T("usunięty")..")" end
        local right="– "..(r.active and T("teraz") or os.date("%d.%m.%Y",r.to))
        local dates=os.date("%d.%m.%Y",r.trip.start)
        local days=K.tripDays({active=r.active and r.trip or nil})
        if not r.active then days=math.floor((r.to-r.trip.start)/86400+0.5)+1 end
        style.font("HelveticaNeue-Bold") style.fontSize(13)
        local dw=math.max(textSize(dates),textSize(right))
        fitLabel(name..(r.active and "  ● "..T("W trasie") or ""),32,ry+40,15,gone and muted or white,true,330-dw-32)
        local regs=K.tripRegs(r.trip)
        local sub=regs
        if regs~="" then
            for _,car in ipairs(K.carData().list) do
                if K.carKey(car.reg)==K.carKey(regs) and (car.note or "")~="" then sub=regs.." · "..car.note end
            end
        else sub=T("Bez auta") end
        fitLabel(sub,32,ry+16,12,muted,true,330-dw-32)
        style.font("HelveticaNeue-Bold") style.fontSize(13)
        label(dates,358-textSize(dates),ry+42,13,white,true)
        label(right,358-textSize(right),ry+26,13,r.active and lime or white,true)
        local dt=TP(days,"%d dzień","%d dni","%d dni")
        style.fontSize(11)
        label(dt,358-textSize(dt),ry+10,11,muted,true)
        target(18,ry+4,354,60,function()
            K.loadDriver(r.d)
            local trip=r.active and activeTrip or nil
            if not trip then for _,t in ipairs(tripHistory) do if t.start==r.trip.start then trip=t end end end
            if not trip then K.loadDriver(nil) return end
            K.settleBack="Trasy"
            receiptTrip,settlementPage,screen=trip,1,"Rozliczenia"
        end)
    end
end

-- Ekran „Rozliczenia” (pracodawca): rozliczenia wszystkich kierowców; trwające na górze, potem od najnowszej.
function K.drawFirmSettlements(top)
    if K.driver and not flow then K.loadDriver(nil) end
    local footer=K.backFooter(math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10))
    local list={}
    for _,r in ipairs(K.firmTrips()) do list[#list+1]=r end
    table.sort(list,function(a,b)
        if a.active~=b.active then return a.active==true end
        if a.trip.start==b.trip.start then return a.rank<b.rank end
        return a.trip.start>b.trip.start
    end)
    local today=todayNoon()
    local high=top-56
    if #list==0 then label("Brak rozliczeń",18,high-30,17,white,true) end
    K.firmSettleScroll=K.firmSettleScroll or {offset=0}
    local rowH=150
    local visible=K.listScroll(K.firmSettleScroll,#list,rowH,high,footer+8)
    for i=1,math.min(visible,#list-K.firmSettleScroll.offset) do
        local r=list[K.firmSettleScroll.offset+i]
        local trip=r.trip
        local y=high-i*rowH+4
        local finish=trip.finish or today
        local count,earned=tripTotals(trip,math.max(trip.start,finish))
        local status=paymentStatus(trip)
        if not trip.finish then status=count==0 and T("Zaplanowana") or T("W trasie") end
        box(18,y,340,142,ink)
        -- Kierowca i rejestracja.
        local name=K.driverLabel(r.d)
        if r.d.state=="deleted" then name=name.." ("..T("usunięty")..")" end
        local regs=K.tripRegs(trip)
        if regs=="" and not trip.finish then regs=r.d.reg or "" end
        style.font("HelveticaNeue-Bold") style.fontSize(13)
        local rw=regs~="" and textSize(regs) or 0
        fitLabel(name,32,y+117,15,r.d.state=="deleted" and muted or lime,true,300-rw-12)
        if regs~="" then label(regs,344-rw,y+118,13,muted,true) end
        local dates=os.date("%d.%m.%Y",trip.start).." – "..(trip.finish and os.date("%d.%m.%Y",trip.finish) or T("teraz"))
        label(dates,32,y+94,15,white,true)
        label(TF("Dni w trasie: %d",count)..((not trip.finish and count>0) and " "..T("(W TRAKCIE)") or ""),32,y+73,13,muted,true)
        box(27,y+9,322,56,blue,9)
        if K.isPaidAny(trip) then K.drawPaidCard(27,y+7,322,trip,earned) else
        label("SUMA DO WYPŁATY",39,y+43,11,white,true)
        label(status,39,y+19,12,white,true)
        local amount=money(netPay(trip,earned))
        local size=21
        style.fontSize(size)
        while size>11 and textSize(amount)>170 do size=size-1 style.fontSize(size) end
        label(amount,337-textSize(amount),y+16,size,white,true)
        end
        target(18,y,340,142,function()
            K.loadDriver(r.d)
            local t=r.active and activeTrip or nil
            if not t then for _,h in ipairs(tripHistory) do if h.start==trip.start then t=h end end end
            if not t then K.loadDriver(nil) return end
            K.settleBack="Rozliczenia firmy"
            receiptTrip,settlementPage,screen=t,1,"Rozliczenia"
        end)
    end
end

-- Karty paliwowe (pracodawca): własne nazwy (bez numerów), przypisanie do kierowcy, ważność.
K.cardNotice="Nazwij kartę po swojemu, np. „DKV – Jan” albo „Orlen 3”. Nie wpisuj numeru karty ani PIN-u – telefon może się zgubić, a te dane mogłyby trafić w niepowołane ręce."
function K.cards()
    local d=K.empData()
    d.cards=d.cards or {}
    d.nextCard=d.nextCard or 1
    return d.cards
end
function K.addCard(name)
    local list=K.cards()
    local d=K.empData()
    local c={id=d.nextCard,name=name}
    d.nextCard=d.nextCard+1
    list[#list+1]=c
    K.saveEmp()
    return c
end
function K.driverById(id)
    for _,d in ipairs(K.empData().drivers) do if d.id==id then return d end end
end
function K.cardOwner(c)
    local d=c.driver and K.driverById(c.driver)
    if d and d.state~="deleted" then return d end
end
function K.driverCards(d)
    local list={}
    if not d then return list end
    for _,c in ipairs(K.cards()) do if c.driver==d.id then list[#list+1]=c end end
    return list
end
function K.cardsSorted()
    local list={}
    for _,c in ipairs(K.cards()) do list[#list+1]=c end
    table.sort(list,function(a,b) return K.upperText(a.name)<K.upperText(b.name) end)
    return list
end
function K.removeCard(card)
    local list=K.cards()
    for i,c in ipairs(list) do if c==card then table.remove(list,i) break end end
    K.saveEmp()
end
-- Data ważności karty: ten sam kalendarz co w Dokumentach.
function K.cardDateFor(card,continue,save,fromWarn)
    local t=os.date("*t",card.expiry or todayNoon())
    K.idCtx={doc=card,next=continue,remind=false,fromWarn=fromWarn,name=card.name,save=save or K.saveEmp,valid="Ważna do %d.%m.%Y",
        cal={year=t.year,month=t.month,selected=card.expiry}}
    flow="idDate"
end
-- Przy uruchomieniu (pracodawca): każda karta z kończącą się ważnością, po kolei.
function K.cardWarnChain(skip,continue)
    for _,c in ipairs(K.cards()) do
        if not skip[c] and K.idWarning(c) then
            skip[c]=true
            local owner=K.cardOwner(c)
            local function next() K.cardWarnChain(skip,continue) end
            K.idCtx={doc=c,skip={},chain=true,title="Ważność karty",name=c.name,sub=owner and K.driverLabel(owner),valid="Ważna do %d.%m.%Y",
                next=next,edit=function() K.cardDateFor(c,next,nil,true) end}
            flow="idWarn"
            return
        end
    end
    flow=nil
    continue()
end
-- Okno ważności jednej karty (z paska KARTY lub z listy Ostrzeżeń).
function K.openCardWarn(c,next)
    next=next or function() flow=nil end
    local owner=K.cardOwner(c)
    K.idCtx={doc=c,skip={},title="Ważność karty",name=c.name,sub=owner and K.driverLabel(owner),valid="Ważna do %d.%m.%Y",
        next=next,edit=function() K.cardDateFor(c,next,nil,true) end}
    flow="idWarn"
end
-- Opis kart kierowcy: nazwa jednej karty albo „Liczba kart: ×N”.
function K.cardsText(list)
    if #list==0 then return nil end
    if #list==1 then return list[1].name end
    return TF("Liczba kart: ×%d",#list)
end

-- Ekran „Karty paliwowe”.
function K.drawCardsScreen(top)
    K.flowX,K.flowW=18,354
    if K.drawInput(18,top-50,354) then return end
    local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
    footer=K.backFooter(footer)
    local nh=K.noticeBox(18,top-56,354,T(K.cardNotice))
    local list=K.cardsSorted()
    local high=top-56-nh-6
    if #list==0 then label("Brak kart.",18,high-34,17,white,true) end
    K.cardsScroll=K.cardsScroll or {offset=0}
    local visible=K.listScroll(K.cardsScroll,#list,64,high,footer+56)
    for i=1,math.min(visible,#list-K.cardsScroll.offset) do
        local c=list[K.cardsScroll.offset+i]
        local y=high-i*64
        local state,days=K.idWarning(c,true)
        K.alertFrame(15,y+1,360,64,16,state)
        box(18,y+4,354,58,ink)
        label(shortenedNote(c.name,300,17,true),32,y+33,17,white,true)
        local owner=K.cardOwner(c)
        label(owner and shortenedNote(K.driverLabel(owner),180,12,true) or T("Bez kierowcy"),32,y+13,12,owner and lime or muted,true)
        if state then
            local text=shortenedNote(K.idWarnText(c,state,days),150,10,true)
            style.font("HelveticaNeue-Bold")
            style.fontSize(10)
            label(text,350-textSize(text),y+15,10,{255,120,120},true)
        elseif c.expiry then
            local text=TD("Ważna do %d.%m.%Y",c.expiry)
            style.font("HelveticaNeue")
            style.fontSize(11)
            label(text,350-textSize(text),y+15,11,muted)
        end
        label("›",352,y+32,22,white,true)
        target(18,y+4,354,58,function() K.editCard(c) end)
    end
    centeredButton(18,footer,354,"+ Dodaj kartę",blue,function() K.editCard(nil) end)
end

-- Edycja karty: nazwa, kierowca, ważność; Usuń kartę.
function K.editCard(c)
    K.cardDraft={card=c,name=c and c.name or "",driver=c and c.driver,expiry=c and c.expiry}
    flow="cardEdit"
end
function K.drawCardEdit(x,top,w)
    local e=K.cardDraft
    if K.drawInput(x,top,w) then return end
    if e.pickDriver then return K.drawCardDriver(x,top,w) end
    label(e.card and "Karta" or "Nowa karta",x+16,top-40,20,white,true)
    local y=top-60
    label("Nazwa karty",x+16,y-16,12,muted,true)
    box(x+10,y-62,w-20,42,card,9)
    if e.name=="" then label("Np. DKV – Jan",x+24,y-48,14,muted)
    else label(shortenedNote(e.name,w-48,15,true),x+24,y-48,15,white,true) end
    target(x+10,y-62,w-20,42,function()
        K.ask("Nazwa karty",e.name,function(text) e.name=text:gsub("%s+"," "):match("^%s*(.-)%s*$") end)
    end)
    local lines=K.wrapText(T("Bez numeru karty i PIN-u – tylko Twoja nazwa."),w-32,11,2)
    for i,line in ipairs(lines) do label(line,x+16,y-78-(i-1)*14,11,orange,true) end
    y=y-110
    label("Kierowca",x+16,y-16,12,muted,true)
    box(x+10,y-62,w-20,42,card,9)
    local owner=e.driver and K.driverById(e.driver)
    if owner and owner.state=="deleted" then owner=nil end
    label(owner and shortenedNote(K.driverLabel(owner),w-60,15,true) or T("Bez kierowcy"),x+24,y-48,15,owner and white or muted,true)
    label("›",x+w-28,y-49,20,white,true)
    target(x+10,y-62,w-20,42,function() e.pickDriver,e.drvScroll=true,{offset=0} end)
    y=y-78
    label("Ważna do",x+16,y-16,12,muted,true)
    box(x+10,y-62,w-20,42,card,9)
    label(e.expiry and os.date("%d.%m.%Y",e.expiry) or T("Bez daty"),x+24,y-48,15,e.expiry and white or muted,true)
    label("›",x+w-28,y-49,20,white,true)
    target(x+10,y-62,w-20,42,function()
        K.cardDateFor({name=e.name~="" and e.name or T("Karta"),expiry=e.expiry},function() flow="cardEdit" end,function() end)
        local ctx=K.idCtx
        local doc=ctx.doc
        local next=ctx.next
        ctx.next=function() e.expiry=doc.expiry next() end
    end)
    local state,days=K.idWarning({expiry=e.expiry})
    if state then label(shortenedNote(K.idWarnText(nil,state,days),w-32,12,true),x+16,y-80,12,{255,104,104},true) end
    local half=(w-30)/2
    local ok=e.name:find("%S")
    if e.card then
        centeredButton(x+10,K.flowBottom+64,w-20,e.confirmDel and "Na pewno? Usuń kartę" or "Usuń kartę",{187,35,57},function()
            if not e.confirmDel then e.confirmDel=true return end
            K.removeCard(e.card)
            flow,K.cardDraft=nil,nil
        end)
    end
    centeredButton(x+10,K.flowBottom+12,half,"Anuluj",card,function() flow,K.cardDraft=nil,nil end)
    centeredButton(x+20+half,K.flowBottom+12,half,"Zapisz",ok and blue or card,function()
        if not ok then return end
        local c=e.card or K.addCard(e.name)
        if c.expiry~=e.expiry then c.ignored=nil end
        c.name,c.driver,c.expiry=e.name,e.driver,e.expiry
        K.saveEmp()
        flow,K.cardDraft=nil,nil
    end)
end
function K.drawCardDriver(x,top,w)
    local e=K.cardDraft
    label(e.name~="" and e.name or T("Karta"),x+16,top-40,20,white,true)
    label("Przypisz kierowcę",x+16,top-66,13,muted,true)
    local rows={{none=true}}
    for _,d in ipairs(K.sortedDrivers(false)) do rows[#rows+1]={d=d} end
    local high=top-80
    local visible=K.listScroll(e.drvScroll,#rows,46,high,K.flowBottom+64)
    for i=1,math.min(visible,#rows-e.drvScroll.offset) do
        local r=rows[e.drvScroll.offset+i]
        local y=high-i*46
        local picked=(r.none and not e.driver) or (r.d and r.d.id==e.driver)
        box(x+10,y+3,w-20,42,picked and blue or card,9)
        label(r.none and T("Bez kierowcy") or K.driverLabel(r.d),x+24,y+17,15,white,true)
        target(x+10,y+3,w-20,42,function()
            e.driver=r.d and r.d.id or nil
            e.pickDriver=nil
        end)
    end
    centeredButton(x+10,K.flowBottom+12,w-20,"Wróć",card,function() e.pickDriver=nil end)
end
K.wideFlows.cardEdit=function(x,top,w) K.drawCardEdit(x,top,w) end

-- Wybór kart kierowcy (formularz kierowcy i pasek KARTY na pulpicie).
-- K.cardSel={driver=d,cards={[id]=true},done=function() … end}
function K.drawDriverCards(x,top,w)
    local s=K.cardSel
    if K.drawInput(x,top,w) then return end
    label("Karty",x+16,top-40,20,white,true)
    local name=s.driver and K.driverLabel(s.driver) or T("Nowy kierowca")
    label(shortenedNote(name,w-32,13,true),x+16,top-64,13,muted,true)
    local list=K.cardsSorted()
    s.scroll=s.scroll or {offset=0}
    local high=top-76
    if #list==0 then label("Brak kart – dodaj pierwszą.",x+16,high-30,14,muted) end
    local visible=K.listScroll(s.scroll,#list,46,high,K.flowBottom+116)
    for i=1,math.min(visible,#list-s.scroll.offset) do
        local c=list[s.scroll.offset+i]
        local y=high-i*46
        local on=s.cards[c.id]
        box(x+10,y+3,w-20,42,on and blue or card,9)
        K.checkCircle(x+32,y+24,on)
        label(shortenedNote(c.name,170,15,true),x+52,y+17,15,white,true)
        local owner=K.cardOwner(c)
        if owner and (not s.driver or owner.id~=s.driver.id) and not on then
            local text=shortenedNote(K.driverLabel(owner),110,11,true)
            style.font("HelveticaNeue-Bold")
            style.fontSize(11)
            label(text,x+w-24-textSize(text),y+18,11,orange,true)
        end
        target(x+10,y+3,w-20,42,function()
            if on then s.cards[c.id]=nil
            elseif owner and (not s.driver or owner.id~=s.driver.id) then s.ask=c
            else
                s.cards[c.id]=true
                -- BB: karta z kończącą się / minioną ważnością → okno ostrzeżenia.
                if K.idWarning(c) then
                    local back=flow
                    K.openCardWarn(c,function() flow=back end)
                    K.idCtx.chain=true
                end
            end
        end)
    end
    centeredButton(x+10,K.flowBottom+64,w-20,"+ Dodaj kartę",green,function()
        K.ask("Nazwa karty","",function(text)
            text=text:gsub("%s+"," "):match("^%s*(.-)%s*$")
            if text=="" then return end
            local c=K.addCard(text)
            s.cards[c.id]=true
            -- DF: nowa karta – od razu „Ważna do” (jak przegląd przy nowym aucie; „Bez daty” pomija).
            K.optAsk={title="Data ważności karty",name=c.name,
                yes=function() K.cardDateFor(c,function() flow="drvCards" end) end,
                no=function() flow="drvCards" end}
            flow="optAsk"
        end)
    end)
    centeredButton(x+10,K.flowBottom+12,w-20,"Gotowe",blue,function() s.done() end)
    if s.ask then
        hits={}
        K.overlayBegin()
        local c=s.ask
        local owner=K.cardOwner(c)
        style.fill(0,0,0,120)
        rect(0,0,390,designHeight)
        local by=K.flowBottom+150
        box(x+10,by,w-20,200,{40,48,66})
        label("KARTA PRZYPISANA DO INNEGO KIEROWCY",x+24,by+168,13,orange,true)
        label(shortenedNote(c.name,w-48,17,true),x+24,by+138,17,white,true)
        label(shortenedNote(owner and K.driverLabel(owner) or "",w-48,14,true),x+24,by+112,14,muted,true)
        centeredButton(x+22,by+64,w-44,"Przenieś do tego kierowcy",blue,function()
            s.cards[c.id]=true
            s.ask=nil
            -- AI: informacja, gdy poprzedni kierowca zostaje bez karty.
            if owner then
                local left=0
                for _,o in ipairs(K.driverCards(owner)) do if o~=c then left=left+1 end end
                if left==0 then K.toast={text=TF("%s zostaje bez przypisanej karty.",K.driverLabel(owner))} end
            end
        end)
        centeredButton(x+22,by+12,w-44,"Wróć",card,function() s.ask=nil end)
        K.overlayEnd()
    end
end
K.wideFlows.drvCards=function(x,top,w) K.drawDriverCards(x,top,w) end
-- Zapis wyboru kart: zaznaczone → ten kierowca, odznaczone tracą kierowcę.
function K.applyCards(d,set)
    for _,c in ipairs(K.cards()) do
        if set[c.id] then c.driver=d.id elseif c.driver==d.id then c.driver=nil end
    end
end
function K.openDriverCards(d)
    local set={}
    for _,c in ipairs(K.driverCards(d)) do set[c.id]=true end
    K.cardSel={driver=d,cards=set,done=function()
        K.applyCards(d,set)
        K.saveEmp()
        flow,K.cardSel=nil,nil
    end}
    flow="drvCards"
end
-- Pasek KARTY na pulpicie kierowcy (pracodawca), pod paskiem AUTO.
-- Karta kierowcy, której ważność kończy się najszybciej (z ostrzeżeniem).
function K.cardSoonest(list)
    local best,bs,bd
    for _,c in ipairs(list) do
        local st,days=K.idWarning(c)
        if st and (not best or days<bd) then best,bs,bd=c,st,days end
    end
    return best,bs,bd
end
function K.cardWarnText(c,state,days)
    if state=="expired" then return TF("UWAGA! KARTA %s – WAŻNOŚĆ MINĘŁA!",K.upperText(c.name)) end
    if days==0 then return TF("UWAGA! KARTA %s – WAŻNOŚĆ KOŃCZY SIĘ DZIŚ!",K.upperText(c.name)) end
    return TF("UWAGA! KARTA %s – WAŻNOŚĆ ZA %d DNI",K.upperText(c.name),days)
end
function K.drawCardBar(top)
    local d=K.driver
    local warnCard,wst,wdays=K.cardSoonest(K.driverCards(d))
    local h=warnCard and 54 or 38
    local y=top-65-h
    box(18,y,354,h,ink)
    local row=y+h-27
    local rx=math.max(80,32+label("KARTY",32,row+3,11,muted,true)+10)
    local text=K.cardsText(K.driverCards(d))
    if text then fitLabel(text,rx,row,16,white,true,300-rx)
    else fitLabel("Bez karty",rx,row+1,15,muted,true,300-rx) end
    if not K.readOnly() then
        style.font("HelveticaNeue-Bold")
        style.fontSize(13)
        local change=T(text and "Zmień" or "Dodaj").."  ›"
        label(change,358-textSize(change),row+1,13,muted,true)
        target(18,y+(warnCard and 22 or 0),354,h-(warnCard and 22 or 0),function() K.openDriverCards(d) end)
    end
    if warnCard then
        label(shortenedNote(K.cardWarnText(warnCard,wst,wdays),326,12,true),32,y+8,12,{255,104,104},true)
        local c=warnCard
        target(18,y,354,24,function() K.openCardWarn(c) end)
    end
    return h+4
end

-- Wybór auta kierowcy (formularz kierowcy): spis aut firmy + „+ Dodaj auto”.
function K.drawDriverCar(x,top,w)
    local e=K.drvDraft
    if K.drawInput(x,top,w) then return end
    label("Auto",x+16,top-40,20,white,true)
    label(shortenedNote(K.driverLabel({first=e.first,last=e.last}),w-32,13,true),x+16,top-64,13,muted,true)
    local list=K.carsSorted()
    local rows={{none=true}}
    for _,c in ipairs(list) do rows[#rows+1]={car=c} end
    e.carScroll=e.carScroll or {offset=0}
    local high=top-76
    local visible=K.listScroll(e.carScroll,#rows,46,high,K.flowBottom+116)
    for i=1,math.min(visible,#rows-e.carScroll.offset) do
        local r=rows[e.carScroll.offset+i]
        local y=high-i*46
        if r.none then
            local picked=(e.reg or "")==""
            box(x+10,y+3,w-20,40,picked and blue or card,9)
            label("Bez auta",x+24,y+15,15,white,true)
            target(x+10,y+3,w-20,40,function() e.reg="" flow="drvEdit" end)
        else
            local c=r.car
            K.carRow(x,y,w,c,K.carKey(c.reg)==K.carKey(e.reg or ""),function()
                K.carGuard(c.reg,function() e.reg=c.reg K.afterCar(c,false,function() flow="drvEdit" end) end)
            end)
        end
    end
    centeredButton(x+10,K.flowBottom+64,w-20,"+ Dodaj auto",green,function()
        K.ask("Rejestracja auta","",function(text)
            if K.carName(text)=="" then return end
            local c,isNew=K.addCar(text)
            K.saveCars()
            e.reg=c.reg
            if isNew then K.inspectAsk(c,function() flow="drvEdit" end) else flow="drvEdit" end
        end)
    end)
    centeredButton(x+10,K.flowBottom+12,w-20,"Wróć",card,function() flow="drvEdit" end)
    K.drawCarAsk(x,w)
end
K.wideFlows.drvCar=function(x,top,w) K.drawDriverCar(x,top,w) end

-- Karta kierowcy: Imię, Nazwisko, Auto (ze spisu), Karty, Notatka; Wygaś/Przywróć, Usuń.
function K.editDriver(d)
    local set={}
    for _,c in ipairs(K.driverCards(d)) do set[c.id]=true end
    K.drvDraft={driver=d,first=d and d.first or "",last=d and d.last or "",reg=d and d.reg or "",note=d and d.note or "",cards=set}
    flow="drvEdit"
end
function K.saveDriver()
    local e=K.drvDraft
    if not (e.first:find("%S") or e.last:find("%S")) then return end
    local data=K.empData()
    local d=e.driver
    if not d then
        d={id=data.nextId,state="active",created=os.time()}
        data.nextId=data.nextId+1
        data.drivers[#data.drivers+1]=d
    end
    d.first,d.last,d.note=e.first,e.last,e.note
    d.reg=K.carName(e.reg or "")
    if d.reg~="" then
        -- Jedno auto = jeden kierowca (jak przy przypisaniu z ekranu auta).
        for _,o in ipairs(data.drivers) do
            if o~=d and K.carKey(o.reg)==K.carKey(d.reg) then o.reg="" end
        end
    end
    K.applyCards(d,e.cards)
    K.saveEmp()
    flow,K.drvDraft=nil,nil
end
function K.drawDriverEdit(x,top,w)
    local e=K.drvDraft
    if K.drawInput(x,top,w) then return end
    label(e.driver and "Kierowca" or "Nowy kierowca",x+16,top-40,20,white,true)
    local fields={{"first","Imię"},{"last","Nazwisko"},{"reg","Auto"},{"cards","Karty"},{"note","Notatka"}}
    for i,f in ipairs(fields) do
        local y=top-60-(i-1)*64
        label(f[2],x+16,y-16,12,muted,true)
        box(x+10,y-62,w-20,42,card,9)
        local key,title=f[1],f[2]
        if key=="reg" or key=="cards" then
            local value
            if key=="reg" then value=(e.reg or "")~="" and K.upperText(e.reg) or nil
            else
                local list={}
                for _,c in ipairs(K.cardsSorted()) do if e.cards[c.id] then list[#list+1]=c end end
                value=K.cardsText(list)
            end
            if value then label(shortenedNote(value,w-60,15,true),x+24,y-48,15,white,true)
            else label(key=="reg" and "+ Dodaj auto" or "+ Dodaj kartę",x+24,y-48,15,lime,true) end
            label("›",x+w-28,y-49,20,white,true)
            target(x+10,y-62,w-20,42,function()
                if key=="reg" then e.carScroll=nil flow="drvCar"
                else
                    K.cardSel={driver=e.driver,cards=e.cards,done=function() flow,K.cardSel="drvEdit",nil end}
                    flow="drvCards"
                end
            end)
        else
            local value=e[key]
            if value=="" then label(key=="note" and "Np. Chłodnia, Kraj" or "Dotknij, aby wpisać",x+24,y-48,14,muted)
            else label(shortenedNote(value,w-48,15,true),x+24,y-48,15,white,true) end
            target(x+10,y-62,w-20,42,function()
                K.ask(title,e[key],function(text) e[key]=text end)
            end)
        end
    end
    local d=e.driver
    local half=(w-30)/2
    if d and not e.confirm then
        local expired=d.state=="expired"
        centeredButton(x+10,K.flowBottom+64,half,expired and "Przywróć" or "Wygaś",settingsShade,function()
            d.state=expired and "active" or "expired"
            K.saveEmp()
            flow,K.drvDraft=nil,nil
        end)
        centeredButton(x+20+half,K.flowBottom+64,half,"Usuń kierowcę",{187,35,57},function()
            K.drvDraft=nil
            K.askDeleteDrivers({d})
        end)
    end
    local ok=e.first:find("%S") or e.last:find("%S")
    centeredButton(x+10,K.flowBottom+12,half,"Anuluj",card,function() flow,K.drvDraft=nil,nil end)
    centeredButton(x+20+half,K.flowBottom+12,half,"Zapisz",ok and blue or card,K.saveDriver)
end
K.wideFlows.drvEdit=function(x,top,w) K.drawDriverEdit(x,top,w) end

-- Usuwanie kierowców: 1) czy usunąć też historię z raportów, 2) drugie potwierdzenie dla „usuń wszystko”.
function K.askDeleteDrivers(list,done)
    K.drvDelete={list=list,step=1,done=done}
    flow="drvDelete"
end
function K.deleteDrivers(list,purge)
    local data=K.empData()
    for _,d in ipairs(list) do
        for _,c in ipairs(K.cards()) do if c.driver==d.id then c.driver=nil end end
        if purge then
            for i=#data.drivers,1,-1 do if data.drivers[i]==d then table.remove(data.drivers,i) end end
            storage.project["emp-"..d.id.."-trips"]=nil
            storage.project["emp-"..d.id.."-memos"]=nil
        else
            d.state="deleted"
        end
        if K.firmSel==d.id then K.firmSel=nil end
        if K.driver==d then K.loadDriver(nil) end
    end
    K.saveEmp()
end
function K.drawDriverDelete(x,top,w)
    local c=K.drvDelete
    local n=#c.list
    local red={187,35,57}
    local finish=function(purge)
        K.deleteDrivers(c.list,purge)
        K.drvDelete,flow=nil,nil
        if c.done then c.done() end
    end
    local title=n==1 and TF("Usunąć kierowcę %s?",K.driverLabel(c.list[1])) or TP(n,"Usunąć %d kierowcę?","Usunąć %d kierowców?","Usunąć %d kierowców?")
    local y=top-40
    if c.step==1 then
        for i,line in ipairs(K.wrapText(title,w-32,18,2)) do label(line,x+16,y-(i-1)*24,18,white,true) end
        y=y-70
        for i,line in ipairs(K.wrapText(T("Usunąć też historię tras z raportów?"),w-32,15,2)) do label(line,x+16,y-(i-1)*20,15,white,true) y=y-20 end
        y=y-10
        for _,line in ipairs(K.wrapText(T("„Nie” – kierowca zniknie z listy i pulpitu, a jego trasy zostaną w raportach z dopiskiem „(usunięty)”."),w-32,13,4)) do label(line,x+16,y,13,muted) y=y-18 end
        centeredButton(x+10,K.flowBottom+116,w-20,"Nie, zostaw w raportach",blue,function() finish(false) end)
        centeredButton(x+10,K.flowBottom+64,w-20,"Tak, usuń wszystko",red,function() c.step=2 end)
        centeredButton(x+10,K.flowBottom+12,w-20,"Wróć",card,function() K.drvDelete,flow=nil,nil end)
    else
        label("Na pewno?",x+16,y,20,white,true)
        y=y-34
        for _,line in ipairs(K.wrapText(T("Trasy, rozliczenia i notatki tych kierowców zostaną usunięte na zawsze. Raporty nie będą ich zawierać. Tego nie można cofnąć."),w-56,14,5)) do label(line,x+16,y,14,{255,120,120},true) y=y-20 end
        centeredButton(x+10,K.flowBottom+64,w-20,"Usuń wszystko",red,function() finish(true) end)
        centeredButton(x+10,K.flowBottom+12,w-20,"Wróć",card,function() c.step=1 end)
    end
end
K.wideFlows.drvDelete=function(x,top,w) K.drawDriverDelete(x,top,w) end

-- Wybór kierowcy dla auta firmy (ekran auta).
function K.drawCarDriver(x,top,w)
    local car=K.carDriverFor
    label(car.reg,x+16,top-40,20,white,true)
    label("Przypisz kierowcę",x+16,top-66,13,muted,true)
    local list=K.sortedDrivers(false)
    K.carDrvScroll=K.carDrvScroll or {offset=0}
    local high=top-80
    local rows={{none=true}}
    for _,d in ipairs(list) do rows[#rows+1]={d=d} end
    local visible=K.listScroll(K.carDrvScroll,#rows,46,high,K.flowBottom+64)
    for i=1,math.min(visible,#rows-K.carDrvScroll.offset) do
        local r=rows[K.carDrvScroll.offset+i]
        local y=high-i*46
        local picked=r.d and K.carKey(r.d.reg)==K.carKey(car.reg)
        box(x+10,y+3,w-20,42,picked and blue or card,9)
        label(r.none and T("Brak kierowcy") or K.driverLabel(r.d),x+24,y+17,15,white,true)
        target(x+10,y+3,w-20,42,function()
            for _,d in ipairs(list) do
                if K.carKey(d.reg)==K.carKey(car.reg) then d.reg="" end
            end
            if r.d then r.d.reg=car.reg end
            K.saveEmp()
            flow,K.carDriverFor=nil,nil
        end)
    end
    centeredButton(x+10,K.flowBottom+12,w-20,"Wróć",card,function() flow,K.carDriverFor=nil,nil end)
end
K.wideFlows.carDriver=function(x,top,w) K.drawCarDriver(x,top,w) end

-- Profil pracodawcy: firma, Language, waluta, kopia, tryb.
function K.drawEmployerProfile(top)
    K.flowX,K.flowW=18,354
    if K.drawInput(18,top-50,354) then return end
    local data=K.empData()
    box(18,top-150,354,94,ink)
    label("Nazwa firmy",34,top-82,13,muted,true)
    box(32,top-138,326,44,card,9)
    label(data.company~="" and shortenedNote(data.company,300,15,true) or T("Wpisz nazwę firmy"),44,top-124,15,data.company~="" and white or muted,true)
    target(32,top-138,326,44,function()
        K.ask("Nazwa firmy",data.company,function(text)
            if text:find("%S") then data.company=text K.saveEmp() end
        end)
    end)
    local c=currentCurrency()
    K.languageButton(18,top-209,172,function() picker="lang" end)
    centeredButton(200,top-209,172,"Ustawienia",settingsShade,function() screen="Ustawienia" end)
    local buttons={
        {"Tryb: Kierowca",function() K.switchRole("driver") end},
        {"O aplikacji",function() K.aboutOpen=true end},
    }
    for i,b in ipairs(buttons) do
        centeredButton(18+((i-1)%2)*182,top-260-math.floor((i-1)/2)*51,172,b[1],b[3] or settingsShade,b[2])
    end
    K.drawLicenseRow(top-440)
    centeredButton(18,K.footerY(),354,"Wróć",card,K.goHome)
end
-- ===== Pierwszy start: język → informacja → rola → formularz =====
-- Język telefonu (Android); gdy nie ma tłumaczenia – angielski.
function K.autoLanguage()
    local sys=LOVE_LICENSE and LOVE_LICENSE.systemLanguage and LOVE_LICENSE.systemLanguage()
    for _,l in ipairs(LANGS) do if l.code==sys then return sys end end
    return "en"
end
function K.welcomeLogo(y)
    if entryIcons.logo then
        style.spriteMode(CENTER)
        sprite(entryIcons.logo,195,y,52*239/69,52)
    end
end
function K.drawWelcomeLang(top)
    -- Bez zapisanego wyboru: na bieżąco język telefonu.
    if not settings and not K.langChosen then
        local code=K.autoLanguage()
        if LANG~=code then setLanguage(code) end
    end
    local y=designHeight/2-110
    K.welcomeLogo(y+220+60)
    box(18,y,354,220,ink)
    local name=LANG
    for _,l in ipairs(LANGS) do if l.code==LANG then name=l.name end end
    style.font("HelveticaNeue-Bold") style.fontSize(13)
    local t="Language"
    label(t,195-textSize(t)/2,y+184,13,muted,true)
    style.fontSize(26)
    label(name,195-textSize(name)/2,y+146,26,white,true)
    K.languageButton(36,y+82,318,function() K.langBack="lang" welcome="langList" end)
    centeredButton(36,y+24,318,"Dalej",blue,function()
        saveSettings(LANG,(settings and settings.currency) or defaultCurrency(LANG))
        welcome="info"
    end)
    local lines=K.wrapText(T("Język zmienisz później w Profilu."),330,12,2)
    for i,line in ipairs(lines) do
        style.font("HelveticaNeue") style.fontSize(12)
        label(line,195-textSize(line)/2,y-24-(i-1)*16,12,muted)
    end
end
K.welcomeTexts={
    {"Drogi kierowco!","KierO zrobił kierowca dla kierowców. Z moich lat za kierownicą zebrałem tu sprawy, które w trasie zawsze trzeba mieć pod ręką: dniówki, bonusy, zaliczki, koszty, notatki, auta, dokumenty i zdjęcia CMR. Traktuj KierO jak swój notatnik trasy."},
    {"Drogi pracodawco!","KierO pomoże Ci pilnować podstawowych spraw Twoich kierowców: tras, dniówek, zaliczek, wypłat, aut i kart."},
    {"Twoje dane są tylko Twoje.","Aplikacja nikogo nie śledzi i nigdzie nie wysyła danych bez Twojej zgody. Wychodzi tylko to, co sam udostępnisz (np. zdjęcia CMR, załadunku i rozładunku)."},
}
function K.drawWelcomeInfo(top)
    -- Wysokość tekstu liczona przed rysowaniem, żeby całość zmieściła się na ekranie.
    local blocks,h={},0
    local size=14
    for _,b in ipairs(K.welcomeTexts) do
        local lines=K.wrapText(T(b[2]),318,size,12)
        blocks[#blocks+1]={title=K.upperText(T(b[1])),lines=lines}
        h=h+26+#lines*19+14
    end
    local boxH=h+90
    local y=math.max(20,designHeight/2-boxH/2-20)
    K.welcomeLogo(math.min(top-30,y+boxH+50))
    box(18,y,354,boxH,ink)
    local ty=y+boxH-36
    for _,b in ipairs(blocks) do
        -- W: nagłówki drukowanymi, wszystko wyśrodkowane.
        style.font("HelveticaNeue-Bold") style.fontSize(17)
        local tw=textSize(b.title)
        tw=math.min(318,tw)
        fitLabel(b.title,195-tw/2,ty,17,lime,true,318)
        ty=ty-26
        style.font("HelveticaNeue") style.fontSize(size)
        for _,line in ipairs(b.lines) do
            style.font("HelveticaNeue") style.fontSize(size)
            label(line,195-textSize(line)/2,ty,size,white) ty=ty-19
        end
        ty=ty-14
    end
    centeredButton(36,y+18,318,"OK",blue,function() welcome="role" end)
end
function K.empPrice()
    local p=LOVE_LICENSE and LOVE_LICENSE.price and LOVE_LICENSE.price("employer") or ""
    return p~="" and p or "19,99 zł"
end
function K.drawWelcomeRole(top)
    local y=designHeight/2-170
    K.welcomeLogo(y+340+50)
    box(18,y+24,354,316,ink)
    style.font("HelveticaNeue-Bold") style.fontSize(21)
    local t=T("Witaj w aplikacji KierO")
    label(t,195-textSize(t)/2,y+300,21,white,true)
    style.fontSize(14)
    t=T("Wybierz tryb")
    label(t,195-textSize(t)/2,y+272,14,muted,true)
    local price=LOVE_LICENSE and LOVE_LICENSE.price and LOVE_LICENSE.price() or ""
    if price=="" then price="9,99 zł" end
    local roles={
        {"Kierowca",blue,TF("14 dni za darmo, potem %s jednorazowo",price),function() welcome="driver" end},
        {"Pracodawca",{255,226,120},TF("7 dni za darmo, potem %s jednorazowo",K.empPrice()),function() welcome="employer" end},
    }
    for i,r in ipairs(roles) do
        local by=y+158-(i-1)*112
        box(36,by,318,96,r[2],16)
        style.font("HelveticaNeue-Bold") style.fontSize(24)
        local title=K.upperText(T(r[1]))
        local dark=r[2]~=blue
        label(title,195-textSize(title)/2,by+52,24,dark and {20,24,32} or white,true)
        style.fontSize(12)
        local sub=r[3]
        label(sub,195-textSize(sub)/2,by+22,12,dark and {40,46,60} or white,true)
        target(36,by,318,96,r[4])
    end
    K.languageButton(65,y-60,260,function() K.langBack="role" welcome="langList" end)
end

-- Przełączenie trybu (Profil): dane obu trybów zostają.
function K.switchRole(role)
    -- T: pierwsze wejście w tryb pracodawcy uruchamia jego 7 dni próby.
    if role=="employer" and LOVE_LICENSE and LOVE_LICENSE.startEmployer then LOVE_LICENSE.startEmployer() end
    profile.role=role
    profile.welcomeDone=true
    storage.project["driver-profile"]=profile
    storage.project:flush()
    setup()
end

-- Ekran powitalny pracodawcy: imię, nazwisko i nazwa firmy na jednym ekranie.
function K.drawEmployerWelcome(top)
    K.flowX,K.flowW=18,354
    if K.drawInput(18,top-50,354) then return end
    local data=K.empData()
    K.empForm=K.empForm or {first=profile.first or "",last=profile.last or ""}
    local f=K.empForm
    local y=designHeight/2+190
    box(18,y-380,354,380,ink)
    label("Profil pracodawcy",34,y-40,20,white,true)
    local fields={
        {"Imię",f.first,"Wpisz imię",function(text) f.first=text end},
        {"Nazwisko",f.last,"Wpisz nazwisko",function(text) f.last=text end},
        {"Nazwa firmy",data.company,"Wpisz nazwę firmy",function(text) data.company=text end},
    }
    for i,fd in ipairs(fields) do
        local fy=y-74-(i-1)*78
        label(fd[1],34,fy,13,muted,true)
        box(32,fy-54,326,44,card,9)
        local v=fd[2] or ""
        label(v~="" and shortenedNote(v,300,15,true) or T(fd[3]),44,fy-40,15,v~="" and white or muted,true)
        target(32,fy-54,326,44,function() K.ask(fd[1],v,fd[4]) end)
    end
    label("Nazwa firmy pojawi się na Pulpicie firmy.",34,y-318,12,muted)
    local ok=data.company:find("%S") and f.first:find("%S") and f.last:find("%S")
    centeredButton(32,y-366,108,"Wróć",card,function() welcome="role" end)
    centeredButton(150,y-366,208,"Rozpocznij",ok and blue or card,function()
        if not ok then return end
        profile.first,profile.last=f.first,f.last
        profile.helloPending=true
        K.empForm=nil
        K.saveEmp()
        K.switchRole("employer")
    end)
end

-- AD: nagłówek notatek firmy (zamiast paska „Dni w trasie”).
function K.drawFirmNotesHead(top)
    local y=top-56
    box(18,y-90,354,90,routeRed)
    label("NOTATKI FIRMY",32,y-30,12,white,true)
    fitLabel(K.upperText(K.empData().company or ""),32,y-66,22,white,true,320)
end

-- X: jednorazowy ekran „Witaj” po pierwszym wejściu na pulpit.
K.helloDriver={
    "Na dobry początek sugerujemy uzupełnić w menu zakładki Auta i Dokumenty (nie jest to obowiązkowe), razem z datami ważności (przegląd auta, prawo jazdy, karty). KierO przypomni Ci, zanim coś się skończy, a do każdej trasy wybierzesz auto i kartę jednym dotknięciem.",
    "Trasy możesz też uzupełniać wstecz, nawet z całego roku, i mieć pełną rozpiskę zarobków.",
    "Wszystko znajdziesz w menu pod trzema kropkami •••.",
}
K.helloEmployer={
    "Na początek sugerujemy uzupełnić w menu zakładki Auta i Karty (nie jest to obowiązkowe), z datami przeglądów i ważności. KierO będzie pilnował terminów za Ciebie.",
    "Potem możesz dodać kierowców i przypisać im auta i karty. Przy każdej kolejnej trasie wszystko będzie pod ręką.",
    "Wszystko znajdziesz w menu pod trzema kropkami •••.",
}
function K.drawHello(top)
    hits={}
    K.overlayBegin()
    style.fill(0,0,0,150)
    rect(0,0,390,designHeight)
    local emp=K.isEmployer()
    local title=emp and TF("Witaj, prezesie firmy %s!",K.empData().company or "") or TF("Witaj, %s!",profile.first or "")
    title=K.upperText(title)
    local size=14
    local blocks,h={},0
    -- Nagłówek może zająć dwie linie (długa nazwa firmy).
    style.font("HelveticaNeue-Bold") style.fontSize(19)
    local tl={}
    local line=""
    for word in title:gmatch("%S+") do
        local try=line=="" and word or line.." "..word
        if textSize(try)<=318 then line=try else
            if line~="" then tl[#tl+1]=line end
            line=word
        end
    end
    if line~="" then tl[#tl+1]=line end
    for _,text in ipairs(emp and K.helloEmployer or K.helloDriver) do
        local lines=K.wrapText(T(text),318,size,12)
        blocks[#blocks+1]=lines
        h=h+#lines*19+14
    end
    local boxH=h+#tl*26+100
    local y=math.max(20,designHeight/2-boxH/2)
    box(18,y,354,boxH,ink)
    local ty=y+boxH-38
    for _,l in ipairs(tl) do
        style.font("HelveticaNeue-Bold") style.fontSize(19)
        local tw=textSize(l)
        tw=math.min(318,tw)
        fitLabel(l,195-tw/2,ty,19,lime,true,318)
        ty=ty-26
    end
    ty=ty-8
    for _,lines in ipairs(blocks) do
        for _,l in ipairs(lines) do
            style.font("HelveticaNeue") style.fontSize(size)
            label(l,195-textSize(l)/2,ty,size,white)
            ty=ty-19
        end
        ty=ty-14
    end
    centeredButton(36,y+18,318,"Dalej",blue,function()
        profile.helloPending=nil
        storage.project["driver-profile"]=profile
        storage.project:flush()
    end)
    K.overlayEnd()
end

-- ===== Resetuj: wszystko od nowa =====
function K.openReset()
    K.resetStep=1
    flow="reset"
end
function K.drawReset(x,top,w)
    local red={187,35,57}
    local y=top-40
    if K.resetStep==1 then
        label("Zacząć od nowa?",x+16,y,20,white,true)
        y=y-36
        for _,line in ipairs(K.wrapText(T("Wszystko, co zapisałeś w KierO, zostanie usunięte z telefonu: trasy i rozliczenia, notatki, auta, dokumenty, karty i kierowcy, a także Twoje ustawienia. Tego nie da się cofnąć."),w-40,14,8)) do
            label(line,x+16,y,14,white) y=y-20
        end
        y=y-12
        for _,line in ipairs(K.wrapText(T("Jeśli chcesz zachować dane, najpierw zrób kopię zapasową w Profilu."),w-40,13,4)) do
            label(line,x+16,y,13,muted) y=y-18
        end
        centeredButton(x+10,K.flowBottom+116,w-20,"Kopia zapasowa",settingsShade,function() flow=nil K.openBackup() end)
        centeredButton(x+10,K.flowBottom+64,w-20,"Usuń wszystko i zacznij od nowa",red,function() K.resetStep=2 end)
        centeredButton(x+10,K.flowBottom+12,w-20,"Wróć",card,function() flow=nil end)
    else
        label("Na pewno?",x+16,y,20,white,true)
        y=y-34
        for _,line in ipairs(K.wrapText(T("Wszystkie dane zostaną usunięte na zawsze. Zakup pełnej wersji zostaje."),w-56,14,4)) do
            label(line,x+16,y,14,{255,120,120},true) y=y-20
        end
        centeredButton(x+10,K.flowBottom+64,w-20,"Usuń wszystko",red,K.resetAll)
        centeredButton(x+10,K.flowBottom+12,w-20,"Wróć",card,function() K.resetStep=1 end)
    end
end
K.wideFlows.reset=function(x,top,w) K.drawReset(x,top,w) end
function K.resetAll()
    if K.wipeDocFiles then pcall(K.wipeDocFiles) end
    for _,key in ipairs(storage.project:keys()) do storage.project[key]=nil end
    K.rests=nil
    -- Dwa zapisy: drugi nadpisuje też kopię .bak (stare dane nie zostają w telefonie).
    storage.project:flush()
    storage.project:flush()
    flow,menu,picker,K.resetStep=nil,false,nil,nil
    K.langChosen,K.langBack,K.empForm,K.firmSel,K.firmPage=nil,nil,nil,nil,nil
    setup()
end

-- ===== Raporty pracodawcy =====
function K.repState()
    if not K.rep then
        local data=K.empData()
        local saved=data.report or {}
        local today=todayNoon()
        K.rep={mode=saved.mode or 2,anchor=today,first=today-30*86400,last=today,
            sort=saved.sort or "name",desc=saved.desc or false,sel={},query=""}
        if saved.sel then
            for _,id in ipairs(saved.sel) do K.rep.sel[id]=true end
        else
            for _,d in ipairs(data.drivers) do if d.state=="active" then K.rep.sel[d.id]=true end end
        end
    end
    return K.rep
end
function K.saveRep()
    local r=K.rep
    local sel={}
    for id,on in pairs(r.sel) do if on then sel[#sel+1]=id end end
    K.empData().report={mode=r.mode,sort=r.sort,desc=r.desc,sel=sel}
    K.saveEmp()
    r.cache=nil
end
-- Podsumowanie jednego kierowcy (bez zmiany wczytanego kierowcy).
function K.aggregateFor(d,first,last,today)
    local a,h,p=activeTrip,tripHistory,K.pending
    local st=storage.project[K.tripsKey(d)]
    if type(st)~="table" then st={} end
    activeTrip,tripHistory=st.active,st.history or {}
    local ok,res=pcall(aggregate,first,last,today)
    activeTrip,tripHistory,K.pending=a,h,p
    if not ok then error(res) end
    return res
end
function K.repRows(first,last)
    local r=K.repState()
    local key=first..":"..last..":"..r.sort..tostring(r.desc)
    if r.cache and r.cacheKey==key then return r.cache end
    local rows,total={},{days=0,trips=0,earned=0,base=0,bonuses=0,advances=0,plus=0,minus=0,net=0,gross=0,paid=0,unpaid=0}
    for _,d in ipairs(K.sortedDrivers(true)) do
        if r.sel[d.id] then
            local data=K.aggregateFor(d,first,last,todayNoon())
            local row={d=d,days=data.days,trips=data.trips,earned=data.earned-(data.base or 0),base=data.base or 0,
                bonuses=entryTotal(data,"bonuses"),advances=entryTotal(data,"advances"),
                plus=entryTotal(data,"extrasPlus"),minus=entryTotal(data,"extrasMinus"),net=data.paid+data.unpaid,paid=data.paid,unpaid=data.unpaid,
                gross=K.earnedTotal(data,data.earned)}
            rows[#rows+1]=row
            for k in pairs(total) do total[k]=total[k]+row[k] end
        end
    end
    local field={name=nil,net="gross",bonuses="bonuses",advances="advances",days="days"}
    table.sort(rows,function(a,b)
        local fa=field[r.sort]
        if fa and a[fa]~=b[fa] then
            if r.desc then return a[fa]<b[fa] end
            return a[fa]>b[fa]
        end
        local la,lb=K.upperText((a.d.last or "").." "..(a.d.first or "")),K.upperText((b.d.last or "").." "..(b.d.first or ""))
        if r.sort=="name" and r.desc then return la>lb end
        return la<lb
    end)
    r.cache,r.cacheKey,r.total=rows,key,total
    return rows
end
function K.drawReports(top)
    K.flowX,K.flowW=18,354
    local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
    local r=K.repState()
    local today=todayNoon()
    if r.picker then
        local p=r.picker
        box(18,top-482,354,414,ink)
        p.plain=true
        drawMonth(18,top-62,354,p,p.field=="first" and "Data od" or "Data do",function(date)
            r[p.field]=date
            r.picker,r.cache=nil,nil
        end)
        centeredButton(28,top-467,334,"Anuluj",card,function() r.picker=nil end)
        return
    end
    -- Kierowcy w raporcie.
    local count,all=0,0
    for _,d in ipairs(K.empData().drivers) do
        all=all+1
        if r.sel[d.id] then count=count+1 end
    end
    centeredButton(18,top-100,354,TF("Kierowcy: %d z %d",count,all).."  ▾",ink,function()
        r.pickScroll={offset=0}
        flow="repPick"
    end)
    -- Okres.
    local names={"Od – do","Miesiąc","Kwartał","Rok"}
    local qw=(354-24)/4
    for i,title in ipairs(names) do
        local mode=i
        centeredButton(18+(i-1)*(qw+8),top-150,qw,title,r.mode==i and blue or ink,function()
            r.mode=mode
            K.saveRep()
        end)
    end
    local first,last,title=periodBounds(r.mode,r.anchor)
    if r.mode==1 then
        first,last=r.first,r.last
        for i,field in ipairs({"first","last"}) do
            local key=field
            local date=r[key]
            centeredButton(18+(i-1)*181,top-200,173,(i==1 and T("Od") or T("Do")).."  "..os.date("%d.%m.%Y",date),card,function()
                local t=os.date("*t",date)
                r.picker={year=t.year,month=t.month,selected=date,field=key}
            end)
        end
    else
        box(18,top-200,354,43,ink)
        style.font("HelveticaNeue-Bold")
        style.fontSize(16)
        label(title,195-textSize(title)/2,top-188,16,white,true)
        for _,dir in ipairs({-1,1}) do
            local step=dir
            centeredButton(dir<0 and 18 or 325,top-200,47,dir<0 and "‹" or "›",card,function()
                local t=os.date("*t",first)
                r.anchor=noon(t.year,t.month+step*({1,1,3,12})[r.mode],1)
                r.cache=nil
            end)
        end
    end
    if first>last then
        label("Data końcowa jest wcześniejsza niż początek.",22,top-240,14,white,true)
        return
    end
    local rows=K.repRows(first,last)
    local tot=r.total
    -- Suma.
    local y=top-208
    box(18,y-116,354,116,ink)
    label("RAZEM",32,y-22,11,muted,true)
    style.font("HelveticaNeue-Bold")
    style.fontSize(18)
    -- AP: na górze Suma zarobiona, pod nią to, co jeszcze zostało do wypłaty (bez tras oznaczonych Wypłacono).
    local v=T("Suma zarobiona")..": "..money(tot.gross)
    local vw=textSize(v)
    if vw>260 then fitLabel(v,98,y-24,18,white,true,260) else label(v,358-vw,y-24,18,white,true) end
    label(TP(tot.trips,"%d trasa","%d trasy","%d tras").." · "..TP(tot.days,"%d dzień","%d dni","%d dni"),32,y-44,13,white,true)
    style.font("HelveticaNeue-Bold")
    style.fontSize(13)
    local g=T("Zostało do wypłaty")..": "..money(tot.unpaid)
    local gw=textSize(g)
    if gw>200 then fitLabel(g,158,y-44,13,lime,true,200) else label(g,358-gw,y-44,13,lime,true) end
    -- AG: kwoty w dwóch równych kolumnach, każda w swojej połowie.
    fitLabel(T("Dniówki")..": "..money(tot.earned),32,y-64,12,muted,true,160)
    fitLabel(T("Wypłacono")..": "..money(tot.paid),200,y-64,12,blue,true,158)
    fitLabel(T("Wypłacone zaliczki")..": "..money(tot.advances),32,y-84,12,orange,true,160)
    fitLabel(T("Bonusy")..": "..money(tot.bonuses),200,y-84,12,yellow,true,158)
    fitLabel(T("Zwroty")..": "..money(tot.plus),32,y-104,12,credit,true,160)
    fitLabel(T("Potrącenia")..": "..money(tot.minus),200,y-104,12,{255,140,140},true,158)
    y=y-124
    -- Sortowanie.
    local sorts={{"name","Nazwisko"},{"net","Zarobki"},{"bonuses","Bonusy"},{"advances","Zaliczki"},{"days","Dni"}}
    local sw=(354-32)/5
    for i,sdef in ipairs(sorts) do
        local bx=18+(i-1)*(sw+8)
        local on=r.sort==sdef[1]
        if on then box(bx-2,y-40,sw+4,38,blue,9) end
        local arrow=on and (r.desc and " ▲" or " ▼") or ""
        if on and sdef[1]=="name" then arrow=r.desc and " ▼" or " ▲" end
        centeredButton(bx,y-38,sw,T(sdef[2])..arrow,card,function()
            if r.sort==sdef[1] then r.desc=not r.desc else r.sort,r.desc=sdef[1],false end
            K.saveRep()
        end)
    end
    y=y-46
    -- Tabela kierowców.
    if #rows==0 then label("Zaznacz kierowców do raportu.",18,y-24,14,muted,true) end
    r.scroll=r.scroll or {offset=0}
    local high=y
    local visible=K.listScroll(r.scroll,#rows,58,high,footer+108)
    for i=1,math.min(visible,#rows-r.scroll.offset) do
        local row=rows[r.scroll.offset+i]
        local ry=high-i*58
        local d=row.d
        box(18,ry+4,354,52,d.state=="active" and card or {48,52,62})
        local name=K.driverLabel(d)
        if d.state=="deleted" then name=name.." ("..T("usunięty")..")"
        elseif d.state=="expired" then name=name.." ("..T("wygaszony")..")" end
        label(shortenedNote(name,200,14,true),30,ry+32,14,white,true)
        style.font("HelveticaNeue-Bold")
        style.fontSize(15)
        local nv=money(row.gross)
        label(nv,360-textSize(nv),ry+31,15,white,true)
        local line=TP(row.days,"%d dzień","%d dni","%d dni").." · "..T("Zaliczki")..": "..moneyShort(row.advances).." · "..T("Zostało do wypłaty")..": "..moneyShort(row.unpaid)
        label(shortenedNote(line,330,11,true),30,ry+12,11,muted,true)
        target(18,ry+4,354,52,function()
            -- Raport tego kierowcy za ten sam okres.
            K.openDriver(d)
            report={mode=r.mode,anchor=r.anchor,first=r.first,last=r.last}
            screen,K.summaryBack="Podsumowanie","Raporty"
        end)
    end
    centeredButton(18,footer+52,354,"CSV / Excel",green,function() K.exportReportCSV(rows,tot,first,last,title) end)
    centeredButton(18,footer,354,"Wróć",card,function() K.leaveDriver() end)
end
function K.exportReportCSV(rows,tot,first,last,title)
    local english=LANG=="en"
    local sep=english and "," or ";"
    local function amount(cents)
        local text=string.format("%.2f",(cents or 0)/100)
        if not english then text=(text:gsub("%.",",")) end
        return text
    end
    local function cell(value)
        value=tostring(value or "")
        if value:find('[";,\n]') then value='"'..value:gsub('"','""')..'"' end
        return value
    end
    local lines={cell(K.empData().company)..sep..cell(os.date("%d.%m.%Y",first).." – "..os.date("%d.%m.%Y",last))}
    local header={"Kierowca","Rejestracja","Notatka","Status","Trasy","Dni w trasie","Podstawa","Dniówki","Bonusy","Potrącenia","Suma zarobiona","Wypłacone zaliczki","Koszty do zwrotu","Wypłacono","Zostało do wypłaty"}
    local row={}
    for i,h in ipairs(header) do row[i]=cell(T(h)) end
    lines[#lines+1]=table.concat(row,sep)
    local status={active="Aktywny",expired="Wygaszony",deleted="Usunięty"}
    for _,r in ipairs(rows) do
        local d=r.d
        lines[#lines+1]=table.concat({cell(K.driverLabel(d)),cell(d.reg),cell(d.note),cell(T(status[d.state])),
            tostring(r.trips),tostring(r.days),amount(r.base),amount(r.earned),amount(r.bonuses),amount(r.minus),
            amount(r.gross),amount(r.advances),amount(r.plus),amount(r.paid),amount(r.unpaid)},sep)
    end
    lines[#lines+1]=table.concat({cell(T("Razem")),"","","",tostring(tot.trips),tostring(tot.days),amount(tot.base),amount(tot.earned),
        amount(tot.bonuses),amount(tot.minus),amount(tot.gross),amount(tot.advances),amount(tot.plus),amount(tot.paid),amount(tot.unpaid)},sep)
    local name="KierO_raport_"..os.date("%d%m%y",first).."_"..os.date("%d%m%y",last)..".csv"
    K.shareData(name,function() return "\239\187\191"..table.concat(lines,"\r\n").."\r\n" end,"text/csv")
end
-- Wybór kierowców do raportu: wyszukiwarka, skróty, grupy.
function K.drawRepPick(x,top,w)
    local r=K.repState()
    if K.drawInput(x,top,w) then return end
    label("Kierowcy w raporcie",x+16,top-40,19,white,true)
    box(x+10,top-94,w-20,40,card,9)
    label(r.query~="" and r.query or T("Szukaj: nazwisko, rejestracja, notatka"),x+24,top-80,14,r.query~="" and white or muted,r.query~="")
    target(x+10,top-94,w-20,40,function()
        K.ask("Szukaj",r.query,function(text) r.query=text r.pickScroll={offset=0} end)
    end)
    local q=K.upperText(r.query or "")
    local function matches(d)
        if q=="" then return true end
        local hay=K.upperText(K.driverLabel(d).." "..(d.reg or "").." "..(d.note or ""))
        return hay:find(q,1,true)~=nil
    end
    local all=K.sortedDrivers(true)
    local rows={}
    local titles={active="Aktywni",expired="Wygaszeni",deleted="Usunięci"}
    local last
    for _,d in ipairs(all) do
        if matches(d) then
            if d.state~=last then rows[#rows+1]={title=titles[d.state]} last=d.state end
            rows[#rows+1]={d=d}
        end
    end
    local bw=(w-44)/4
    local shortcuts={
        {"Wszyscy",function() for _,d in ipairs(all) do r.sel[d.id]=true end end},
        {"Aktywni",function() r.sel={} for _,d in ipairs(all) do if d.state=="active" then r.sel[d.id]=true end end end},
        {"Wyczyść",function() r.sel={} end},
        {"Widoczni",function() for _,row in ipairs(rows) do if row.d then r.sel[row.d.id]=true end end end},
    }
    for i,sc in ipairs(shortcuts) do
        centeredButton(x+10+(i-1)*(bw+8),top-146,bw,sc[1],settingsShade,function() sc[2]() K.saveRep() end)
    end
    local high=top-152
    local visible=K.listScroll(r.pickScroll,#rows,44,high,K.flowBottom+64)
    for i=1,math.min(visible,#rows-r.pickScroll.offset) do
        local row=rows[r.pickScroll.offset+i]
        local y=high-i*44
        if row.title then
            label(row.title,x+16,y+14,12,muted,true)
        else
            local d=row.d
            box(x+10,y+3,w-20,40,card,9)
            K.checkCircle(x+32,y+23,r.sel[d.id])
            label(shortenedNote(K.driverLabel(d),w-80,14,true),x+50,y+16,14,d.state=="active" and white or muted,true)
            target(x+10,y+3,w-20,40,function()
                r.sel[d.id]=not r.sel[d.id] or nil
                K.saveRep()
            end)
        end
    end
    centeredButton(x+10,K.flowBottom+12,w-20,"Gotowe",blue,function() flow=nil end)
end
K.wideFlows.repPick=function(x,top,w) K.drawRepPick(x,top,w) end

-- ===== BG: Tachograf – pauzy tygodniowe (tylko informacyjnie, bez liczenia czasu jazdy) =====
-- Regularna ≥ 45 h, skrócona ≥ 24 h; brak do 45 h oddaje się jednym ciągiem do końca 3. tygodnia
-- po tygodniu skróconej pauzy; następna pauza najpóźniej 6×24 h po końcu poprzedniej.
K.H=3600
-- BZ: u pracodawcy każdy pracownik ma własne pauzy (K.restDriver – podgląd w spisie firmy).
function K.restKey()
    local d=K.restDriver or K.driver
    if K.isEmployer() and d and not d.firm then return "emp-"..d.id.."-rests" end
    return "kiero-rests"
end
function K.restAllowed()
    if not K.isEmployer() then return true end
    return K.driver and not K.driver.firm and not K.readOnly() or false
end
function K.restData()
    local key=K.restKey()
    if not K.rests or K.restsFor~=key then
        local d=storage.project[key]
        K.rests=type(d)=="table" and d or {}
        K.rests.list=K.rests.list or {}
        K.restsFor=key
    end
    return K.rests
end
function K.saveRests() storage.project[K.restKey()]=K.restData() end
function K.restSorted()
    local l={}
    for _,r in ipairs(K.restData().list) do l[#l+1]=r end
    table.sort(l,function(a,b) return a.start>b.start end)
    return l
end
function K.restOngoing()
    for _,r in ipairs(K.restData().list) do if not r.finish then return r end end
end
function K.restKind(r)
    if not r.finish then return nil end
    local h=(r.finish-r.start)/K.H
    if h>=45 then return "regular" elseif h>=24 then return "reduced" end
    return "short"
end
K.restKindName={regular="Regularna",reduced="Skrócona",short="Za krótka (< 24 h)"}
function K.restDebt(r)
    if K.restKind(r)~="reduced" then return 0 end
    return 45*K.H-(r.finish-r.start)
end
function K.weekStart(ts)
    local t=os.date("*t",ts)
    local wd=(t.wday+5)%7
    return os.time{year=t.year,month=t.month,day=t.day-wd,hour=0,min=0,sec=0}
end
-- Termin oddania: poniedziałek 00:00 po 3. tygodniu (= niedziela 24:00).
function K.restDeadline(r)
    local ws=os.date("*t",K.weekStart(r.start))
    return os.time{year=ws.year,month=ws.month,day=ws.day+28,hour=0,min=0,sec=0}
end
function K.restDay(ts)
    local t=os.date("*t",ts)
    return T(weekdays[(t.wday+5)%7+1]).." "..os.date("%d.%m",ts)
end
function K.restWhen(ts) return K.restDay(ts)..os.date(", %H:%M",ts) end
-- BK: termin pokazujemy jako 23:59 (minuta zapasu).
function K.restDeadlineText(r) return K.restDay(K.restDeadline(r)-60)..", 23:59" end
-- BM: dwie ostatnie pauzy tygodniowe skrócone pod rząd (bez regularnej pomiędzy) → para lub nil.
function K.restTwoReduced()
    local weekly={}
    for _,r in ipairs(K.restSorted()) do
        local k=K.restKind(r)
        if k=="regular" or k=="reduced" then weekly[#weekly+1]=r end
        if #weekly==2 then break end
    end
    if #weekly==2 and K.restKind(weekly[1])=="reduced" and K.restKind(weekly[2])=="reduced" then
        return weekly[1],weekly[2]
    end
end
-- BK: najpóźniejszy start oddania = 23:59 dnia terminu minus wszystkie długi z tym samym lub wcześniejszym terminem.
-- BM: przy dwóch skróconych pod rząd oddanie przed następną pauzą regularną (doklejone do niej).
function K.restLatestStart(r)
    local a,b=K.restTwoReduced()
    if (r==a or r==b) and not (a.paid or b.paid) then
        local total=K.restDebt(a)+K.restDebt(b)
        local nxt=a.finish+144*K.H-total
        local normal=math.min(K.restDeadline(a),K.restDeadline(b))-60-total-9*K.H
        if nxt<normal then return nxt,total,true end
    end
    local finish=K.restDeadline(r)-60
    local total=0
    for _,u in ipairs(K.restUnpaid()) do
        if K.restDeadline(u)<=K.restDeadline(r) then total=total+K.restDebt(u) end
    end
    return finish-total-9*K.H,total,false
end
-- Oddanie łączy się z odpoczynkiem min. 9 h: razem bez przerwy.
function K.restBlock(r)
    local d=K.restDebt(r)
    return d,d+9*K.H
end
function K.restPaidText(r)
    if r.paidBy then
        for _,o in ipairs(K.restData().list) do
            if o.id==r.paidBy and o.finish then
                return TF("Oddano ✓ w pauzie %s–%s",os.date("%d.%m",o.start),os.date("%d.%m",o.finish))
            end
        end
    end
    return TF("Oddano ✓ %s",os.date("%d.%m.%Y",r.paid))
end
-- BZ: spis firmy – niespłacone skrócone pauzy wszystkich pracowników.
function K.firmRestDebts()
    local out={}
    for _,d in ipairs(K.empData().drivers) do
        if d.state=="active" then
            K.restDriver=d
            for _,r in ipairs(K.restUnpaid()) do
                local ls=K.restLatestStart(r)
                local dd,blk=K.restBlock(r)
                out[#out+1]={d=d,r=r,ls=ls,debt=dd,blk=blk,pair=select(3,K.restLatestStart(r)),
                    deadline=K.restDeadlineText(r),st=K.restStatusColor(r)}
            end
            K.restDriver=nil
        end
    end
    K.rests=nil
    table.sort(out,function(a,b) return a.ls<b.ls end)
    return out
end
function K.drawFirmRests(top)
    if K.driver and not flow then K.loadDriver(nil) end
    local footer=K.backFooter(math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10))
    local list=K.firmRestDebts()
    local y=top-58
    if #list==0 then
        label("Nikt nie ma pauz do oddania",22,y-20,15,muted)
        return
    end
    K.firmRestScroll=K.firmRestScroll or {offset=0}
    local visible=K.listScroll(K.firmRestScroll,#list,104,y,footer)
    for i=1,math.min(visible,#list-K.firmRestScroll.offset) do
        local e=list[K.firmRestScroll.offset+i]
        local r=e.r
        local by=y-100
        K.alertFrame(15,by-3,360,102,16,e.st)
        box(18,by,354,96,ink,10)
        local nm=K.tileName(e.d)
        fitLabel(nm,30,y-24,15,white,true,190)
        style.font("HelveticaNeue-Bold") style.fontSize(12)
        local rng=os.date("%d.%m",r.start).."–"..os.date("%d.%m",r.finish)
        label(rng,358-textSize(rng),y-22,12,muted,true)
        fitLabel(e.pair and TF("Do oddania: %s jednym ciągiem",K.hm(e.debt)) or TF("Do oddania: %s + 9 h = %s bez przerwy",K.hm(e.debt),K.hm(e.blk)),
            30,y-44,13,e.st and {255,120,120} or orange,true,330)
        fitLabel(TF("Zacznij oddawać najpóźniej: %s",K.restWhen(e.ls)),30,y-64,13,e.ls<os.time() and {255,120,120} or white,true,330)
        fitLabel(TF("by skończyć w terminie: %s",e.deadline),30,y-84,12,muted,false,330)
        local de,rr=e.d,r
        target(18,by,354,96,function()
            K.openDriver(de)
            screen="Pauzy tygodniowe"
            K.restCtx={rest=rr}
            flow="restEdit"
        end)
        y=y-104
    end
end
-- BX: następna pauza tygodniowa ≤ 144 h; po dwóch skróconych oddanie idzie PRZED nią.
function K.restNextStart(last)
    local nxt=last.finish+144*K.H
    local a,b=K.restTwoReduced()
    if a and a==last and not (a.paid or b.paid) then nxt=nxt-K.restDebt(a)-K.restDebt(b) end
    return nxt
end
-- BM: dwie pauzy tygodniowe zaczęte w tym samym tygodniu – podejrzane daty.
function K.restSameWeek(r)
    local k=K.restKind(r)
    if k~="regular" and k~="reduced" then return false end
    for _,o in ipairs(K.restData().list) do
        local ok=K.restKind(o)
        if o~=r and (ok=="regular" or ok=="reduced") and K.weekStart(o.start)==K.weekStart(r.start) then return true end
    end
    return false
end
function K.hm(sec)
    local mins=math.max(0,math.floor(sec/60+0.5))
    local h,m=math.floor(mins/60),mins%60
    if m==0 then return TF("%d h",h) end
    return TF("%d h %d min",h,m)
end
function K.restLastWeekly()
    for _,r in ipairs(K.restSorted()) do
        local k=K.restKind(r)
        if k=="regular" or k=="reduced" then return r end
    end
end
function K.restUnpaid()
    local out={}
    for _,r in ipairs(K.restSorted()) do
        if K.restKind(r)=="reduced" and not r.paid then out[#out+1]=r end
    end
    return out
end
function K.restAlert()
    local now=os.time()
    for _,r in ipairs(K.restUnpaid()) do
        if K.restDeadline(r)-now<=7*86400 then return true end
    end
    if not K.restOngoing() then
        local l=K.restLastWeekly()
        if l and l.finish+144*K.H-now<=24*K.H then return true end
    end
    return false
end
function K.restAfterFinish(r)
    K.saveRests()
    -- BY: nadwyżka ponad wymagane (regularna 45 h, krótka pauza 9 h) spłaca całe zaległe od najstarszej.
    local k=K.restKind(r)
    local need=k=="regular" and 45*K.H or (k=="short" and 9*K.H) or nil
    local excess=need and (r.finish-r.start)-need or 0
    if excess>0 then
        local list=K.restUnpaid()
        table.sort(list,function(a,b) return a.start<b.start end)
        local pays,sum={},0
        for _,u in ipairs(list) do
            local d=K.restDebt(u)
            if u~=r and u.start<r.start and sum+d<=excess+59 and r.start<K.restDeadline(u) then
                pays[#pays+1]=u
                sum=sum+d
            end
        end
        if #pays>0 then
            K.restCtx={rest=r,pays=pays,need=need,sum=sum}
            flow="restPay"
            return
        end
    end
    flow=nil
end
function K.restOpenTime(r,field,isNew)
    local ts=r[field] or os.time()
    local t=os.date("*t",ts)
    K.restCtx={rest=r,field=field,isNew=isNew,h=t.hour,m=t.min,
        cal={year=t.year,month=t.month,selected=noon(t.year,t.month,t.day),plain=true,restMarks=true}}
    flowError=nil
    flow="restTime"
end
function K.restStatusColor(r)
    if r.paid or K.restKind(r)~="reduced" then return nil end
    local left=K.restDeadline(r)-os.time()
    if left<=0 then return "expired" elseif left<=7*86400 then return "soon" end
end

-- BZ: pracodawca – pasek z nazwiskiem oglądanego pracownika.
function K.restWho(top)
    if K.isEmployer() and K.driver and not K.driver.firm then
        box(18,top-94,354,40,ink)
        fitLabel(K.driverLabel(K.driver),32,top-81,16,white,true,326)
        return top-46
    end
    return top
end
function K.drawRests(top)
    K.flowX,K.flowW=18,354
    if K.drawInput(18,top-50,354) then return end
    local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
    footer=K.homeBack(footer)
    top=K.restWho(top)
    local note=T("Orientacyjnie – obowiązują wskazania tachografu i przepisy.")
    style.font("HelveticaNeue") style.fontSize(10)
    local ns=math.min(10,10*350/math.max(1,textSize(note)))
    style.fontSize(ns)
    label(note,195-textSize(note)/2,footer,ns,muted)
    footer=footer+20
    local now=os.time()
    local y=top-56
    local on=K.restOngoing()
    local h=180
    if not on and K.restTwoReduced() then h=198 end
    box(18,y-h,354,h,ink)
    local half=(354-30)/2
    if on then
        local el=now-on.start
        label("PAUZA TRWA",32,y-28,12,lime,true)
        label(K.hm(el),32,y-66,30,white,true)
        label(TF("od %s",K.restWhen(on.start)),32,y-88,12,muted)
        if el<45*K.H then
            local goal=el<24*K.H and 24 or 45
            label(TF("Do %d h brakuje: %s",goal,K.hm(goal*K.H-el)),32,y-110,13,white,true)
        else
            label("Pauza regularna (≥ 45 h)",32,y-110,13,lime,true)
        end
        centeredButton(28,y-h+10,half,"Zakończ teraz",blue,function()
            on.finish=math.max(on.start+60,os.time())
            K.restAfterFinish(on)
        end)
        centeredButton(38+half,y-h+10,half,"Inna godzina",card,function() K.restOpenTime(on,"finish") end)
    else
        local last=K.restLastWeekly()
        if last then
            label("OSTATNIA PAUZA",32,y-28,12,muted,true)
            fitLabel(T(K.restKindName[K.restKind(last)]).." · "..K.hm(last.finish-last.start),32,y-56,18,white,true,320)
            local nxt=K.restNextStart(last)
            label("Następną zacznij najpóźniej:",32,y-78,12,muted)
            local late=nxt-now<=24*K.H
            label(K.restWhen(nxt),32,y-100,16,late and {255,120,120} or lime,true)
            if K.restKind(last)=="reduced" then
                local a,b=K.restTwoReduced()
                if a and not (a.paid or b.paid) then
                    local total=K.restDebt(a)+K.restDebt(b)
                    fitLabel(TF("Musi być regularna + oddanie: 45 h + %s = %s",K.hm(total),K.hm(45*K.H+total)),32,y-120,12,orange,true,320)
                    fitLabel(T("2 skrócone pod rząd – tylko w transporcie międzynarodowym"),32,y-138,11,{255,120,120},true,320)
                else
                    fitLabel(T("Musi być regularna (≥ 45 h)"),32,y-120,12,orange,true,320)
                end
            end
        else
            label("PAUZY TYGODNIOWE",32,y-28,12,muted,true)
            for i,line in ipairs(K.wrapText(T("Zaznacz początek i koniec pauzy tygodniowej – KierO policzy, czy była regularna, ile trzeba oddać i do kiedy."),318,13,4)) do
                label(line,32,y-36-i*18,13,white)
            end
        end
        centeredButton(28,y-h+10,half,"Pauza teraz",blue,function()
            local list=K.restData().list
            list[#list+1]={id=os.time(),start=os.time()}
            K.saveRests()
            K.toast={text=T("✓ Pauza rozpoczęta")}
            K.alertCheck("rests")
        end)
        centeredButton(38+half,y-h+10,half,"Dodaj pauzę",card,function()
            local r={id=os.time()}
            K.restOpenTime(r,"start",true)
        end)
    end
    y=y-h-10
    -- Do oddania (najpilniejsze pierwsze).
    local unpaid=K.restUnpaid()
    table.sort(unpaid,function(a,b) return a.start<b.start end)
    for i=1,math.min(2,#unpaid) do
        local r=unpaid[i]
        local st=K.restStatusColor(r)
        K.alertFrame(15,y-81,360,82,16,st)
        box(18,y-78,354,76,ink)
        local ls,total,pair=K.restLatestStart(r)
        local d,blk=K.restBlock(r)
        fitLabel(pair and TF("Do oddania: %s jednym ciągiem",K.hm(d)) or TF("Do oddania: %s + 9 h = %s bez przerwy",K.hm(d),K.hm(blk)),32,y-26,15,st and {255,120,120} or orange,true,320)
        local startText=TF("Zacznij oddawać najpóźniej: %s",K.restWhen(ls))
        if total>K.restDebt(r) and not pair then startText=startText.." "..TF("(razem %s)",K.hm(total)) end
        if pair then startText=TF("Razem z następną pauzą – zacznij najpóźniej: %s",K.restWhen(ls)) end
        fitLabel(startText,32,y-48,13,ls<os.time() and {255,120,120} or white,true,320)
        fitLabel(TF("by skończyć w terminie: %s · za pauzę z %s",K.restDeadlineText(r),os.date("%d.%m",r.start)),32,y-68,12,muted,false,320)
        local rr=r
        target(18,y-78,354,76,function() K.restCtx={rest=rr} flow="restEdit" end)
        y=y-84
    end
    -- Historia pauz.
    local list=K.restSorted()
    if #list==0 then return end
    label("Historia pauz",22,y-22,13,muted,true)
    y=y-30
    K.restScroll=K.restScroll or {offset=0}
    local visible=K.listScroll(K.restScroll,#list,52,y,footer)
    for i=1,math.min(visible,#list-K.restScroll.offset) do
        local r=list[K.restScroll.offset+i]
        local ry=y-i*52
        box(18,ry+4,354,46,card,9)
        local range=os.date("%d.%m %H:%M",r.start).." – "..(r.finish and os.date("%d.%m %H:%M",r.finish) or T("trwa"))
        fitLabel(range,30,ry+28,13,white,true,200)
        local k=K.restKind(r)
        local sub=k and (T(K.restKindName[k]).." · "..K.hm(r.finish-r.start)) or T("Pauza trwa")
        if K.restSameWeek(r) then sub=sub.." · "..T("2 pauzy w tym tygodniu?") end
        fitLabel(sub,30,ry+10,11,(k=="short" or K.restSameWeek(r)) and {255,120,120} or muted,false,200)
        local right,rc
        if k=="reduced" then
            if r.paid then right,rc=T("Oddano ✓"),lime
            else right,rc=TF("Oddaj %s",K.hm(K.restDebt(r))),K.restStatusColor(r) and {255,120,120} or orange end
        elseif k=="regular" then right,rc=T("Regularna"),lime end
        if right then
            style.font("HelveticaNeue-Bold") style.fontSize(12)
            label(right,352-textSize(right),ry+20,12,rc,true)
        end
        local rr=r
        target(18,ry+4,354,46,function() K.restCtx={rest=rr} flow="restEdit" end)
    end
end

function K.drawRestEdit(x,top,w)
    local c=K.restCtx
    local r=c.rest
    local k=K.restKind(r)
    label(k and K.restKindName[k] or "Pauza trwa",x+16,top-40,20,white,true)
    local y=top-72
    label(TF("Początek: %s",K.restWhen(r.start)),x+16,y,14,white) y=y-22
    label(r.finish and TF("Koniec: %s",K.restWhen(r.finish)) or T("Koniec: trwa"),x+16,y,14,white) y=y-22
    if r.finish then label(TF("Długość: %s",K.hm(r.finish-r.start)),x+16,y,14,white,true) y=y-22 end
    if k=="reduced" then
        y=y-6
        if r.paid then
            fitLabel(K.restPaidText(r),x+16,y,14,lime,true,w-32)
        else
            local ls,_,pair=K.restLatestStart(r)
            local d,blk=K.restBlock(r)
            if pair then
                fitLabel(TF("Do oddania: %s jednym ciągiem",K.hm(d)),x+16,y,14,orange,true,w-32) y=y-20
            else
                fitLabel(TF("Do oddania: %s bez przerwy",K.hm(blk)),x+16,y,14,orange,true,w-32) y=y-18
                fitLabel(TF("%s zaległe + 9 h pauzy dziennej",K.hm(d)),x+16,y,13,orange,false,w-32) y=y-20
            end
            if pair then
                fitLabel(T("2 skrócone pod rząd – oddaj razem z następną pauzą tygodniową"),x+16,y,12,orange,true,w-32) y=y-20
            end
            fitLabel(TF("Zacznij oddawać najpóźniej: %s",K.restWhen(ls)),x+16,y,13,ls<os.time() and {255,120,120} or white,true,w-32) y=y-20
            fitLabel(TF("by skończyć w terminie: %s",K.restDeadlineText(r)),x+16,y,13,muted,false,w-32) y=y-18
        end
        y=y-12
    elseif k=="short" then
        y=y-6
        for _,line in ipairs(K.wrapText(T("Krótsza niż 24 h – to nie jest pauza tygodniowa."),w-32,13,3)) do
            label(line,x+16,y,13,{255,120,120}) y=y-18
        end
    end
    y=y-56
    if k=="reduced" then
        centeredButton(x+10,y,w-20,r.paid and "Cofnij oddanie" or "Oddałem ✓",r.paid and card or green,function()
            r.paid=not r.paid and os.time() or nil
            K.saveRests()
        end)
        y=y-52
    end
    local half=(w-30)/2
    centeredButton(x+10,y,half,"Zmień początek",card,function() K.restOpenTime(r,"start") end)
    centeredButton(x+20+half,y,half,r.finish and "Zmień koniec" or "Zakończ",card,function() K.restOpenTime(r,"finish") end)
    y=y-52
    centeredButton(x+10,y,w-20,K.restDelAsk==r and "Na pewno? Usuń" or "Usuń",{187,35,57},function()
        if K.restDelAsk~=r then K.restDelAsk=r return end
        K.restDelAsk=nil
        local list=K.restData().list
        for i=#list,1,-1 do if list[i]==r then table.remove(list,i) end end
        K.saveRests()
        flow=nil
    end)
    centeredButton(x+10,K.flowBottom+12,w-20,"Wróć",card,function() K.restDelAsk=nil flow=nil end)
end

function K.drawRestTime(x,top,w)
    local c=K.restCtx
    if K.drawInput(x,top,w) then return end
    local r=c.rest
    drawMonth(x,top,w,c.cal,T(c.field=="start" and "Początek pauzy" or "Koniec pauzy"),function(date)
        c.cal.selected=date
    end)
    if c.cal.yearPick then return end
    local y=top-410
    label("Godzina",x+14,y+48,13,muted,true)
    -- −/+ zmienia o 1; dotknięcie liczby – wpisanie z klawiatury.
    local function group(gx,value,minus,plus,typed)
        button(gx,y,40,37,"−",card,minus)
        box(gx+44,y,52,37,card,8)
        local s=string.format("%02d",value)
        style.font("HelveticaNeue-Bold") style.fontSize(18)
        label(s,gx+70-textSize(s)/2,y+9,18,white,true)
        target(gx+44,y,52,37,typed)
        button(gx+100,y,40,37,"+",card,plus)
    end
    local function ask(title,max,set)
        K.ask(title,"",function(text)
            local n=tonumber((text or ""):match("^%s*(%d+)%s*$") or "")
            if n and n<=max then set(n) end
        end)
    end
    group(x+10,c.h,function() c.h=(c.h+23)%24 end,function() c.h=(c.h+1)%24 end,
        function() ask("Godzina (0–23)",23,function(n) c.h=n end) end)
    label(":",x+w/2-3,y+8,20,white,true)
    group(x+w-150,c.m,function() c.m=(c.m+59)%60 end,function() c.m=(c.m+1)%60 end,
        function() ask("Minuty (0–59)",59,function(n) c.m=n end) end)
    if flowError then
        for i,line in ipairs(K.wrapText(T(flowError),w-28,13,3)) do
            label(line,x+14,y-14-i*18,13,{255,120,120},true)
        end
    end
    local third=(w-40)/3
    local canOngoing=c.isNew and c.field=="finish" and not K.restOngoing()
    local okX,okW=x+20+third,w-30-third
    centeredButton(x+10,K.flowBottom+12,third,"Anuluj",card,function() flowError=nil flow=c.isNew and nil or "restEdit" end)
    if canOngoing then
        okX,okW=x+30+2*third,third
        centeredButton(x+20+third,K.flowBottom+12,third,"Trwa nadal",card,function()
            local list=K.restData().list
            for _,o in ipairs(list) do
                if o~=r and o.finish and o.finish>r.start then
                    flowError="Ta pauza nakłada się na inną zapisaną pauzę." return
                end
            end
            list[#list+1]=r
            K.saveRests()
            flow=nil
            K.alertCheck("rests")
        end)
    end
    centeredButton(okX,K.flowBottom+12,okW,"OK",c.cal.selected and blue or card,function()
        if not c.cal.selected then return end
        local d=os.date("*t",c.cal.selected)
        local ts=os.time{year=d.year,month=d.month,day=d.day,hour=c.h,min=c.m,sec=0}
        if ts>os.time()+60 then flowError="Ta godzina jeszcze nie minęła." return end
        if c.field=="finish" and ts<=r.start then flowError="Koniec musi być po początku pauzy." return end
        if c.field=="start" and r.finish and ts>=r.finish then flowError="Początek musi być przed końcem pauzy." return end
        local s,f=c.field=="start" and ts or r.start,c.field=="finish" and ts or r.finish
        -- Nowa pauza, krok „początek”: koniec jeszcze nieznany – sprawdzamy tylko sam początek.
        if c.isNew and c.field=="start" then f=s+1 end
        for _,o in ipairs(K.restData().list) do
            if o~=r and s<(o.finish or os.time()) and (f or os.time())>o.start then
                flowError="Ta pauza nakłada się na inną zapisaną pauzę." return
            end
        end
        flowError=nil
        r[c.field]=ts
        if c.isNew and c.field=="start" then
            K.restOpenTime(r,"finish",true)
            local t=os.date("*t",ts+45*K.H)
            if ts+45*K.H<=os.time() then
                c=K.restCtx
                c.h,c.m=t.hour,t.min
                c.cal.year,c.cal.month,c.cal.selected=t.year,t.month,noon(t.year,t.month,t.day)
            end
            return
        end
        if c.isNew then
            local list=K.restData().list
            list[#list+1]=r
            K.alertCheck("rests")
        end
        if c.field=="finish" then K.restAfterFinish(r) else K.saveRests() flow="restEdit" end
    end)
end

function K.drawRestPay(x,top,w)
    local c=K.restCtx
    local r,pays=c.rest,c.pays
    label("Oddanie pauzy",x+16,top-40,20,white,true)
    local y=top-76
    local len=r.finish-r.start
    local spare=math.max(0,len-c.need-c.sum)
    local head=c.need==45*K.H
        and TF("Ta pauza trwała %s = 45 h regularnej + %s oddania + %s zapasu.",K.hm(len),K.hm(c.sum),K.hm(spare))
        or TF("Ta pauza trwała %s = 9 h odpoczynku + %s oddania + %s zapasu.",K.hm(len),K.hm(c.sum),K.hm(spare))
    for _,line in ipairs(K.wrapText(head,w-32,15,4)) do label(line,x+16,y,15,white) y=y-22 end
    y=y-8
    local parts={}
    for _,u in ipairs(pays) do parts[#parts+1]=os.date("%d.%m",u.start).." ("..K.hm(K.restDebt(u))..")" end
    local txt=#pays==1 and TF("Rekompensuje skróconą pauzę: %s.",parts[1])
        or TF("Rekompensuje %d ostatnie skrócone pauzy: %s.",#pays,table.concat(parts,", "))
    for _,line in ipairs(K.wrapText(txt,w-32,15,5)) do label(line,x+16,y,15,orange,true) y=y-22 end
    y=y-8
    label(#pays==1 and "Oznaczyć jako oddaną?" or "Oznaczyć wszystkie jako oddane?",x+16,y,15,white,true)
    local half=(w-30)/2
    centeredButton(x+10,K.flowBottom+12,half,"Nie",card,function() flow=nil end)
    centeredButton(x+20+half,K.flowBottom+12,half,#pays==1 and "Tak, oddane" or "Tak, wszystkie oddane",green,function()
        for _,u in ipairs(pays) do u.paid,u.paidBy=r.finish,r.id end
        K.saveRests()
        flow=nil
    end)
end
K.wideFlows.restEdit=function(x,top,w) K.drawRestEdit(x,top,w) end
K.wideFlows.restTime=function(x,top,w) K.drawRestTime(x,top,w) end
-- CU: start trasy przy trwającej pauzie.
function K.drawRestOngoingStart(x,top,w)
    local r=K.restOngoing()
    if not r then tripDraft.restAsked=true K.afterDate() return end
    local cx,up=x+w/2,function(t) return K.upperText(T(t)) end
    local light={120,190,255}
    K.alertText(up("Trwa pauza"),top-60,26,white,cx,w)
    K.alertText(K.upperText(TF("Od %s",os.date("%d.%m.%Y %H:%M",r.start))),top-95,15,muted,cx,w)
    K.alertText(K.upperText(TF("razem %s",K.hm(os.time()-r.start))),top-150,38,light,cx,w)
    K.alertText(up("Zakończyć pauzę przed startem trasy?"),top-195,15,white,cx,w)
    centeredButton(x+10,top-270,w-20,"Zakończ pauzę teraz",blue,function()
        r.finish=os.time()
        K.saveRests()
        K.alertCheck("rests")
        tripDraft.restAsked=true
        K.afterDate()
    end)
    centeredButton(x+10,top-322,w-20,"Zacznij trasę z pauzą",card,function()
        tripDraft.restAsked=true
        flow="restOngoingInfo"
    end)
    centeredButton(x+10,K.flowBottom+12,w-20,"Wróć",card,function() flow="date" end)
end
function K.drawRestOngoingInfo(x,top,w)
    local r=K.restOngoing()
    local cx=x+w/2
    local y=top-30
    K.alertText(K.upperText(T("Uwaga!")),y-28,26,orange,cx,w)
    style.font("HelveticaNeue-Bold") style.fontSize(56)
    label("⚠",cx-textSize("⚠")/2,y-110,56,yellow,true)
    y=y-130
    K.alertText(K.upperText(T("Zaczynasz trasę z ustawioną pauzą")),y-22,20,white,cx,w)
    if r then
        K.alertText(K.upperText(TF("Pauza trwa od %s",os.date("%d.%m %H:%M",r.start))),y-60,15,{120,190,255},cx,w)
    end
    K.alertText(T("Zakończysz ją w Kalendarzu pauz"),y-100,14,muted,cx,w)
    K.alertText(T("albo w oknie dnia na Pulpicie."),y-120,14,muted,cx,w)
    centeredButton(x+10,K.flowBottom+64,w-20,"OK, dalej",blue,function() K.afterDate() end)
    centeredButton(x+10,K.flowBottom+12,w-20,"Wróć",card,function() flow="restOngoingStart" end)
end
K.wideFlows.restOngoingStart=function(x,top,w) K.drawRestOngoingStart(x,top,w) end
K.wideFlows.restOngoingInfo=function(x,top,w) K.drawRestOngoingInfo(x,top,w) end
K.wideFlows.restPay=function(x,top,w) K.drawRestPay(x,top,w) end

-- BI: Kalendarz pauz (TACHOGRAF) – dni pauzy jasnoczerwone, start ●, koniec ┤ (ciemnoniebieskie).
K.restRed={240,128,128}
K.restMark={20,45,120}
function K.restsOnDay(date)
    local d=os.date("*t",date)
    local s=os.time{year=d.year,month=d.month,day=d.day,hour=0,min=0,sec=0}
    local e=os.time{year=d.year,month=d.month,day=d.day+1,hour=0,min=0,sec=0}
    local out={}
    for _,r in ipairs(K.restSorted()) do
        if r.start<e and (r.finish or os.time())>s then out[#out+1]=r end
    end
    return out,s,e
end
-- BS: przerywana linia od końca skróconej pauzy do dnia „zacznij oddawać najpóźniej” (otwarte kółeczko).
function K.dashLine(x1,y1,x2,y2,color)
    local horiz=math.abs(y2-y1)<0.5
    local len=horiz and math.abs(x2-x1) or math.abs(y2-y1)
    local dir=horiz and (x2>=x1 and 1 or -1) or (y2>=y1 and 1 or -1)
    local p=0
    while p<len do
        local seg=math.min(5,len-p)
        if horiz then box(math.min(x1+dir*p,x1+dir*(p+seg)),y1-1.25,seg,2.5,color,1)
        else box(x1-1.25,math.min(y1+dir*p,y1+dir*(p+seg)),2.5,seg,color,1) end
        p=p+9
    end
end
function K.ringMark(cx,cy,color)
    for i=0,23 do
        local a=i*math.pi/12
        dot(cx+7*math.cos(a),cy+7*math.sin(a),color,3)
    end
end
-- g: {first=noon 1. dnia, offset, rows, x=function(col) lewa krawędź, y=function(row) dół, w, h}
function K.restPaths(g)
    local function idx(d) return g.offset+math.floor((d-g.first)/86400+0.5) end
    local function dayNoon(ts) local t=os.date("*t",ts) return noon(t.year,t.month,t.day) end
    for _,r in ipairs(K.restUnpaid()) do
        if r.finish then
            local e,t=idx(dayNoon(r.finish)),idx(dayNoon((K.restLatestStart(r))))
            if t>e then
                local er,ec,tr,tc=math.floor(e/7),e%7,math.floor(t/7),t%7
                if not (tr<0 or er>=g.rows) then
                    local function px(col) return g.x(col)+g.w*0.7 end
                    local function py(row)
                        row=math.max(-0.45,math.min(g.rows-0.55,row))
                        return g.y(row)+g.h/2
                    end
                    local c=K.restMark
                    local sx,sy=px(ec),py(er)
                    if er<0 then sy=g.y(0)+g.h+12 end
                    if t>=g.offset+g.days then
                        -- Termin w następnym miesiącu: linia do dolnej krawędzi (ciąg dalszy po przewinięciu).
                        K.dashLine(sx,sy-8,sx,g.y(g.rows-1)-6,c)
                    elseif tr>er then
                        local vy=py(tr)
                        K.dashLine(sx,sy-8,sx,vy,c)
                        if tr<g.rows and tc~=ec then K.dashLine(sx,vy,px(tc)+(tc>ec and -8 or 8),vy,c) end
                    else
                        K.dashLine(sx+8,sy,px(tc)-8,sy,c)
                    end
                    if t<g.offset+g.days then K.ringMark(px(tc),py(tr),c) end
                end
            end
        end
    end
end
-- BJ: ostrzeżenia o pauzach przy uruchomieniu (kierowca).
function K.restWarnChain(continue)
    local items={}
    local now=os.time()
    local unpaid=K.restUnpaid()
    table.sort(unpaid,function(a,b) return a.start<b.start end)
    for _,r in ipairs(unpaid) do
        local st=K.restStatusColor(r)
        if st then items[#items+1]={kind="debt",r=r,state=st} end
    end
    if not K.restOngoing() then
        local last=K.restLastWeekly()
        if last then
            local nxt=K.restNextStart(last)
            if nxt-now<=24*K.H and now-nxt<=3*86400 then
                items[#items+1]={kind="next",ts=nxt,last=last,state=nxt<now and "expired" or "soon"}
            end
        end
    end
    if #items==0 then continue() return end
    K.restWarn={items=items,i=1,next=continue}
    flow="restWarn"
end
function K.restWarnNext()
    local c=K.restWarn
    c.i=c.i+1
    if c.i>#c.items then flow,K.restWarn=nil,nil c.next() end
end
function K.drawRestWarn(x,top,w)
    local c=K.restWarn
    if not c then flow=nil return end
    local it=c.items[c.i]
    local cx=x+w/2
    local red={255,104,104}
    local up=function(key) return K.upperText(T(key)) end
    local expired=it.state=="expired"
    local y=top-20
    if expired then
        box(x+12,y-42,w-24,42,{214,40,40},10)
        K.alertText("⚠ "..up("Alarm"),y-30,20,white,cx,w)
        y=y-56
        if K.buzzed~=it then
            K.buzzed=it
            if love and love.system and love.system.vibrate then pcall(love.system.vibrate,0.4) end
        end
    end
    K.alertText(up("Uwaga!"),y-30,26,red,cx,w)
    y=y-40
    style.font("HelveticaNeue-Bold") style.fontSize(64)
    label("⚠",cx-textSize("⚠")/2,y-72,64,expired and red or yellow,true)
    y=y-86
    local lines={}
    local function add(t,size,color) if t and t~="" then lines[#lines+1]={t,size,color} end end
    if it.kind=="debt" then
        local r=it.r
        local ls,total,pair=K.restLatestStart(r)
        add(up(expired and "Termin oddania pauzy minął" or "Oddaj pauzę"),20,white)
        local d,blk=K.restBlock(r)
        if pair then
            add(K.upperText(K.hm(d)),44,expired and red or yellow)
        else
            add(K.upperText(TF("%s bez przerwy",K.hm(blk))),36,expired and red or yellow)
            add(K.upperText(TF("%s zaległe + 9 h pauzy dziennej",K.hm(d))),14,orange)
        end
        add(K.upperText(TF("za pauzę z %s",os.date("%d.%m",r.start))),13,muted)
        if not expired then
            add(up(pair and "Razem z następną pauzą – zacznij najpóźniej" or "Zacznij oddawać najpóźniej"),15,muted)
            add(K.upperText(K.restWhen(ls)),22,lime)
        end
        add(K.upperText(TF("by skończyć w terminie: %s",K.restDeadlineText(r))),12,muted)
    else
        add(up(expired and "Pauza tygodniowa spóźniona" or "Zacznij pauzę tygodniową"),20,white)
        add(up("Najpóźniej"),15,muted)
        add(K.upperText(K.restWhen(it.ts)),30,expired and red or lime)
        if K.restKind(it.last)=="reduced" then add(up("Musi być regularna (≥ 45 h)"),13,orange) end
    end
    for _,l in ipairs(lines) do
        y=y-l[2]-12
        K.alertText(l[1],y,l[2],l[3],cx,w)
    end
    local fb=K.flowBottom
    centeredButton(x+10,fb+12,w-20,"Ignoruj",card,K.restWarnNext)
    if it.kind=="debt" then
        centeredButton(x+10,fb+64,w-20,"Oddałem ✓",green,function()
            it.r.paid=os.time()
            K.saveRests()
            K.restWarnNext()
        end)
    else
        centeredButton(x+10,fb+64,w-20,"Rozpocznij pauzę",K.restMark,function()
            local list=K.restData().list
            list[#list+1]={id=os.time(),start=os.time()}
            K.saveRests()
            K.toast={text=T("✓ Pauza rozpoczęta")}
            K.alertCheck("rests")
            K.restWarnNext()
        end)
    end
end
K.wideFlows.restWarn=function(x,top,w) K.drawRestWarn(x,top,w) end
-- Pełny opis pauzy: {tekst, kolor, rozmiar, pogrubienie}
function K.restInfoLines(r)
    local out={}
    local red={255,120,120}
    local range=os.date("%d.%m %H:%M",r.start).." – "..(r.finish and os.date("%d.%m %H:%M",r.finish) or T("trwa"))
    out[#out+1]={range,white,14,true}
    local k=K.restKind(r)
    if not k then
        local el=os.time()-r.start
        out[#out+1]={T("Pauza trwa").." · "..K.hm(el),lime,13,true}
        if el<45*K.H then
            local goal=el<24*K.H and 24 or 45
            out[#out+1]={TF("Do %d h brakuje: %s",goal,K.hm(goal*K.H-el)),white,13}
        end
        return out
    end
    out[#out+1]={T(K.restKindName[k]).." · "..K.hm(r.finish-r.start),k=="short" and red or muted,13}
    if k=="reduced" then
        if r.paid then
            out[#out+1]={K.restPaidText(r),lime,13,true}
        else
            local ls,_,pair=K.restLatestStart(r)
            local d,blk=K.restBlock(r)
            if pair then
                out[#out+1]={TF("Do oddania: %s jednym ciągiem",K.hm(d)),orange,14,true}
            else
                out[#out+1]={TF("Do oddania: %s bez przerwy",K.hm(blk)),orange,14,true}
                out[#out+1]={TF("%s zaległe + 9 h pauzy dziennej",K.hm(d)),orange,13}
            end
            if pair then out[#out+1]={T("2 skrócone pod rząd – oddaj razem z następną pauzą tygodniową"),orange,12,true} end
            out[#out+1]={TF("Zacznij oddawać najpóźniej: %s",K.restWhen(ls)),ls<os.time() and red or white,13,true}
            out[#out+1]={TF("by skończyć w terminie: %s",K.restDeadlineText(r)),muted,12}
        end
    end
    return out
end
-- BT: opis pauzy dla dolnego pola dnia na Pulpicie.
function K.restSumText(r)
    local k=K.restKind(r)
    local t=TF("razem %s",K.hm(r.finish-r.start))
    if k=="regular" then return t.." · "..T("regularna") end
    if k=="reduced" then return t.." "..TF("(%s za mało)",K.hm(K.restDebt(r))) end
    return t.." "..T("(za krótka)")
end
function K.restDayLines(date)
    local out={}
    local list,ds,de=K.restsOnDay(date)
    table.sort(list,function(a,b) return a.start<b.start end)
    for _,r in ipairs(list) do
        local hm=function(ts) return os.date("%H:%M",ts) end
        local startHere,endHere=r.start>=ds,r.finish and r.finish<de
        if not r.finish then
            out[#out+1]=TF("Pauza trwa od %s · %s",startHere and hm(r.start) or K.restWhen(r.start),K.hm(os.time()-r.start))
        elseif startHere and endHere then
            out[#out+1]=TF("Pauza %s–%s",hm(r.start),hm(r.finish)).." · "..K.restSumText(r)
        elseif startHere then
            out[#out+1]=TF("Start pauzy %s",hm(r.start))
        elseif endHere then
            out[#out+1]=TF("Koniec pauzy %s",hm(r.finish)).." · "..K.restSumText(r)
        else
            out[#out+1]=TF("Pauza: %s – %s",os.date("%d.%m %H:%M",r.start),os.date("%d.%m %H:%M",r.finish))
        end
    end
    return out
end
function K.restPresetDay(date)
    local c=K.restCtx
    local t=os.date("*t",date)
    c.cal.year,c.cal.month,c.cal.selected=t.year,t.month,noon(t.year,t.month,t.day)
end
-- Przycisk „Start pauzy” / „Koniec pauzy” dla dnia (kalendarz pauz i okno dnia na Pulpicie).
function K.restDayButton(x,y,w,date)
    if not K.restAllowed() or date>todayNoon() then return false end
    local on=K.restOngoing()
    if on then
        centeredButton(x,y,w,"Zakończ pauzę",K.restMark,function()
            K.restOpenTime(on,"finish")
            local st=os.date("*t",on.start)
            if date>=noon(st.year,st.month,st.day) then K.restPresetDay(date) end
        end)
    else
        centeredButton(x,y,w,"Rozpocznij pauzę",K.restMark,function()
            K.restOpenTime({id=os.time()},"start",true)
            K.restPresetDay(date)
        end)
    end
    return true
end
function K.drawRestCal(top)
    K.flowX,K.flowW=18,354
    local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
    footer=K.homeBack(footer)
    top=K.restWho(top)
    local c=K.restCalState or {}
    K.restCalState=c
    local nowT=os.date("*t")
    c.year=c.year or nowT.year
    c.month=c.month or nowT.month
    c.selected=c.selected or todayNoon()
    local today=todayNoon()
    local y=top-60
    -- Nagłówek: miesiąc, „Dziś”, ‹ ›.
    local away=c.year~=nowT.year or c.month~=nowT.month
    fitLabel(T(months[c.month]).." "..c.year,18,y-30,20,white,true,182)
    box(206,y-44,58,44,away and blue or ink)
    fitLabel("Dziś",214,y-30,14,white,true,44)
    target(206,y-44,58,44,function() c.year,c.month,c.selected=nowT.year,nowT.month,today end)
    for _,o in ipairs({{270,"‹",-1},{325,"›",1}}) do
        local bx,glyph,delta=table.unpack(o)
        box(bx,y-44,47,44,ink)
        label(glyph,bx+17,y-42,27)
        target(bx,y-44,47,44,function()
            local t=os.date("*t",noon(c.year,c.month+delta,1))
            c.year,c.month=t.year,t.month
        end)
    end
    y=y-56
    for i,name in ipairs(weekdays) do label(name,33+(i-1)*51,y-14,11,white,true) end
    y=y-22
    local first=noon(c.year,c.month,1)
    local offset=weekdayIndex(first)-1
    local last=os.date("*t",noon(c.year,c.month+1,0)).day
    local rows=math.ceil((last+offset)/7)
    local step=math.min(46,math.floor(260/rows))
    local w,h=47,step-4
    for day=1,last do
        local date=noon(c.year,c.month,day)
        local index=offset+day-1
        local col=index%7
        local x=18+col*51
        local ty=y-(math.floor(index/7)+1)*step
        local list,ds,de=K.restsOnDay(date)
        local bg,fg
        if date==today then bg,fg=blue,routeWhite
        elseif #list>0 then bg,fg=K.restRed,white
        else bg,fg=col>=5 and orange or card,col>=5 and ink or white end
        if date==c.selected then box(x-3,ty-3,w+6,h+6,credit,8) end
        box(x,ty,w,h,bg,6)
        label(day,x+5,ty+(h-14)/2,12,fg,true)
        if #list>0 then
            local hasStart,hasEnd=false,false
            for _,r in ipairs(list) do
                if r.start>=ds then hasStart=true end
                if r.finish and r.finish<de then hasEnd=true end
            end
            local cy=ty+h/2
            local x1,x2=x+(day>=10 and 23 or 19),x+w-6
            if not hasEnd then x2=x+w end
            if hasStart then dot(x1+5,cy,K.restMark,10) x1=x1+8 end
            if hasEnd then box(x2-3,cy-7,3,14,K.restMark,1.5) x2=x2-3 end
            if x2>x1 then box(x1,cy-1.5,x2-x1,3,K.restMark,1.5) end
        end
        target(x-2,ty-2,51,step,function() c.selected=date end)
    end
    local gy=y
    K.restPaths({first=first,offset=offset,rows=rows,days=last,w=w,h=h,x=function(col) return 18+col*51 end,
        y=function(row) return gy-(row+1)*step end})
    y=y-rows*step-14
    -- Wybrany dzień: pauzy tego dnia + Start / Koniec pauzy.
    label(TD("Dzień · %d.%m.%Y",c.selected),20,y-16,14,lime,true)
    y=y-26
    local list=K.restsOnDay(c.selected)
    if #list==0 then
        label("Brak pauzy w tym dniu",20,y-16,13,muted)
        y=y-28
    end
    -- Pod kalendarzem pełna informacja o pauzie (jak w oknie pauzy); dotknięcie – edycja.
    for _,r in ipairs(list) do
        local lines=K.restInfoLines(r)
        local ch=22+#lines*17
        if y-ch-6<footer then break end
        local cy=y-ch-6
        box(18,cy,354,ch,ink,10)
        local ly=y-26
        for _,l in ipairs(lines) do
            fitLabel(l[1],30,ly,l[3] or 13,l[2] or white,l[4],310)
            ly=ly-17
        end
        label("›",350,cy+ch/2-10,20,muted,true)
        local rr=r
        target(18,cy,354,ch,function() K.restCtx={rest=rr} flow="restEdit" end)
        y=cy-6
    end
    if y-53>=footer then K.restDayButton(18,y-49,354,c.selected) end
end

-- CS: wybór pozycji menu (wspólne dla kafelków i list).
function K.menuPick(item,groupTitle)
    local save,discard=actionPending(screen)
    if save and item~=screen then
        menu=false
        K.askLeave(save,discard,function()
            K.sendKind=nil
            if item=="Start trasy" or item=="Koniec trasy" then openTripFlow() return end
            if item=="Dodaj starszą trasę" then K.startOld() return end
            if item=="Edytuj trasę" then K.openTripEdit(activeTrip) return end
            if item=="CMR i fotki" then resetDocs() end
            if item==memoScreen then memo={scroll={limit=0,offset=0,step=108}} end
            screen=item
        end)
        return
    end
    if item=="Wyślij CMR i fotki" then K.sendKind,K.fromQuick=nil,nil end
    if screen=="Profil" and item~="Profil" then leaveProfile() end
    if item=="Start trasy" or item=="Koniec trasy" then
        menu=false
        openTripFlow()
    elseif item=="Dodaj starszą trasę" then
        menu=false
        K.startOld()
    elseif item=="Edytuj trasę" then
        K.openTripEdit(activeTrip)
    else
        if item=="CMR i fotki" then resetDocs() else docs=nil end
        if item==memoScreen then memo={scroll={limit=0,offset=0,step=108}} end
        if item=="Podsumowanie" then report,K.summaryBack=nil,nil end
        if item=="Auta" then K.carView,K.carsScroll,K.carBulk,K.carBulkConfirm=nil,nil,nil,nil end
        if item=="Karty" then K.cardsScroll=nil end
        if item=="Dokumenty" then K.idScroll=nil end
        if item=="Kierowcy" then K.drvBulk=nil K.leaveDriver("Kierowcy") return end
        if item=="Trasy" then K.firmTripScroll=nil K.leaveDriver("Trasy") return end
        if item=="Rozliczenia" and groupTitle=="FIRMA" then K.firmSettleScroll=nil K.leaveDriver("Rozliczenia firmy") return end
        if item=="Pulpit firmy" then K.leaveDriver() return end
        if item=="Notatki" and groupTitle=="FIRMA" then
            K.loadDriver(K.firmSelf())
            memo={scroll={limit=0,offset=0,step=108}}
            menu,screen=false,memoScreen
            return
        end
        -- Z pulpitu firmy (podgląd kierowcy w kalendarzu) do innych ekranów firmy: bez kierowcy.
        if screen=="Pulpit firmy" or (K.driver and K.driver.firm) then K.loadDriver(nil) end
        if item=="Raporty" and K.rep then K.rep.cache=nil end
        if item=="Historia tras" or item=="Rozliczenia tras" then historyScroll.offset,historyScroll.drag=0,nil removal=nil end
        settlementPage=1
        menu,screen=false,item
    end
end
-- CS: nowe menu – kafelki grup na cały ekran, po dotknięciu duża lista pozycji.
K.menuLook={
    ["TRASA I ROZLICZENIA"]={"Trasa i rozliczenia","truck",{26,140,240}},
    ["TACHOGRAF"]={"Tachograf i pauzy","clock",{58,79,196}},
    ["NOTATKI"]={"Notatki","note",{224,169,42}},
    ["AUTA I DOKUMENTY"]={"Auta i dokumenty","card",{46,156,90}},
    ["CMR I ZDJĘCIA"]={"CMR i zdjęcia","camera",{212,87,60}},
    ["USTAWIENIA"]={"Profil i ustawienia","person",{91,100,120}},
    ["FIRMA"]={"Firma","truck",{200,50,60}},
}
function K.menuIcon(kind,cx,cy)
    local wcol={255,255,255}
    style.noFill() style.stroke(255,255,255) style.strokeWidth(2.4)
    if kind=="truck" then
        rect(cx-11,cy-4,15,11,2) rect(cx+4,cy-4,7,7,2)
        style.noStroke() dot(cx-6,cy-6,wcol,6) dot(cx+6,cy-6,wcol,6)
    elseif kind=="clock" then
        style.shapeMode(CENTER) ellipse(cx,cy,22,22) style.shapeMode(CORNER)
        line(cx,cy,cx,cy+7) line(cx,cy,cx+5,cy-3)
    elseif kind=="note" then
        rect(cx-8,cy-11,16,22,2) line(cx-4,cy+3,cx+4,cy+3) line(cx-4,cy-3,cx+4,cy-3)
    elseif kind=="card" then
        rect(cx-11,cy-8,22,16,3) line(cx-6,cy+2,cx+3,cy+2) line(cx-6,cy-3,cx+6,cy-3)
    elseif kind=="camera" then
        rect(cx-11,cy-8,22,15,3) style.shapeMode(CENTER) ellipse(cx,cy-0.5,9,9) style.shapeMode(CORNER)
    else
        style.shapeMode(CENTER) ellipse(cx,cy+5,10,10) style.shapeMode(CORNER)
        line(cx-8,cy-10,cx-5,cy-3) line(cx-5,cy-3,cx+5,cy-3) line(cx+5,cy-3,cx+8,cy-10)
    end
    style.noStroke()
end
-- DB: kafel „Zasada 56 dni” na górze Tachografu – kontrola drogowa sięga 56 dni wstecz (+ dziś).
function K.draw56(y)
    local h=216
    local today=todayNoon()
    local from,till=today-56*86400,today+56*86400
    box(18,y-h,354,h,ink,16)
    box(18,y-h,8,h,{58,79,196},4)
    fitLabel(K.upperText(T("Zasada 56 dni")),36,y-30,13,K.gold,true,320)
    style.font("HelveticaNeue-Bold") style.fontSize(64)
    label("56",36,y-104,64,white,true)
    local nw=textSize("56")
    fitLabel(K.upperText(T("dni wstecz")),44+nw,y-66,16,white,true,354-nw-40)
    fitLabel(T("tyle dni może sprawdzić kontrola"),44+nw,y-88,12,muted,true,354-nw-40)
    local function row(yy,t,d,col)
        fitLabel(T(t),36,yy,13,muted,true,200)
        local v=os.date("%d.%m.%Y",d)
        style.font("HelveticaNeue-Bold") style.fontSize(17)
        label(v,356-textSize(v),yy-2,17,col,true)
    end
    row(y-128,"Sprawdzą od tej daty",from,lime)
    row(y-156,"Dzisiejszy dzień sprawdzą do",till,{120,190,255})
    fitLabel(TF("Na kontroli drogowej nie sprawdzą dni sprzed %s.",os.date("%d.%m.%Y",from)),36,y-186,12,muted,true,320)
    fitLabel("Rozp. (UE) 165/2014, art. 36 (zm. 2020/1054)",36,y-206,10,{130,138,160},false,320)
    return h+12
end
local function drawMenu(top)
    hits = {}
    for i=0,79 do
        local t=i/79
        style.fill(117+46*t,54+5*t,211+8*t)
        rect(0,i*designHeight/80,390,designHeight/80+0.5)
    end
    target(0,0,390,designHeight,function() end)
    local function big(y,title,action)
        box(18,y,354,56,{20,26,38},16)
        style.font("HelveticaNeue-Bold") style.fontSize(19)
        local t=T(title)
        label(t,195-textSize(t)/2,y+17,19,white,true)
        target(18,y,354,56,action)
    end
    local footer=math.max(28,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+8)
    local groups = {
        {title="TRASA I ROZLICZENIA",shade=ink,items=activeTrip and {"Pulpit","Edytuj trasę","Koniec trasy","Dodaj starszą trasę","Historia tras","Rozliczenia tras","Podsumowanie"}
            or {"Pulpit","Start trasy","Historia tras","Rozliczenia tras","Podsumowanie"}},
        {title="TACHOGRAF",shade={35,45,68},items={"Pauzy tygodniowe","Kalendarz pauz"}},
        {title="NOTATKI",shade={35,45,68},items={memoScreen}},
        {title="AUTA I DOKUMENTY",shade={35,45,68},items={"Auta","Dokumenty"}},
        {title="CMR I ZDJĘCIA",shade=documentShade,items={"Wyślij CMR i fotki","CMR i fotki"}},
        {title="USTAWIENIA",shade=settingsShade,items={"Profil","Ustawienia"}}
    }
    if not K.isEmployer() and K.restAlert and K.alertOn("rests") and K.restAlert() then groups[2].dot=true end
    if K.isEmployer() then
        -- AC: grupa FIRMA na czerwono (nagłówek jaśniejszy), zawsze na samej górze (AA).
        local firmGroup={title="FIRMA",shade=routeRed,head={240,128,128},headInk=white,
            items={"Pulpit firmy","Kierowcy","Trasy","Rozliczenia","Raporty","Pauzy do oddania","Auta","Karty","Notatki"}}
        groups={firmGroup}
        if K.driver and not K.driver.firm and screen~="Pulpit firmy" then
            -- W kierowcy: jego menu na górze, FIRMA na dole zwinięta (rozwija się dotknięciem nagłówka).
            local items={"Pulpit","Historia tras","Podsumowanie"}
            if not K.readOnly() then
                table.insert(items,2,activeTrip and "Koniec trasy" or "Start trasy")
                if activeTrip then
                    table.insert(items,2,"Edytuj trasę")
                    table.insert(items,4,"Dodaj starszą trasę")
                end
            end
            groups={{title=K.upperText(K.driverLabel(K.driver)),shade=ink,items=items},
                {title="TACHOGRAF",shade={35,45,68},items={"Pauzy tygodniowe","Kalendarz pauz"}},
                {title="NOTATKI",shade={35,45,68},items={memoScreen}}}
            groups[#groups+1]=firmGroup
        end
        groups[#groups+1]={title="USTAWIENIA",shade=settingsShade,items={"Profil","Ustawienia"}}
    end
    local group
    for _,g in ipairs(groups) do if g.title==K.menuGroup then group=g end end
    local function look(g) return K.menuLook[g.title] or {g.title,"truck",{26,140,240}} end
    -- nagłówek
    box(18,top-46,46,44,card)
    if group then
        K.strokeLine(45,top-14,36,top-24,3,white) K.strokeLine(36,top-24,45,top-34,3,white)
        target(18,top-46,46,44,function() K.menuGroup=nil end)
        fitLabel(T(look(group)[1]),77,top-36,26,white,true,295)
    else
        K.strokeLine(33,top-16,49,top-32,3,white) K.strokeLine(49,top-16,33,top-32,3,white)
        target(18,top-46,46,44,function() menu=false end)
        label("Menu",77,top-36,28,white,true)
    end
    local y=top-64
    if group and group.title=="TACHOGRAF" then y=y-K.draw56(y) end
    if group then
        -- lista pozycji grupy
        local n=#group.items
        local step=math.min(66,math.floor((y-footer-74)/math.max(1,n)))
        for _,item in ipairs(group.items) do
            local active=screen==item or (item=="Rozliczenia" and screen=="Rozliczenia firmy" and group.title=="FIRMA")
            local col=active and blue or (item=="Koniec trasy" and routeRed) or card
            box(18,y-step+6,354,step-6,col,14)
            fitLabel(T(item),36,y-step+6+(step-6)/2-12,20,white,true,290)
            K.strokeLine(350,y-step+6+(step-6)/2+6,356,y-step+6+(step-6)/2,2.6,white)
            K.strokeLine(356,y-step+6+(step-6)/2,350,y-step+6+(step-6)/2-6,2.6,white)
            local gt=group.title
            target(18,y-step+6,354,step-6,function()
                K.menuPick(item,gt)
                -- DE: „Wróć” z tego ekranu wraca do listy grupy.
                if not menu and item~="Pulpit" then K.menuBack={group=gt,screen=screen} else K.menuBack=nil end
            end)
            y=y-step
        end
        big(footer,"‹ Wróć do menu",function() K.menuGroup=nil end)
        return
    end
    -- pasek „Pulpit”
    local home=groups[1].items[1]
    box(18,y-64,354,64,blue,16)
    if K.isEmployer() and home=="Pulpit firmy" then
        label(T("Pulpit firmy"),34,y-40,20,white,true)
    elseif activeTrip then
        local d=math.max(0,(tripTotals(activeTrip,todayNoon())))
        label(T("Trasa w toku"),34,y-30,20,white,true)
        local reg=K.tripRegs(activeTrip)
        fitLabel(TF("%d dni",d)..(reg~="" and " · "..reg or ""),34,y-52,13,white,false,200)
    else
        label(T("Brak aktywnej trasy"),34,y-40,18,white,true)
    end
    style.font("HelveticaNeue-Bold") style.fontSize(19)
    local pl=T(home).." ›"
    label(pl,356-textSize(pl),y-40,19,white,true)
    target(18,y-64,354,64,function() K.menuBack=nil K.menuPick(home,groups[1].title) end)
    y=y-76
    -- kafelki
    local cols=2
    local tw=(354-12)/2
    local rows=math.ceil(#groups/cols)
    local th=math.min(124,math.floor((y-footer-76-(rows-1)*12)/rows))
    for i,g in ipairs(groups) do
        local c,r=(i-1)%cols,math.floor((i-1)/cols)
        local tx,ty=18+c*(tw+12),y-th-r*(th+12)
        local lk=look(g)
        box(tx,ty,tw,th,card,18)
        box(tx+14,ty+th-54,40,40,lk[3],12)
        K.menuIcon(lk[2],tx+34,ty+th-34)
        if g.dot then dot(tx+tw-18,ty+th-18,{255,90,90},14) end
        local name=T(lk[1])
        local a,b2=name:match("^(.-)%s+(%S+%s+%S+)$")
        if a and a~="" and #name>12 then
            fitLabel(a,tx+14,ty+34,19,white,true,tw-24)
            fitLabel(b2,tx+14,ty+12,19,white,true,tw-24)
        else
            fitLabel(name,tx+14,ty+12,19,white,true,tw-24)
        end
        local items,gt=g.items,g.title
        target(tx,ty,tw,th,function()
            if #items==1 then K.menuBack=nil K.menuPick(items[1],gt) else K.menuGroup=gt end
        end)
    end
    big(footer,"Zamknij",function() menu=false end)
end

function draw()
    background(120,53,212)
    uiScale = math.min(WIDTH/390,HEIGHT/780)
    designHeight = math.min(844,HEIGHT/uiScale)
    left, bottom = (WIDTH-390*uiScale)/2,(HEIGHT-designHeight*uiScale)/2
    hits = {}
    K.dragScroll=nil
    matrix.push()
    style.push()
    matrix.translate(left,bottom,0)
    matrix.scale(uiScale,uiScale,1)
    style.shapeMode(CORNER)
    style.textAlign(LEFT | BOTTOM)
    style.noStroke()
    for i=0,79 do
        local t=i/79
        style.fill(117+46*t,54+5*t,211+8*t)
        rect(0,i*designHeight/80,390,designHeight/80+0.5)
    end
    local safeArea = viewer.safeArea
    local insetTop = safeArea and tonumber(safeArea.top) or 0
    local safeTop = (insetTop - bottom) / uiScale
    local top = designHeight - math.max(60,safeTop+12)
    local lic=LOVE_LICENSE
    if lic and lic.ios then
        lic.update()
        if lic.blocking() then
            K.drawPaywall(top)
            style.pop()
            matrix.pop()
            return
        end
    end
    if welcome then
        drawWelcome(top)
        style.pop()
        matrix.pop()
        return
    end
    local titleWidth
    if (screen=="Pulpit" or screen=="Pulpit firmy") and entryIcons.logo then
        titleWidth=K.drawHeader(top)
    else
        box(18,top-46,46,44,ink)
        for i=0,2 do dot(33+i*8,top-24,white,4) end
        titleWidth=fitLabel(K.screenTitle(),77,top-34,24,white,true,372-77-8)
    end
    if screen=="Profil" then
        if K.isEmployer() then K.drawEmployerProfile(top) else drawProfile(top) end
    elseif screen=="Ustawienia" then
        K.drawSettings(top)
    elseif screen=="Raporty" then
        K.drawReports(top)
    elseif screen=="Kierowcy" then
        K.drawDrivers(top)
    elseif screen=="Trasy" then
        K.drawFirmTrips(top)
    elseif screen=="Rozliczenia firmy" then
        K.drawFirmSettlements(top)
    elseif screen=="Pulpit" or screen=="Pulpit firmy" then
        if screen=="Pulpit" and not K.isEmployer() then K.headerTop,K.headerTitleW=top,titleWidth end
        K.drawHeaderName(top,titleWidth)
        if screen=="Pulpit firmy" then K.drawFirm(top) else drawDashboard(top) end
    elseif screen=="Rozliczenia" then
        drawSettlement(top,receiptTrip)
        -- AQ/AT: „Wróć” na dole zamiast przycisku w rogu.
        local footer=math.max(38,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+10)
        centeredButton(18,footer,354,"Wróć",card,function()
            screen,receiptTrip=K.settleBack or "Historia tras",nil
            K.settleBack=nil
        end)
    elseif screen==memoScreen then
        if K.driver and K.driver.firm then K.drawFirmNotesHead(top) else drawTrip(top) end
        drawMemoPage(top)
    elseif screen=="Podsumowanie" then
        drawSummary(top)
    elseif screen=="Historia tras" or screen=="Rozliczenia tras" then
        drawHistory(top)
    elseif screen=="Wyślij CMR i fotki" then
        K.drawSend(top)
    elseif screen=="CMR i fotki" then
        drawDocuments(top)
    elseif screen=="Lista kontrolna" then
        K.drawChecklistEditor(top)
    elseif screen=="Auta" then
        K.drawCarsScreen(top)
    elseif screen=="Karty" then
        K.drawCardsScreen(top)
    elseif screen=="Dokumenty" then
        K.drawIdDocs(top)
    elseif screen=="Pauzy tygodniowe" then
        K.drawRests(top)
    elseif screen=="Kalendarz pauz" then
        K.drawRestCal(top)
    elseif screen=="Pauzy do oddania" then
        K.drawFirmRests(top)
    elseif screen=="Kopia zapasowa" then
        K.drawBackup(top)
    elseif screen=="Mój Paragon" then
        K.drawMyFull(top)
    end
    -- Przy uruchomieniu: kończąca się ważność dokumentów kierowcy.
    if K.idLaunch and (screen=="Pulpit" or screen=="Pulpit firmy") and not flow and not welcome and not menu and not profile.helloPending then
        K.idLaunch=nil
        -- CA: każdy rodzaj tylko przy włączonym alercie.
        local function step(kind,fn,nxt) return function() if K.alertOn(kind) then fn(nxt) else nxt() end end end
        local function chain(kind,fn,nxt) return function() if K.alertOn(kind) then fn({},nxt) else nxt() end end end
        if not K.isEmployer() then
            local notes=function() if K.alertOn("notes") then K.openDriverRemind() end end
            K.baseAskChain(chain("docs",K.idWarnChain,chain("cars",K.carWarnChain,step("rests",K.restWarnChain,notes))))
        else
            local notes=function() if K.alertOn("notes") then K.openFirmRemind() end end
            chain("cards",K.cardWarnChain,chain("cars",K.carWarnChain,notes))()
        end
    end
    -- Przy uruchomieniu między trasami: notatki „Przed wyjazdem”.
    if K.showBefore and not K.alertOn("notes") then K.showBefore=false end
    if K.showBefore and screen=="Pulpit" and not flow and not activeTrip and not K.isEmployer() then
        if #K.beforeMemos()==0 then K.showBefore=false else
            hits={}
            style.fill(0,0,0,120)
            rect(0,0,390,designHeight)
            local footer=math.max(28,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+4)
            K.flowBottom,K.flowX,K.flowW=footer,18,354
            box(18,footer,354,top-10-footer,ink)
            K.drawBeforeTrip(18,top-10,354,true)
        end
    end

    if menu then drawMenu(top) else K.menuGroup=nil end
    target(18,top-46,46,44,function()
        if menu and K.menuGroup then K.menuGroup=nil return end
        if docs and docs.confirm then return end
        if profileField then readProfileField() keyboard.hide() profileField=nil end
        if screen==memoScreen and memo.confirm then return end
        if screen==memoScreen and memo.typing then
            memo.draft[memo.typing]=keyboard.text or memo.draft[memo.typing]
            keyboard.hide()
            memo.typing=nil
            return
        end
        if screen==memoScreen and memo.draft then return end
        removal=nil
        menu=not menu
    end)
    -- AT: bez domku w rogu – każdy ekran ma „Wróć” na dole.
    if removal and removal.confirm then drawRemovalPrompt(top) end
    if flow then drawTripFlow(top) end
    if picker then drawPicker(top) end
    if K.leavePrompt then K.drawLeavePrompt(top) end
    if K.beforeAsk then K.drawBeforeAsk(top) end
    if K.firmAsk then K.drawFirmAsk(top) end
    if K.aboutOpen then K.drawAbout(top) end
    if K.empTrialAsk then K.drawEmpTrialAsk(top) end
    if K.cmrAsk then K.drawCmrAsk(top) end
    if K.alertAsk then K.drawAlertAsk(top) end
    if profile.helloPending and (screen=="Pulpit" or screen=="Pulpit firmy") and not welcome then K.drawHello(top) end
    if K.toast then
        K.toast.at=K.toast.at or os.time()
        if os.time()-K.toast.at>=3 then K.toast=nil else
            local y=math.max(40,((viewer.safeArea and viewer.safeArea.bottom or 0)-bottom)/uiScale+60)
            box(48,y,294,44,{24,150,84},12)
            style.fontSize(16)
            local t=T(K.toast.text)
            label(t,195-textSize(t)/2,y+13,16,white,true)
        end
    end
    -- BO: blokada PIN – przy starcie i po minucie w tle (wtedy draw() nie jest wywoływane).
    local nowT=os.time()
    if K.pinOn() and K.lastFrame and nowT-K.lastFrame>=60 and not K.pinMode then K.pinMode="unlock" end
    K.lastFrame=nowT
    if K.pinMode then K.drawPin(top) end
    -- CS: ślad dotknięcia klawisza cyfr – jasny szary blask, gaśnie po puszczeniu.
    local fl=K.flash
    if fl then
        local age=fl.up and K.now()-fl.up or 0
        if age>0.3 then K.flash=nil else
            local a=1-age/0.3
            style.fill(235,238,245,60*a) rect(fl.x-4,fl.y-4,fl.w+8,fl.h+8,13)
            style.fill(235,238,245,120*a) rect(fl.x,fl.y,fl.w,fl.h,9)
        end
    end

    style.pop()
    matrix.pop()
end

function touched(touch)
    if not uiScale then return end
    local x,y=(touch.x-left)/uiScale,(touch.y-bottom)/uiScale
    if LOVE_LICENSE and LOVE_LICENSE.ios and LOVE_LICENSE.blocking() then
        if touch.state~=ENDED then return end
        for i=#hits,1,-1 do
            local h=hits[i]
            if x>=h.x and x<=h.x+h.w and y>=h.y and y<=h.y+h.h then h.action() return end
        end
        return
    end
    if touch.state==BEGAN then
        for i=#hits,1,-1 do
            local h=hits[i]
            if x>=h.x and x<=h.x+h.w and y>=h.y and y<=h.y+h.h then
                if h.key then K.flash={x=h.x,y=h.y,w=h.w,h=h.h,id=touch.id} end
                break
            end
        end
    elseif K.flash and K.flash.id==touch.id and not K.flash.up and (touch.state==ENDED or touch.state==CANCELLED) then
        K.flash.up=K.now()
    end
    local inMemos=screen==memoScreen and not memo.draft and not memo.picker and not memo.confirm
    local inDocs=screen=="CMR i fotki" and docs and not docs.confirm and not docs.doc
    local scroll = K.dragScroll or inDocs and docs.scroll or inMemos and memo.scroll or ((screen=="Historia tras" or screen=="Rozliczenia tras") and historyScroll or noteScroll)
    local free=(inDocs or inMemos or screen=="Pulpit" or screen=="Historia tras" or screen=="Rozliczenia tras") and not menu and not flow and not (removal and removal.confirm)
    -- AE: przytrzymanie kafelka kierowcy → przesuwanie.
    if screen=="Pulpit firmy" and not menu and not flow and not picker and not profile.helloPending then
        local pr=K.firmPress
        if touch.state==BEGAN then
            K.firmPress=nil
            for _,h in ipairs(K.firmTileHits or {}) do
                if x>=h.x and x<=h.x+h.w and y>=h.y and y<=h.y+h.h then
                    K.firmPress={id=touch.id,x=x,y=y,t=K.now(),d=h.d}
                end
            end
        elseif pr and pr.id==touch.id then
            if pr.lifted then
                pr.fx,pr.fy=x,y
                if touch.state==ENDED or touch.state==CANCELLED then K.firmDrop() end
                return
            end
            if math.abs(x-pr.x)>12 or math.abs(y-pr.y)>12 or touch.state==ENDED or touch.state==CANCELLED then
                K.firmPress=nil
            end
        end
    end
    -- Pulpit firmy: przesunięcie w lewo/prawo po kafelkach zmienia stronę kierowców.
    if screen=="Pulpit firmy" and not menu and not flow and not picker and (K.firmPages or 1)>1 and K.firmTilesHigh then
        local sw=K.firmSwipe
        if touch.state==BEGAN and y<=K.firmTilesHigh and y>=K.firmTilesLow then
            K.firmSwipe={id=touch.id,x=x,y=y}
        elseif sw and sw.id==touch.id then
            local dx,dy=x-sw.x,y-sw.y
            if math.abs(dx)>24 and math.abs(dx)>math.abs(dy) then sw.moved=true end
            if touch.state==ENDED or touch.state==CANCELLED then
                K.firmSwipe=nil
                if sw.moved then
                    if dx<-50 then K.firmPage=math.min((K.firmPage or 0)+1,K.firmPages-1)
                    elseif dx>50 then K.firmPage=math.max((K.firmPage or 0)-1,0) end
                    return
                end
            elseif sw.moved then return end
        end
    end
    -- CI: pole pod kreską – przesunięcie w lewo/prawo: kalendarz · Zarobione · Mój Paragon.
    if screen=="Pulpit" and free and K.pageArea and not picker and not K.quickPanel and #K.dashPages()>1 then
        local sw=K.pageSwipe
        if touch.state==BEGAN and y<K.pageArea.high and y>K.pageArea.low then
            K.pageSwipe={id=touch.id,x=x,y=y}
        elseif sw and sw.id==touch.id then
            local dx,dy=x-sw.x,y-sw.y
            if math.abs(dx)>24 and math.abs(dx)>math.abs(dy)*1.3 then sw.moved=true K.pageAnim=nil end
            -- CY: przesunięcie za palcem; na pierwszej/ostatniej stronie z oporem
            local n=#K.dashPages()
            local cur=K.dashPage or 1
            local rdx=dx
            if (dx>0 and cur<=1) or (dx<0 and cur>=n) then rdx=dx*0.3 end
            sw.dx=math.max(-390,math.min(390,rdx))
            if touch.state==ENDED or touch.state==CANCELLED then
                K.pageSwipe=nil
                if sw.moved then
                    if scroll and scroll.drag and scroll.drag.id==touch.id then scroll.drag=nil end
                    local before=K.dashPage or 1
                    if dx<-40 then K.dashTurn(1) elseif dx>40 then K.dashTurn(-1) end
                    local step=(K.dashPage or 1)-before
                    K.pageAnim={from=sw.dx+step*390,t0=K.now()}
                    return
                end
            elseif sw.moved then return end
        end
    end
    -- CC: kafelek Zarobione – przesunięcie w lewo/prawo zmienia stronę.
    if screen=="Pulpit" and free and activeTrip and K.earnRect and not picker then
        local r,sw=K.earnRect,K.earnSwipe
        if touch.state==BEGAN and x>=r.x and x<=r.x+r.w and y>=r.y-14 and y<=r.y+r.h then
            K.earnSwipe={id=touch.id,x=x,y=y}
        elseif sw and sw.id==touch.id then
            local dx=x-sw.x
            if math.abs(dx)>18 then sw.moved=true end
            if touch.state==ENDED or touch.state==CANCELLED then
                K.earnSwipe=nil
                if sw.moved then
                    if dx<-30 then K.earnTurn(1) elseif dx>30 then K.earnTurn(-1) end
                    return
                end
            elseif sw.moved then return end
        end
    end
    -- Pulpit: przesunięcie palcem w górę/dół pod kafelkami przełącza kalendarz i szybkie zdjęcia.
    if screen=="Pulpit" and free and not K.isEmployer() and K.quickSplit and not picker and not K.leavePrompt and ((K.dashPage or 1)==1 or K.quickPanel) then
        local sw=K.swipe
        if touch.state==BEGAN and y<K.quickSplit+10 and not (noteScroll.limit>0 and y>=noteScroll.low and y<=noteScroll.high and not K.quickPanel) then
            K.swipe={id=touch.id,x=x,y=y}
        elseif sw and sw.id==touch.id then
            local dy,dx=y-sw.y,x-sw.x
            if math.abs(dy)>24 and math.abs(dy)>math.abs(dx) then sw.moved=true end
            if touch.state==ENDED or touch.state==CANCELLED then
                K.swipe=nil
                if sw.moved then
                    if dy>50 then K.setQuick(true) elseif dy<-50 then K.setQuick(false) end
                    return
                end
            elseif sw.moved then return end
        end
    end
    if (K.dragScroll or free) and scroll.limit>0 then
        -- DD: nowe dotknięcie zawsze zaczyna przewijanie (stare, niezakończone nie blokuje).
        if touch.state==BEGAN and x>=18 and x<=372 and y>=scroll.low and y<=scroll.high then
            scroll.drag = {id=touch.id,y=y,offset=scroll.offset}
        elseif scroll.drag and scroll.drag.id==touch.id then
            local drag = scroll.drag
            local distance = y-drag.y
            if math.abs(distance)>7 then drag.moved=true end
            local delta = math.floor(distance/(scroll.step or 25)+0.5)
            scroll.offset = math.max(0,math.min(scroll.limit,drag.offset+delta))
            if touch.state==ENDED or touch.state==CANCELLED then scroll.drag=nil end
            if drag.moved then return end
        end
    end
    if touch.state~=ENDED then return end
    for i=#hits,1,-1 do
        local button=hits[i]
        if x>=button.x and x<=button.x+button.w and y>=button.y and y<=button.y+button.h then
            button.action()
            return
        end
    end
end

