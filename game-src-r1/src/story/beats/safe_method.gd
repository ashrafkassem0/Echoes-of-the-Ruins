extends Beat


func run() -> void:
	controls(true)
	var ammar = node("Ammar")
	enable("AmmarUse")
	await wait_for("ammar")
	enable("AmmarUse", false)
	ammar.hold(true)
	await say("ammar_method")
	ammar.hold(false)
	finish()