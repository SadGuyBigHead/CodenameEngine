package funkin.game;

import haxe.Json;
import haxe.io.Path;

final class NoteSkin
{
	public static final FALLBACK_ID:String = 'game/notes/fallback';

	static var cache:Map<String, NoteSkin> = [];

	@:optional
	@:jcustomparse(dave.data.DataParse.scalePoint)
	@:jcustomwrite(dave.data.DataWrite.scalePoint)
	public var scale:FlxPoint;

	@:optional
	public var covers:NoteSkinHoldCovers;

	@:optional
	public var arrows:NoteSkinArrows;

	@:optional
	public var receptors:NoteSkinReceptors;

	@:optional
	public var splashes:NoteSkinSplash;

	@:optional
	public var layout:Array<Array<Int>>;

	@:jignored
	public var id:String;

	// stupid whatever
	public static function get(path:String)
	{
		final id:String = Path.withoutExtension(path);
		if (cache.exists(id))
			return cache[id];

		final jsonPath:String = Paths.getPath(Path.normalize("images/" + Path.withExtension(path, "json")));
		final isFallback:Bool = id == FALLBACK_ID;
		final def:NoteSkin = isFallback ? null : get(FALLBACK_ID);

		final parser = new json2object.JsonParser<NoteSkin>();
		final noteSkin:NoteSkin = (!Assets.exists(jsonPath) ? null : parser.fromJson(Assets.getText(jsonPath))) ?? new NoteSkin();

		if (parser.errors != null)
		{
			for (error in parser.errors)
				trace('NoteSkin Error ($id): ' + json2object.ErrorUtils.convertError(error));
		}

		if (!isFallback)
		{
			noteSkin.merge(def);
		}
		noteSkin.id = id;

		return cache[id] = noteSkin;
	}

	public function merge(other:NoteSkin)
	{
		this.scale ??= other.scale.clone();
		this.covers = other.covers.clone(this.covers);
		this.arrows = other.arrows.clone(this.arrows);
		this.receptors = other.receptors.clone(this.receptors);
		this.splashes = other.splashes?.clone(this.splashes) ?? this.splashes;
	}

	function new()
	{
	}

	public function toString():String
	{
		return 'NoteSkin ($id, $scale, $covers, $arrows, $receptors, $splashes)';
	}
}

final class NoteSkinHoldCovers
{
	@:optional
	public var disabled:Bool;

	@:optional
	public var asset:String;

	@:jcustomparse(dave.data.DataParse.scalePoint)
	@:jcustomwrite(dave.data.DataWrite.scalePoint)
	public var scale:FlxPoint;

	@:jcustomparse(dave.data.DataParse.point)
	@:jcustomwrite(dave.data.DataWrite.point)
	public var offset:FlxPoint;

	@:optional
	public var anims:Array<NoteSkinHoldCoverAnimations>;

	public function new()
	{
	}

	public function merge(other:NoteSkinHoldCovers)
	{
		this.asset ??= other.asset;
		this.scale ??= other.scale.clone();
		this.offset ??= other.offset.clone();
		this.anims ??= [];
		for (i in 0...other.anims.length)
			this.anims[i] = other.anims[i].clone(this.anims[i]);
	}

	public function clone(covers:NoteSkinHoldCovers):NoteSkinHoldCovers
	{
		covers ??= new NoteSkinHoldCovers();
		covers.merge(this);
		return covers;
	}

	public function toString():String
	{
		return 'NoteSkinHoldCovers ($asset, $scale, $offset, $anims)';
	}
}

final class NoteSkinHoldCoverAnimations
{
	public var start:NoteSkinAnimation;
	public var hold:NoteSkinAnimation;
	public var end:NoteSkinAnimation;

	public function new()
	{
	}

	public function merge(other:NoteSkinHoldCoverAnimations)
	{
		this.start = other.start.clone(this.start);
		this.hold = other.hold.clone(this.hold);
		this.end = other.end.clone(this.end);
	}

	public function clone(anims:NoteSkinHoldCoverAnimations)
	{
		anims ??= new NoteSkinHoldCoverAnimations();
		anims.merge(this);
		return anims;
	}

	public function toString():String
	{
		return 'NoteSkinHoldCoverAnimations ($start, $hold, $end)';
	}
}

