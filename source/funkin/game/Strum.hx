package funkin.game;

import flixel.math.FlxPoint;
import flixel.util.typeLimit.OneOfTwo;
import funkin.backend.system.Conductor;
import funkin.game.NoteSkin;

class Strum extends StrumLineSprite
{
	/**
	 * Extra data that can be added to the strum.
	**/
	public var extra:Map<String, Dynamic> = [];

	/**
	 * Which animation suffix on characters that should be used when hitting notes.
	 */
	public var animSuffix:String = "";

	/**
	 * Whenever the strum should act as a CPU strum.
	 * WARNING: Unused.
	**/
	@:dox(hide) public var cpu:Bool = false; // Unused

	/**
	 * The last time the note/confirm animation was hit.
	**/
	public var lastHit:Float = -5000;

	/**
	 * The strum line that this strum belongs to.
	**/
	public var strumLine:StrumLine = null;

	/**
	 * The scroll speed of the notes.
	**/
	public var scrollSpeed:Null<Float> = null; // custom scroll speed per strum

	/**
	 * The direction of the notes.
	 * If you don't want angle of the strum to interfere with the direction the notes are going,
	 * you can set noteAngle to = 0, and then you can use the angle of the strum without it affecting the direction of the notes.
	**/
	public var noteAngle:Null<Float> = null;

	public var lastDrawCameras(default, null):Array<FlxCamera> = [];

	public var confirmLength:Float;

	// Copy fields
	public var copyStrumCamera:Bool = true;
	public var copyStrumScrollX:Bool = true;
	public var copyStrumScrollY:Bool = true;
	public var copyStrumAngle:Bool = true;
	public var updateNotesPosX:Bool = true;
	public var updateNotesPosY:Bool = true;
	public var extraCopyFields(default, set):Array<String> = [];

	public var animAngle:Float;

	var judgementAnimAngle:Float;

	public var variant(default, set):String;

	function set_variant(variant:String):String
	{
		variant ??= "normal";
		variantAnims = animMap[variant] ?? animMap["normal"];
		if (this.variant == variant)
		{
			return variant;
		}

		final transitionAnim:String = "transition-" + this.variant + "-" + variant;
		if (state == STATIC && animation.exists(transitionAnim))
		{
			inStateAnim = false;
			animation.play(transitionAnim);
			animAngle = transitionMap[transitionAnim].staticAnim.angle ?? .0;
		}
		else
		{
			playStateAnim(false);
		}

		return this.variant = variant;
	}

	public var variantAnims:NoteSkinReceptorAnimations;

	public var shapeMode(default, set):Bool = false;

	public function set_shapeMode(isShape:Bool)
	{
		if (isShape == shapeMode)
		{
			return isShape;
		}

		shapeMode = isShape;

		variant = isShape ? "shape" : "normal";
		centerSprite();
		return isShape;
	}

	public var noteSkin(default, set):NoteSkin;

