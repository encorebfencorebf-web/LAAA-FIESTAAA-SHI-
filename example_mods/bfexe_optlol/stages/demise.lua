
-- ==========================================
-- DEMISE OPTIMIZED SCRIPT
-- Android / Low-end Friendly
-- 30% Asset Resize Compensation
-- ==========================================

local bgWidth = 1267
local gap = 824
local speed = 1724
local bgScale = 0.67
local bgY = 200
local mesSpeed = 1550

local spacing = bgWidth + gap
local threshold = -spacing

-- ASSET RESIZE COMPENSATION
local resizeFactor = 100 / 30

-- POJELUI UI
local pojeluiScale = 0.5 * resizeFactor
local pojeluiBaseX = 0
local pojeluiBaseY = 0
local pojeluiTime = 0

-- REDEYE
local redeyeScale = 0.5 * resizeFactor
local redeyeActive = false
local redeyeTweenTime = 0.5

-- SPACE DODGE
local dodgeTimer = 0
local dodgeActive = false
local dodgeCharacter = 'bbody'

-- MAP FREEZE
local demiseStopped = false

-- BACKGROUND CACHE
local bgPositions = {}
local bgVisibility = {}

-- CHARACTER CACHE
local lastDadX = nil
local lastDadY = nil
local lastBfX = nil
local lastBfY = nil

-- MESBOARD CACHE
local mesboardX = 0
local mesboardWidth = 0

-- CHARACTER GROUPS
local huggyCharacters = {
    'huggy',
    'huggyv',
    'huggyvb'
}

local bfCharacters = {
    'bbody',
    'bbodyv',
    'bbodyvb'
}

-- BACKGROUND IMAGES
local bgImages = {
    'BG/dem1',
    'BG/dem2',
    'BG/dem1',
    'BG/dem3',
    'BG/dem2'
}

local bgvImages = {
    'BG/demv2',
    'BG/demv1',
    'BG/demv4',
    'BG/demv3',
    'BG/dem4f'
}

local bgpImages = {
    'BG/dem1pj',
    'BG/dem2pj',
    'BG/dem1pj',
    'BG/dem1pj',
    'BG/dem2pj'
}

-- ==========================================
-- BACKGROUND HELPERS
-- ==========================================

local function createBGSet(prefix, images, visible)
    local positions = {}

    bgVisibility[prefix] = visible

    for i = 1, 5 do
        local name = prefix .. i
        local x = spacing * (i - 1)

        positions[i] = x

        makeLuaSprite(name, images[i], x, bgY)
        scaleObject(name, bgScale * 2, bgScale * 2)
        addLuaSprite(name, false)

        setProperty(name .. '.visible', visible)
    end

    bgPositions[prefix] = positions
end

local function setBGSetVisible(prefix, visible, alpha)
    local positions = bgPositions[prefix]

    bgVisibility[prefix] = visible

    for i = 1, 5 do
        local name = prefix .. i

        if visible then
            setProperty(name .. '.x', positions[i])
        end

        setProperty(name .. '.visible', visible)

        if alpha ~= nil then
            setProperty(name .. '.alpha', alpha)
        end
    end
end

-- ==========================================
-- BACKGROUND SCROLLING
-- ==========================================

local function scrollBGSet(prefix, move)
    local positions = bgPositions[prefix]
    local visible = bgVisibility[prefix]

    local furthest = positions[1]

    for i = 2, 5 do
        if positions[i] > furthest then
            furthest = positions[i]
        end
    end

    for i = 1, 5 do
        local x = positions[i] - move

        if x <= threshold then
            x = furthest + spacing
            furthest = x
        elseif x > furthest then
            furthest = x
        end

        positions[i] = x

        if visible then
            setProperty(prefix .. i .. '.x', x)
        end
    end
end

-- ==========================================
-- CHARACTER FOLLOW
-- ==========================================

local function updateCharacterPositions()
    local dadX = getProperty('dad.x')
    local dadY = getProperty('dad.y')

    local bfX = getProperty('boyfriend.x')
    local bfY = getProperty('boyfriend.y')

    if dadX ~= lastDadX then
        for i = 1, 3 do
            setProperty(huggyCharacters[i] .. '.x', dadX)
        end

        lastDadX = dadX
    end

    if dadY ~= lastDadY then
        for i = 1, 3 do
            setProperty(huggyCharacters[i] .. '.y', dadY)
        end

        lastDadY = dadY
    end

    if bfX ~= lastBfX then
        for i = 1, 3 do
            setProperty(bfCharacters[i] .. '.x', bfX)
        end

        lastBfX = bfX
    end

    if bfY ~= lastBfY then
        for i = 1, 3 do
            setProperty(bfCharacters[i] .. '.y', bfY)
        end

        lastBfY = bfY
    end
end

-- ==========================================
-- CREATE
-- ==========================================

