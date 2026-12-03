currAnim = {}
allAnims = animations:getAnimations()
Anim = animations.model

-- Misc/not emote animations, or just technical animations.model
local ignored = {
    Blink = Anim.Blink,
    Dick = Anim.Dick,
    Dick2 = Anim.Dick2,
    Soul = Anim.Soul,
    test = Anim.test,
    RHorn = Anim.RHorn,
    LHorn = Anim.LHorn
}
-- Adding animations from JimmyAnims.lua
function events.entity_init()
    for name, text in pairs(animsList) do
        ignored[name] = animations.model.name
    end
end
-- Adding animations from specialActions.lua

-- WIP

-- Function that finds all unusual or emote animations in current moment
local function updCurrAnim(playingAnim)

    local gettingAnims = {} -- Future currAnim

    -- cheking in current animations, which ones are ignored
    for i, animation in ipairs(playingAnim) do
        i = animation:getName() -- playingAnims is indexed array, not table.
        if ignored[i] == nil then
            gettingAnims[i] = animation -- adding not ignored animations
        end
    end

    -- removing not playing animations
    for name, animation in pairs(currAnim) do
        if animation:isPlaying() == false then
            currAnim[name] = nil
        end
    end

    currAnim = gettingAnims
end

-- Stop current animations
function pings.stopAnim()
    for name, animation in pairs(currAnim) do
        animation:setPlaying(false)
    end
end

-- Play some animation 
function pings.playAnim(theAnim)
    if Anim[theAnim]:isPlaying() then
        Anim[theAnim]:setPlaying(false)
    else
        pings.stopAnim()
        Anim[theAnim]:setPlaying(true)
    end
end
function events.tick()
    updCurrAnim(animations:getPlaying())
end
