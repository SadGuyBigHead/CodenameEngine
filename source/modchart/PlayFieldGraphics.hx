package modchart;

import flixel.util.FlxColor;
import funkin.game.Note;
import flixel.math.FlxRect;
import openfl.display.BitmapData;
import flixel.graphics.frames.FlxFramesCollection;
import flixel.graphics.FlxGraphic;
import flixel.graphics.frames.FlxFrame;
import openfl.geom.Rectangle;
import openfl.geom.Matrix;
import flixel.math.FlxMath;
import flixel.math.FlxPoint;
import flixel.math.FlxMatrix;
import openfl.geom.Point;
import dave.Vector;

using flixel.util.FlxColorTransformUtil;
using util.FlxFrameTools;

#if !modchart_debug
@:fileXml('tags="haxe,release"')
@:noDebug
#end
@:nullSafety
@:access(flixel.graphics.FlxGraphic.shader)
class PlayFieldGraphics implements IFlxDestroyable
{
	var holdFrames:Map<String, HoldGraphics> = [];

	public function new()
	{
	}

	@:nullSafety(Off)
	public function getHoldFrames(note:Note):HoldGraphics
	{
		final key = note.graphic.assetsKey;
		if (holdFrames.exists(key))
			return holdFrames.get(key);
		final frames = new HoldGraphics(note, Options.antialiasing);
		holdFrames.set(key, frames);
		return frames;
	}

	@:nullSafety(Off)
	public function destroy()
	{
		if (holdFrames != null)
		{
			for (i in holdFrames)
				i?.destroy();
			holdFrames.clear();
			holdFrames = null;
		}
	}
}

#if !modchart_debug
@:fileXml('tags="haxe,release"')
@:noDebug
#end
@:access(flixel.graphics.frames.FlxFrame)
@:access(flixel.graphics.FlxGraphic)
@:access(openfl.geom.Matrix.__pool)
@:access(openfl.geom.Rectangle.__pool)
@:access(openfl.geom.Point.__pool)
class HoldGraphics implements IFlxDestroyable
{
	// under ideal circumstances, these will all be the same graphic
	public var holdFrames = new Array<HoldFrames>();
	public var graphics = new Array<FlxGraphic>();

