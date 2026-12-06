package modchart;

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
#if !modchart_debug
@:fileXml('tags="haxe,release"')
@:noDebug
#end
@:access(flixel.graphics.tile.FlxDrawQuadsItem)
@:access(flixel.graphics.tile.FlxDrawTrianglesItem)
@:access(flixel.FlxSprite.drawComplex)
@:access(flixel.FlxCamera)
@:access(funkin.game.NoteGroup)
@:access(funkin.game.Note)
@:access(funkin.game.StrumLine)
@:access(funkin.game.PlayState)
@:allow(funkin.game.JudgementDisplay)
final class NoteRenderer3D extends NoteRenderer
{
	var scene:DaveFoxScene;
	
	var mods:ArrowEffects;
	var modchart:Modchart;

	// lazy
	var wavyHolds:Vector<Bool>;

	// got by `getArrowEffectsPos`
	var modPos = Vector3D.get();
	var modRot = Vector3D.get();
	var modZoom = Vector3D.get();
	var modSkew = FlxPoint.get();
	var modColor = FlxColor.WHITE;
	var modGlow = 0.0;
	var modDark = 1.0;
	var modYOffset = 0.0;

	// holds
	var modPos1 = Vector3D.get();
	var modRot1 = Vector3D.get();
	var modZoom1 = Vector3D.get();
	var modColor1 = FlxColor.WHITE;
	var modGlow1 = 0.0;

	var matrix3d:Matrix3D = new Matrix3D();

	var p = FlxPoint.get();
	var p2 = FlxPoint.get();
	var v3 = Vector3D.get();

	public function new(game:PlayState, playerMult:Int = 1)
	{
		super(game, playerMult);
		mods = new ArrowEffects(new NotePositionMetrics(), game.strumLines.length * playerMult, game.conductor);

		for (pn in 0...mods.players)
		{
			playField(pn).active = pn < game.strumLines.length;
		}

		// final luaPath = ''
		modchart = new Modchart(game.timeline, mods, "songs/" + PlayState.SONG.meta.name.toLowerCase() + "/modchart.lua");
		mods.active = modchart.active;

		wavyHolds = new Vector<Bool>(mods.players);
		splashes = cast [for (i in 0...mods.players) []];
	
		scene = new DaveFoxScene(FlxG.width, FlxG.height);
	}

	public function getYOffset(pn:Int, column:Int, beat:Float, ms:Float):Float
	{
		final playerState = mods.playerStates[pn];
		mods.curr_options = playerState;
		playerState.curr_dir = column + 1;
		if (beat == mods.conductor.curBeatFloat)
		{
			final z = playerState.getZeroYOffset();
			if (z != null)
				return z;
		}
		return mods.getYOffset(playerState, column, beat, ms, false, !mods.active);
	}

	public function getArrowEffectsPos(pn:Int, beat:Float, ms:Float, column:Int, receptor:Bool, hold:Bool, ?yOffset:Float)
	{
		final playerState = mods.playerStates[pn];
		// basically the distance
		mods.curr_options = playerState;
		playerState.curr_dir = column + 1;
		yOffset ??= getYOffset(pn, column, beat, ms);
		modYOffset = yOffset;

		// basic get functions
		modPos.x = mods.getXPos(playerState, column, yOffset);
		modPos.y = mods.getYPos(playerState, column, yOffset, mods.position.reverseOffset, true);
		modPos.z = mods.getZPos(playerState, column, yOffset);

		if (receptor)
		{
			modDark = FlxMath.remapToRange(playerState.fDark + playerState.colDark[column], .5, 1, 1, 0).clamp(0, 1);
		}
		else
		{
			modGlow = 255 * mods.getGlow(playerState, column, yOffset, -1, mods.position.reverseOffset).clamp(-1, 1);
			modColor.alphaFloat = mods.getAlpha(playerState, column, yOffset, -1, mods.position.reverseOffset).clamp(-1, 1);
			modColor.redFloat = (1 - mods.getRedVisible(playerState, column, yOffset, -1, mods.position.reverseOffset)).clamp(-1, 1);
			modColor.greenFloat = (1 - mods.getGreenVisible(playerState, column, yOffset, -1, mods.position.reverseOffset)).clamp(-1, 1);
			modColor.blueFloat = (1 - mods.getBlueVisible(playerState, column, yOffset, -1, mods.position.reverseOffset)).clamp(-1, 1);
		}

		// dumb order cause we dont want holds rotating in those axis
		modRot.y = mods.getRotationY(playerState, yOffset, false, column) + playerState.splines.rotationy.getPercentage(yOffset, column);
		if (!hold)
		{
			modRot.x = -mods.getRotationX(playerState, yOffset, false, column) + playerState.splines.rotationx.getPercentage(yOffset, column);
			modRot.z = mods.getRotationZ(playerState, yOffset, false, column) + playerState.splines.rotationz.getPercentage(yOffset, column);
		}
		else
		{
			modRot.x = modRot.z = 0;
		}

		final miniZoom = FlxMath.remapToRange(playerState.fEffects(EFFECT_MINI), 0, 1, 1, .5);
		modZoom.w = (mods.getZoom(playerState, yOffset, column) * miniZoom) + playerState.splines.size.getPercentage(yOffset, column);
		modZoom.x = mods.getZoomX(playerState, yOffset, column);
		modZoom.y = mods.getZoomY(playerState, yOffset, column);
		modZoom.z = mods.getZoomZ(playerState, yOffset, column);
		modZoom *= modZoom.w;

		if (!hold)
		{
			modSkew.x = mods.getSkewX(playerState, yOffset, column) + playerState.splines.skew.getPercentage(yOffset, column);
			modSkew.y = mods.getSkewY(playerState, yOffset, column);
		}

		// move values
		modPos.x += (playerState.moveX + playerState.colMoveX[column] + playerState.splines.x.getPercentage(yOffset, column)) * ArrowEffects.ARROW_SIZE;
		modPos.y += (playerState.moveY + playerState.colMoveY[column] + playerState.splines.y.getPercentage(yOffset, column)) * ArrowEffects.ARROW_SIZE;
		modPos.z += (playerState.moveZ + playerState.colMoveZ[column] + playerState.splines.z.getPercentage(yOffset, column)) * ArrowEffects.ARROW_SIZE;
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		if (mods.active)
		{
			mods.update(elapsed);
			modchart.update(elapsed);
		}
		for (pn in 0...mods.players)
		{
			if (mods.active)
				wavyHolds[pn] = mods.needWavyHolds(mods.playerStates[pn]);
			#if debug
			FlxG.watch.addQuick('numSplashes-$pn', splashes[pn].length);
			FlxG.watch.addQuick('wavyHolds-$pn', wavyHolds[pn]);
			#end
		}
		scene.update(elapsed);
	}
	
