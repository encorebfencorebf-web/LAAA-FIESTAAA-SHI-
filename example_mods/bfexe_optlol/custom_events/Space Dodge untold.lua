local MISS_DAMAGE = 0.4
local MIN_HEALTH = 0.05

function onTimerCompleted(tag)
    if tag == 'spaceDodgeTimer' then
        if not dodged and not dying then

            canDodge = false

            -- Kurangi health tanpa memulai death sequence.
            local health = tonumber(getProperty('health')) or 1
            local remainingHealth = math.max(
                MIN_HEALTH,
                health - MISS_DAMAGE
            )

            setProperty('health', remainingHealth)

            -- Sembunyikan Paper Character saja.
            runHaxeCode([[
                var paper = game.variables.get("paperDodge");
                if (paper != null) {
                    FlxTween.cancelTweensOf(paper);
                    paper.visible = false;
                }
            ]])
        end
    end
end