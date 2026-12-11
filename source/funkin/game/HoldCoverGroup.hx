package funkin.game;

import dave.Vector;

class HoldCoverGroup extends FlxTypedGroup<HoldCover>
{
	var awaitingHoldCovers:Vector<Note>;

	public function new(strumLine:StrumLine)
	{
		super();
		awaitingHoldCovers = new Vector<Note>(strumLine.data.keyCount ?? 4);
	}

	public function noteHit(note:Note)
	{
		if (note.sustainLength <= 0 || note.noteSkin.covers.disabled)
		{
			return;
		}
		if (awaitingHoldCovers[note.strumID] == null || awaitingHoldCovers[note.strumID].endTime < note.endTime)
		{
			awaitingHoldCovers[note.strumID] = note;
		}
	}

	public function updateCovers(songPos:Float)
	{
		final len:Int = awaitingHoldCovers.length;
		for (col in 0...len)
		{
			if (awaitingHoldCovers[col] != null && songPos >= awaitingHoldCovers[col].strumTime)
			{
				members[col]?.start(awaitingHoldCovers[col].sustainLength * .001);
				awaitingHoldCovers[col] = null;
			}
		}
	}
}
