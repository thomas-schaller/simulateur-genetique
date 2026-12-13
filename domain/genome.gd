class_name GeneticGenome
extends RefCounted

var _code: String
var code: String:
	get:
		return _code


func _init(value: String) -> void:
	_code = value.to_upper()
	assert(GenomeCodec.is_valid(_code), "Génome invalide")


func copy() -> GeneticGenome:
	return GeneticGenome.new(_code)
