function onCreate()
    makeLuaSprite('vict', 'BG/vict', -125, 50)
    scaleObject('vict', 1.9, 1.9, true)
    addLuaSprite('vict')

    -- Character SMI
    createInstance('smi', 'objects.Character', {750, 350, 'smi', false})
    addInstance('smi', false)

    -- Character SMId
    createInstance('smid', 'objects.Character', {750, 350, 'smid', false})
    addInstance('smid', false)

    -- Character yarnaby
    createInstance('yarn', 'objects.Character', {1625, 0, 'yarnaby', false})
    addInstance('yarn', false)

    -- Character piano
    createInstance('p', 'objects.Character', {-775, 0, 'piano', false})
    addInstance('p', false)

    -- add layer up
    setObjectOrder('p', 10)
    setObjectOrder('smid', 20)
end