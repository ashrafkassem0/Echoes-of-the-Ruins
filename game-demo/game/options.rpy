define config.name = "أصداء الخراب"
define config.version = "0.1"
define config.window_title = "أصداء الخراب — المشهد الأول"
define config.save_directory = "echoes-of-the-ruins-scene1"
define build.name = "echoes_scene1"

define config.rtl = True
define config.language = "arabic"

define config.has_sound = True
define config.has_music = True
define config.has_voice = True
define config.default_afm_enable = True
define config.default_wait_for_voice = True
define config.default_afm_time = 0.85
define config.check_conflicting_properties = True

define gui.show_name = False

init -1 python:
    gui.init(1920, 1080)

init python:
    gui.text_font = "fonts/Amiri-Regular.ttf"
    gui.name_text_font = "fonts/Amiri-Bold.ttf"
    gui.interface_text_font = "fonts/Amiri-Regular.ttf"
    gui.text_size = 42
    gui.name_text_size = 34
