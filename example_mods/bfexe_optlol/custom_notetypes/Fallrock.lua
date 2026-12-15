function onCreate()
    for i = 0, getProperty('unspawnNotes.length') - 1 do
        if getPropertyFromGroup('unspawnNotes', i, 'noteType') == 'Fallrock' then
            setPropertyFromGroup('unspawnNotes', i, 'texture', 'Fallrock')
            setPropertyFromGroup('unspawnNotes', i, 'ignoreNote', true)
            setPropertyFromGroup('unspawnNotes', i, 'hitHealth', '0')
            setPropertyFromGroup('unspawnNotes', i, 'lowPriority', true)

            if version >= '0.7' then
                setPropertyFromGroup('unspawnNotes', i, 'rgbShader.enabled', false)
            end
        end
    end
end

function goodNoteHit(id, noteData, noteType, isSustainNote)
    if noteType == 'Fallrock' then
        -- Fallrock ditekan
        _G.Call = 'fallmiss'
    end
end