	function set_noteSkin(noteSkin:NoteSkin)
	{
		if (this.noteSkin == noteSkin)
		{
			return noteSkin;
		}
		this.noteSkin = noteSkin;
		frames = Paths.getFrames(noteSkin.id);
		antialiasing = true;

		animMap = noteSkin.receptors.anims[column % noteSkin.receptors.anims.length];

		// var doShape:Bool = false;
		// for (frame in frames.frames)
		// {
		//	if (frame.name.startsWith(shape.staticAnim.name))
		//	{
		//		doShape = true;
		//		break;
		//	}
		// }

		for (variant => anims in animMap)
		{
			if (variant.startsWith("transition-"))
			{
				final variants:String = variant.substr("transition-".length);
				final idx:Int = variants.indexOf("-");
				if (idx == -1)
				{
					trace("fake transition variant", variant);
					continue;
				}
				final fromVariant:String = variants.substr(0, idx);
				final toVariant:String = variants.substr(idx + 1);

				final abName:String = 'transition-$fromVariant-$toVariant';
				animation.addByPrefix(abName, anims.staticAnim.name, anims.staticAnim.fps ?? 24, false);
				final abAnim = animation.getByName(abName);
				if (abAnim == null)
				{
					trace("fake transition variant anim", abName);
					continue;
				}
				final baName:String = 'transition-$toVariant-$fromVariant';

				// ok
				final reversedIndices:Array<Int> = [for (i in 0...abAnim.numFrames) i];
				reversedIndices.reverse();
				animation.addByIndices(baName, anims.staticAnim.name, reversedIndices, "", anims.staticAnim.fps ?? 24, false);

				transitionMap[abName] = transitionMap[baName] = anims;
			}
			else
			{
				final prefix:String = variant == "normal" ? "" : (variant + "-");

				animation.addByPrefix(prefix + "static", anims.staticAnim.name, anims.staticAnim.fps ?? 24, false);
				animation.addByPrefix(prefix + "pressed", anims.pressed.name, anims.pressed.fps ?? 24, false);
				animation.addByPrefix(prefix + "confirm", anims.confirm.name, anims.confirm.fps ?? 24, false);

				// trace("ok", prefix, prefix + "static", anims.staticAnim.name, animation.exists(prefix + "static"));
				// trace("ok", prefix, prefix + "pressed", anims.staticAnim.name, animation.exists(prefix + "pressed"));
				// trace("ok", prefix, prefix + "confirm", anims.staticAnim.name, animation.exists(prefix + "confirm"));
			}
		}

		final judgementAnims = noteSkin.receptors.judgementAnims;
		if (judgementAnims != null)
		{
			for (variant => judgementAnim in judgementAnims)
			{
				final prefix = variant == "normal" ? "" : variant + "-";
				for (i => anim in judgementAnim.anims)
					animation.addByPrefix(prefix + "judgement" + Std.string(i), anim.name, anim.fps ?? 24, false);
				judgementAnimAngle = judgementAnim.angles != null ? judgementAnim.angles[column] : .0;
			}
		}

		final scale = Flags.DEFAULT_NOTE_SCALE * strumLine.strumScale;
		this.scale.set(scale, scale).scale(noteSkin.scale);

		final confirm = animation.getByName("confirm");

		if (confirm == null)
		{
			trace("uh oh");
		}
		else
		{
			confirmLength = confirm.numFrames * (1 / confirm.frameRate) * 1000;
		}

		targetFrame = frames.frames[(animation.getByName("static")?.frames[0] ?? 0)];

		variant = "normal";
		state = STATIC;
		centerSprite();

		return this.noteSkin = noteSkin;
	}

	public var state(default, set):StrumState = STATIC;

	function set_state(state:StrumState)
	{
		this.state = state;
		playStateAnim(true);
		return state;
	}

	public var inStateAnim:Bool;

	var animMap:Map<String, NoteSkinReceptorAnimations> = [];
	
	var transitionMap:Map<String, NoteSkinReceptorAnimations> = [];

	public function new(x = .0, y = .0)
	{
		super(x, y);
		animation.onFinish.add(onAnimFinish);
	}

	@:noCompletion public var __cachedCopyFields:Array<Array<OneOfTwo<String, Int>>> = null;

	private function set_extraCopyFields(val:Array<String>)
	{
		extraCopyFields = val == null ? [] : val;
		__cachedCopyFields = null;
		return extraCopyFields;
	}

	private inline function __initCachedCopyFields()
	{
		if (__cachedCopyFields != null)
			return;
		__cachedCopyFields = [for (field in extraCopyFields) CoolUtil.parsePropertyString(field)];
	}

	private inline function __applyCopyFields(daNote:Note)
	{
		for (i in 0...extraCopyFields.length)
		{
			final parsed = __cachedCopyFields[i];
			final fromProp = CoolUtil.parseProperty(this, parsed);
			final toProp = CoolUtil.parseProperty(daNote, parsed);
			toProp.setValue(fromProp.getValue());
		}
	}