	override function draw()
	{
		super.draw();
		scene.draw();
	}

	override function drawReceptors(camera:FlxCamera, pn:Int)
	{
		for (col => receptor in strumLine(pn).members)
		{
			// update mod positions
			getArrowEffectsPos(pn, mods.conductor.curBeatFloat, mods.conductor.songPosition, col, true, false);

			if (modDark <= 0.0 || !isOnScreen(modYOffset, pn))
				continue;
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
			// now, get distance from y offset!
			note.__distance = getYOffset(pn, note.noteData, note.holdMiss ? note.holdMissBeatTime : note.beatTime, note.holdMiss ? note.holdMissTime : note.strumTime);
			note.__dark = getMissDark(note);
			
			final holdComplete:Bool = note.held && !note.holdMiss && mods.conductor.songPosition > note.endTime;
			if (note.__distance > strumLine.drawDistanceMax)
				break;
			else if (note.hold.invalid || note.sustainLength <= 0 || holdComplete)
				continue;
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
			if (!note?.exists || note.held && !note.holdMiss && note.strumTime <= mods.conductor.songPosition)
				continue;
			getArrowEffectsPos(pn, note.beatTime, note.strumTime, note.noteData, false, false, note.__distance);
			// better draw distance based on pixel distance rather than song distance
			if (isTooClose(modYOffset, pn))
				continue;
			else if (isTooFar(modYOffset, pn))
				break;
		}
		ng.__currentlyLooping = oldCur;
	}

	override function drawSprite(camera:FlxCamera, pn:Int, sprite:FlxSprite, rgbColor:Null<RGBColor> = null, hue:Float = .0)
	{
		
	}

	override function drawSplashes(camera:FlxCamera, pn:Int)
	{
		for (splash in splashes[pn])
		{
			// update mod positions
			getArrowEffectsPos(pn, mods.conductor.curBeatFloat, mods.conductor.songPosition, splash.strum.ID, true, false);
			if (modDark <= 0.0 || !isOnScreen(modYOffset, pn))
				continue;
		}
	}

	override function drawHoldCovers(camera:FlxCamera, pn:Int)
	{
		final strumLine = strumLine(pn);
		for (cover in strumLine.holdCovers.members)
		{
			if (!cover.visible)
				continue;
			// update mod positions
			getArrowEffectsPos(pn, mods.conductor.curBeatFloat, mods.conductor.songPosition, cover.ID, true, false);
			if (modDark <= 0.0 || !isOnScreen(modYOffset, pn))
				continue;
		}
	}

	public inline function playField(pn:Int)
	{
		return mods.playerStates[pn].playField;
	}

	override function destroy()
	{
		super.destroy();
		mods = FlxDestroyUtil.destroy(mods);
		modchart = FlxDestroyUtil.destroy(modchart);
		scene = FlxDestroyUtil.destroy(scene);
	}
}