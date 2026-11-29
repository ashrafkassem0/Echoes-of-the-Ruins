extends Node

signal pump_state_changed(state: String)
signal command_recognized(command_id: String)
signal voice_outcome(outcome: String, text: String)
signal phrase_heard(phrase_id: String)
signal phrase_practiced(phrase_id: String)
signal lamp_state_requested(lamp_id: String, state: String)
signal look_reload_requested()
signal interacted(interact_id: String)
signal beat_started(beat_id: String)
signal dialogue_finished(dialogue_id: String)