	public function new(note:Note, aa:Bool)
	{
		final frames = note.frames;
		final aa = aa;

		final padding = aa ? 2 : 0;
		var groups:Array<HoldFrameGroup> = [];

		function pushFrameEntry(body:HoldFrameEntry, cap:HoldFrameEntry)
		{
			var groupFound:Null<HoldFrameGroup> = null;
			final h = Math.max(cap.frame.frame.height, body.frame.frame.height);
			for (group in groups)
			{
				var foundBody:Null<HoldFrameEntry> = null;
				var foundCap:Null<HoldFrameEntry> = null;
				for (frame in group.frames)
				{
					if (!frame.cap && frame.frame == body.frame)
					{
						foundBody = body;
					}
					if (frame.cap && frame.frame == cap.frame)
					{
						foundCap = cap;
					}
				}
				if (foundBody != null && foundCap != null)
				{
					foundBody.directions = foundBody.directions.concat(body.directions);
					foundBody.quants = foundBody.quants.concat(body.quants);
					foundCap.directions = foundCap.directions.concat(cap.directions);
					foundCap.quants = foundCap.quants.concat(cap.quants);
					return;
				}

				if (groupFound != null)
					continue;
				if (FlxMath.equal(group.height, h, 1 + FlxMath.EPSILON))
				{
					groupFound = group;
				}
				else
				{
					trace("bad group", group.height, h);
				}
			}

			if (groupFound == null)
			{
				groups.push({height: cast h, frames: [body, cap]});
			}
			else
			{
				groupFound.frames.push(body);
				groupFound.frames.push(cap);
				// it shouldn't matter too much if one pixel gets cut off
				groupFound.height = cast Math.min(groupFound.height, h);
			}
		}

		final useQuants:Bool = Options.quants && note.noteSkin.arrows.quants != null;

		if (!useQuants)
		{
			final anims = note.noteSkin.arrows.anims;

			for (col => anim in anims)
			{
				final bodyName:String = anim.holdBody.name;
				final capName:String = anim.holdCap.name;
				final bodyFrame:FlxFrame = frames.getByName(bodyName + "0000") ?? frames.getByName(bodyName);
				var capFrame:FlxFrame = frames.getByName(capName + "0000") ?? frames.getByName(capName);

				if (bodyFrame == null || capFrame == null)
					throw 'Cant find frames for body/cap! (look: $bodyName, $capName)';

				final body:HoldFrameEntry = {
					directions: [col],
					quants: [0],
					array: holdFrames,
					frame: bodyFrame,
					pos: 0,
					cap: false,
					width: bodyFrame.getFrameWidth(),
					height: bodyFrame.getFrameHeight()
				}
				final cap:HoldFrameEntry = {
					directions: [col],
					quants: [0],
					array: holdFrames,
					frame: capFrame,
					pos: 0,
					cap: true,
					width: capFrame.getFrameWidth(),
					height: capFrame.getFrameHeight()
				}

				pushFrameEntry(body, cap);
			}
		}
		else
		{
			final quants = note.noteSkin.arrows.quants;

			for (col in 0...quants.anims.length)
			{
				for (quant in 0...quants.anims[col].length)
				{
					final anim = quants.anims[col][quant];

					final bodyName:String = anim.holdBody.name;
					final capName:String = anim.holdCap.name;
					final bodyFrame:FlxFrame = frames.getByName(bodyName + "0000") ?? frames.getByName(bodyName);
					final capFrame:FlxFrame = frames.getByName(capName + "0000") ?? frames.getByName(capName);

					if (bodyFrame == null || capFrame == null)
						throw 'Cant find frames for body/cap! (look: $bodyName, $capName)';

					final body:HoldFrameEntry = {
						directions: [col],
						quants: [quant],
						array: holdFrames,
						frame: bodyFrame,
						pos: 0,
						cap: false,
						width: bodyFrame.getFrameWidth(),
						height: bodyFrame.getFrameHeight()
					}
					final cap:HoldFrameEntry = {
						directions: [col],
						quants: [quant],
						array: holdFrames,
						frame: capFrame,
						pos: 0,
						cap: true,
						width: capFrame.getFrameWidth(),
						height: capFrame.getFrameHeight()
					}

					pushFrameEntry(body, cap);
				}
			}
		}

		final matrix = new FlxMatrix();
		final clipRect = Rectangle.__pool.get();
		// get this like this so we can draw with it
		Main.forceGPUOnlyBitmapsOff = true;
		final noteBitmap = Assets.getBitmapData(frames.parent.assetsKey, false);
		Main.forceGPUOnlyBitmapsOff = false;

		trace("[HoldGraphic] Generating " + groups.length + " bitmaps for holds...");
		for (i => group in groups)
		{
			final key = '${frames.parent.assetsKey}-hold-$i';
			final draw = FlxG.bitmap.get(key) == null;

			var w = 0;
			var h = group.height;

			for (frame in group.frames)
			{
				frame.pos = w;
				w += Math.ceil(frame.width) + padding;
				// we want to loop the body frame until we can fit the cap
				while (frame.cap && frame.height >= (aa ? h - (padding + 1) : h))
					h += group.height;
			}

			// amount of times to draw the body vertically

			var bitmap = draw ? new BitmapData(w, h, true, 0x00) : null;
			final graphic = draw ? FlxG.bitmap.add(new FlxGraphic(key, bitmap, true), false, key) : FlxG.bitmap.get(key);
			bitmap ??= graphic.bitmap;
			PlayState.instance.graphicCache.cacheGraphic(graphic);
			graphics.push(graphic);
			for (frame in group.frames)
			{
				final frameRect = frame.frame.frame;
				final sourceSize = frame.frame.sourceSize;
				final bodies = Math.ceil(h / frame.height);
				if (draw)
				{
					matrix.identity();
					if (frame.frame.angle != ANGLE_0)
					{
						if (frame.frame.angle != ANGLE_90)
						{
							matrix.rotateByNegative90();
							matrix.translate(frame.pos - frameRect.y, frameRect.x + sourceSize.y);
						}
						else
						{
							matrix.rotateByPositive90();
							matrix.translate(frame.pos + frameRect.y + sourceSize.y, -frameRect.x);
						}
					}
					else
					{
						matrix.translate(frame.pos - frameRect.x, -frameRect.y);
					}
					clipRect.setTo(frame.pos, .0, frame.width, frame.height);
					inline function drawToBitmap()
					{
						graphic.bitmap.draw(noteBitmap, matrix, null, null, clipRect, false);
					}
					inline function moveY(y:Float)
					{
						matrix.translate(0, y);
						clipRect.y += y;
					}
					if (frame.cap)
					{
						drawToBitmap();
						// draw one pixel of the top of the cap at the bottom to prevent weird wrapping seams
						if (aa)
						{
							moveY(h - 1);
							drawToBitmap();
						}
					}
					else
					{
						for (_ in 0...bodies)
						{
							drawToBitmap();
							moveY(frame.height);
						}
					}
				}
				final newFrame = new FlxFrame(graphic);
				newFrame.name = frame.frame.name + "-generated"; // AI GENERATED MODS
				newFrame.frame = FlxRect.get(frame.pos, 0, frame.width, frame.height);
				newFrame.sourceSize.set(frame.width, frame.height);

				for (direction in frame.directions)
				{
					for (quant in frame.quants)
					{
						frame.array[direction] ??= {bodies: [], caps: []}
						if (frame.cap)
						{
							frame.array[direction].caps[quant] = newFrame;
						}
						else
						{
							frame.array[direction].bodies[quant] = newFrame;
						}
					}
				}

				//if (note.noteType == "Shape Note")
				//{
				//	final dummySpr = new FlxSprite(0, 0, graphic);
				//	dummySpr.scrollFactor.set();
				//	dummySpr.screenCenter();
				//	dummySpr.y += graphic.height * i;
				//	FlxG.state.add(dummySpr);
				//}
			}
		}

		// cleanup
		noteBitmap.dispose();
		Rectangle.__pool.release(clipRect);
	}

	public function getHoldFrame(direction:Int, quantIndex:Int, cap:Bool)
	{
		final frames = cap ? holdFrames[direction % holdFrames.length].caps : holdFrames[direction % holdFrames.length].bodies;
		return frames[quantIndex.clamp(0, frames.length - 1)];
	}

	public function destroy()
	{
		if (holdFrames != null)
		{
			for (frames in holdFrames)
			{
				frames.bodies = FlxDestroyUtil.destroyArray(frames.bodies);
				frames.caps = FlxDestroyUtil.destroyArray(frames.caps);
			}
			holdFrames = null;
		}
		graphics = null;
	}
}

private typedef HoldFrames =
{
	bodies:Array<FlxFrame>,
	caps:Array<FlxFrame>,
}

private typedef HoldFrameEntry =
{
	directions:Array<Int>,
	quants:Array<Int>,
	array:Array<HoldFrames>,
	frame:FlxFrame,
	pos:Int,
	cap:Bool,
	width:Float,
	height:Float
}

private typedef HoldFrameGroup =
{
	height:Int,
	frames:Array<HoldFrameEntry>
}
