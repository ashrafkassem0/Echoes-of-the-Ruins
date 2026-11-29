extends Node

const SAMPLE := {
	"id": "box",
	"start": "a",
	"nodes": {
		"a": { "speaker": "panel", "text": "Local unit ready.", "next": "b" },
		"b": { "choices": [ { "text_ar": "نعم.", "next": "" }, { "text": "Try it.", "next": "" } ] }
	}
}


func test_english_line_reveals_first_word_then_full():
	Dialogue.start_from_dict(SAMPLE)
	var first: String = DialogueBox.line.text
	DialogueBox.show_full()
	var ok: bool = first == "Local" and DialogueBox.line.text == "Local unit ready." and not DialogueBox.revealing
	Dialogue._finish()
	return ok


func test_choices_become_buttons_and_close():
	Dialogue.start_from_dict(SAMPLE)
	DialogueBox.show_full()
	Dialogue.advance()
	var count: int = DialogueBox.choices.get_child_count()
	Dialogue.choose(0)
	var ok: bool = count == 2 and not DialogueBox.panel.visible
	return ok


func test_no_meaning_without_translation():
	return DialogueBox.meaning_for("") == "" and DialogueBox.meaning_for("NO_SUCH_ID") == ""