--[[
    Script by: Trevent
    credit me if you use it in your mod
]]--

local buttons = {
    "resume",
    "restart",
    "botplay",
    "practice",
    "exit"
}

local option = 1
local cubes1Image = "hotline_pause/pw1"

-- Aset pause sudah di-resize 50%, jadi di-scale 2x lagi.
local ASSET_SCALE = 2

-- Android virtual buttons
local BUTTON_XML = 'images/androidcontrols/virtualbuttons.xml'
local FLASH_DURATION = 0.15

local virtualButtons = {
    up = {x1 = 0, y1 = 465, x2 = 132, y2 = 592},
    down = {x1 = 0, y1 = 592, x2 = 132, y2 = 720},
    a = {x1 = 1148, y1 = 588, x2 = 1280, y2 = 720}
}

local buttonState = {}
local flashTime = {}
local frameNames = nil

function readFrameNames()
    local names = {}

    local success, xml = pcall(getTextFromFile, BUTTON_XML)

    if not success or xml == nil then
        return names
    end

    for name in string.gmatch(xml, 'name="([^"]+)"') do
        table.insert(names, name)
    end

    return names
end

function frameIndices(prefix)
    if not frameNames or #frameNames == 0 then
        return {0}
    end

    local indices = {}

    for _, name in ipairs(frameNames) do
        local number = string.match(name, '^' .. prefix .. '(%d+)$')

        if number then
            local n = tonumber(number)

            if string.format('%s%04d', prefix, n) == name then
                table.insert(indices, n)
            end
        end
    end

    table.sort(indices)

    if #indices == 0 then
        return nil
    end

    return indices
end

function addButtonAnimation(tag, animName, prefix)
    local indices = frameIndices(prefix)

    if indices then
        local list = {}

        for _, index in ipairs(indices) do
            table.insert(list, index)
        end

        addAnimationByIndices(
            tag,
            animName,
            prefix,
            table.concat(list, ','),
            24,
            false
        )
    else
        addAnimationByPrefix(tag, animName, prefix, 24, false)
    end
end

function setupButton(tag, base, x, y)
    makeAnimatedLuaSprite(tag, 'androidcontrols/virtualbuttons', x, y)

    addButtonAnimation(tag, 'idle', base)
    addButtonAnimation(tag, 'press', base .. 'Pressed')

    playAnim(tag, 'idle', true)

    buttonState[tag] = false
    flashTime[tag] = 0

    setObjectCamera(tag, 'other')
    setProperty(tag .. '.alpha', 0.5)

    addLuaSprite(tag, true)
    insertToCustomSubstate(tag)
end

function isInside(tag, mx, my)
    local area = virtualButtons[tag]

    return mx > area.x1 and mx < area.x2
       and my > area.y1 and my < area.y2
end

function setButtonPressed(tag, pressed)
    if buttonState[tag] == pressed then
        return
    end

    buttonState[tag] = pressed

    if pressed then
        playAnim(tag, 'press', true)
    else
        playAnim(tag, 'idle', true)
    end
end

function updateButtonStates(elapsed)
    local mx = getMouseX('camHUD')
    local my = getMouseY('camHUD')
    local holding = mousePressed('left')

    for _, tag in ipairs({'up', 'down', 'a'}) do
        if flashTime[tag] > 0 then
            flashTime[tag] = math.max(0, flashTime[tag] - elapsed)
        end

        local pressed = flashTime[tag] > 0
            or (holding and isInside(tag, mx, my))

        setButtonPressed(tag, pressed)
    end
end

function clicked(tag)
    local mx = getMouseX('camHUD')
    local my = getMouseY('camHUD')

    return mouseClicked('left') and isInside(tag, mx, my)
end

function triggered(tag, key)
    if clicked(tag) then
        return true
    end

    if keyJustPressed(key) then
        flashTime[tag] = FLASH_DURATION
        return true
    end

    return false
end

-- Buat sprite aset, scale 2x, lalu tengah secara vertikal.
-- startX = posisi awal X (di luar layar untuk slide-in).
function setupSprite(tag, image, startX)
    makeLuaSprite(tag, image, startX or 0, 0)
    scaleObject(tag, ASSET_SCALE, ASSET_SCALE) -- updateHitbox otomatis
    setObjectCamera(tag, "camOther")
    setProperty(tag .. ".y", (screenHeight - getProperty(tag .. ".height")) / 2)
    insertToCustomSubstate(tag)
