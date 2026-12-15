local dodgeTimer = 0
local dodgeActive = false

local jumpbTimer = 0
local jumpbActive = false

local noteTimer = 0
local noteCheckActive = false

function onCreate()
    -- Jump Body / Rintangan
    makeLuaSprite('jumpb', 'jumpb', 3950, 0)
    scaleObject('jumpb', 1, 1)
    addLuaSprite('jumpb', true)

    setProperty('jumpb.visible', true)
end

function onEvent(name, value1, value2)
    if name == 'Space Dodge' then

        -- Timer Dodge BF
        dodgeTimer = 0.75
        dodgeActive = true

        -- Timer tambahan khusus jumpb
        jumpbTimer = 0.5
        jumpbActive = true

        -- Matikan animasi note BF
        for i = 0, getProperty('notes.length') - 1 do
            if getPropertyFromGroup('notes', i, 'mustPress') then
                setPropertyFromGroup('notes', i, 'noAnimation', true)
            end
        end
    end
end

function onUpdate(elapsed)

    -- Y jumpb mengikuti Y BF, tetapi diturunkan 250 pixel
    setProperty('jumpb.y', getProperty('boyfriend.y') + 250)

    -- Timer khusus jumpb
    if jumpbActive then
        jumpbTimer = jumpbTimer - elapsed

        if jumpbTimer <= 0 then
            jumpbTimer = 0
            jumpbActive = false

            -- Jumpb mulai bergerak setelah 0.5 detik
            setProperty('jumpb.x', 2500)

            doTweenX('jumpbMove', 'jumpb', -500, 1.75, 'linear')
        end
    end

    -- Timer sebelum Dodge BF
    if dodgeActive then
        dodgeTimer = dodgeTimer - elapsed

        if dodgeTimer <= 0 then
            dodgeTimer = 0
            dodgeActive = false

            -- BF melakukan Dodge
            characterPlayAnim('boyfriend', 'Dodge', true)
            setProperty('boyfriend.specialAnim', true)

            -- Timer animasi Dodge
            noteTimer = 0.41666665
            noteCheckActive = true
        end
    end

    -- Timer animasi Dodge BF
    if noteCheckActive then
        noteTimer = noteTimer - elapsed

        if noteTimer <= 0 then
            noteTimer = 0
            noteCheckActive = false

            -- BF mendarat
            characterPlayAnim('boyfriend', 'idle', true)
            setProperty('boyfriend.specialAnim', false)

            -- Cek note lawan yang memiliki Note Type
            for i = 0, getProperty('notes.length') - 1 do
                if not getPropertyFromGroup('notes', i, 'mustPress')
                and getPropertyFromGroup('notes', i, 'noteType') ~= '' then

                    -- AKSI NOTE DI SINI

                end
            end
        end
    end
end