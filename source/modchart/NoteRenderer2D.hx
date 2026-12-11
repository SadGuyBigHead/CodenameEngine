package modchart;

import funkin.game.StrumLineSprite;
import funkin.game.Note;
import funkin.game.Splash;
import flixel.math.FlxMatrix;
import flixel.math.FlxAngle;
import flixel.math.FlxRect;
import flixel.graphics.tile.FlxDrawBaseItem;
import flixel.graphics.frames.FlxFrame;
import flixel.graphics.FlxGraphic;
import modchart.PlayFieldGraphics.HoldGraphics;
import flixel.util.FlxPool;
import flixel.util.FlxPool.IFlxPooled;
import math.Vector3D;
import openfl.geom.Matrix3D;
import flixel.graphics.tile.FlxDrawQuadsItem;
import flixel.system.FlxAssets.FlxShader;
import modchart.ArrowEffects.Effect;
import openfl.geom.ColorTransform;
import flixel.math.FlxMath;
import flixel.math.FlxPoint;
import flixel.util.FlxColor;
import flixel.group.FlxSpriteGroup;
import funkin.game.PlayState;
import dave.Vector;

using flixel.util.FlxColorTransformUtil;
using util.ColorTransformTools;

/**
 * Sorta lazy thing to draw notes and stuff instead of the main guys
 * 
 * Broken things:
 * - holds that go backwards go crazy
 * - holds with appearance mods only fade nicely on enter and snap when becoming not white idk just try it and see for yourself
 * - gotta adjust fade distance its just bad right now
 * - centering holds is just kinda annoying and random
 * - spiralholds is buggy and rotates around the top of a note instead of the middle
 * - adding onto that having holds starting at the center should be done better in general i think??
 */
@:access(flixel.graphics.tile.FlxDrawQuadsItem)
@:access(flixel.graphics.tile.FlxDrawTrianglesItem)
@:access(flixel.FlxSprite.drawComplex)
@:access(flixel.FlxCamera)
@:access(funkin.game.NoteGroup)
@:access(funkin.game.Note)
@:access(funkin.game.StrumLine)
@:access(funkin.game.PlayState)
@:allow(funkin.game.JudgementDisplay)
final class NoteRenderer2D extends NoteRenderer
{
	var simpleShader:SimpleShader = new SimpleShader();

	var matrix:FlxMatrix = new FlxMatrix();

	var clippedFrame:FlxFrame;

	var point:FlxPoint = FlxPoint.get();

	override function drawReceptors(camera:FlxCamera, pn:Int)
	{
		for (col => receptor in strumLine(pn).members)
		{
			final dark:Float = getReceptorDark(col, pn);
			receptor.colorTransform.setOffsets(dark, dark, dark, 0);
			drawSprite(camera, pn, receptor);
		}
	}

	override function drawReceptorGlows(camera:FlxCamera, above:Bool, pn:Int)
	{
		for (col => receptor in strumLine(pn).members)
		{
			if (!receptor.noteSkin.receptors.overlayConfirmGlow || receptor.noteSkin.receptors.confirmGlowOverNotes != above)
			{
				continue;
			}

			final prevFrame = receptor.frame;
			final prevWidth = receptor.width;
			final prevHeight = receptor.height;
			final prevOriginX = receptor.origin.x;
			final prevOriginY = receptor.origin.y;
			final prevOffsetX = receptor.offset.x;
			final prevOffsetY = receptor.offset.y;
			final prevAnimAngle = receptor.animAngle;
			final prevAnimAlpha = receptor.animAlpha;
			final prevAnimScale = receptor.animScale;

			receptor.colorTransform.setOffsets(0.0, 0.0, 0.0, 0.0);

			receptor.doGlow(false, false, true);
			drawSprite(camera, pn, receptor);
			receptor.doGlow(false);
			drawSprite(camera, pn, receptor);

			receptor.frame = prevFrame;
			receptor.width = prevWidth;
			receptor.height = prevHeight;
			receptor.origin.x = prevOriginX;
			receptor.origin.y = prevOriginY;
			receptor.offset.x = prevOffsetX;
			receptor.offset.y = prevOffsetY;
			receptor.animAngle = prevAnimAngle;
			receptor.animAlpha = prevAnimAlpha;
			receptor.animScale = prevAnimScale;
		}
	}

