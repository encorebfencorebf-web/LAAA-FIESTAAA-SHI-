function onCreate()
	for i = 0, getProperty('unspawnNotes.length')-1 do
		if getPropertyFromGroup('unspawnNotes', i, 'noteType') == 'Apoppygelnote' then
			setPropertyFromGroup('unspawnNotes', i, 'texture', 'poppygelNoteAssets');
			setPropertyFromGroup('unspawnNotes', i, 'hitHealth', '-0.023');
			setPropertyFromGroup('unspawnNotes', i, 'ignoreNote', true);
			setPropertyFromGroup('unspawnNotes', i, 'lowPriority', true);
			if version >= '0.7' then
				setPropertyFromGroup('unspawnNotes', i, 'rgbShader.enabled', false);
			end
		end
	end
	addLuaScript('scripts/InkScreen')
end

function goodNoteHit(id, noteData, noteType, isSustainNote)
	if noteType == 'Apoppygelnote' then
		-- put something here if you want
		addInk()
	end
end
function addInk()
    callScript('scripts/pogelScreen','addInk')
end