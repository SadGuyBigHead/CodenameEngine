package dave.subtitles;

import openfl.filters.DropShadowFilter;
import openfl.filters.GlowFilter;
import openfl.events.Event;
import openfl.text.TextField;
import openfl.display.Sprite;
import openfl.Assets;
import flixel.util.FlxColor;

using StringTools;
using util.ArrayTools;
using funkin.backend.utils.ArrayUtil;

/**
 * DOUBLE STEAL: STOLE FROM MAYO STEALING FROM HERSELF
 */
class SubtitleManager extends Sprite
{
	// ok???
	static final sectionRegex = #if (windows || linux) ~/([0-9]+)\r\n([0-9:,]+) --> ([0-9:,]+)\r\n(.+)/ums #else ~/([0-9]+)\n([0-9:,]+) --> ([0-9:,]+)\n(.+)/ums #end;

	static final timeRegex = ~/([0-9][0-9]):([0-9][0-9]):([0-9][0-9]),([0-9][0-9][0-9])/;

	final background:Sprite;
	final textField:TextField;

	final parts:Array<SubtitlePart> = [];

	var part:SubtitlePart;

	public function new()
	{
		super();
		background = new Sprite();
		addChild(background);

		textField = new TextField();
		textField.text = 'lalalal im subtitles im sub and title';
		textField.selectable = false;
		textField.wordWrap = true;
		final format = textField.getTextFormat();
		format.font = '_sans';
		format.color = FlxColor.WHITE;
		format.size = 32;
		format.align = CENTER;
		textField.setTextFormat(format);
		textField.height = textField.textHeight;
		addChild(textField);

		visible = false;

		FlxG.stage.addEventListener(Event.RESIZE, resize);
	}

	public function clear()
	{
		parts.clearArray();
		visible = false;
	}

	public function update(time:Int):Void
	{
		for (part in parts)
		{
			if (part.startTime <= time && part.text.trim().length > 0)
			{
				if (time < part.endTime)
				{
					visible = true;
					textField.alpha = background.alpha = 1;
					textField.htmlText = part.text;
					resize(null);
					this.part = part;
				}

				parts.remove(part);
			}

			if (part.endTime > time)
				break;
		}

		if (part != null && time >= part.endTime)
		{
			textField.alpha -= FlxG.elapsed * 2;
			if (textField.alpha <= 0)
			{
				background.alpha -= FlxG.elapsed * 4;
				if (background.alpha <= 0)
				{
					visible = false;
					part = null;
				}
			}
		}
	}

	function resize(_)
	{
		// find nice ratio
		final stageWidth = stage.stageWidth;
		final stageHeight = stage.stageHeight;
		final ratio = Math.max(FlxG.scaleMode.gameSize.x / FlxG.width, FlxG.scaleMode.gameSize.y / FlxG.height);

		if (visible)
		{
			// rescale text
			scaleX = scaleY = ratio;
			background.graphics.clear();
			textField.width = FlxG.scaleMode.gameSize.x / scaleX;

			// find bounds of last character
			var bounds = null;
			var lastBounds = textField.text.length - 1;
			while (bounds == null && lastBounds >= 0)
				bounds = textField.getCharBoundaries(lastBounds--);
			textField.height = bounds.y + bounds.height;

			var i = 0;
			var bgX = Math.POSITIVE_INFINITY;
			var bgY = Math.POSITIVE_INFINITY;

			while (i < textField.text.length - 1)
			{
				final bounds = textField.getCharBoundaries(i++);

				if (bounds != null)
				{
					if (bounds.x < bgX)
						bgX = bounds.x;

					if (bounds.y < bgY)
						bgY = bounds.y;
				}
			}

			background.graphics.beginFill(FlxColor.BLACK, .3);
			background.graphics.drawRect(0, 0, textField.textWidth + 20, textField.height + 20);
			background.graphics.endFill();
			background.graphics.beginFill(FlxColor.BLACK, .3);
			background.graphics.drawRect(5, 5, textField.textWidth + 10, textField.height + 10);
			background.graphics.endFill();
			background.x = bgX - 10;
			background.y = bgY - 10;

			x = (stageWidth - width) * .5;
			y = stageHeight - height - 40;
		}
	}

	function parseTime(inp:String):Int
	{
		timeRegex.match(inp);

		final hours = Std.parseInt(timeRegex.matched(1));
		final minutes = Std.parseInt(timeRegex.matched(2));
		final seconds = Std.parseInt(timeRegex.matched(3));
		final milliseconds = Std.parseInt(timeRegex.matched(4));

		return (hours * 3600000) + (minutes * 60000) + (seconds * 1000) + milliseconds;
	}

	public function load(id:String):Array<SubtitlePart>
	{
		if (FlxG.save.data.showSubtitles)
		{
			reloadFormat();

			parts.clearArray();

			var content = Assets.getText(id);

			if (content == null)
			{
				trace("[SubtitleManager] No .srt file found!");
				return [];
			}

			trace("[SubtitleManager] A .srt file was found!");

			while (sectionRegex.match(content))
			{
				final index = Std.parseInt(sectionRegex.matched(1));
				final startTime = parseTime(sectionRegex.matched(2));
				final endTime = parseTime(sectionRegex.matched(3));
				final pos = sectionRegex.matchedPos();

				var text = sectionRegex.matched(4);
				if (sectionRegex.match(text))
				{
					text = sectionRegex.matchedLeft();
					content = sectionRegex.matched(0);
				}
				else
				{
					content = content.substr(pos.len);
				}
				parts.push({
					index: index,
					startTime: startTime,
					endTime: endTime,
					text: text.replace('\r', '').trim(),
				});
			}
			parts.sort((a, b) -> a.index - b.index);
		}
		else
		{
			clear();
		}

		return parts;
	}

	function reloadFormat():Void
	{
		switch (Options.language)
		{
			case 'ja':
				final format = textField.getTextFormat();
				format.font = Assets.getFont(Paths.font("meiryo.ttf")).fontName;
				format.color = FlxColor.WHITE;
				format.size = 32;
				format.align = CENTER;
				textField.setTextFormat(format);
				textField.height = textField.textHeight;
			default:
				final format = textField.getTextFormat();
				format.font = '_sans';
				format.color = FlxColor.WHITE;
				format.size = 32;
				format.align = CENTER;
				textField.setTextFormat(format);
				textField.height = textField.textHeight;
		}
	}
}

typedef SubtitlePart =
{
	var index:Int;
	var startTime:Int;
	var endTime:Int;
	var text:String;
}
