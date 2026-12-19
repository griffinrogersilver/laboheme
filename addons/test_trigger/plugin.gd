@tool
extends EditorPlugin
## Editor-only helper (day 54). Write a scene path into res://.run_scene (for example
## "res://tests/test_runner.tscn") and the editor rescans the project, deletes the request
## and runs that scene, even while the editor window is in the background. Results land
## where the scene writes them (test_output.txt, screenshots/smoke_log.txt).
## A request older than 10 minutes is ignored, so a stale file can't surprise you later.

const REQUEST := "res://.run_scene"
const MAX_AGE_SEC := 600

var _since := 0.0


func _process(delta: float) -> void:
	_since += delta
	if _since < 1.0:
		return
	_since = 0.0
	if not FileAccess.file_exists(REQUEST):
		return
	var scene := FileAccess.get_file_as_string(REQUEST).strip_edges()
	var age := Time.get_unix_time_from_system() - FileAccess.get_modified_time(REQUEST)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(REQUEST))
	if age > MAX_AGE_SEC or not scene.begins_with("res://") or not scene.ends_with(".tscn") or not ResourceLoader.exists(scene):
		push_warning("Test trigger: ignored request for '%s'." % scene)
		return
	if EditorInterface.is_playing_scene():
		EditorInterface.stop_playing_scene()
	EditorInterface.get_resource_filesystem().scan()
	print("Test trigger: running ", scene)
	EditorInterface.play_custom_scene(scene)
