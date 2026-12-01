style default:
    font "fonts/Amiri-Regular.ttf"
    shaper "harfbuzz"
    reading_order "wrtl"
    color "#f6efe2"
    language "unicode"

style window:
    background Solid("#140e18f2")
    xalign 0.5
    yalign 1.0
    xfill True
    ysize 320
    padding (80, 36, 600, 42)

style say_label:
    font "fonts/Amiri-Bold.ttf"
    size 34
    color "#e8b56a"
    text_align 1.0
    xalign 1.0
    yalign 0.0

style say_dialogue:
    size 44
    color "#f7f1e6"
    text_align 1.0
    xalign 1.0
    xfill True
    line_spacing 8
    adjust_spacing False

style say_thought is say_dialogue

style choice_vbox:
    xalign 0.34
    yalign 0.42
    spacing 18

style choice_button:
    background Solid("#2a2118f2")
    hover_background Solid("#6b4428")
    padding (36, 16)
    xminimum 520

style choice_button_text:
    font "fonts/Amiri-Regular.ttf"
    color "#f6efe2"
    hover_color "#f0d7a2"
    size 40
    xalign 0.5
    text_align 0.5

style menu_button:
    background Solid("#2a2118ee")
    hover_background Solid("#6b4428")
    padding (28, 12)
    xminimum 280

style menu_button_text:
    font "fonts/Amiri-Regular.ttf"
    color "#f6efe2"
    hover_color "#f0d7a2"
    size 36
    xalign 0.5
    text_align 0.5


screen say(who, what):
    window:
        id "window"

        vbox:
            xfill True
            spacing 14

            if who is not None:
                text who id "who"

            text what id "what"

    if not renpy.variant("small"):
        add SideImage() xalign 1.0 yalign 1.0


screen choice(items):
    vbox:
        style_prefix "choice"

        for i in items:
            textbutton i.caption action i.action


screen input(prompt):
    window:
        vbox:
            text prompt
            input id "input" color "#f6efe2"


screen main_menu():
    tag menu
    on "show" action Play("music", "audio/night.ogg", fadein=1.0)

    add "bg workshop"
    add Solid("#00000088")

    vbox:
        xalign 0.5
        yalign 0.5
        spacing 18

        text "أصداء الخراب" size 84 color "#f3e6cf" xalign 0.5 text_align 0.5
        text "المشهد الأول" size 40 color "#e9b872" xalign 0.5 text_align 0.5
        text "يمشي مع الصوت. اضغط إن أردت أن تسرّع." size 26 color "#cbbba6" xalign 0.5 text_align 0.5
        null height 18
        textbutton "ابدأ" action Start() style "menu_button"
        textbutton "خروج" action Quit(confirm=False) style "menu_button"


screen scene_end():
    vbox:
        xalign 0.5
        yalign 0.5
        spacing 16

        text "نهاية المشهد الأول" size 64 color "#e9b872" xalign 0.5 text_align 0.5
        text "الليل في الورشة، والصباح في البيت." size 32 color "#f6efe2" xalign 0.5 text_align 0.5


screen game_menu(title, scroll=None, yinitial=0.0, spacing=0):
    tag menu
    add Solid("#000000cc")

    vbox:
        xalign 0.5
        yalign 0.5
        spacing 18

        text title size 48 color "#e9b872" xalign 0.5 text_align 0.5
        textbutton "عودة" action Return() style "menu_button"
        textbutton "البداية" action MainMenu(confirm=True) style "menu_button"
        textbutton "خروج" action Quit(confirm=True) style "menu_button"


screen confirm(message, yes_action, no_action):
    modal True
    zorder 200

    add Solid("#000000bb")

    frame:
        xalign 0.5
        yalign 0.5
        background Solid("#241910")
        padding (48, 36)

        vbox:
            spacing 24
            text message xalign 0.5 text_align 0.5 size 36
            hbox:
                xalign 0.5
                spacing 36
                textbutton "نعم" action yes_action style "menu_button"
                textbutton "لا" action no_action style "menu_button"

    key "game_menu" action no_action


screen skip_indicator():
    zorder 100
    text "تجاوز" xalign 0.5 yalign 0.08 size 28 color "#e9b872"


screen notify(message):
    zorder 100
    text "[message!tq]" xalign 0.5 yalign 0.12 size 28 color "#f6efe2"
    timer 2.5 action Hide("notify")


translate arabic strings:

    old "Are you sure you want to quit?"
    new "هل تريد الخروج؟"

    old "Are you sure you want to return to the main menu?\nThis will lose unsaved progress."
    new "العودة إلى البداية؟"
