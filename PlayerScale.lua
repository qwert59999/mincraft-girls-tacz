--[[

Version v1.0
Written by Bitslayn

Ty Katt @kitcat962, Manuel_, and others on Discord for helping me with this script!

]] --

-- #REGION Values
-- Configuration
config:setName("PlayerScale")
local cheating = config:load("positionCamera") or
    true                                               -- Sets whether camera position offset should be applied (This is considered cheating)
local playerScale = config:load("playerScale") or 0.87 -- The default height with no config
local playerHeight = 32                                -- Change this to however tall your avatar is in BlockBench units (Only used for converting to imperial and metric measurements)

-- Keybinds
local shiftKey = keybinds:fromVanilla("key.sneak")
local ctrlKey = keybinds:fromVanilla("key.sprint")
-- #ENDREGION

-- #REGION Measurements & Action Wheel Title
-- Calculates what the player's height should be in feet, inches and centimeters based on BlockBench units and saves them to a variable
local function calculateHeights(scale)
  local metricHeight = scale * (playerHeight / 16 * 15) / 30 * 1.875
  local metricLabel = math.round(metricHeight * 100) * 0.01 .. "m"

  local imperialHeight = metricHeight * 3.281
  local imperialLabel = math.floor(imperialHeight) ..
      "\\\'" .. math.round((imperialHeight - math.floor(imperialHeight)) * 12) .. "\\\""

  return metricLabel, imperialLabel
end


-- Action label with current player scale
function ScrollTitle()
  local metricLabel, imperialLabel = calculateHeights(playerScale)
  -- Checkbox if you're cheating :3
  local cheatBox = ""
  if cheating then
    cheatBox = "☑"
  else
    cheatBox = "☐"
  end
  -- Gray text that appears below the label
  local subtitle =
  "\n\nShift: ±0.1  Ctrl: ±0.01\n\nLMB: Reset\nRMB: Save\nShift + RMB: Load\nCtrl + RMB: Cheats " .. cheatBox

  return '[{"color":"#ffffff","text":"Height ' ..
      metricLabel ..
      " (" ..
      imperialLabel ..
      ")\nScale = " .. playerScale .. '"}, {"color":"#aaaaaa","text":"' .. subtitle .. '"}]'
end

-- #ENDREGION

-- #REGION Ping scale
local pingTimer = -1

-- Save & Load player scale from config
function SaveScale()
  config:save("playerScale", playerScale)
  host:setActionbar("Saved scale!")
end

function LoadScale()
  if config:load("playerScale") ~= nil then
    SetScale(config:load("playerScale"))
    host:setActionbar("Loaded scale!")
  else
    host:setActionbar("No!")
  end
end

-- Function to call for increasing or decreasing player scale with the scroll wheel
function ScrollScale(dir)
  -- Scale won't be pinged until 5 ticks after player stops scrolling
  pingTimer = 5
  local incriment = 1
  -- Checks whether player is holding down shift or ctrl and adjusts incriment value
  if shiftKey:isPressed() then
    incriment = 0.1
  elseif ctrlKey:isPressed() then
    incriment = 0.01
  end
  -- Exits the function if the player decreases scale lower than allowed by incriment value
  -- For example the player tries decreasing the value by 1 and the scale is already 1, it won't be decreased at all.
  if playerScale + dir * incriment <= incriment - incriment then
    return
  end
  -- Increases or decreases the player's scale based on incriment value
  playerScale = math.clamp(playerScale + dir * incriment, 0.01, 8)
end

-- Function to call when setting the player's scale manually
function SetScale(scale)
  pingTimer = 0
  playerScale = scale
end

-- Actually pings the player's scale to other players
function pings.setScale(scale)
  playerScale = scale
end

-- Delay sending a ping until exhausted ping timer
function events.tick()
  if pingTimer > 0 then
    pingTimer = pingTimer - 1
  elseif pingTimer == 0 then
    pings.setScale(playerScale)
    pingTimer = -1
  end
end

-- #ENDREGION

-- #REGION Render
-- Toggles whether camera manipulation should be enabled
function ToggleCheats()
  if cheating then
    cheating = false
    host:setActionbar("Cheats disabled!")
  else
    cheating = true
    host:setActionbar("Cheats enabled!")
  end
  config:save("positionCamera", cheating)
end

-- Visually scale the player's model and camera
function events.render()
  -- Scale value interpolation go brr
  local scale = (math.lerp(models:getScale()[1], playerScale, 0.05))

  -- Scale player models
  for i in pairs(ScaledModels) do
    ScaledModels[i]:setScale(scale)
  end
  renderer:setShadowRadius(0.5 * scale)

  -- Adjusts player camera according to scale
  if cheating then
    if renderer:isFirstPerson() then
      renderer:setCameraPos(0, 0, 0)
    else
      renderer:setCameraPos(0, 0, 4 * (scale - 1))
    end
    renderer:setOffsetCameraPivot(0, player:getEyeHeight() * scale - player:getEyeHeight(), 0)
    renderer:setEyeOffset(0, player:getEyeHeight() * scale - player:getEyeHeight(), 0)
  else
    renderer:setCameraPos(0, 0, 0)
    renderer:setOffsetCameraPivot(0, 0, 0)
    renderer:setEyeOffset(0, 0, 0)
  end
end

-- #ENDREGION
