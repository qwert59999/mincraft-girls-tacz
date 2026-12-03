Root = models.model.Root

bounceParts = {
    -- vec(modelPart, Velocity, Next rotation step): Weight, Fading, Min limit, Top, Bottom, Right, Left, Type
    -- vec3:Number, Number, Number, Number, Number, Number, Number, Number
    [{Root.Torso.Breasts.RBreast, {0, 0, 0}, {0, 0, 0}}] = {1.4, 1.1, 0.3, 30, -10, 20, -20, 1},
    [{Root.Torso.Breasts.LBreast, {0, 0, 0}, {0, 0, 0}}] = {1.4, 1.1, 0.3, 30, -10, 20, -20, 1},
    [{Root.Torso.Hips.Ass.RAss, {0, 0, 0}, {0, 0, 0}}] = {1.5, 1.2, 0.3, 30, -10, 20, -20, 2},
    [{Root.Torso.Hips.Ass.LAss, {0, 0, 0}, {0, 0, 0}}] = {1.5, 1.2, 0.3, 30, -10, 20, -20, 2},
    [{Root.Torso.Hips.Dick, {0, 0, 0}, {0, 0, 0}}] = {1.2, 1.3, 0.3, 30, -10, 20, -20, 4}
}

local function transformToPlayer(type)
    if type == nil or type == 1 then

        -- Player variables
        local Yaw = player:getBodyYaw() % 360 -- Current Y rotation
        local Vel = player:getVelocity() -- Player XYZ velocity
        local YawVel = player:getBodyYaw(0) - player:getBodyYaw(1) -- Difference between last and this tick player rotation

        -- Force calculation
        local sideForce = (math.cos(math.rad(Yaw)) * Vel[1] + math.sin(math.rad(Yaw)) * Vel[3]) * 16
        local frontForce = (-math.sin(math.rad(Yaw)) * Vel[1] + math.cos(math.rad(Yaw)) * Vel[3]) * 16
        -- To understand how it works, just try to create 2 systems of coords, one have X 
        -- axis always same as player yaw, and the other one have X axis relative to world. 
        local verticalForce = Vel[2] * 16
        local rotationForce = YawVel / 8
        return {frontForce, sideForce, verticalForce, rotationForce}

    elseif type == 2 or type == 3 then

        -- Player variables
        local Yaw = player:getBodyYaw() % 360 -- Current Y rotation
        local Vel = player:getVelocity() -- Player XYZ velocity
        local YawVel = player:getBodyYaw(0) - player:getBodyYaw(1) -- Difference between last and this tick rotation

        -- Force calculation
        local sideForce = (math.cos(math.rad(Yaw)) * Vel[1] + math.sin(math.rad(Yaw)) * Vel[3]) * 8
        local frontForce = (-math.sin(math.rad(Yaw)) * Vel[1] + math.cos(math.rad(Yaw)) * Vel[3]) * 8
        -- To understand how it works, just try to create 2 systems of coords, one have X 
        -- axis always same as player yaw, and the other one have X axis relative to world. 
        local verticalForce = Vel[2] * 16
        local rotationForce = YawVel / 16
        return {frontForce, sideForce, verticalForce, rotationForce}

    elseif type == 4 then

        -- Player variables
        local Yaw = player:getBodyYaw() % 360 -- Current Y rotation
        local Vel = player:getVelocity() -- Player XYZ velocity
        local YawVel = player:getBodyYaw(0) - player:getBodyYaw(1) -- Difference between last and this tick rotation

        -- Force calculation
        local sideForce = (math.cos(math.rad(Yaw)) * Vel[1] + math.sin(math.rad(Yaw)) * Vel[3]) * 16
        -- To understand how it works, just try to create 2 systems of coords, one have X 
        -- axis always same as player yaw, and the other one have X axis relative to world. 
        local verticalForce = Vel[2] * 16
        local rotationForce = YawVel / 8
        return {nil, sideForce, verticalForce, rotationForce}
    end
end