	override function drawHolds(camera:FlxCamera, pn:Int)
	{
		// messy ill make it better later i just want it to work right now
		final strumLine = strumLine(pn);
		final ng = strumLine.notes;

		final oldCur = ng.__currentlyLooping;
		ng.__currentlyLooping = true;

		var i = ng.length - 1;
		while (i >= 0)
		{
			final note = ng.__loopSprite = ng.members[i--];
			if (!note?.exists)
				continue;
			// since holds are drawn first we always update these values no matter what
			note.__distance = note.strum.getDistance(note, note.holdMiss ? note.holdMissTime : null);
			note.__dark = getMissDark(note);
			note.colorTransform.setOffsets(note.__dark, note.__dark, note.__dark, 0);

			if (note.__distance > strumLine.drawDistanceMax)
				break;
			else if (note.hold.invalid || note.sustainLength <= 0 || note.held && !note.holdMiss && conductor.songPosition > note.endTime)
				continue;
			final hold = note.hold;
			final receptor = strumLine.members[hold.column];

			final startY = ((note.held && !note.holdMiss) ? Math.max(.0, note.__distance) : note.__distance);
			final endY = note.strum.getDistance(note, hold.endMs);

			var capY = receptor.noteSkin.receptors.cutOffHoldCap ? endY : endY - hold.capHeight;
			final bodyHeight = capY - startY;

			// check if we are really gonna draw
			if (hold.hit && !note.holdMiss && endY < .0 || !hold.hit && bodyHeight < .0)
				continue;

			final originalX = note.x;
			final originalY = note.y;
			note.applyStrumPos();

			final aa = hold.antialiasing;
			final drawItem = camera.startQuadBatch(hold.graphic, note.colorTransform.hasRGBMultipliers(), note.colorTransform.hasRGBAOffsets(), null, aa,
				simpleShader);
			initDrawItem(pn, drawItem);

			// draw body
			if (bodyHeight > .0)
			{
				var frame = clippedFrame;
				if (frame == null || clippedFrame.parent != hold.body.parent)
					frame = clippedFrame = hold.body.copyTo(clippedFrame);
				else
					frame.frame.copyFrom(hold.body.frame);
				frame.frame.top = -bodyHeight / hold.scale; // it will make it wrap, and also have the top be clipped
				frame.frame.bottom = 0;
				// frame.uv.top = FlxMath.lerp(h.body.uv.top, h.body.uv.bottom, ratio);

				// temoparaorely offset the stored matrix
				final x:Float = note.x;
				final y:Float = startY + note.strum.y;
				hold.bodyMatrix.tx += x;
				hold.bodyMatrix.ty += y;
				drawItem.addQuad(frame, hold.bodyMatrix, note.colorTransform);
				hold.bodyMatrix.tx -= x;
				hold.bodyMatrix.ty -= y;
				for (_ in 0...FlxDrawQuadsItem.VERTICES_PER_QUAD)
					pushHueColor(0, drawItem);
			}

			// draw cap
			// but dont if cap is offscreen
			if (endY <= strumLine.drawDistanceMax)
			{
				var frame = clippedFrame;
				if (frame == null || clippedFrame.parent != hold.cap.parent)
					frame = clippedFrame = hold.cap.copyTo(clippedFrame);
				else
					frame.frame.copyFrom(hold.cap.frame);
				if (bodyHeight < .0)
				{
					frame.frame.top = (hold.capHeight - endY) / hold.scale;
					capY = .0;
				}
				// frame.uv.top = FlxMath.lerp(h.body.uv.top, h.body.uv.bottom, ratio);

				if (frame.frame.height > .0)
				{
					// temoparaorely offset the stored matrix
					final x:Float = note.x;
					final y:Float = capY + note.strum.y;
					hold.capMatrix.tx += x;
					hold.capMatrix.ty += y;
					drawItem.addQuad(frame, hold.capMatrix, note.colorTransform);
					hold.capMatrix.tx -= x;
					hold.capMatrix.ty -= y;

					for (_ in 0...FlxDrawQuadsItem.VERTICES_PER_QUAD)
						pushHueColor(0, drawItem);
				}
			}

			note.x = originalX;
			note.y = originalY;
		}
		ng.__currentlyLooping = oldCur;
	}

