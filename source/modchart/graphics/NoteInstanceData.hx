package modchart.graphics;

import flixel.util.FlxColor;
#if !macro
import foxlite.renderer.FoxRenderer;
import foxlite.mesh.buffer.FoxVertexMultiBuffer;
import foxlite.instancing.FoxInstanceData;
import foxlite.polyfill.TypedArray;
import openfl.display3D.Context3D;
import lime.utils.Float32Array;

class NoteInstanceData extends FoxInstanceData
{
	static inline final GLOW_LEN:Int = 1; // yeah
	static inline final UVOFFSET_LEN:Int = GLOW_LEN + 2; // 1 + 2
	static inline final COLORABLE_LEN:Int = (UVOFFSET_LEN + 1) * 4; // 4 * 4

	/**
	 * Changes based on amount of features
	 * Colorable at all: 4x4 matrix
	 * [glow, uvxy, uv.y, 0],
	 * [r.r, r.g, r.b, 0],
	 * [g.r, g.g, g.b, 0],
	 * [b.r, b.g, b.b, 0],
	 * Has a uv offset: vec3
	 * [glow, uv.x, uv.y]
	 * Has non of that: float
	 * glow
	 * This always leaves glow as the first element :)
	 */
	public var noteData:FoxVertexMultiBuffer = new FoxVertexMultiBuffer(0, 0, true); // RETURN OF THE NOTE DATA

	public var numRegions:Int = 1;

	var _noteData(get, never):Float32Array;

	inline function get__noteData():Float32Array
	{
		return cast noteData.data;
	}

	var __tmpNoteDataBuffer:Float32Array;

	var colorable:Bool;
	var hasUVOffset:Bool;

	var noteDataLen:Int;

	public function new(colorable:Bool, hasUVOffset:Bool)
	{
		super();
		this.colorable = colorable;
		this.hasUVOffset = hasUVOffset;
		if (colorable)
			noteDataLen = COLORABLE_LEN;
		else if (hasUVOffset)
			noteDataLen = UVOFFSET_LEN;
		else
			noteDataLen = GLOW_LEN;
		__tmpNoteDataBuffer = new Float32Array(noteDataLen);
	}

	override function reallocate(size:Int)
	{
		super.reallocate(size);
		noteData.clearRegions();
		noteData.dispose();

		var buffer = TypedArray.Float32ArrayN(size * noteDataLen);

		final bytesPerElement = 4; // float
		final components = colorable ? 4 : hasUVOffset ? 3 : 1;
		final byteLength = components * bytesPerElement; // 4 components
		final chunks = colorable ? 4 : 1;
		final stride = chunks * byteLength; // 4 chunks

		noteData.addRegion(components, stride, 0); // note uv offset and glow
		if (colorable)
		{
			noteData.addRegion(components, stride, byteLength); // note r
			noteData.addRegion(components, stride, byteLength * 2); // note g
			noteData.addRegion(components, stride, byteLength * 3); // note b
			numRegions = 4;
		}

		noteData.uploadFromTypedArray(buffer);
		FoxRenderer.allocationsThisFrame += 2;
	}

	public function setNoteData(pos:Int, glow:Float, uvOffsetX:Float, uvOffsetY:Float, r:FlxColor, g:FlxColor, b:FlxColor)
	{
		if (colorable)
			pos *= COLORABLE_LEN;
		else if (hasUVOffset)
			pos *= UVOFFSET_LEN;

		if (colorable)
		{
			final rOffset:Int = 4;
			final gOffset:Int = 8;
			final bOffset:Int = 12;

			_noteData[rOffset + pos] = r.redFloat;
			_noteData[rOffset + pos + 1] = r.greenFloat;
			_noteData[rOffset + pos + 2] = r.blueFloat;

			_noteData[gOffset + pos] = g.redFloat;
			_noteData[gOffset + pos + 1] = g.greenFloat;
			_noteData[gOffset + pos + 2] = g.blueFloat;

			_noteData[bOffset + pos] = b.redFloat;
			_noteData[bOffset + pos + 1] = b.greenFloat;
			_noteData[bOffset + pos + 2] = b.blueFloat;
		}

		if (hasUVOffset)
		{
			_noteData[pos + 1] = uvOffsetX;
			_noteData[pos + 2] = uvOffsetY;
		}

		_noteData[pos] = glow;
	}

	override function flushAll()
	{
		super.flushAll();
		noteData.updateFromTypedArray(_noteData);
	}
}
#end