function onCreate()
    -- MESBOARD
    makeLuaSprite('mesboard', 'BG/mesboard', 0, -150)
    scaleObject('mesboard', 1.666667 * 2, 1.666667 * 2)
    setScrollFactor('mesboard', 1.3, 1.0)
    addLuaSprite('mesboard', true)

    mesboardX = 0
    mesboardWidth = getProperty('mesboard.width')

    -- BG TEST
    makeLuaSprite('bgtest', 'BG/factory', 0, bgY)
    scaleObject('bgtest', bgScale * 1.666667, bgScale * 1.666667)
    addLuaSprite('bgtest', false)
    setProperty('bgtest.alpha', 0)

    -- BACKGROUNDS
    createBGSet('bg', bgImages, true)
    createBGSet('bgv', bgvImages, false)
    createBGSet('bgp', bgpImages, false)

    -- HUGGY
    createInstance(
        'huggy',
        'objects.Character',
        {0, 0, 'huggylegs', false}
    )
    addInstance('huggy', false)

    createInstance(
        'huggyv',
        'objects.Character',
        {0, 0, 'huggylegsv', false}
    )
    addInstance('huggyv', false)

    createInstance(
        'huggyvb',
        'objects.Character',
        {0, 0, 'huggylegsvb', false}
    )
    addInstance('huggyvb', false)

    -- BF BODY
    createInstance(
        'bbody',
        'objects.Character',
        {0, 0, 'bfbody', false}
    )
    addInstance('bbody', false)

    createInstance(
        'bbodyv',
        'objects.Character',
        {0, 0, 'bfbodyv', false}
    )
    addInstance('bbodyv', false)

    createInstance(
        'bbodyvb',
        'objects.Character',
        {0, 0, 'bfbodyvb', false}
    )
    addInstance('bbodyvb', false)

    -- POJELUI
    makeLuaSprite('pojelui1', 'pojelui', 0, 0)
    setObjectCamera('pojelui1', 'other')
    scaleObject('pojelui1', pojeluiScale, pojeluiScale)
    addLuaSprite('pojelui1', true)
    setProperty('pojelui1.visible', false)

    -- REDEYE
    makeLuaSprite('redeye', 'redeye', 0, 0)
    setObjectCamera('redeye', 'other')
    scaleObject('redeye', redeyeScale, redeyeScale)
    screenCenter('redeye')
    addLuaSprite('redeye', true)

    setProperty('redeye.alpha', 0)
    setProperty('redeye.visible', false)
end

-- ==========================================
-- CREATE POST
-- ==========================================

function onCreatePost()
    local dadX = getProperty('dad.x')
    local dadY = getProperty('dad.y')

    for i = 1, 3 do
        local name = huggyCharacters[i]

        setProperty(name .. '.x', dadX)
        setProperty(name .. '.y', dadY)
    end

    lastDadX = dadX
    lastDadY = dadY

    setProperty('huggy.alpha', 1)
    setProperty('huggy.visible', true)
    setProperty('huggyv.visible', false)
    setProperty('huggyvb.visible', false)

    local dadOrder = getObjectOrder('dadGroup') - 1

    setObjectOrder('huggy', dadOrder)
    setObjectOrder('huggyv', dadOrder)
    setObjectOrder('huggyvb', dadOrder)

    local bfX = getProperty('boyfriend.x')
    local bfY = getProperty('boyfriend.y')

    for i = 1, 3 do
        local name = bfCharacters[i]

        setProperty(name .. '.x', bfX)
        setProperty(name .. '.y', bfY)
    end

    lastBfX = bfX
    lastBfY = bfY

    setProperty('bbody.alpha', 1)
    setProperty('bbody.visible', true)
    setProperty('bbodyv.visible', false)
    setProperty('bbodyvb.visible', false)

    local bfOrder = getObjectOrder('boyfriendGroup') - 1

    setObjectOrder('bbody', bfOrder)
    setObjectOrder('bbodyv', bfOrder)
    setObjectOrder('bbodyvb', bfOrder)
end

-- ==========================================
-- DIPANGGIL DARI SCRIPT LAIN
-- ==========================================

function stop(value1)
    if value1 == 'Space Dodge' then
        runTimer('DemiseFreeze', 0.41666665)
    end
end

-- ==========================================
-- SPACE DODGE EVENT
-- ==========================================

function onEvent(name, value1, value2)
    if name == 'Space Dodge' then
        dodgeTimer = 0.75
        dodgeActive = true

        if getProperty('bbodyvb.visible') then
            dodgeCharacter = 'bbodyvb'

        elseif getProperty('bbodyv.visible') then
            dodgeCharacter = 'bbodyv'

        elseif getProperty('bbody.visible') then
            dodgeCharacter = 'bbody'
        end
    end
end

-- ==========================================
-- UPDATE
-- ==========================================

