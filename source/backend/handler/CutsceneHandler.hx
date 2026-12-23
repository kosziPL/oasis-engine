package backend.handler;

import state.PlayState;
import flixel.FlxG;
import flixel.FlxBasic;
import flixel.FlxSprite;
import flixel.animation.FlxAnimation;
import flixel.system.FlxSound;
import flixel.util.FlxSort;
import openfl.media.Sound;

class CutsceneHandler extends FlxBasic
{
	public var timedEvents:Array<Dynamic> = [];
	public var finishCallback:Void->Void = null;
	public var finishCallback2:Void->Void = null;
	public var onStart:Void->Void = null;
	public var endTime:Float = 0;
	public var objects:Array<FlxSprite> = [];
	public var music:String = null;
	public function new()
	{
		super();

		timer(0, function()
		{
			if(music != null)
			{
				FlxG.sound.playMusic(Path.music(music), 0, false);
				FlxG.sound.music.fadeIn();
			}
			if(onStart != null) onStart();
		});
		PlayState.instance.add(this);
	}

	private var cutsceneTime:Float = 0;
	private var firstFrame:Bool = false;
	var voice:FlxSound;
	var voiceStart:Float;
	var tracks:Array<{sprite:FlxSprite, anim:FlxAnimation, start:Float, loop:Bool}> = [];

	// Dialogue is the clock. Only silent gaps advance on the game clock.
	public function playVoice(sound:Sound, start:Float = 0):Void
	{
		if (sound == null) return;
		voice = FlxG.sound.play(sound);
		if (voice == null || !voice.playing)
		{
			voice = null;
			return;
		}

		voiceStart = start;
		cutsceneTime = start;
		voice.onComplete = function()
		{
			// FlxSound resets its time and can be recycled immediately after this callback.
			cutsceneTime = Math.max(cutsceneTime, voiceStart + voice.length / 1000);
			voice = null;
		};
	}

	public function syncAnimation(sprite:FlxSprite, start:Float, loop:Bool = false):Void
	{
		var anim = sprite.animation.curAnim;
		if (anim == null) return;
		// Stop Flixel advancing these frames a second time at the gameplay playback rate.
		anim.pause();
		tracks.push({sprite: sprite, anim: anim, start: start, loop: loop || anim.looped});
	}

	function updateAnimations():Void
	{
		var i = tracks.length;
		while (i > 0)
		{
			var track = tracks[--i];
			var anim = track.anim;
			if (track.sprite.animation.curAnim != anim || anim.finished)
			{
				tracks.splice(i, 1);
				continue;
			}
			var frame = Math.floor((cutsceneTime - track.start) * anim.frameRate);
			if (frame < 0) continue;
			if (track.loop) frame %= anim.numFrames;
			if (frame >= anim.numFrames)
			{
				tracks.splice(i, 1);
				anim.finish();
			}
			else if (anim.curFrame != frame)
				anim.curFrame = frame;
		}
	}

	override function update(elapsed)
	{
		super.update(elapsed);

		if(FlxG.state != PlayState.instance || !firstFrame)
		{
			firstFrame = true;
			return;
		}

		if (voice != null && !voice.exists) voice = null;
		if (voice == null)
			cutsceneTime += elapsed;
		else if (voice.playing)
			cutsceneTime = Math.max(cutsceneTime, voiceStart + voice.time / 1000);
		// Run the final cues before their sprites are destroyed, even after a long frame.
		while(timedEvents.length > 0 && timedEvents[0][0] <= cutsceneTime)
		{
			var event = timedEvents.shift();
			event[1]();
		}
		updateAnimations();

		if(endTime <= cutsceneTime)
		{
			for (track in tracks)
				if (track.sprite.animation.curAnim == track.anim) track.anim.resume();
			tracks.resize(0);
			if(finishCallback != null) finishCallback();
			if(finishCallback2 != null) finishCallback2();

			for (spr in objects)
			{
				spr.kill();
				PlayState.instance.remove(spr);
				spr.destroy();
			}
			
			kill();
			destroy();
			PlayState.instance.remove(this);
		}
	}

	public function push(spr:FlxSprite)
	{
		objects.push(spr);
	}

	public function timer(time:Float, func:Void->Void)
	{
		timedEvents.push([time, func]);
		timedEvents.sort(sortByTime);
	}

	function sortByTime(Obj1:Array<Dynamic>, Obj2:Array<Dynamic>):Int
	{
		return FlxSort.byValues(FlxSort.ASCENDING, Obj1[0], Obj2[0]);
	}
}