	/**
	 * Whenever the strum is pressed.
	**/
	public var getPressed:StrumLine->Bool = null;

	/**
	 * Whenever the strum was just pressed.
	**/
	public var getJustPressed:StrumLine->Bool = null;

	/**
	 * Whenever the strum was just released.
	**/
	public var getJustReleased:StrumLine->Bool = null;

	@:dox(hide) public inline function __getPressed(strumLine:StrumLine):Bool
	{
		return getPressed != null ? getPressed(strumLine) : strumLine.members.length != 4 ? ControlsUtil.getPressed(strumLine.controls,
			strumLine.members.length + "k" + ID) : switch (ID)
			{
				case 0: strumLine.controls.NOTE_LEFT;
				case 1: strumLine.controls.NOTE_DOWN;
				case 2: strumLine.controls.NOTE_UP;
				case 3: strumLine.controls.NOTE_RIGHT;
				default: false;
			}
	}

	@:dox(hide) public inline function __getJustPressed(strumLine:StrumLine)
	{
		return getJustPressed != null ? getJustPressed(strumLine) : strumLine.members.length != 4 ? ControlsUtil.getJustPressed(strumLine.controls,
			strumLine.members.length + "k" + ID) : switch (ID)
			{
				case 0: strumLine.controls.NOTE_LEFT_P;
				case 1: strumLine.controls.NOTE_DOWN_P;
				case 2: strumLine.controls.NOTE_UP_P;
				case 3: strumLine.controls.NOTE_RIGHT_P;
				default: false;
			}
	}

	@:dox(hide) public inline function __getJustReleased(strumLine:StrumLine)
	{
		return getJustReleased != null ? getJustReleased(strumLine) : strumLine.members.length != 4 ? ControlsUtil.getJustReleased(strumLine.controls,
			strumLine.members.length + "k" + ID) : switch (ID)
			{
				case 0: strumLine.controls.NOTE_LEFT_R;
				case 1: strumLine.controls.NOTE_DOWN_R;
				case 2: strumLine.controls.NOTE_UP_R;
				case 3: strumLine.controls.NOTE_RIGHT_R;
				default: false;
			}
	}

	/**
	 * Gets the scroll speed of the notes.
	 * @param note (Optional) The note
	**/
	public inline function getScrollSpeed(?note:Note):Float
	{
		if (note != null && note.scrollSpeed != null)
			return note.scrollSpeed;
		if (scrollSpeed != null)
			return scrollSpeed;
		if (PlayState.instance != null)
			return PlayState.instance.scrollSpeed;
		return 1;
	}

	/**
	 * Gets the angle of the notes.
	 * If you don't want angle of the strum to interfere with the direction the notes are going,
	 * you can set noteAngle to = 0, and then you can use the angle of the strum without it affecting the direction of the notes.
	 * @param note (Optional) The note
	**/
	public inline function getNotesAngle(?note:Note):Float
	{
		if (note != null && note.noteAngle != null)
			return note.noteAngle;
		if (noteAngle != null)
			return noteAngle;
		return angle;
	}

	public override function update(elapsed:Float)
	{
		super.update(elapsed);

		if (inStateAnim && state == STATIC)
		{
			centerSprite();
		}

		//if (cpu)
		//{
		//	switch state
		//	{
		//		case GLOW(_):
		//			if (lastHit + (Conductor.instance.crochet * 0.5) < Conductor.instance.songPosition)
		//			{
		//				state = STATIC;
		//			}
		//		default:
		//	}
		//}
	}

	public override function draw()
	{
	}

	@:noCompletion public static inline final PIX180:Float = 565.4866776461628; // 180 * Math.PI
	@:noCompletion public static final N_WIDTHDIV2:Float = Note.swagWidth / 2; // DEPRECATED

