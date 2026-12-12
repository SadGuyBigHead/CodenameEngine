package funkin.game;

import funkin.backend.system.Conductor;
import flixel.graphics.frames.FlxFrame;

class StrumLineSprite extends FlxSprite
{
	public var animAngle:Float;

	public var animScale:Float = 1.0;

	public var animAlpha:Float = 1.0;

	public var animAngularVelocity:Float = 0.0;

	public var hue:Float;

	public function centerSprite()
	{
		updateHitbox();
		centerOrigin();

		// wtf lol
		offset.x = (frameWidth * 0.5);
		offset.y = (frameHeight * 0.5);
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		if (animAngularVelocity > .0)
		{
			// secretly confusion
			angle = Conductor.instance.curBeatFloat * animAngularVelocity;
		}
	}
}
