extends Node

const TRANSLATIONS := {
	"en": {
		"prologue_sense": "...Did you hear that?",
		"hint_move": "A / D  —  Move",
		"hint_jump": "SPACE  —  Jump across the ledge",
		"hint_double_jump": "Press SPACE again in mid-air to double jump",
		"hint_interact": "Something is glowing ahead... Press E to interact",
		"dialogue_greeting": "Can you hear me? Follow my light. I will guide you.",
		"terminal_01": "TERMINAL 01\nMain power is offline. Records suggest the system locked itself before the incident.",
		"interact": "E  INTERACT",
		"stamina": "STAMINA  %d / %d",
		"pause_title": "PAUSED",
		"resume": "RESUME",
		"language": "LANGUAGE",
		"english": "English",
		"vietnamese": "Vietnamese",
		"pause_hint": "Press ESC to resume",
		"chapter_1": "CHAPTER 1",
		"chapter_1_name": "THE DESCENT"
	},
	"vi": {
		"prologue_sense": "...Bạn có nghe thấy gì không?",
		"hint_move": "A / D  —  Di chuyển",
		"hint_jump": "SPACE  —  Nhảy qua mỏm đá",
		"hint_double_jump": "Nhấn SPACE lần nữa khi đang ở trên không để nhảy kép",
		"hint_interact": "Có thứ gì đó phát sáng phía trước... Nhấn E để tương tác",
		"dialogue_greeting": "Bạn nghe thấy tôi chứ? Hãy đi theo ánh sáng. Tôi sẽ dẫn đường.",
		"terminal_01": "THIẾT BỊ 01\nNguồn điện chính đã ngắt. Dữ liệu cho thấy hệ thống tự khóa trước khi sự cố xảy ra.",
		"interact": "E  TƯƠNG TÁC",
		"stamina": "THỂ LỰC  %d / %d",
		"pause_title": "TẠM DỪNG",
		"resume": "TIẾP TỤC",
		"language": "NGÔN NGỮ",
		"english": "Tiếng Anh",
		"vietnamese": "Tiếng Việt",
		"pause_hint": "Nhấn ESC để tiếp tục",
		"chapter_1": "CHƯƠNG 1",
		"chapter_1_name": "CUỘC HÀNH TRÌNH XUỐNG SÂU"
	}
}

var current_language := "en"

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load("user://settings.cfg") == OK:
		var saved := str(config.get_value("accessibility", "language", "en"))
		if TRANSLATIONS.has(saved):
			current_language = saved
	TranslationServer.set_locale(current_language)

func text(key: String) -> String:
	var language_table: Dictionary = TRANSLATIONS.get(current_language, TRANSLATIONS["en"])
	return str(language_table.get(key, TRANSLATIONS["en"].get(key, key)))

func set_language(language_code: String) -> void:
	if not TRANSLATIONS.has(language_code):
		return
	current_language = language_code
	TranslationServer.set_locale(current_language)
	var config := ConfigFile.new()
	config.set_value("accessibility", "language", current_language)
	config.save("user://settings.cfg")

func get_language() -> String:
	return current_language
