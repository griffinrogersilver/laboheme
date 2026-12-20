extends RefCounted
## Day 142: counts the street captions you've read (each caption once), for the flâneur memoirs.
## The caption text is the key, so the same fountain read in two eras counts twice — it says
## two different things.



static func read(note: String) -> bool:
	var key := "caption:%d" % note.hash()
	if Game.count(key) > 0:
		return false
	Game.bump(key)
	Game.bump("captions_read")
	return true
