
-- ==========================================
-- NOX OPTIMIZED SCRIPT
-- LOW-END ANDROID FRIENDLY
-- ==========================================

local noxStartX = 800

local returning = false
local returnTimer = 0
local returnDuration = 2
local returnFromX = 0

-- RECEPTOR CACHE
local playerStrumX = {}
local playerStrumY = {}

-- NOTE CACHE
local noteLastX = {}
local noteHidden = {}

-- ==========================================
-- CREATE
-- ==========================================

function onCreate()
    -- BACKGROUND
    makeLuaSprite('pn1', 'BG/pn1', -250, -250)
    scaleObject('pn1', 3.166667, 3.166667)
    addLuaSprite('pn1', true)

    makeLuaSprite('pn', 'BG/pasta', -250, -250)
    scaleObject('pn', 3.166667, 3.166667)
    addLuaSprite('pn', false)

    makeLuaSprite('pn2', 'BG/pn2', 200, 200)
    scaleObject('pn2', 2, 2)
    addLuaSprite('pn2', true)

    -- NOX
    createInstance(
        'nox',
        'objects.Character',
        {800, -150, 'noxrun', false}
    )
    addInstance('nox', false)

    setProperty('pn.visible', true)
end

-- ==========================================
-- CREATE POST
-- ==========================================

function onCreatePost()
    -- OBJECT ORDER
    setObjectOrder(
        'pn',
        getObjectOrder('boyfriendGroup') - 3
    )

    setObjectOrder(
        'nox',
        getObjectOrder('boyfriendGroup') - 3.1
    )

    setObjectOrder(
        'pn1',
        getObjectOrder('boyfriendGroup') - 4
    )

    setObjectOrder(
        'pn2',
        getObjectOrder('boyfriendGroup') + 1
    )

    -- PINDAHKAN OPPONENT RECEPTOR
    for i = 0, 3 do
        local bfX = getPropertyFromGroup(
            'playerStrums',
            i,
            'x'
        )

        local bfY = getPropertyFromGroup(
            'playerStrums',
            i,
            'y'
        )

        playerStrumX[i] = bfX
        playerStrumY[i] = bfY

        setPropertyFromGroup(
            'opponentStrums',
            i,
            'x',
            bfX
        )

        setPropertyFromGroup(
            'opponentStrums',
            i,
            'y',
            bfY
        )
    end
end

-- ==========================================
-- NOTE OPTIMIZATION
-- ==========================================

function onUpdatePost()
    local noteCount = getProperty('notes.length')

    if noteCount <= 0 then
        return
    end

    -- CACHE POSISI RECEPTOR
    for i = 0, 3 do
        playerStrumX[i] = getPropertyFromGroup(
            'playerStrums',
            i,
            'x'
        )
    end

    -- PROSES NOTE OPPONENT
    for i = 0, noteCount - 1 do
        local mustPress = getPropertyFromGroup(
            'notes',
            i,
            'mustPress'
        )

        if not mustPress then
            local direction = getPropertyFromGroup(
                'notes',
                i,
                'noteData'
            )

            local targetX = playerStrumX[direction]

            -- UPDATE POSISI HANYA JIKA BERUBAH
            if targetX ~= nil and noteLastX[i] ~= targetX then
                setPropertyFromGroup(
                    'notes',
                    i,
                    'x',
                    targetX
                )

                noteLastX[i] = targetX
            end

            -- SEMBUNYIKAN NOTE OPPONENT
            if not noteHidden[i] then
                setPropertyFromGroup(
                    'notes',
                    i,
                    'alpha',
                    0
                )

                noteHidden[i] = true
            end
        else
            noteLastX[i] = nil
            noteHidden[i] = nil
        end
    end
end

-- ==========================================
-- STEP EVENTS
-- ==========================================

function onStepHit()
    -- STEP 100
    if curStep == 100 then
        setProperty(
            'nox.x',
            getProperty('nox.x') + 1800
        )
    end

    -- STEP 542
    if curStep == 542 then
        returnFromX = getProperty('nox.x')
        returnTimer = 0
        returning = true
    end
end

-- ==========================================
-- NOX RETURN ANIMATION
-- ==========================================

function onUpdate(elapsed)
    if not returning then
        return
    end

    returnTimer = returnTimer + elapsed

    local progress = returnTimer / returnDuration

    if progress >= 1 then
        progress = 1
        returning = false
    end

    local newX = returnFromX
        + (noxStartX - returnFromX) * progress

    setProperty('nox.x', newX)
end