local function calculating()

    for bouncePart, partSettings in pairs(bounceParts) do
        local playerForces = transformToPlayer(partSettings[8])
        -- Current vars
        local currentRot = {bouncePart[1]:getOffsetRot()["x"], bouncePart[1]:getOffsetRot()["y"],
                            bouncePart[1]:getOffsetRot()["z"]}
        local currentPos = bouncePart[1]:getPos()
        local partVel = bouncePart[2]
        -- Working with settings
        local partWeight = partSettings[1] -- How much part affected by gravity
        local partFading = partSettings[2] -- How fast part lose velocity
        local minLimit = partSettings[3] -- Min velocity value after part stopping moving
        local topLimit = partSettings[4] -- Nah im not describing that. Get fking eyes duhhh
        local bottomLimit = partSettings[5]
        local rightLimit = partSettings[6]
        local leftLimit = partSettings[7]

        -- Working with forces
        if partSettings[8] ~= 4 then
            partVel[1] = partVel[1] + (-playerForces[1] - playerForces[3] + math.abs(playerForces[4] / 2)) -- Forward/backward moving
        elseif partSettings[8] == 2 or partSettings[8] == 3 then
            partVel[1] = partVel[1] - playerForces[3] + math.abs(playerForces[4] / 2) -- Forward/backward moving
        else
            partVel[1] = partVel[1] - playerForces[3] -- Forward/backward moving
        end
        partVel[2] = partVel[2] - (playerForces[2] + playerForces[4]) -- Left/right
        if partSettings[8] == 1 then
            partVel[3] = -partVel[2] / 2 -- Also left/right     
        else
            partVel[3] = 0
        end

        -- Gravity 

        for i, value in ipairs(currentRot) do
            if currentRot[i] ~= 0 then
                if currentRot[i] < minLimit and currentRot[i] > -minLimit then
                    currentRot[i] = 0
                    partVel[i] = partVel[i] / 5
                elseif currentRot[i] > 0 then
                    partVel[i] = partVel[i] - partWeight

                elseif currentRot[i] < 0 then
                    partVel[i] = partVel[i] + partWeight
                end
            end

        end

        -- Making "step" by adding velocity to current rotation
        for i, value in ipairs(currentRot) do
            currentRot[i] = currentRot[i] + partVel[i]
            currentRot[i] = currentRot[i] / partFading
        end

        -- Applying limits
        if currentRot[1] > topLimit then
            currentRot[1] = topLimit
            partVel[1] = partVel[1] / math.abs(partFading * partVel[1])
        elseif currentRot[1] < bottomLimit then
            currentRot[1] = bottomLimit
            partVel[1] = partVel[1] / math.abs(partFading * partVel[1])
        end
        if currentRot[2] > rightLimit then
            currentRot[2] = rightLimit
            partVel[2] = partVel[2] / math.abs(partFading * partVel[2])
        elseif currentRot[2] < leftLimit then
            currentRot[2] = leftLimit
            partVel[2] = partVel[2] / math.abs(partFading * partVel[2])
        end
        if partSettings[8] == 1 then
            if currentRot[3] > rightLimit / 2 then
                currentRot[3] = rightLimit / 2
                partVel[3] = rightLimit / 2
            elseif currentRot[3] < leftLimit / 2 then
                currentRot[3] = leftLimit / 2
                partVel[3] = leftLimit / 2
            end
        end

        -- Finally saving our next step
        bouncePart[3] = currentRot
    end
end
function events.tick()
    -- Calling for our machinations 
    calculating()
    -- Result: you hate lua
end
function events.render(delta)
    -- Rendering
    for bouncePart, partSettings in pairs(bounceParts) do
        if bouncePart[1] ~= nil and bouncePart[2] ~= nil and bouncePart[3] ~= nil then
            -- Lerp function are weird asf, dont ask me how it works 
            local currentRot = {bouncePart[1]:getOffsetRot()["x"], bouncePart[1]:getOffsetRot()["y"],
                                bouncePart[1]:getOffsetRot()["z"]}
            -- logTable(bouncePart)
            -- log(currentRot)
            local finalRot = {0, 0, 0}
            local nextStep = bouncePart[3]
            for i, value in ipairs(finalRot) do
                finalRot[i] = math.lerp(currentRot[i], nextStep[i], delta)
            end
            if partSettings[8] == 2 or partSettings == 3 then
                if partSettings[8] == 2 then
                    finalRot = vec(finalRot[1] + vanilla_model.RIGHT_LEG:getOriginRot()[2], finalRot[2], finalRot[3])
                elseif partSettings[8] == 3 then
                    finalRot = vec(finalRot[1] + vanilla_model.LEFT_LEG:getOriginRot()[2], finalRot[2], finalRot[3])
                end
            else
                finalRot = vec(finalRot[1], finalRot[2], finalRot[3])
            end
            bouncePart[1]:setOffsetRot(finalRot)
            if partSettings[8] == 4 then
                bouncePart[1].Dick2:setOffsetRot(finalRot)
                bouncePart[1].Dick2.Dick3:setOffsetRot(finalRot)
            end
        end
    end
end
