package debug;

import flixel.FlxG;
import openfl.Lib;
import openfl.text.TextField;
import openfl.text.TextFormat;
import lime.system.System as LimeSystem;

/**
	FPS Counter - BFEXEOPT (optimized)
	Updates only twice per second. Does NOT force any framerate;
	the framerate is controlled by ClientPrefs.
**/
#if cpp
#if windows
@:cppFileCode('#include <windows.h>')
#elseif (ios || mac)
@:cppFileCode('#include <mach-o/arch.h>')
#else
@:headerInclude('sys/utsname.h')
#end
#end
class FPSCounter extends TextField
{
	public var currentFPS(default, null):Int;

	public var memoryMegas(get, never):Float;

	@:noCompletion private var updateTime:Int;
	@:noCompletion private var framesCount:Int;
	@:noCompletion private var prevTime:Int;
	@:noCompletion private var lastShownFPS:Int = -1;
	@:noCompletion private var lastShownMem:Float = -1;

	public var os:String = '';

	public function new(x:Float = 10, y:Float = 10, color:Int = 0x000000)
	{
		super();

		#if !officialBuild
		if (LimeSystem.platformName == LimeSystem.platformVersion || LimeSystem.platformVersion == null)
			os = '\nOS: ${LimeSystem.platformName}' #if cpp + ' ${getArch() != 'Unknown' ? getArch() : ''}' #end;
		else
			os = '\nOS: ${LimeSystem.platformName}' #if cpp + ' ${getArch() != 'Unknown' ? getArch() : ''}' #end + ' - ${LimeSystem.platformVersion}';
		#end

		positionFPS(x, y);

		currentFPS = 0;

		selectable = false;
		mouseEnabled = false;

		defaultTextFormat = new TextFormat("_sans", 14, color);

		width = FlxG.width;
		multiline = true;

		text = "FPS: ";

		prevTime = Lib.getTimer();
		updateTime = prevTime + 500;

		framesCount = 0;
	}

	public dynamic function updateText():Void
	{
		text = 'FPS: $currentFPS'
			+ '\nMemory: ${flixel.util.FlxStringUtil.formatBytes(memoryMegas)}'
			+ '\nPORT & OPT BY BFEXEOPT'
			+ os;

		textColor = 0xFFFFFFFF;

		if (currentFPS < ClientPrefs.data.framerate * 0.5)
			textColor = 0xFFFF0000;
	}

	private override function __enterFrame(deltaTime:Float):Void
	{
		// Count frames (very cheap)
		framesCount++;

		var currentTime = Lib.getTimer();

		// Everything else runs only twice per second
		if (currentTime >= updateTime)
		{
			var elapsed = currentTime - prevTime;

			if (elapsed > 0)
				currentFPS = Math.ceil((framesCount * 1000) / elapsed);

			framesCount = 0;
			prevTime = currentTime;
			updateTime = currentTime + 500;

			// Skip the expensive text rebuild when hidden
			if (visible)
				updateText();
		}
	}

	inline function get_memoryMegas():Float
	{
		return cpp.vm.Gc.memInfo64(cpp.vm.Gc.MEM_INFO_USAGE);
	}

	public inline function positionFPS(X:Float, Y:Float, ?scale:Float = 1)
	{
		scaleX = scaleY = #if android (scale > 1 ? scale : 1) #else (scale < 1 ? scale : 1) #end;

		x = FlxG.game.x + X;
		y = FlxG.game.y + Y;
	}

	#if cpp
	#if windows
	@:functionCode('
		SYSTEM_INFO osInfo;

		GetSystemInfo(&osInfo);

		switch(osInfo.wProcessorArchitecture)
		{
			case 9:
				return ::String("x86_64");
			case 5:
				return ::String("ARM");
			case 12:
				return ::String("ARM64");
			case 6:
				return ::String("IA-64");
			case 0:
				return ::String("x86");
			default:
				return ::String("Unknown");
		}
	')
	#elseif (ios || mac)
	@:functionCode('
		const NXArchInfo *archInfo = NXGetLocalArchInfo();
		return ::String(archInfo == NULL ? "Unknown" : archInfo->name);
	')
	#else
	@:functionCode('
		struct utsname osInfo{};
		uname(&osInfo);
		return ::String(osInfo.machine);
	')
	#end
	@:noCompletion
	private function getArch():String
	{
		return "Unknown";
	}
	#end
}
