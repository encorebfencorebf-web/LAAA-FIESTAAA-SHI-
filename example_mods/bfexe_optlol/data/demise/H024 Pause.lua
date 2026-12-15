--[[
    Script by: Trevent
    credit me if you use it in your mod
    , DI BUAT OLEH bfexeopt Optimized script TOOLS!
    FUCK YOU HAHAHA
]]--

local buttons = {
    "resume",
    "restart",
    "botplay",
    "practice",
    "exit"
}

local option = 1

-- Aset pause sudah di-resize 50%, jadi di-scale 2x lagi.
local ASSET_SCALE = 2

-- ==================================================
-- ANDROID BUTTON SYSTEM
-- ==================================================

local BUTTON_IMAGE = 'androidcontrols/virtualbuttons'
local BUTTON_XML = 'images/androidcontrols/virtualbuttons.xml'
local PRESS_SUFFIX = 'Pressed'
local FLASH_DURATION = 0.15

local virtualButtons = {
    up   = {x1 = 0,    y1 = 465, x2 = 132,  y2 = 592},
    down = {x1 = 0,    y1 = 592, x2 = 132,  y2 = 720},
    a    = {x1 = 1148, y1 = 588, x2 = 1280, y2 = 720}
}

local buttonState = {}
local flashTime = {}
local frameNames = nil

-- cache input per frame (hemat panggilan fungsi)
local mx, my = 0, 0
local holding = false
local justClicked = false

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

local function frameIndices(prefix)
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
        addAnimationByIndices(
            tag,
            animName,
            prefix,
            table.concat(list, ','),
            24,
            false
        )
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

    -- hanya masuk substate (tidak ditambah ke game dua kali)
    insertToCustomSubstate(tag)
end

local function isInside(tag, x, y)
    local area = virtualButtons[tag]

    return x > area.x1 and x < area.x2
        and y > area.y1 and y < area.y2
end

local function setButtonPressed(tag, pressed)
    if buttonState[tag] == pressed then return end

    buttonState[tag] = pressed
    playAnim(tag, pressed and 'press' or 'idle', true)
end

local function updateButtonStates(elapsed)
    for tag, _ in pairs(virtualButtons) do
        local flashing = (flashTime[tag] or 0) > 0

        if flashing then
            flashTime[tag] = math.max(0, flashTime[tag] - elapsed)
        end

        setButtonPressed(
            tag,
            flashing or (holding and isInside(tag, mx, my))
        )
    end
end

local function triggered(tag, key)
    if justClicked and isInside(tag, mx, my) then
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

-- Buat sprite aset, scale 2x, lalu taruh di tengah layar.
-- offsetX = geser kecil dari tengah (dipakai tombol opsi).
local function setupSprite(tag, image, offsetX)
    makeLuaSprite(tag, image, 0, 0)
    scaleObject(tag, ASSET_SCALE, ASSET_SCALE) -- updateHitbox otomatis
    setObjectCamera(tag, "camOther")

    local w = getProperty(tag .. ".width")
    local h = getProperty(tag .. ".height")

    setProperty(tag .. ".x", (screenWidth - w) / 2 + (offsetX or 0))
    setProperty(tag .. ".y", (screenHeight - h) / 2)

    insertToCustomSubstate(tag)
end

-- ==================================================
-- PAUSE
-- ==================================================

function onPause()
    openCustomSubstate("hPause", true)
    return Function_Stop
end

-- update tampilan menu hanya saat pilihan berubah
local function refreshOptions()
    for i, button in ipairs(buttons) do
        local on = (option == i)
        playAnim(button, on and "on" or "off")
        setProperty(button .. ".alpha", on and 1 or 0.75)
    end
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
    -- musik loop langsung, volume tetap 0.1 (tanpa fade)
    playSound("hotline_pause_sounds/memories", 0.1, "pause", true)

    -- semua layer langsung di posisi akhir (tanpa tween), di tengah layar
    setupSprite("b", "hotline_pause/overlay")
    setupSprite("cubes1", "hotline_pause/demi")
    setupSprite("cubes2", "hotline_pause/cubes2")
    setupSprite("sideBar", "hotline_pause/sideBar")

    -- Android buttons (tidak diubah)
    setupButton('down', 'down', 0, 588)
    setupButton('up', 'up', 0, 465)
    setupButton('a', 'a', 1148, 588)

    -- Menu options (di tengah, selisih 5px antar tombol tetap ada)
    for i, button in ipairs(buttons) do
        setupSprite(button, "hotline_pause/" .. button, (i - 1) * 5)
    end

    refreshOptions()
end

-- ==================================================
-- INPUT
-- ==================================================

function onCustomSubstateUpdate(n, elapsed)
    if n ~= "hPause" then return end

    elapsed = elapsed or 0.016

    -- baca input sekali per frame
    mx = getMouseX('camHUD')
    my = getMouseY('camHUD')
    holding = mousePressed('left')
    justClicked = mouseClicked('left')

    updateButtonStates(elapsed)

    optionSelection()

    if triggered('a', 'accept') then
        playSound("hotline_pause_sounds/entersfx")
        optionSelected()
    end
end

function optionSelection()
    local moved = false

    if triggered('up', 'up') then
        option = option - 1

        if option < 1 then
            option = #buttons
        end

        moved = true
    end

    if triggered('down', 'down') then
        option = option + 1

        if option > #buttons then
            option = 1
        end

        moved = true
    end

    if moved then
        playSound("hotline_pause_sounds/selectsfx", 0.5)
        refreshOptions()
    end
end

-- ==================================================
-- MENU ACTIONS
-- ==================================================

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