final class NoteSkinArrows
{
	@:optional
	public var anims:Array<NoteSkinArrowAnimations>;

	@:optional
	public var quants:NoteSkinArrowQuantAnimations;

	public function new()
	{
	}

	public function merge(other:NoteSkinArrows)
	{
		this.anims ??= [];
		for (i in 0...other.anims.length)
			this.anims[i] = other.anims[i].clone(this.anims[i]);
		this.quants = other.quants?.clone(this.quants) ?? this.quants;
	}

	public function clone(arrows:NoteSkinArrows)
	{
		arrows ??= new NoteSkinArrows();
		arrows.merge(this);
		return arrows;
	}

	public function toString():String
	{
		return 'NoteSkinArrows ($anims, $quants)';
	}
}

final class NoteSkinArrowAnimations
{
	public var scroll:NoteSkinAnimation;
	@:optional
	public var hold:Null<NoteSkinAnimation>;
	public var holdBody:NoteSkinAnimation;
	public var holdCap:NoteSkinAnimation;

	public function new()
	{
	}

	public function merge(other:NoteSkinArrowAnimations)
	{
		this.scroll = other.scroll.clone(this.scroll);
		this.hold = other.hold?.clone(this.hold) ?? this.hold;
		this.holdBody = other.holdBody.clone(this.holdBody);
		this.holdCap = other.holdCap.clone(this.holdCap);
	}

	public function clone(anims:NoteSkinArrowAnimations)
	{
		anims ??= new NoteSkinArrowAnimations();
		anims.merge(this);
		return anims;
	}

	public function toString():String
	{
		return 'NoteSkinArrowAnimations ($scroll, $hold, $holdBody, $holdCap)';
	}
}

final class NoteSkinArrowQuantAnimations
{
	@:optional
	public var angles:Null<Array<Float>>;

	public var anims:Array<Array<NoteSkinArrowAnimations>>;

	public function new()
	{
	}

	public function merge(other:NoteSkinArrowQuantAnimations)
	{
		this.angles = other.angles?.copy() ?? this.angles;
		this.anims ??= [];
		for (col in 0...other.anims.length)
		{
			this.anims[col] ??= [];
			for (quant in 0...other.anims[col].length)
				this.anims[col][quant] = other.anims[col][quant].clone(this.anims[col][quant]);
		}
	}

	public function clone(quants:NoteSkinArrowQuantAnimations)
	{
		quants ??= new NoteSkinArrowQuantAnimations();
		quants.merge(this);
		return quants;
	}

	public function toString():String
	{
		return 'NoteSkinArrowQuantAnimations ($angles, $anims)';
	}
}

final class NoteSkinReceptors
{
	public var anims:Array<Map<String, NoteSkinReceptorAnimations>>;

	@:optional
	public var judgementAnims:Map<String, NoteSkinReceptorJudgementAnims>;

	@:optional
	public var playPressedOnConfirm:Null<Bool>;

	@:optional
	public var overlayConfirmGlow:Null<Bool>;

	@:optional
	public var confirmGlowOverNotes:Null<Bool>;

	@:optional
	public var cutOffHoldCap:Null<Bool>;

	@:optional
	public var keepNotesOnHold:Null<Bool>;

	@:optional
	public var holdEndTransitionLength:Null<Float>;

	public function new()
	{
	}

	public function merge(other:NoteSkinReceptors)
	{
		this.anims ??= [];
		for (i in 0...other.anims.length)
		{
			this.anims[i] ??= [];
			for (variant in other.anims[i].keys())
				this.anims[i][variant] = other.anims[i][variant].clone(this.anims[i][variant]);
		}
		this.judgementAnims ??= [];
		if (other.judgementAnims != null)
		{
			for (variant in other.judgementAnims.keys())
				this.judgementAnims[variant] = other.judgementAnims[variant].clone(this.judgementAnims[variant]);
		}
		this.playPressedOnConfirm ??= other.playPressedOnConfirm;
		this.overlayConfirmGlow ??= other.overlayConfirmGlow;
		this.confirmGlowOverNotes ??= other.confirmGlowOverNotes;
		this.cutOffHoldCap ??= other.cutOffHoldCap;
		this.keepNotesOnHold ??= other.keepNotesOnHold;
		this.holdEndTransitionLength ??= other.holdEndTransitionLength;
	}

