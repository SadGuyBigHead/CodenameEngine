function onNoteCreation(event)
{
	if (event.note.noteType == "Mine")
	{
		event.note.mine = true;
	}
}