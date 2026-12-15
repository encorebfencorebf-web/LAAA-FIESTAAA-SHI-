local messages = {
    "Skill issue",
    "you almost there",
    "get up",
    "nobody here for choice",
    "you can take it",
    "you can die later",
    "this isn't about you",
    "everybody needs you",
    "we're almost there",
    "i still have plans for you",
    "you have to do",
    "do not give up",
    "we're just getting started",
    "wake up",
    "they fate worst than death",
    "you not alone",
    "don't let them near you",
    "i never said it will be easy",
    "fejek",
    "you still have to do",
    "you can't die here now",
    "pls do not die",
    "you so perfect for die",
    "we need you",
    "have great power come's great responsbility",
    "you start it and you must end it",
    "jorona",
    "nobody will forgive you",
    "Yoo ITS me BFEXEOPT HAHA XD",
    "you are not alone from BFEXEOPT yooooooooooooo wtf",
    
    "you can do this all day",
    "you gf is waiting"
}

function onGameOverStart()
    local randomMessage = messages[getRandomInt(1, #messages)]

    makeLuaText('gameOverMessage', randomMessage, 1000, 0, 560)
    setTextSize('gameOverMessage', 32)
    setTextAlignment('gameOverMessage', 'center')
    setObjectCamera('gameOverMessage', 'other')
    addLuaText('gameOverMessage')

    return Function_Continue
end