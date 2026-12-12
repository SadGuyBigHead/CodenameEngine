package funkin.game;

import funkin.backend.system.Conductor;
import flixel.graphics.frames.FlxFrame;
import openfl.display.BlendMode;
import funkin.game.NoteSkin;

class StrumLineSprite extends FlxSprite
{
	public var animAngle:Float;
	public var animScale:Float = 1.0;
	public var animAlpha:Float = 1.0;
	public var animAngularVelocity:Float = 0.0;

	var lastAnimAngle:Float;
	var lastAnimScale:Float;
	var lastAnimAlpha:Float;
	var lastAnimAngularVelocity:Float;
	var lastBlend:BlendMode;

	public var hue:Float;

	public function centerSprite()
	{
		updateHitbox();
		centerOrigin();

		// wtf lol
		offset.x = (frameWidth * 0.5);
		offset.y = (frameHeight * 0.5);
	}

	public function applyAnim(anim:NoteSkinAnimation)
	{
		lastAnimAngle = animAngle;
		lastAnimScale = animScale;
		lastAnimAlpha = animAlpha;
		lastAnimAngularVelocity = animAngularVelocity;
		lastBlend = blend;

		animAngle = anim.angle ?? 0;
		animScale = anim.scale ?? 1.0;
		animAlpha = anim.alpha ?? 1.0;
		animAngularVelocity = anim.angularVelocity ?? 0.0;
		blend = (anim.blend?.toLowerCase());
	}

	public function applyLastAnim()
	{
		animAngle = lastAnimAngle;
		animScale = lastAnimScale;
		animAlpha = lastAnimAlpha;
		animAngularVelocity = lastAnimAngularVelocity;
		blend = lastBlend;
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
