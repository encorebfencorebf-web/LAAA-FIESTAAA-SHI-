
package options;

import states.MainMenuState;
import backend.StageData;

class OptionsState extends MusicBeatState
{
	var options:Array<String> = [
		'Controls',
		'Graphics',
		'Visuals',
		'Gameplay'
		#if TRANSLATIONS_ALLOWED , 'Language' #end
	];

	private var grpOptions:FlxTypedGroup<Alphabet>;
	private static var curSelected:Int = 0;

	public static var menuBG:FlxSprite;
	public static var onPlayState:Bool = false;

	var selectorLeft:Alphabet;
	var selectorRight:Alphabet;

	function openSelectedSubstate(label:String)
	{
		removeTouchPad();
		persistentUpdate = false;

		switch(label)
		{
			case 'Controls':
				openSubState(new options.ControlsSubState());

			case 'Graphics':
				openSubState(new options.GraphicsSettingsSubState());

			case 'Visuals':
				openSubState(new options.VisualsSettingsSubState());

			case 'Gameplay':
				openSubState(new options.GameplaySettingsSubState());

			case 'Language':
				openSubState(new options.LanguageSubState());
		}
	}

	override function create()
	{
		#if DISCORD_ALLOWED
		DiscordClient.changePresence("Options Menu", null);
		#end

		var bg:FlxSprite = new FlxSprite().loadGraphic(Paths.image('menuDesat'));
		bg.antialiasing = ClientPrefs.data.antialiasing;
		bg.color = 0xFFea71fd;
		bg.updateHitbox();
		bg.screenCenter();
		add(bg);

		// Port credit - left center
		var creditText:FlxText = new FlxText(
			30,
			(FlxG.height - 24) / 2,
			0,
			"PORT & OPT BY BFEXEOPT",
			20
		);

		creditText.setFormat(
			"VCR OSD Mono",
			20,
			FlxColor.WHITE,
			LEFT,
			FlxTextBorderStyle.OUTLINE,
			FlxColor.BLACK
		);

		creditText.borderSize = 1.5;
		creditText.scrollFactor.set();
		creditText.antialiasing = ClientPrefs.data.antialiasing;
		add(creditText);

		if (controls.mobileC)
		{
			var tipText:FlxText = new FlxText(
				150,
				FlxG.height - 24,
				0,
				'Press ' + (FlxG.onMobile ? 'C' : 'CTRL or C') + ' to Go Mobile Controls Menu',
				16
			);

			tipText.setFormat(
				"VCR OSD Mono",
				17,
				FlxColor.WHITE,
				LEFT,
				FlxTextBorderStyle.OUTLINE,
				FlxColor.BLACK
			);

			tipText.borderSize = 1.25;
			tipText.scrollFactor.set();
			tipText.antialiasing = ClientPrefs.data.antialiasing;
			add(tipText);
		}

		grpOptions = new FlxTypedGroup<Alphabet>();
		add(grpOptions);

		for (num => option in options)
		{
			var optionText:Alphabet = new Alphabet(
				0,
				0,
				Language.getPhrase('options_$option', option),
				true
			);

			optionText.screenCenter();
			optionText.y += (92 * (num - (options.length / 2))) + 45;
			grpOptions.add(optionText);
		}

		selectorLeft = new Alphabet(0, 0, '>', true);
		add(selectorLeft);

		selectorRight = new Alphabet(0, 0, '<', true);
		add(selectorRight);

		changeSelection();
		ClientPrefs.saveSettings();

		#if mobile
		addTouchPad('UP_DOWN', 'A_B_C');
		#end

		super.create();
	}

	override function closeSubState()
	{
		super.closeSubState();

		ClientPrefs.saveSettings();

		#if DISCORD_ALLOWED
		DiscordClient.changePresence("Options Menu", null);
		#end

		controls.isInSubstate = false;
		removeTouchPad();

		#if mobile
		addTouchPad('UP_DOWN', 'A_B_C');
		#end

		persistentUpdate = true;
	}

	var exiting:Bool = false;

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		if (!exiting)
		{
			if (controls.UI_UP_P)
				changeSelection(-1);

			if (controls.UI_DOWN_P)
				changeSelection(1);

			if (touchPad.buttonC.justPressed || (FlxG.keys.justPressed.CONTROL && controls.mobileC))
			{
				persistentUpdate = false;
				openSubState(new mobile.substates.MobileControlSelectSubState());
			}

			if (controls.BACK)
			{
				exiting = true;
				FlxG.sound.play(Paths.sound('cancelMenu'));

				if (onPlayState)
				{
					StageData.loadDirectory(PlayState.SONG);
					LoadingState.loadAndSwitchState(new PlayState());
					FlxG.sound.music.volume = 0;
				}
				else
				{
					MusicBeatState.switchState(new MainMenuState());
				}
			}
			else if (controls.ACCEPT)
			{
				openSelectedSubstate(options[curSelected]);
			}
		}
	}

	function changeSelection(change:Int = 0)
	{
		curSelected = FlxMath.wrap(
			curSelected + change,
			0,
			options.length - 1
		);

		for (num => item in grpOptions.members)
		{
			item.targetY = num - curSelected;
			item.alpha = 0.6;

			if (item.targetY == 0)
			{
				item.alpha = 1;

				selectorLeft.x = item.x - 63;
				selectorLeft.y = item.y;

				selectorRight.x = item.x + item.width + 15;
				selectorRight.y = item.y;
			}
		}

		FlxG.sound.play(Paths.sound('scrollMenu'));
	}

	override function destroy()
	{
		ClientPrefs.loadPrefs();
		super.destroy();
	}
}
