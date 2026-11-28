-- AssetList.lua | 2026-11-28 18:12
-- Hooligan Numer Jeden by Tomasz Ortyl
-- TYMCZASOWE NARZEDZIE: kopiuje do schowka liste wszystkich assetow projektu
-- (grafiki, dzwieki, muzyka). Po uzyciu usun te zakladke i linijke
-- exportAssetList() z konca setup() w Main.lua.

local function assetField(a,key)
    local ok,value=pcall(function() return a[key] end)
    if ok and value~=nil then return tostring(value) end
end

local function assetLabel(a)
    local name=assetField(a,"name")
    local ext=assetField(a,"ext")
    if name and ext and ext~="" and not name:find("%.") then
        return name.."."..ext
    end
    return name or assetField(a,"path") or tostring(a)
end

function exportAssetList()
    local names={}
    local ok,err=pcall(function()
        for _,a in ipairs(asset.all) do
            names[#names+1]=assetLabel(a)
        end
    end)
    table.sort(names)
    local list=table.concat(names,"\n")
    if pasteboard and pasteboard.copy then
        pasteboard.copy(list)
        print("ASSETY: "..#names.." plikow skopiowano do schowka")
    else
        print("ASSETY: "..#names.." plikow (brak schowka - lista ponizej)")
        print(list)
    end
    if not ok then print("BLAD LISTY ASSETOW: "..tostring(err)) end
end
