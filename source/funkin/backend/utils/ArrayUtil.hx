package funkin.backend.utils;

import flixel.tweens.FlxTween;
import flixel.util.FlxDestroyUtil;
import openfl.Vector;

class ArrayUtil
{
	public static function clearArray<T>(array:Array<T>):Array<T>
	{
		while (array.length > 0)
			array.pop();
		return array;
	}

	public static function destroyArray<T:IFlxDestroyable>(array:Array<T>):Array<T>
	{
		while (array.length > 0)
			array.pop().destroy();
		return null;
	}

	public static function killArray<T:FlxBasic>(array:Array<T>):Array<T>
	{
		for (basic in array)
			basic.kill();
		return array;
	}

	public static function clearVoidArray(array:Array<Void->Void>):Array<Void->Void>
	{
		while (array.length > 0)
			array.pop()();
		return null;
	}

	public static function clearTweenArray<T:FlxTween>(array:Array<T>):Array<T>
	{
		while (array.length > 0)
		{
			final tween = array.pop();
			tween?.cancel();
			tween?.destroy();
		}
		return array;
	}

	public static function toMapString<T>(array:Array<T>):String
	{
		return '[${[for (i => v in array) '$i => $v'].join(', ')}]';
	}

	public static function clearVector<T>(vector:Vector<T>):Vector<T>
	{
		vector.length = 0;
		return vector;
	}

	public static function clearArrayOf<T>(array:Array<T>, element:T):Array<T>
	{
		final array = array.copy();
		while (array.contains(element))
			array.remove(element);
		return array;
	}

	public static function clearDuplicates<T>(array:Array<T>, ?clean:Bool = true):Array<T>
	{
		for (i => element in array)
		{
			var index = -1;
			while ((index = array.lastIndexOf(element)) != -1 && index != i)
			{
				if (clean)
					array.splice(index, 1);
				else
					array[index] = null;
			}
		}
		return array;
	}

	public static function concatArray<T>(array:Array<T>, array2:Array<T>):Array<T>
	{
		for (i in array2)
			array.push(i);
		return array;
	}

	public static function sortByList(arr:Array<String>, list:Array<String>):Array<String>
	{
		arr.sort((a, b) ->
		{
			final i1 = list.indexOf(a);
			final i2 = list.indexOf(b);
			if (i1 == -1 && i2 == -1)
				return 0;
			else if (i1 == -1)
				return 1;
			else if (i2 == -1)
				return -1;
			return i1 - i2;
		});
		return arr;
	}

	public static function populate<T>(arr:Array<T>, index:Int, length:Int):Array<T>
	{
		for (_ in 0...length + 1)
			arr.insert(index, null);
		return arr;
	}

	public static inline function getLast<T>(arr:Array<T>):T
	{
		return arr[arr.length - 1];
	}
}
