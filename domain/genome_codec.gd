class_name GenomeCodec
extends RefCounted

const FORMAT_VERSION: String = "v1"
const HEX: String = "0123456789ABCDEF"
const SHAPE_NAMES: Array[String] = ["Cercle", "Carré", "Triangle", "Losange"]


static func is_valid(value: String) -> bool:
	if value.length() != 9 or not value[2] in "0123":
		return false
	for digit in value:
		if not digit in HEX:
			return false
	return true


static func encode(size_value: int, shape: int, rgb: int) -> String:
	if size_value < 0 or size_value > 255 or shape < 0 or shape > 3 or rgb < 0 or rgb > 0xFFFFFF:
		return ""
	return "%02X%01X%06X" % [size_value, shape, rgb]


static func decode(value: String) -> Dictionary:
	if not is_valid(value):
		return {}
	var size_value: int = value.substr(0, 2).hex_to_int()
	return {
		"size_value": size_value,
		"dimension": 20.0 + 100.0 * float(size_value) / 255.0,
		"shape": value.substr(2, 1).hex_to_int(),
		"rgb": value.substr(3, 6).hex_to_int(),
	}
