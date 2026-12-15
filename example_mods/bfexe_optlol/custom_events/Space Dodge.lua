local MISS_DAMAGE = 0.4
local MIN_HEALTH = 0.05

function onTimerCompleted(tag)
    if tag == 'spaceDodgeTimer' then
        if not dodged and not dying then
            canDodge = false

            -- Kurangi health tanpa memicu Game Over.
            local health = tonumber(getProperty('health')) or 1
            local newHealth = math.max(
                MIN_HEALTH,
                health - MISS_DAMAGE
            )

            setProperty('health', newHealth)

            -- Sembunyikan Paper Character.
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