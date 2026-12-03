vanilla_model.PLAYER:setVisible(false)
vanilla_model.ARMOR:setVisible(false)
vanilla_model.CAPE:setVisible(false)
vanilla_model.ELYTRA:setVisible(false)
Root = models.model.Root
require("GSAnimBlend")
local anims = require('JimmyAnims')
anims(animations.model)
local squapi = require("SquAPI")
squapi.randimation:new(animations.model.Soul, 150, true)
squapi.randimation:new(animations.model.RHorn, 400, false)
squapi.randimation:new(animations.model.LHorn, 400, false)
squapi.randimation:new(animations.model.Blink, 250, true)
squapi.smoothHead:new({Root.Neck, Root.Neck.Chairman}, nil, nil, nil, false, false)
local SwingingPhysics = require("swinging_physics")
local swingOnHead = SwingingPhysics.swingOnHead
swingOnHead(Root.Neck.Chairman.Hair.FHair, 0, {-5, 30, -5, 5, -10, 10}, nil, nil)
swingOnHead(Root.Neck.Chairman.Hair.LHair, -90, {-15, 10, -5, 5, -10, 10}, nil, nil)
swingOnHead(Root.Neck.Chairman.Hair.LHair.LHair2, -90, {-15, 15, -5, 5, -10, 10}, Root.Neck.Chairman.Hair.LHair, 1)
swingOnHead(Root.Neck.Chairman.Hair.LHair.LHair2.LHair3, -90, {-15, 15, -5, 5, -10, 10}, Root.Neck.Chairman.Hair.LHair.Hair2, 2)
swingOnHead(Root.Neck.Chairman.Hair.RHair, 90, {-25, 10, -5, 5, -10, 10}, nil, nil)
swingOnHead(Root.Neck.Chairman.Hair.RHair.RHair2, 90, {-25, 15, -5, 5, -10, 10}, Root.Neck.Chairman.Hair.RHair, 1)
swingOnHead(Root.Neck.Chairman.Hair.RHair.RHair2.RHair3, 90, {-25, 15, -5, 5, -10, 10}, Root.Neck.Chairman.Hair.RHair.Hair2, 2)
swingOnHead(Root.Neck.Chairman.Hair.BHair, 180, {-50, 5, -15, 15, -25, 25}, nil, nil)
swingOnHead(Root.Neck.Chairman.Hair.BHair.BHair2, 180, {-50, 5, -15, 15, -25, 25}, Root.Neck.Chairman.Hair.BHair, 1)
swingOnHead(Root.Neck.Chairman.Hair.BHair.BHair2.BHair3, 180, {-50, 5, -15, 15, -25, 25}, Root.Neck.Chairman.Hair.BHair.BHair2, 2)
swingOnHead(Root.Neck.Chairman.Hair.RBHair, 180, {-50, 5, -15, 15, -25, 25}, nil, nil)
swingOnHead(Root.Neck.Chairman.Hair.RBHair.RBHair2, 180, {-50, 5, -15, 15, -25, 25}, Root.Neck.Chairman.Hair.RBHair, 1)
swingOnHead(Root.Neck.Chairman.Hair.RBHair.RBHair2.RBHair3, 180, {-50, 5, -15, 15, -25, 25}, Root.Neck.Chairman.Hair.RBHair.RBHair2, 2)
swingOnHead(Root.Neck.Chairman.Hair.LBHair, 180,{-50, 5, -15, 15, -25, 25}, nil, nil)
swingOnHead(Root.Neck.Chairman.Hair.LBHair.LBHair2, 180, {-50, 5, -15, 15, -25, 25}, Root.Neck.Chairman.Hair.LBHair, 1)
swingOnHead(Root.Neck.Chairman.Hair.LBHair.LBHair2.LBHair3, 180, {-50, 5, -15, 15, -25, 25}, Root.Neck.Chairman.Hair.LBHair.LBHair2, 2)
local swingOnBody = SwingingPhysics.swingOnBody
swingOnBody(Root.Torso.Hips.Balls, 0, {-30, 30, -30, 30, -30, 30})

function events.entity_init()
    models:setSecondaryRenderType("Eyes")
    renderer:setOffsetCameraPivot(0, 0.05, 0)
    renderer:setCameraPos(0, 0, 0)
end

function events.tick()

end

function events.render()

end
