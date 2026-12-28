extends Node
## Global signal bus. Systems never reference UI directly; they emit here.

signal toast(text: String)
signal stats_changed
signal time_changed
signal day_started(day: int)
signal era_changed(era_id: String)
signal location_opened(loc_id: String)
signal dialogue_requested(npc_id: String)
signal story_card(title: String, body: String)
signal story_choice(plot_id: String, step_id: String)
signal history_card(card_id: String)
signal scene_changed(scene_id: String, arrive_at: String)   # v3.2: you took the train, see SceneTravel
signal minigame_requested(kind: String)   # day 210: a short game inside a life, e.g. the café shift
signal card_table_requested           # v3.1: sit down to Le Jeu des Bohèmes, see CardGame   # v3: a dated real-history card, see History
signal evenings_opened               # day 247: the same night from the other chair, see Evenings
signal exhibition_opened             # day 246: 1971 hangs what's left, see Exhibition1971
signal bargain_offered               # day 245: your demon would like a word, see Bargain
signal paper_out                      # day 244: Sunday's paper has a Saturday of yours in it, see Verdict
signal table_changed                  # day 243: somebody sat down at your table, or got up
signal street_changed                 # day 241: something you left, or found, changed the street
signal find_opened(loc_id: String)    # day 241: something of yours has turned up here, see Legacy
signal plot_advanced(plot_id: String, step_index: int)
signal game_started
signal game_over(reason: String)
signal how_asked                      # day 250: "how am I?": the journal at You, see stat_hub.gd
signal slept                          # day 250: a night in your own bed, see Bedtime
