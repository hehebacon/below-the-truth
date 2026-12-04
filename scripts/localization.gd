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
	},
	"es": {
		"prologue_sense": "...¿Has oído eso?",
		"hint_move": "A / D — Moverse",
		"hint_jump": "ESPACIO — Saltar el borde",
		"hint_double_jump": "Pulsa ESPACIO otra vez en el aire para dar un doble salto",
		"hint_interact": "Hay algo brillante delante... Pulsa E para interactuar",
		"dialogue_greeting": "¿Puedes oírme? Sigue mi luz. Te guiaré.",
		"terminal_01": "TERMINAL 01\nLa energía principal está desconectada. Los registros indican que el sistema se bloqueó antes del incidente.",
		"interact": "E  INTERACTUAR",
		"stamina": "RESISTENCIA  %d / %d",
		"pause_title": "EN PAUSA",
		"resume": "CONTINUAR",
		"language": "IDIOMA",
		"pause_hint": "Pulsa ESC para continuar",
		"chapter_1": "CAPÍTULO 1",
		"chapter_1_name": "EL DESCENSO"
	},
	"fr": {
		"prologue_sense": "...Tu as entendu ça ?",
		"hint_move": "A / D — Se déplacer",
		"hint_jump": "ESPACE — Sauter par-dessus le rebord",
		"hint_double_jump": "Appuie encore sur ESPACE en plein air pour effectuer un double saut",
		"hint_interact": "Quelque chose brille devant... Appuie sur E pour interagir",
		"dialogue_greeting": "Tu m'entends ? Suis ma lumière. Je vais te guider.",
		"terminal_01": "TERMINAL 01\nL'alimentation principale est coupée. Les journaux indiquent que le système s'est verrouillé avant l'incident.",
		"interact": "E  INTERAGIR",
		"stamina": "ENDURANCE  %d / %d",
		"pause_title": "EN PAUSE",
		"resume": "REPRENDRE",
		"language": "LANGUE",
		"pause_hint": "Appuie sur ÉCHAP pour reprendre",
		"chapter_1": "CHAPITRE 1",
		"chapter_1_name": "LA DESCENTE"
	}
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
