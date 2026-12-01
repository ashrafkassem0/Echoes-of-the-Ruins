# المشهد الأول: الليل في الورشة، ثم الصباح في البيت.
# الجمل الإنجليزية منصوصة كما هي في اللعبة. لا تُعدَّل.

default maha_lied = False
default maha_busy = False
default maha_silent = False

define father = Character("صوت الأب", color="#ffb4a8", what_text_align=0.0, what_xalign=0.0)
define nader = Character("نادر", color="#e8b56a", image="nader")
define maha = Character("مها", color="#e9b872", image="maha")
define notebook = Character("الدفتر", color="#f0d7a2", what_text_align=0.0, what_xalign=0.0)

image bg workshop = Transform("images/bg_workshop.jpg", xysize=(1920, 1080), fit="cover")
image bg home = Transform("images/bg_home.jpg", xysize=(1920, 1080), fit="cover")

image side nader = Transform("images/nader.jpg", xysize=(520, 700), fit="cover")
image side maha = Transform("images/maha.jpg", xysize=(520, 700), fit="cover")

label start:

    $ preferences.set_volume("music", 0.7)
    $ preferences.set_volume("sfx", 1.0)
    $ preferences.set_volume("voice", 1.0)
    $ preferences.afm_enable = True
    $ preferences.wait_voice = True
    $ preferences.afm_time = 0.85
    $ preferences.emphasize_audio = True

    scene bg workshop with fade
    play music "audio/night.ogg" fadein 1.2

    "الليل. جهاز قديم على طاولة الورشة."

    play sound "audio/alarm.ogg"
    $ renpy.pause(1.45)
    stop sound

    voice "audio/father.ogg"
    father "Nader… it’s Dad. Don’t use the main station. Check the local unit first. If you can hear this—"

    play sound "audio/thud.ogg"
    "ينقطع الصوت. نادر يضرب الجهاز ولا يخبر أحداً."

    scene bg home with dissolve
    play music "audio/morning.ogg" fadeout 1.2 fadein 1.2

    "الصباح."

    voice "audio/notebook.ogg"
    notebook "Estimate: replace the pump coupling — 3 minutes."

    voice "audio/maha_ate.ogg"
    maha "نادر. هل أكلت؟"

    voice "audio/nader_yes.ogg"
    nader "نعم."
    $ maha_lied = True

    voice "audio/maha_plate.ogg"
    maha "إذن لماذا طبقك ما زال ممتلئاً؟"

    voice "audio/maha_avoid.ogg"
    maha "هل أنت مشغول، أم تتجنبني؟"

    menu:

        "مشغول.":
            $ maha_busy = True
            voice "audio/nader_busy.ogg"
            nader "مشغول."

        "الصمت":
            $ maha_silent = True
            "نادر لا يجيب."

    "مها لاحظت."

    stop music fadeout 1.6
    window hide
    scene black with dissolve
    show screen scene_end
    pause
    hide screen scene_end

    return
