-- BloodSteps.lua | 2026-12-17
-- Hooligan Numer Jeden by Tomasz Ortyl
-- NOWY | krwawe slady stop (tylko Codea): postac, ktora stanie na plamie krwi (PNG blood_stain), idac dalej zostawia kilka malych pikselowych sladow, ktore szybko bledna

------------------------------------------------
-- SLADY KRWI ZA POSTACIAMI
--
-- Postac (hero i przeciwnik), ktorej stopy sa na plamie krwi z GroundBlood,
-- "nasiaka" krwia. Gdy potem idzie, co krok zostawia slad stopy
-- (na zmiane lewa / prawa), coraz bledszy. Po kilku krokach slady sie koncza.
-- Kazdy slad blaknie i znika po kilku sekundach.
-- Slady leza na ziemi: rysowane razem z plamami, pod postaciami.
-- Rysowanie: same prostokaty (rect).
------------------------------------------------

BloodSteps = {
    STEPS = 7,            -- ile sladow po wyjsciu z plamy
    STRIDE = 34,          -- odstep miedzy sladami (px planszy)
    LIFE = 3.6,           -- czas zycia sladu (s czasu gry)
    FADE = 1.6,           -- ostatnie sekundy zycia: blakniecie
    MAX = 90,             -- limit sladow na arenie
    PX = 9,               -- rozmiar piksela sladu
}

local BS = BloodSteps
BS.marks = {}
BS.units = setmetatable({}, {__mode = "k"})

local function bsIsBody(u)
    if not u or u.dead or u.removed or u.isStructure then return false end
    return true
end

-- Czy punkt (stopy) lezy na ktorejs plamie krwi.
function BS:onStain(gb, x, y)
    for _, st in ipairs(gb.stains or {}) do
        if st.image and st.x and st.y then
            local w, h = 0, 0
            if gb.getRenderedSize then w, h = gb:getRenderedSize(st.image) end
            if w > 0 and h > 0 then
                -- elipsa mniejsza od obrazka: brzegi PNG sa przezroczyste
                local rx, ry = w * 0.40, h * 0.36
                local dx, dy = (x - st.x) / rx, (y - st.y) / ry
                if dx * dx + dy * dy <= 1 then return true end
            end
        end
    end
    return false
end

function BS:addMark(x, y, dir, strength, foot)
    if #self.marks >= self.MAX then table.remove(self.marks, 1) end
    self.marks[#self.marks + 1] = {
        x = x, y = y + (foot and 7 or -7),
        dir = dir, t = 0,
        a = 150 + 95 * strength,
        r = math.random(170, 196), g = math.random(8, 18), b = math.random(14, 24)
    }
end

function BS:update(gb, dt, heroes, enemies)
    dt = math.max(0, tonumber(dt) or 0)
    -- starzenie sladow
    for i = #self.marks, 1, -1 do
        local m = self.marks[i]
        m.t = m.t + dt
        if m.t >= self.LIFE then table.remove(self.marks, i) end
    end
    if dt <= 0 then return end
    local function scan(list)
        for _, u in ipairs(list or {}) do
            if bsIsBody(u) then
                local q = self.units[u]
                if not q then
                    q = {soak = 0, lastX = u.x or 0, stepX = u.x or 0, foot = false}
                    self.units[u] = q
                end
                local x = u.x or 0
                local fy = gb.getUnitFootY and gb:getUnitFootY(u) or ((u.y or 0) - 60)
                if self:onStain(gb, x, fy) then
                    q.soak = self.STEPS
                    q.stepX = x
                elseif q.soak > 0 and math.abs(x - q.stepX) >= self.STRIDE then
                    local dir = (x >= q.lastX) and 1 or -1
                    q.foot = not q.foot
                    self:addMark(x, fy, dir, q.soak / self.STEPS, q.foot)
                    q.soak = q.soak - 1
                    q.stepX = x
                end
                q.lastX = x
            end
        end
    end
    scan(heroes)
    scan(enemies)
end

-- Slad stopy z pikseli: podeszwa + palce w strone marszu.
function BS:draw()
    if #self.marks == 0 then return end
    local p = self.PX
    pushStyle()
    noStroke()
    rectMode(CORNER)
    for _, m in ipairs(self.marks) do
        local a = m.a
        local left = self.LIFE - m.t
        if left < self.FADE then a = a * math.max(0, left / self.FADE) end
        if a > 1 then
            fill(m.r, m.g, m.b, a)
            local x, y = m.x, m.y
            -- podeszwa 3x2 pikseli
            rect(x - p * 1.5, y - p, p * 3, p * 2)
            -- palce: 1 piksel przed podeszwa, w strone marszu
            rect(x + m.dir * p * 1.5 - (m.dir < 0 and p or 0), y - p * 0.5, p, p)
            -- pieta: piksel z tylu, lzejszy
            fill(m.r, m.g, m.b, a * 0.6)
            rect(x - m.dir * p * 1.5 - (m.dir > 0 and p or 0), y - p * 0.5, p, p)
        end
    end
    popStyle()
end

------------------------------------------------
-- PODPIECIE POD GroundBlood (bez zmian w innych plikach)
------------------------------------------------
function BS:install()
    if self.installed or type(GroundBlood) ~= "table" then return end
    self.installed = true

    local origUpdate = GroundBlood.update
    GroundBlood.update = function(gb, dt, heroes, enemies, ...)
        if origUpdate then origUpdate(gb, dt, heroes, enemies, ...) end
        BS:update(gb, dt, heroes, enemies)
    end

    local origDraw = GroundBlood.draw
    GroundBlood.draw = function(gb, ...)
        if origDraw then origDraw(gb, ...) end
        BS:draw()
    end

    local origInit = GroundBlood.init
    GroundBlood.init = function(gb, ...)
        if origInit then origInit(gb, ...) end
        -- nowa walka: czysta arena
        BS.marks = {}
        BS.units = setmetatable({}, {__mode = "k"})
    end
end

BS:install()