end

-- Posisi X agar sprite berada di tengah layar.
function centerX(tag)
    return (screenWidth - getProperty(tag .. ".width")) / 2
end

function onStepHit()
    if curStep >= 1983 then
        cubes1Image = "hotline_pause/pw3"
    elseif curStep >= 558 then
        cubes1Image = "hotline_pause/pw2"
    elseif curStep >= 543 then
        cubes1Image = "hotline_pause/secret"
    else
        cubes1Image = "hotline_pause/pw1"
    end
end

function onPause()
    openCustomSubstate("hPause", true)
    return Function_Stop
end

function onCustomSubstateCreate(n)
    if n ~= "hPause" then return end

    option = 1
    buttonState = {}
    flashTime = {}

    if frameNames == nil then
        frameNames = readFrameNames()
    end

    setPropertyFromClass('flixel.FlxG', 'mouse.visible', true)

    playSound("hotline_pause_sounds/entersfx")
    playSound("hotline_pause_sounds/memories", 0, "pause")
    soundFadeIn("pause", 10, 0, 0.10)

    setupSprite("b", "hotline_pause/overlay")
    setProperty("b.alpha", 0)

    setupSprite("cubes1", cubes1Image, 350)
    setupSprite("cubes2", "hotline_pause/cubes2", -1600)
    setupSprite("sideBar", "hotline_pause/sideBar", -1400)

    -- Android buttons (tidak diubah)
    setupButton('down', 'down', 0, 588)
    setupButton('up', 'up', 0, 465)
    setupButton('a', 'a', 1148, 588)

    for _, button in ipairs(buttons) do
        setupSprite(button, "hotline_pause/" .. button, -800)
    end

    doTweenAlpha("bTA", "b", 1, 0.35, "linear")
    doTweenX("sideBarTX", "sideBar", centerX("sideBar"), 0.25, "quadOut")
    doTweenX("cubes1TX", "cubes1", centerX("cubes1"), 0.35, "quadOut")
    doTweenX("cubes2TX", "cubes2", centerX("cubes2"), 0.35, "quadOut")

    mostrarOpciones()
end

function mostrarOpciones()
    for i, button in ipairs(buttons) do
        runTimer("show" .. button, 0.05 * i)
    end
end

function onTimerCompleted(t)
    for i, button in ipairs(buttons) do
        if t == "show" .. button then
            doTweenX(button.."TY", button, centerX(button) + (i - 1) * 5, 0.15, "quadOut")
        end
    end
end

function onSoundFinished(t)
    if t == "pause" then
        playSound("pause", 1, "pause")
    end
end

function onCustomSubstateUpdate(n, elapsed)
    if n ~= "hPause" then return end

    elapsed = elapsed or 0.016

    updateButtonStates(elapsed)

    optionSelection()

    if triggered('a', 'accept') then
        playSound("hotline_pause_sounds/entersfx")
        optionSelected()
    end
end

function optionSelection()
    if triggered('up', 'up') then
        option = option - 1
        playSound("hotline_pause_sounds/selectsfx", 0.5)

        if option < 1 then
            option = #buttons
        end
    end

    if triggered('down', 'down') then
        option = option + 1
        playSound("hotline_pause_sounds/selectsfx", 0.5)

        if option > #buttons then
            option = 1
        end
    end

    for i, button in ipairs(buttons) do
        if option == i then
            playAnim(button, "on")
            setProperty(button..".alpha", 1)
        else
            playAnim(button, "off")
            setProperty(button..".alpha", 0.75)
        end
    end
end

function optionSelected()
    if option == 1 then
        closeCustomSubstate()
    elseif option == 2 then
        restartSong()
    elseif option == 3 then
        setProperty("cpuControlled", not getProperty("cpuControlled"))
        setProperty("botplayTxt.visible", not getProperty("botplayTxt.visible"))
    elseif option == 4 then
        setProperty("practiceMode", not getProperty("practiceMode"))
    elseif option == 5 then
        exitSong()
    end
end

function onCustomSubstateDestroy(n)
    if n == "hPause" then
        stopSound("pause")
    end
end