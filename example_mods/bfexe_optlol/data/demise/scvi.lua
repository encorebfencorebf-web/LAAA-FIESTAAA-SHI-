function onCreate()
    precacheVideo('dem')
end

function onStepHit()
    if curStep == 2311 then
        precacheVideo('dem2')
    end
end