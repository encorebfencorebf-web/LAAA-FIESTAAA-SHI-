function onCreate()
    -- Buat sprite Animationbfdoey
    makeAnimatedLuaSprite(
        'Animationbfdoey',
        'Animationbfdoey',
        1230,
        745
    )

    -- Kompensasi scale setelah resize 50%
    scaleObject('Animationbfdoey', 3.5, 3.5)

    -- Animasi A dengan FPS 12
    addAnimationByPrefix(
        'Animationbfdoey',
        'A',
        'A',
        12,
        false
    )

    -- Sembunyikan saat awal
    setProperty('Animationbfdoey.visible', false)

    -- Tambahkan sprite ke game
    addLuaSprite('Animationbfdoey', true)
end

-- Fungsi yang dipanggil oleh script Space Dodge
function showAnimation()
    setProperty('Animationbfdoey.visible', true)
    objectPlayAnimation('Animationbfdoey', 'A', true)
end