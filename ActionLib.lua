require("PlayerScale")

-- Keybinds
local shiftKey = keybinds:fromVanilla("key.sneak")
local ctrlKey = keybinds:fromVanilla("key.sprint")

-- Action wheel
local mainPage = action_wheel:newPage()
local animPage = action_wheel:newPage()
action_wheel:setPage(mainPage)

local goToAnims = mainPage:newAction():setTitle("Animations page"):setItem("minecraft:sculk_sensor"):onLeftClick(
    function()
        action_wheel:setPage(animPage)
    end)
local goBack = animPage:newAction():setTitle("Main page"):setItem("minecraft:sculk_vein"):onLeftClick(function()
    action_wheel:setPage(mainPage)
end)

-- Scale player action wheel action
ScaledModels = {models.model}
local scaleAction = mainPage:newAction():setItem("minecraft:piston"):onScroll(ScrollScale) -- Incriment/Decriment scale
:onLeftClick(function()
    SetScale(1) -- Reset scale
end):onRightClick(function()
    if ctrlKey:isPressed() then
        ToggleCheats() -- Toggles camera manipulation
    elseif not shiftKey:isPressed() then
        SaveScale() -- Save scale
    else
        LoadScale() -- Load saved scale
    end
end)
function events.tick()
    scaleAction:setTitle(ScrollTitle())
end
local switchTexture = mainPage:newAction():setItem("minecraft:echo_shard"):setOnToggle(function(Toggle)

    if Toggle then
        local tex = textures:copy("Name", textures["texture"])
        local size = tex:getDimensions()

        local contrast = 1.15

        local function clamp(v)
            return math.min(math.max(v, 0), 1)
        end

        tex:applyFunc(0, 0, size.x, size.y, function(color, x, y)
            local r, g, b, a = color.x, color.y, color.z, color.w

            r = (r - 0.5) * contrast + 0.5
            g = (g - 0.5) * contrast + 0.5
            b = (b - 0.5) * contrast + 0.5

            local darken = 0.02
            r = r - darken
            g = g - darken
            b = b - darken

            return vec(clamp(r), clamp(g), clamp(b), a)
        end)
        tex:update()
        models:setPrimaryTexture("CUSTOM", tex)
        models:setPrimaryRenderType("CUTOUT_EMISSIVE_SOLID")
    else
        textures["texture"]:restore()
        models:setPrimaryTexture("CUSTOM", textures["texture"])
        models:setPrimaryRenderType("CUTOUT")
    end

end)

local function quickAnim(item, title, animation)
    local anim = animPage:newAction():setTitle(title):setItem(item):onLeftClick(function()
        pings.playAnim(animation)
    end)
end

quickAnim("minecraft:oak_stairs", "Sit 1", "Sit1")
quickAnim("minecraft:spruce_stairs", "Sit 2", "Sit2")
quickAnim("minecraft:dark_oak_stairs", "Sit 3", "Sit3")

quickAnim("minecraft:oak_slab", "Lay 1", "Lay1")
quickAnim("minecraft:spruce_slab", "Lay 2", "Lay2")
quickAnim("minecraft:dark_oak_slab", "Lay 3", "Lay3")

local dickAction = mainPage:newAction():setTitle("Enable canon"):setItem("minecraft:end_rod"):onLeftClick(function()
    local Toggle = not config:load("Dick")
    if Toggle then
        animations.model.Dick2:setPlaying(true)
        Root.Torso.Hips.Balls:setVisible(true)
        Root.Torso.Hips.Dick:setVisible(true)
    else
        animations.model.Dick2:setPlaying(false)
        Root.Torso.Hips.Balls:setVisible(false)
        Root.Torso.Hips.Dick:setVisible(false)
    end
    config:save("Dick", Toggle)
end)

function events.entity_init()
    local Dih = config:load("Dick")
    if Dih then
        animations.model.Dick2:setPlaying(true)
        Root.Torso.Hips.Balls:setVisible(true)
        Root.Torso.Hips.Dick:setVisible(true)
    else
        animations.model.Dick2:setPlaying(false)
        Root.Torso.Hips.Balls:setVisible(false)
        Root.Torso.Hips.Dick:setVisible(false)
    end
end