	override function drawArrows(camera:FlxCamera, pn:Int)
	{
		final strumLine = strumLine(pn);
		final ng = strumLine.notes;

		final oldCur = ng.__currentlyLooping;
		ng.__currentlyLooping = true;

		var i = ng.length - 1;
		while (i >= 0)
		{
			final note = ng.__loopSprite = ng.members[i--];
			final receptor = strumLine.members[note.noteData] ?? strumLine.members[0];
			final visuallyHeld:Bool = note.held && !note.holdMiss && note.strumTime <= conductor.songPosition;
			if (!note?.exists || !receptor.noteSkin?.receptors.keepNotesOnHold && visuallyHeld)
				continue;

			if (receptor.noteSkin?.receptors.keepNotesOnHold && visuallyHeld)
			{
				note.__distance = .0;
			}

			// better draw distance based on pixel distance rather than song distance
			if (isTooClose(note.__distance, pn))
				continue;
			else if (isTooFar(note.__distance, pn))
				break;

			// apply colors
			var ofs:Float = note.__dark;
			note.colorTransform.setOffsets(ofs, ofs, ofs, .0);

			final originalX = note.x;
			final originalY = note.y;
			note.applyStrumPos();
			drawSprite(camera, pn, note);
			note.x = originalX;
			note.y = originalY;
		}
		ng.__currentlyLooping = oldCur;
	}

	override function drawSprite(camera:FlxCamera, pn:Int, sprite:StrumLineSprite)
	{
		if (sprite.alpha <= .0 || sprite.animAlpha <= .0)
		{
			return;
		}
		// override shader
		sprite.shader = simpleShader;
		final a:Float = sprite.alpha;
		sprite.alpha *= sprite.animAlpha;
		sprite.angle += sprite.animAngle;

		point.copyFrom(sprite.scale);
		sprite.scale.scale(sprite.animScale);

		sprite.drawComplex(camera);

		sprite.alpha = a;
		sprite.angle -= sprite.animAngle;

		sprite.scale.copyFrom(point);

		// push our custom stuff
		final item = camera._headTiles;
		initDrawItem(pn, item);

		for (_ in 0...FlxDrawQuadsItem.VERTICES_PER_QUAD)
		{
			pushHueColor(sprite.hue, item);
		}
	}

	override function drawSplashes(camera:FlxCamera, pn:Int)
	{
		for (splash in splashes[pn])
		{
			if (!splash.visible)
				continue;
			splash.setPosition(splash.strum.x, splash.strum.y);

			drawSprite(camera, pn, splash);
		}
	}

	override function drawHoldCovers(camera:FlxCamera, pn:Int)
	{
		final strumLine = strumLine(pn);
		for (cover in strumLine.holdCovers.members)
		{
			if (!cover.visible)
				continue;
			cover.setPosition(strumLine.members[cover.ID].x, strumLine.members[cover.ID].y);

			drawSprite(camera, pn, cover);
		}
	}

	function pushHueColor<T>(hue:Float, item:FlxDrawBaseItem<T>)
	{
		item.hue.push(hue);
	}

	function initDrawItem<T>(pn:Int, item:FlxDrawBaseItem<T>)
	{
		item.simpleShader ??= simpleShader;
	}

	inline function pushColor(arr:Array<Float>, color:FlxColor)
	{
		arr.pushr(color.redFloat, color.greenFloat, color.blueFloat);
	}
}

/**
 * Dumb
 */
class SimpleShader extends FlxShader
{
	@:glVertexSource('
		#pragma header

		attribute float hue;

		varying float _hue;

		void main()
		{
			#pragma body
			_hue = hue;
			gl_Position = openfl_Matrix * openfl_Position;
		}
	')
	@:glFragmentSource('
		#pragma header

		varying float _hue;

		vec3 hueShift(vec3 col, float hue) 
		{
			const vec3 k = vec3(0.57735, 0.57735, 0.57735);
			float cosAngle = cos(hue);
			return vec3(col * cosAngle + cross(k, col) * sin(hue) + k * dot(k, col) * (1.0 - cosAngle));
		}

		void main() 
		{
			vec4 color = flixel_texture2D(bitmap, openfl_TextureCoordv);

			gl_FragColor = vec4(hueShift(color.rgb, _hue), color.a);
		}')
	public function new()
	{
		super();
		bitmap.wrap = REPEAT;
	}
}
