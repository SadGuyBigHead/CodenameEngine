package funkin.game;

import flixel.sound.FlxSound;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import funkin.backend.scripting.Script;
import funkin.backend.scripting.events.CancellableEvent;
import funkin.backend.scripting.events.gameover.*;
import funkin.backend.system.Conductor;
import funkin.editors.charter.Charter;
import funkin.menus.FreeplayState;
import funkin.menus.StoryMenuState;

class DaveGameOver extends MusicBeatSubstate
{
	var songId:String;
	var character:Character;

	public var player:Bool;

	var camFollow:FlxObject;

	public var game:PlayState = PlayState.instance; // shortcut

	public static var instance:DaveGameOver = null;

	var x:Float = 0;
	var y:Float = 0;

	public var lossSFX:FlxSound;

	public var startSequenceEnded:Bool = false;

	public function new(song:String, character:Character, x:Float, y:Float, player:Bool = true)
	{
		super();

		this.songId = song;
		this.character = character;
		this.x = x;
		this.y = y;
		this.player = player;
	}

	public override function create()
	{
		super.create();

		if (FlxG.sound.music != null)
			FlxG.sound.music.stop();

		character = new Character(x, y, characterName, player);
		character.danceOnBeat = false;
		character.playAnim('firstDeath');
		add(character);

		var camPos = character.getCameraPosition();
		camFollow = new FlxObject(camPos.x, camPos.y, 1, 1);
		add(camFollow);
		FlxG.camera.target = camFollow;

		lossSFX = FlxG.sound.play(Paths.sound(lossSFXName));
		Conductor.instance.changeBPM(gameOverSongBPM);
		cancelConductorUpdate = true;

		DiscordUtil.call("onGameOver", []);
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		gameoverScript.callOne("update", elapsed);

		if (__cancelDefault)
			return;

		if (controls.ACCEPT)
			endBullshit();
		if (controls.BACK)
			exit();

		if (!isEnding && startSequenceEnded)
		{
			CoolUtil.playMusic(Paths.music(gameOverSong), false, 1, true, Flags.DEFAULT_BPM);
			character.playAnim("deathLoop", true, DANCE);
			cancelConductorUpdate = false;
		}
	}

	var isEnding:Bool = false;

	function endBullshit():Void
	{
		if (isEnding)
			return;

		isEnding = true;

		character.playAnim('deathConfirm', true);
		if (FlxG.sound.music != null)
			FlxG.sound.music.stop();
		FlxG.sound.music = null;

		var sound = FlxG.sound.play(Paths.sound(retrySFX));

		var secsLength:Float = sound.length / 1000;
		var waitTime = 0.7;
		var fadeOutTime = secsLength - 0.7;

		if (fadeOutTime < 0.5)
		{
			fadeOutTime = secsLength;
			waitTime = 0;
		}

		new FlxTimer().start(waitTime, function(tmr:FlxTimer)
		{
			FlxG.camera.fade(FlxColor.BLACK, fadeOutTime, false, function()
			{
				MusicBeatState.skipTransOut = true;
				FlxG.switchState(new PlayState());
			});
		});
	}

	function exit()
	{
		if (PlayState.chartingMode && Charter.undos.unsaved)
		{
			game.saveWarn(false);
		}
		else
		{
			if (Charter.instance != null)
				Charter.instance.__clearStatics();

			if (FlxG.sound.music != null)
				FlxG.sound.music.stop();

			FlxG.switchState(PlayState.isStoryMode ? new StoryMenuState() : new FreeplayState());
		}
	}

	override function destroy()
	{
		super.destroy();
		instance = null;
	}
}