function onUpdate(elapsed)
    if not demiseStopped then
        -- POJELUI WOBBLE
        if getProperty('pojelui1.visible') then
            pojeluiTime = pojeluiTime + elapsed

            local wobbleX = math.sin(pojeluiTime * 7) * 3
            local wobbleY = math.sin(pojeluiTime * 10) * 2
            local wobbleAngle = math.sin(pojeluiTime * 8) * 1.5

            setProperty('pojelui1.x', pojeluiBaseX + wobbleX)
            setProperty('pojelui1.y', pojeluiBaseY + wobbleY)
            setProperty('pojelui1.angle', wobbleAngle)
        end

        -- CHARACTER FOLLOW
        updateCharacterPositions()

        -- BACKGROUND SCROLLING
        local move = speed * elapsed

        scrollBGSet('bg', move)
        scrollBGSet('bgv', move)
        scrollBGSet('bgp', move)

        -- MESBOARD SCROLLING
        mesboardX = mesboardX - mesSpeed * elapsed

        if mesboardX < -mesboardWidth then
            mesboardX = screenWidth + 500
        end

        setProperty('mesboard.x', mesboardX)
    end

    -- SPACE DODGE TIMER
    if dodgeActive then
        dodgeTimer = dodgeTimer - elapsed

        if dodgeTimer <= 0 then
            dodgeTimer = 0
            dodgeActive = false

            setProperty('bbody.visible', false)
            setProperty('bbodyv.visible', false)
            setProperty('bbodyvb.visible', false)

            runTimer('SpaceDodgeReturn', 0.41666)
        end
    end
end

-- ==========================================
-- TIMER
-- ==========================================

function onTimerCompleted(tag, loops, loopsLeft)
    if tag == 'DemiseFreeze' then
        demiseStopped = true

        setProperty('bbody.visible', false)
        setProperty('bbodyv.visible', false)
        setProperty('bbodyvb.visible', false)

        return
    end

    if tag == 'SpaceDodgeReturn' then
        if demiseStopped then
            return
        end

        setProperty('bbody.visible', dodgeCharacter == 'bbody')
        setProperty('bbodyv.visible', dodgeCharacter == 'bbodyv')
        setProperty('bbodyvb.visible', dodgeCharacter == 'bbodyvb')
    end
end

-- ==========================================
-- STEP EVENTS
-- ==========================================

function onStepHit()
    -- STEP 1600
    if curStep == 1600 then
        setProperty('huggy.visible', false)
        setProperty('huggyv.visible', true)

        setProperty('bbody.visible', false)
        setProperty('bbodyv.visible', true)

        setBGSetVisible('bg', false)
        setBGSetVisible('bgv', true, 0.5)

        setProperty(
            'boyfriendCameraOffset[0]',
            getProperty('boyfriendCameraOffset[0]') + 200
        )

        setProperty(
            'boyfriendCameraOffset[1]',
            getProperty('boyfriendCameraOffset[1]') + 100
        )

        setProperty('mesboard.alpha', 0)
        setProperty('opponentStrums.alpha', 0)
    end

    -- STEP 1728
    if curStep == 1728 then
        setProperty(
            'boyfriendCameraOffset[0]',
            getProperty('boyfriendCameraOffset[0]') - 200
        )

        setProperty(
            'boyfriendCameraOffset[1]',
            getProperty('boyfriendCameraOffset[1]') - 100
        )

        setProperty('opponentStrums.alpha', 1)
        setProperty('cameraFollow.x', -200)
        setProperty('cameraFollow.y', -100)

        for i = 1, 5 do
            setProperty('bgv' .. i .. '.alpha', 1)
        end
    end

    -- STEP 1856
    if curStep == 1856 then
        setProperty('huggyv.visible', false)
        setProperty('bbodyv.visible', false)

        setProperty('huggyvb.visible', true)
        setProperty('bbodyvb.visible', true)
    end

    -- STEP 2124
    if curStep == 2124 then
        setProperty('huggyvb.visible', false)
        setProperty('bbodyvb.visible', false)

        setProperty('huggyv.visible', true)
        setProperty('bbodyv.visible', true)
    end

    -- STEP 2272
    if curStep == 2272 then
        setBGSetVisible('bgv', false)
        setBGSetVisible('bgp', true, 1)

        setProperty('huggyvb.visible', false)
        setProperty('bbodyvb.visible', false)

        setProperty('huggyv.visible', false)
        setProperty('bbodyv.visible', false)

        setProperty('huggy.visible', true)
        setProperty('bbody.visible', true)
    end

    -- STEP 2383
    if curStep == 2383 then
        pojeluiBaseX = 0
        pojeluiBaseY = 0
        pojeluiTime = 0

        setProperty('pojelui1.x', pojeluiBaseX)
        setProperty('pojelui1.y', pojeluiBaseY)
        setProperty('pojelui1.visible', true)

        redeyeActive = true

        setProperty('redeye.visible', true)
        setProperty('redeye.alpha', 0)

        doTweenAlpha(
            'redeyeFadeIn',
            'redeye',
            1,
            redeyeTweenTime,
            'linear'
        )
    end
end

-- ==========================================
-- REDEYE TWEEN
-- ==========================================

function onTweenCompleted(tag)
    if tag == 'redeyeFadeIn' and redeyeActive then
        doTweenAlpha(
            'redeyeFadeOut',
            'redeye',
            0,
            redeyeTweenTime,
            'linear'
        )

    elseif tag == 'redeyeFadeOut' and redeyeActive then
        doTweenAlpha(
            'redeyeFadeIn',
            'redeye',
            1,
            redeyeTweenTime,
            'linear'
        )
    end
end
