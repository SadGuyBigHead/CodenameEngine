package funkin.game;

import funkin.backend.scripting.events.splash.SplashShowEvent;

using flixel.util.FlxColorTransformUtil;
using util.ColorTransformTools;

final class SplashGroup extends FlxTypedGroup<Splash>
{
	var asset:String;

	public function new(asset:String)
	{
		this.asset = asset ?? "game/notes/splash";
		super();
	}

	public var grp = new FlxTypedGroup();

	function splashFactory()
	{
		final spr = new Splash();
		spr.frames = Paths.getSparrowAtlas(asset);
		spr.animation.addByPrefix("1", "splash1", 18, false);
		spr.animation.addByPrefix("2", "splash2", 18, false);
		spr.animation.onFinish.add(_ ->
		{
			PlayState.instance.noteRenderer.splashKilled(spr);
			spr.kill();
		});
		return spr;
	}

	public function splash(event:SplashShowEvent):Null<Splash>
	{
		final noteSkin:NoteSkin = event.strum?.noteSkin;

		if (noteSkin.splashes?.disabled)
		{
			return null;
		}

		final strumScale = event.strum.strumLine.strumScale;
		final spr = recycle(null, splashFactory);
		spr.ID = event.strum.ID;
		spr.strum = event.strum;
		spr.animation.play(Std.string(FlxG.random.int(1, 2)), true);
		spr.angle = FlxG.random.float(-360, 360);
		spr.centerSprite();
		
		final useQuants:Bool = (Options.quants && noteSkin?.arrows.quants != null && noteSkin?.receptors.judgementAnims != null);
		if (useQuants)
		{
			spr.colorTransform.setOffsets(255.0, 255.0, 255.0, 0.0);
		}
		else
		{
			final hues:Array<Float> = noteSkin?.splashes?.hues;
			spr.hue = hues == null ? .0 : hues[spr.ID % hues.length];
		}
		return spr;
	}
}