	public function clone(receptors:NoteSkinReceptors)
	{
		receptors ??= new NoteSkinReceptors();
		receptors.merge(this);
		return receptors;
	}

	public function toString():String
	{
		return 'NoteSkinReceptors ($anims, $judgementAnims)';
	}
}

final class NoteSkinReceptorAnimations
{
	// bruh
	@:alias("static")
	public var staticAnim:NoteSkinAnimation;
	@:optional
	public var pressed:NoteSkinAnimation;
	@:optional
	public var confirm:NoteSkinAnimation;
	@:optional
	public var holdConfirm:NoteSkinAnimation;

	public function new()
	{
	}

	public function merge(other:NoteSkinReceptorAnimations)
	{
		this.staticAnim = other.staticAnim.clone(this.staticAnim);
		this.pressed = other.pressed?.clone(this.pressed) ?? this.pressed;
		this.confirm = other.confirm?.clone(this.confirm) ?? this.confirm;
		this.holdConfirm = other.holdConfirm?.clone(this.holdConfirm) ?? this.holdConfirm;
	}

	public function clone(anims:NoteSkinReceptorAnimations)
	{
		anims ??= new NoteSkinReceptorAnimations();
		anims.merge(this);
		return anims;
	}

	public function toString():String
	{
		return 'NoteSkinReceptorAnimations ($staticAnim, $pressed, $confirm, $holdConfirm)';
	}
}

// stupid name
final class NoteSkinReceptorJudgementAnims
{
	@:optional
	public var angles:Array<Float>;

	public var anims:Array<NoteSkinAnimation>;

	@:optional
	public var holdConfirm:NoteSkinAnimation;

	@:optional
	public var pressed:NoteSkinAnimation;
	
	public function new()
	{
	}

	public function merge(other:NoteSkinReceptorJudgementAnims)
	{
		this.angles = other.angles?.copy() ?? this.angles;

		for (i in 0...other.anims.length)
			this.anims[i] = other.anims[i].clone(this.anims[i]);
		this.holdConfirm = other.holdConfirm?.clone(this.holdConfirm) ?? this.holdConfirm;
		this.pressed = other.pressed?.clone(this.pressed) ?? this.pressed;
	}

	public function clone(anims:NoteSkinReceptorJudgementAnims)
	{
		anims ??= new NoteSkinReceptorJudgementAnims();
		anims.merge(this);
		return anims;
	}

	public function toString():String
	{
		return 'NoteSkinReceptorJudgementAnims ($angles, $anims, $holdConfirm)';
	}
}

class NoteSkinSplash
{
	@:optional
	public var disabled:Bool;

	@:optional
	public var asset:String;

	@:optional
	public var hues:Array<Float>;

	public function new()
	{
	}

	public function merge(other:NoteSkinSplash)
	{
		this.hues = other.hues?.copy() ?? hues;

		if (other.hues != null)
		{
			this.hues ??= [];
			for (i in 0...other.hues.length)
				this.hues[i] = this.hues[i] ?? other.hues[i];
		}
	}

	public function clone(splashes:NoteSkinSplash)
	{
		splashes ??= new NoteSkinSplash();
		splashes.merge(this);
		return splashes;
	}

	public function toString():String
	{
		return 'NoteSkinSplash ($disabled, $asset, $hues)';
	}
}

final class NoteSkinAnimation
{
	public var name:String;

	@:optional
	public var fps:Null<Float>;

	@:optional
	public var angle:Null<Float>;

	@:optional
	@:jcustomparse(dave.data.DataParse.indices)
	@:jcustomwrite(dave.data.DataWrite.indices)
	public var indices:Array<Int>;

	public function new()
	{
	}

	public function merge(other:NoteSkinAnimation)
	{
		this.name ??= other.name;
		this.fps ??= other.fps;
		this.angle ??= other.angle;
	}

	public function clone(anim:NoteSkinAnimation)
	{
		anim ??= new NoteSkinAnimation();
		anim.merge(this);
		return anim;
	}

	public function toString():String
	{
		return 'NoteSkinAnimation ($name, $fps, $angle)';
	}
}