	static var __lastStrumW:Float = Math.NaN;
	static var __lastStrumH:Float = Math.NaN;
	static var __lastStrumHalfW:Float = 0;
	static var __lastStrumHalfH:Float = 0;
	static var __noteOffset:FlxPoint = FlxPoint.get();
	static var __lastNoteAngle:Float = Math.NaN;
	static var __lastAngleCos:Float = 0;
	static var __lastAngleSin:Float = 0;

	/**
	 * Updates the position of a note.
	 * @param daNote The note
	**/
	public function updateNotePosition(daNote:Note)
	{
		if (!daNote.exists)
			return;

		daNote.strum = this;
		if (copyStrumCamera)
			daNote.__strumCameras = lastDrawCameras;
		if (copyStrumScrollX)
			daNote.scrollFactor.x = scrollFactor.x;
		if (copyStrumScrollY)
			daNote.scrollFactor.y = scrollFactor.y;
		if (copyStrumAngle && daNote.copyStrumAngle)
		{
			daNote.__noteAngle = getNotesAngle(daNote);
			daNote.angle = angle;
		}

		updateNotePos(daNote);
		if (extraCopyFields.length > 0)
		{
			__initCachedCopyFields();
			__applyCopyFields(daNote);
		}
		daNote.__hasStrumPos = true;
	}

	public inline function getDistance(note:Note, ?time:Float)
	{
		return (((time ?? note.strumTime) - Conductor.instance.songPosition) * 0.45 * getScrollSpeed(note));
	}

	private inline function updateNotePos(daNote:Note)
	{
		var shouldX = updateNotesPosX && daNote.updateNotesPosX;
		var shouldY = updateNotesPosY && daNote.updateNotesPosY;

		if (shouldX || shouldY)
		{
		}
	}

	/**
	 * Updates the animation state based on the player input.
	 * @param pressed Whenever the player is pressing the button
	 * @param justPressed Whenever the player just pressed the button
	 * @param justReleased Whenever the player just released the button
	**/
	public function updatePlayerInput(pressed:Bool, justPressed:Bool, justReleased:Bool)
	{
		if (justPressed && state == STATIC)
		{
			state = PRESSED;
		}
		else if (state == PRESSED && (justReleased || !pressed))
		{
			state = STATIC;
		}
	}

	/**
	 * Plays the confirm animation.
	 * @param time The time
	**/
	public inline function press(time:Float, ?judgement:Int)
	{
		lastHit = time;
		state = GLOW(judgement);
	}

	public function playStateAnim(forced:Bool = true)
	{
		final prefix:String = variant == "normal" ? "" : (variant + "-");

		switch state
		{
			case STATIC:
				animation.play(prefix + "static", forced);
				animAngle = variantAnims.staticAnim.angle ?? 0;
			case PRESSED:
				animation.play(prefix + "pressed", forced);
				animAngle = variantAnims.pressed.angle ?? 0;
			case GLOW(judgement):
				final judgementAnim:String = prefix + 'judgement$judgement';
				final useConfirm:Bool = !Options.quants || (judgement == null || !animation.exists(judgementAnim));
				final glowAnim:String = useConfirm ? (prefix + "confirm") : judgementAnim;
				animation.play(glowAnim, forced);
				// ok whatever im hungry as hell bro
				animAngle = (useConfirm ? (variantAnims.confirm.angle ?? 0) : judgementAnimAngle);
		}
		inStateAnim = true;
		centerSprite();
	}

	function onAnimFinish(name:String)
	{
		switch state
		{
			case STATIC:
				if (name.startsWith("transition-"))
				{
					playStateAnim(true);
				}
			case PRESSED:
				// pressed is a pressing pressed
			case GLOW(_):
				state = STATIC;
		}
	}
}

enum StrumState
{
	STATIC;
	PRESSED;
	GLOW(?judgement:Null<Int>);
}
