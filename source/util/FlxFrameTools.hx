package util;

import flixel.graphics.frames.FlxFrame;

class FlxFrameTools
{
	public static function getFrameWidth(frame:FlxFrame):Float
	{
		return frame.angle == ANGLE_0 ? frame.frame.width : frame.frame.height;
	}
	
	public static function getFrameHeight(frame:FlxFrame):Float
	{
		return frame.angle == ANGLE_0 ? frame.frame.height : frame.frame.width;
	}
}