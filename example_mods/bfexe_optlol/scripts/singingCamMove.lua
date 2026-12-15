
-----------------------------------------------------------
-- Lightweight Camera Movement
-- Original concept by NicolasMyt / BF Myt
-----------------------------------------------------------

local enableSystem = true

local BfOfs = 15
local GfOfs = 17
local DadOfs = 20

local lastCamX = nil
local lastCamY = nil
local cameraMoving = false

local def = 1.0

local function followCamera(x, y)
    if lastCamX ~= x or lastCamY ~= y then
        triggerEvent('Camera Follow Pos', x, y)
        lastCamX = x
        lastCamY = y
    end
end

local function getDirection(anim)
    if anim == 'singLEFT' or anim == 'singLEFT-alt' then
        return 'left'
    elseif anim == 'singRIGHT' or anim == 'singRIGHT-alt' then
        return 'right'
    elseif anim == 'singUP' or anim == 'singUP-alt' then
        return 'up'
    elseif anim == 'singDOWN' or anim == 'singDOWN-alt' then
        return 'down'
    end

    return nil
end

local function updateCamera(character, x, y, ofs, isDad)
    local anim = getProperty(character .. '.animation.curAnim.name')
    local direction = getDirection(anim)

    if direction == 'left' then
        x = x - ofs

    elseif direction == 'right' then
        x = x + (isDad and ofs / 2 or ofs)

    elseif direction == 'up' then
        y = y - ofs

    elseif direction == 'down' then
        y = y + ofs
    end

    if direction ~= nil then
        cameraMoving = true
        followCamera(x, y)

    elseif anim == 'idle' or anim == 'idle-alt' then
        followCamera(x, y)

    elseif cameraMoving then
        followCamera(x, y)
        cameraMoving = false
    end
end

function onCreatePost()
    def = getProperty('defaultCamZoom')
end

function onUpdate()
    if not enableSystem then
        return
    end

    if not mustHitSection then
        if gfSection then
            -- GF: rumus asli
            local x = getMidpointX('gf')
                + getProperty('gf.cameraPosition[0]')
                + getProperty('girlfriendCameraOffset[0]')

            local y = getMidpointY('gf')
                + getProperty('gf.cameraPosition[1]')
                + getProperty('girlfriendCameraOffset[1]')

            updateCamera('gf', x, y, GfOfs, false)

        else
            -- Dad: rumus asli
            local x = getMidpointX('dad') + 150
                + getProperty('dad.cameraPosition[0]')
                + getProperty('opponentCameraOffset[0]')

            local y = getMidpointY('dad') - 100
                + getProperty('dad.cameraPosition[1]')
                + getProperty('opponentCameraOffset[1]')

            updateCamera('dad', x, y, DadOfs, true)
        end

    else
        -- BF: rumus asli, cameraPosition X menggunakan MINUS
        local x = getMidpointX('boyfriend') - 100
            - getProperty('boyfriend.cameraPosition[0]')
            + getProperty('boyfriendCameraOffset[0]')

        local y = getMidpointY('boyfriend') - 100
            + getProperty('boyfriend.cameraPosition[1]')
            + getProperty('boyfriendCameraOffset[1]')

        updateCamera('boyfriend', x, y, BfOfs, false)
    end
end

function onEvent(name, v1, v2)
    if name == 'enableCamMove' then
        if v1 == '0' then
            enableSystem = false
        elseif v1 == '1' then
            enableSystem = true
        end

        lastCamX = nil
        lastCamY = nil
        cameraMoving = false
    end

    if name == 'Set Property' and v1 == 'defaultCamZoom' then
        def = tonumber(v2) or def
    end

    if name == 'Set Cam Zoom' then
        def = tonumber(v1) or def
    end
end
