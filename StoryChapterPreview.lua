-- StoryChapterPreview.lua | 2026-11-28 15:20
-- Hooligan Numer Jeden by Tomasz Ortyl
-- Zostala tylko funkcja pozycji Izziego i Angeli przy pokonanym Bolo
-- (uzywana w Main.lua po finalowej walce). Stare podglady STORY 02-05 usuniete.

-- Shared by the victory walk and scene: keep the corpse at its actual position.
function getFinalBossDialoguePositions(boloX,boloY)
    local w=GAME_W or 2560
    local bodyX=tonumber(boloX) or w*.60
    local y=math.max(320,math.min(656,tonumber(boloY) or 455))
    local best,score
    for ix=380,w*.58,40 do
        for ax=w*.52,w*.82,40 do
            if math.abs(ix-bodyX)>=340 and math.abs(ax-bodyX)>=340 and ax-ix>=360 then
                local cost=math.abs(ix-w*.40)+math.abs(ax-w*.68)
                if not score or cost<score then best={iziX=ix,iziY=y,angelaX=ax,angelaY=y};score=cost end
            end
        end
    end
    return best or {iziX=380,iziY=y,angelaX=w*.68,angelaY=y}
end
