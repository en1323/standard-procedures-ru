extends Node
## Standard Procedures - русский перевод.
## Файлы игры не меняются: скрипт подключается через override.cfg.

const CYR_LOCALE := "ru"


class RuTranslation extends Translation:
	var exact := {}
	var lower := {}
	var templates := []
	var cache := {}
	var spaces := RegEx.create_from_string("\\s+")
	var letters := RegEx.create_from_string("[A-Za-z]")

	func setup(data: Dictionary) -> void:
		locale = "ru"
		exact = data["exact"]
		for key: String in exact:
			lower[key.to_lower()] = exact[key]
		for pair: Array in data["templates"]:
			var parts: PackedStringArray = String(pair[0]).split("%s")
			var pattern := "^"
			var longest := ""
			for i in parts.size():
				if i > 0:
					pattern += "(.*?)"
				pattern += _escape(parts[i])
				if parts[i].length() > longest.length():
					longest = parts[i]
			templates.append([longest, RegEx.create_from_string(pattern + "$"), String(pair[1]).split("%s")])

	func _escape(text: String) -> String:
		var out := ""
		for c in text:
			out += ("\\" + c) if c in "\\^$.|?*+()[]{}/-" else c
		return out

	func _norm(text: String) -> String:
		text = text.replace("\u2019", "'").replace("\u2018", "'")
		text = text.replace("\u201c", "\"").replace("\u201d", "\"").replace("\\'", "'")
		return spaces.sub(text, " ", true).strip_edges()

	func _find(key: String) -> String:
		if exact.has(key):
			return exact[key]
		var low := key.to_lower()
		# Слова целиком строчными - это обычно чат или имена игроков, их не трогаем.
		if key != low and lower.has(low):
			var found: String = lower[low]
			return found.to_upper() if key == key.to_upper() else found
		return ""

	func _lookup(source: String) -> String:
		var key := _norm(source)
		var found := _find(key)
		if found.is_empty():
			for t: Array in templates:
				if not key.contains(t[0]):
					continue
				var m: RegExMatch = t[1].search(key)
				if m == null:
					continue
				var parts: PackedStringArray = t[2]
				found = parts[0]
				for i in range(1, parts.size()):
					var arg := m.get_string(i)
					var arg_ru := _find(arg)
					found += (arg if arg_ru.is_empty() else arg_ru) + parts[i]
				break
		if found.is_empty():
			return ""
		# Переносы строк по краям нужны игре для отступов - сохраняем их.
		var head := source.substr(0, source.length() - source.strip_edges(true, false).length())
		var tail := source.substr(source.strip_edges(false, true).length())
		return head + found + tail

	func _get_message(src_message: StringName, _context: StringName) -> StringName:
		if cache.has(src_message):
			return cache[src_message]
		var source := String(src_message)
		var result := &""
		if letters.search(source) != null:
			result = StringName(_lookup(source))
		if cache.size() > 4000:
			cache.clear()
		cache[src_message] = result
		return result


func _enter_tree() -> void:
	var path := (get_script() as Script).resource_path.get_base_dir().path_join("ru.json")
	if not FileAccess.file_exists(path):
		path = OS.get_executable_path().get_base_dir().path_join("russian/ru.json")
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary:
		push_error("Russian translation: cannot read " + path)
		return
	var ru := RuTranslation.new()
	ru.setup(data)
	TranslationServer.add_translation(ru)
	TranslationServer.set_locale(CYR_LOCALE)
