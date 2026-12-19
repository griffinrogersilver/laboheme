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
signal plot_advanced(plot_id: String, step_index: int)
signal game_started
signal game_over(reason: String)
