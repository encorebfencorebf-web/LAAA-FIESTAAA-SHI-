-- Script by: Trevent

local buttons = {
    "resume",
    "restart",
    "botplay",
    "practice",
    "exit"
}

local option = 1
local lastOption = 0

-- Aset pause sudah di-resize 50%, jadi di-scale 2x lagi.
local ASSET_SCALE = 2

-- ==================================================
-- TOMBOL ANDROID
-- ==================================================

local BUTTON_IMAGE = 'androidcontrols/virtualbuttons'
local BUTTON_XML = 'images/androidcontrols/virtualbuttons.xml'

-- Akhiran nama frame saat tombol ditekan di XML:
-- down -> downPressed, up -> upPressed, a -> aPressed
local PRESS_SUFFIX = 'Pressed'

-- Lama animasi tekan saat tombol keyboard dipakai (detik).
local FLASH_DURATION = 0.15

-- Area sentuh tombol Android (koordinat camHUD).
local virtualButtons = {
    up   = {x1 = 0,    y1 = 465, x2 = 132,  y2 = 592},
    down = {x1 = 0,    y1 = 592, x2 = 132,  y2 = 720},
    a    = {x1 = 1148, y1 = 588, x2 = 1280, y2 = 720}
}

local buttonState = {}
local flashTime = {}
local frameNames = nil

-- Membaca semua nama frame dari XML tombol.
local function readFrameNames()
    local names = {}

    local ok, xml = pcall(getTextFromFile, BUTTON_XML)

    if ok and type(xml) == 'string' then
        for name in xml:gmatch('name="([^"]+)"') do
            names[#names + 1] = name
        end
    end

    return names
end

-- Mencari semua nomor frame yang namanya persis prefix + 4 digit,
-- misalnya "downPressed0000" dan "downPressed0001" -> {0, 1}.
-- Prefix "down" tidak akan ikut mengambil frame "downPressed0000".
local function frameIndices(prefix)
    -- XML tidak terbaca: anggap penamaan standar (prefix0000).
    if #frameNames == 0 then
        return {0}
    end

    local list = {}

    for _, name in ipairs(frameNames) do
        local digits = name:match('^' .. prefix .. '(%d+)$')

        if digits then
            local n = tonumber(digits)

            if string.format('%s%04d', prefix, n) == name then
                list[#list + 1] = n
            end
        end
    end

    table.sort(list)

    if #list == 0 then
        return nil
    end

    return list
end

local function addButtonAnimation(tag, animName, prefix)
    local list = frameIndices(prefix)

    if list ~= nil then
        addAnimationByIndices(tag, animName, prefix, table.concat(list, ','), 24, false)
    else
        debugPrint('Frame ' .. prefix .. '0000 tidak ada di XML, memakai prefix biasa')
        addAnimationByPrefix(tag, animName, prefix, 24, false)
    end
end

local function setupButton(tag, base, x, y)
    makeAnimatedLuaSprite(tag, BUTTON_IMAGE, x, y)

    addButtonAnimation(tag, 'idle', base)
    addButtonAnimation(tag, 'press', base .. PRESS_SUFFIX)

    playAnim(tag, 'idle', true)
    buttonState[tag] = false

    setObjectCamera(tag, 'other')
    setProperty(tag .. '.alpha', 0.5)
    addLuaSprite(tag, true)
    insertToCustomSubstate(tag)
end

local function isInside(tag, mx, my)
    local area = virtualButtons[tag]

    return mx > area.x1 and mx < area.x2
        and my > area.y1 and my < area.y2
end

-- Ganti animasi hanya saat statusnya berubah.
local function setButtonPressed(tag, pressed)
    if buttonState[tag] == pressed then return end

    buttonState[tag] = pressed
    playAnim(tag, pressed and 'press' or 'idle', true)
end

-- Tombol tampil "tekan" selama disentuh, dan kembali normal saat
-- dilepas atau tidak disentuh.
local function updateButtonStates(elapsed)
    local mx = getMouseX('camHUD')
    local my = getMouseY('camHUD')
    local holding = mousePressed('left')

    for tag, _ in pairs(virtualButtons) do
        local flashing = (flashTime[tag] or 0) > 0

        if flashing then
            flashTime[tag] = flashTime[tag] - elapsed
        end

        setButtonPressed(tag, flashing or (holding and isInside(tag, mx, my)))
    end
end

local function clicked(tag)
    return mouseClicked('left')
        and isInside(tag, getMouseX('camHUD'), getMouseY('camHUD'))
end

-- Sentuhan baru pada tombol, atau tombol keyboard-nya.
local function triggered(tag, key)
    if clicked(tag) then
        return true
    end

    if keyJustPressed(key) then
        flashTime[tag] = FLASH_DURATION
        return true
    end

    return false
end

-- ==================================================
-- ASET PAUSE (scale 2x + posisi tengah)
-- ==================================================

-- Buat sprite aset, scale 2x, lalu tengah secara vertikal.
local function setupSprite(tag, image, startX)
    makeLuaSprite(tag, image, startX or 0, 0)
    scaleObject(tag, ASSET_SCALE, ASSET_SCALE) -- updateHitbox otomatis
    setObjectCamera(tag, "camOther")
    setProperty(tag .. ".y", (screenHeight - getProperty(tag .. ".height")) / 2)
    insertToCustomSubstate(tag)
end

-- Posisi X agar sprite berada di tengah layar.
local function centerX(tag)
    return (screenWidth - getProperty(tag .. ".width")) / 2
end

-- ==================================================
-- PAUSE
-- ==================================================

function onPause()
    openCustomSubstate("hPause", true)
    return Function_Stop
end

function onCustomSubstateCreate(n)
    if n ~= "hPause" then return end

    option = 1
    lastOption = 0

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

    setupSprite("cubes1", "hotline_pause/playtime", 350)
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
    updateOptionVisuals()
end

function mostrarOpciones()
    for i, button in ipairs(buttons) do
        runTimer("show" .. button, 0.05 * i)
    end
end

function updateOptionVisuals()
    if lastOption == option then return end

    lastOption = option

    for i, button in ipairs(buttons) do
        if option == i then
            playAnim(button, "on", true)
            setProperty(button..".alpha", 1)
        else
            playAnim(button, "off", true)
            setProperty(button..".alpha", 0.75)
        end
    end
end

function onTimerCompleted(t)
    for i, button in ipairs(buttons) do
        if t == "show" .. button then
            doTweenX(button.."TY", button, centerX(button) + (i - 1) * 5, 0.15, "quadOut")
            return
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

        updateOptionVisuals()

    elseif triggered('down', 'down') then
        option = option + 1
        playSound("hotline_pause_sounds/selectsfx", 0.5)

        if option > #buttons then
            option = 1
        end

        updateOptionVisuals()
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
