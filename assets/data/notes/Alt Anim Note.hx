final dirs = ["LEFT", "DOWN", "UP", "RIGHT"];

function onNoteHit(event)
{
	if (event.noteType == "Alt Anim Note")
	{
		if (event.character.hasAnim("sing" + dirs[event.direction] + strumLines.members[event.player ? 1 : 0].animSuffix + "-alt"))
		{
			event.animSuffix = strumLines.members[event.player ? 1 : 0].animSuffix + "-alt";
		}
		else
		{
			event.animSuffix = "-alt";
		}
	}
}

function onSustainHit(event)
{
	if (event.noteType == "Alt Anim Note")
	{
		if (event.character.hasAnim("sing" + dirs[event.direction] + strumLines.members[event.player ? 1 : 0].animSuffix + "-alt"))
		{
			event.animSuffix = strumLines.members[event.player ? 1 : 0].animSuffix + "-alt";
		}
		else
		{
			event.animSuffix = "-alt";
		}
	}
}

function onPlayerMiss(event)
{
	if (event.noteType == "Alt Anim Note")
	{
		if (event.character.hasAnim("sing" + dirs[event.direction] + "miss" + strumLines.members[event.player ? 1 : 0].animSuffix + "-alt"))
		{
			event.animSuffix = "miss" + strumLines.members[event.player ? 1 : 0].animSuffix + "-alt";
		}
		else
		{
			event.animSuffix = "miss-alt";
		}
	}
}
