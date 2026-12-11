package dave.data;

import haxe.ds.Either;
import flixel.util.FlxColor;
import hxjsonast.Json;
import hxjsonast.Json.JObjectField;
import hxjsonast.Tools;
import math.DaveMathUtil;

/**
 * `json2object` has an annotation `@:jcustomparse` which allows for mutation of parsed values.
 *
 * It also allows for validation, since throwing an error in this function will cause the issue to be properly caught.
 * Parsing will fail and `parser.errors` will contain the thrown exception.
 *
 * Functions must be of the signature `(hxjsonast.Json, String) -> T`, where the String is the property name and `T` is the type of the property.
 */
@:nullSafety
class DataParse
{
	// ======================
	// GENERAL
	// =====================
	public static function stringArray(val:Json, name:String):Array<String>
	{
		switch val.value
		{
			case JString(string):
				return [string];
			case JArray(_):
				return [for (i in cast(Tools.getValue(val), Array<Dynamic>)) '$i'];
			default:
				return [];
		}
	}

	/**
	 * `@:jcustomparse(funkin.data.DataParse.stringNotEmpty)`
	 * @param json Contains the `pos` and `value` of the property.
	 * @param name The name of the property.
	 * @throws Error If the property is not a string or is empty.
	 * @return The string value.
	 */
	public static function stringNotEmpty(json:Json, name:String):String
	{
		switch (json.value)
		{
			case JString(s):
				if (s == "")
				{
					throw 'Expected property $name to be non-empty.';
				}

				return s;
			default:
				throw 'Expected property $name to be a string, but it was ${json.value}.';
		}
	}

	/**
	 * Parser which outputs a Dynamic value, either a object or something else.
	 * @param json
	 * @param name
	 * @return The value of the property.
	 */
	public static function dynamicValue(json:Json, name:String):Dynamic
	{
		return Tools.getValue(json);
	}

	/**
	 * Parser which outputs a `Either<Float, Array<Float>>`.
	 */
	public static function eitherFloatOrFloats(json:Json, name:String):Null<Either<Float, Array<Float>>>
	{
		switch (json.value)
		{
			case JNumber(f):
				return Either.Left(Std.parseFloat(f));
			case JArray(fields):
				return Either.Right(fields.map((field) -> cast Tools.getValue(field)));
			default:
				throw 'Expected property $name to be one or multiple floats, but it was ${json.value}.';
		}
	}

	/**
	 * Array of JSON fields `[{key, value}, {key, value}]` to a Dynamic object `{key:value, key:value}`.
	 * @param fields
	 * @return Dynamic
	 */
	static function jsonFieldsToDynamicObject(fields:Array<JObjectField>):Dynamic
	{
		var result:Dynamic = {};

		for (field in fields)
		{
			Reflect.setField(result, field.name, Tools.getValue(field.value));
		}

		return result;
	}

	/**
	 * Array of JSON elements `[Json, Json, Json]` to a Dynamic array `[String, Object, Int, Array]`
	 * @param jsons
	 * @return Array<Dynamic>
	 */
	static function jsonArrayToDynamicArray(jsons:Array<Json>):Array<Null<Dynamic>>
	{
		return [for (json in jsons) Tools.getValue(json)];
	}

	// ======================
	// SPRITE STUFF
	// =====================

	public static function color(val:Json, name:String):Null<FlxColor>
	{
		switch val.value
		{
			case JString(string):
				return FlxColor.fromString(string) ?? FlxColor.BLACK;
			case JArray(_):
				final arr:Array<Int> = cast Tools.getValue(val);
				return FlxColor.fromRGB(arr[0], arr[1], arr[2], arr[3] ?? 255);
			default:
				throw 'Expected String or Array for field $name';
		}
	}

	@:nullSafety(Off)
	public static function point(json:Json, name:String):FlxPoint
	{
		switch json.value
		{
			case JArray(values):
				final arr:Array<Float> = cast Tools.getValue(json);
				return FlxPoint.get(DaveMathUtil.getFloat(arr[0]), DaveMathUtil.getFloat(arr[1]));
			case JObject(fields):
				final dyn:Dynamic = Tools.getValue(json);
				return FlxPoint.get(DaveMathUtil.getFloat(dyn?.x), DaveMathUtil.getFloat(dyn?.y));
			default:
				return FlxPoint.get();
		}
	}

	@:nullSafety(Off)
	public static function scalePoint(json:Json, name:String):FlxPoint
	{
		switch json.value
		{
			case JArray(values):
				final arr:Array<Float> = cast Tools.getValue(json);
				return FlxPoint.get(DaveMathUtil.getFloat(arr[0], 1.0), DaveMathUtil.getFloat(arr[1], 1.0));
			case JObject(fields):
				final dyn:Dynamic = Tools.getValue(json);
				return FlxPoint.get(DaveMathUtil.getFloat(dyn?.x, 1.0), DaveMathUtil.getFloat(dyn?.y, 1.0));
			case JNumber(f):
				final num:Float = DaveMathUtil.getFloat(f, 1.0);
				return FlxPoint.get(num, num);
			default:
				return FlxPoint.get(1.0, 1.0);
		}
	}

	@:nullSafety(Off)
	public static function indices(json:Json, name:String):Array<Int>
	{
		switch json.value
		{
			case JNumber(s):
				return [DaveMathUtil.parseInt(s)];
			case JArray(values):
				for (value in values)
				{
					switch value.value
					{
						case JArray(values):
							final range:Array<Int> = cast Tools.getValue(value);

							// get the start and end of iterator
							final start:Int = range.length == 1 ? 0 : FlxMath.minInt(range[0], range[1]);
							final end:Int = range.length == 1 ? range[0] : FlxMath.maxInt(range[0], range[1]);

							// make array of all values
							final arr = [for (i in start...end + 1) i];

							// reverse if the end was less than the start
							final reverse = range.length > 1 && range[1] < range[0];
							if (reverse)
							{
								arr.reverse();
							}

							return arr;
						default:
					}
				}
				return Tools.getValue(json);
			default:
				return null;
		}
	}
}
