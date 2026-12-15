
local botplayMessages = {
    'sorry i lazy',
}

local options = {
    ['Show BOTPLAY'] = true,
    ['Text Size'] = 30,
    ['Text Color'] = 'ffffff',
    ['Text Font'] = 'None',
    ['Static Text'] = false,
    ['Text Transparency'] = 100,
}

function onCreatePost()
    local chosenBotMessage = getRandomInt(1, #botplayMessages)

    local message = botplayMessages[chosenBotMessage]

    if options['Show BOTPLAY'] then
        message = 'BOTPLAY\n' .. message
    end

    setTextString('botplayTxt', message)
    setTextSize('botplayTxt', options['Text Size'])
    setTextColor('botplayTxt', options['Text Color'])

    if options['Text Font'] ~= 'None' then
        setTextFont('botplayTxt', options['Text Font'] .. '.ttf')
    end

    if options['Static Text'] then
        setProperty(
            'botplayTxt.alpha',
            math.max(0, math.min(100, options['Text Transparency'])) / 100
        )
    end
end
