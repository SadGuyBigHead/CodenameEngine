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
import funkin.backend.system.Conductor;

using flixel.util.FlxColorTransformUtil;
using util.ColorTransformTools;

/**
 * Base note renderer for 2d and 3d rendering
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
@:noCustomClass
class NoteRenderer extends flixel.FlxBasic
{
	public var graphics:PlayFieldGraphics = new PlayFieldGraphics();

	// multiplier for the amount of players.. so like 2 would mean 4 players where 3 and 4 copies 1 and 2
	public final playerMult:Int = 1;

	public final players:Int;

	var splashes:Vector<Array<Splash>>;

	var game:PlayState;

	var ct = new ColorTransform();

	var conductor:Conductor;

	public function new(game:PlayState, playerMult:Int = 1, ?conductor:Conductor)
	{
		super();
		this.game = game;
		this.playerMult = playerMult;
		this.conductor = conductor ?? Conductor.instance;
		this.players = game.strumLines.length * playerMult;

		splashes = new Vector<Array<Splash>>(players);
		for (pn in 0...players)
			splashes[pn] = [];
	}

	override function draw()
	{
		super.draw();

		for (pn in 0...players)
		{
			if (!strumLine(pn).visible)
				continue;
			for (camera in strumLine(pn).cameras)
			{
				if (!camera.exists)
					continue;
				drawPlayField(camera, pn);
			}
		}
	}

	public function drawPlayField(camera:FlxCamera, pn:Int)
	{
		drawReceptors(camera, pn);
		drawReceptorGlows(camera, false, pn);
		drawHolds(camera, pn);
		drawHoldCovers(camera, pn);
		drawArrows(camera, pn);
		drawReceptorGlows(camera, true, pn);
		drawSplashes(camera, pn);
	}

	// if the last calculated mod y offset is on screen
	inline function isTooClose(yOffset:Float, pn:Int):Bool
	{
		return yOffset < strumLine(pn).drawDistanceMin;
	}

	inline function isTooFar(yOffset:Float, pn:Int):Bool
	{
		return yOffset > strumLine(pn).drawDistanceMax;
	}

	inline function isOnScreen(yOffset:Float, pn:Int):Bool
	{
		return !isTooClose(yOffset, pn) && !isTooFar(yOffset, pn);
	}

	function drawReceptors(camera:FlxCamera, pn:Int)
	{
	}

	function drawHolds(camera:FlxCamera, pn:Int)
	{
	}

	function drawHoldCovers(camera:FlxCamera, pn:Int)
	{
	}

	function drawArrows(camera:FlxCamera, pn:Int)
	{
	}

	function drawReceptorGlows(camera:FlxCamera, above:Bool, pn:Int)
	{
	}

	function drawSplashes(camera:FlxCamera, pn:Int)
	{
	}

	function drawSprite(camera:FlxCamera, pn:Int, sprite:StrumLineSprite)
	{
	}

	// get our codenames i dont like codenames
	inline function strumLine(pn:Int)
	{
		return game.strumLines.members[pn % game.strumLines.length];
	}

	function getMissDark(note:Note):Float
	{
		if (note.holdLife < 1.0)
			return ((1.0 - note.holdLife) * -100).clamp(-100, 0);
		if (!note.tooLate || note.mine)
			return 0;
		final dark:Float = FlxMath.remapToRange(note.strumTime - conductor.songPosition, -note.hitWindow, -note.hitWindow - 100, 0, -100);
		return dark.clamp(-100, 0);
	}

	function getReceptorDark(col:Int, pn:Int):Float
	{
		final heldLife:Float = 1.0 - (strumLine(pn).__heldActive[col] ? strumLine(pn).__heldLife[col] : 1.0);
		final dark:Float = (heldLife * -100).clamp(-100, 0);
		return dark;
	}

	public inline function splashAdded(splash:Splash)
	{
		if (splash != null)
		{
			for (m in 0...playerMult)
				splashes[splash.strum.strumLine.ID + (m * game.strumLines.length)].push(splash);
		}
	}

	public inline function splashKilled(splash:Splash)
	{
		if (splash != null)
		{
			for (m in 0...playerMult)
				splashes[splash.strum.strumLine.ID + (m * game.strumLines.length)].remove(splash);
		}
	}
}
