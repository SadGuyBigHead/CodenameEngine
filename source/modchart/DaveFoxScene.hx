package modchart;

import foxlite.FoxScene;
import foxlite.renderer.FoxRenderer;

/**
 * Resizes scene to fit with the screen
 */
class DaveFoxScene extends FoxScene
{
	var _targetWidth:Int;
	var _targetHeight:Int;
	var _lastScaleX:Float;
	var _lastScaleY:Float;

	public function new(width:Int, height:Int)
	{
		// lazy initialization
		FoxRenderer.staticInit();
		_targetWidth = width;
		_targetHeight = height;
		super(width, height);
	}

	override function draw()
	{
		updateSize();
		super.draw();
	}

	function updateSize()
	{
		if (_lastScaleX != FlxG.scaleMode.scale.x || _lastScaleY != FlxG.scaleMode.scale.y)
		{
			_lastScaleX = FlxG.scaleMode.scale.x;
			_lastScaleY = FlxG.scaleMode.scale.y;
			setupBuffers(cast(width = _targetWidth * FlxG.scaleMode.scale.x * FlxG.stage.window.scale),
				cast(height = _targetHeight * FlxG.scaleMode.scale.y * FlxG.stage.window.scale));
			setGraphicSize(_targetWidth, _targetHeight);
			updateHitbox();
		}
	}
}
