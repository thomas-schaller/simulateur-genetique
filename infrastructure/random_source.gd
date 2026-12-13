class_name SeededRandomSource
extends GeneticRandomSource

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var used_seed: int


func _init(seed_value: int) -> void:
	used_seed = seed_value
	_rng.seed = seed_value


func integer(from: int, to: int) -> int:
	return _rng.randi_range(from, to)


func probability() -> float:
	# randi porte sur 32 bits ; le diviseur exclut exactement la borne 1.
	return float(_rng.randi()) / 4294967296.0


func snapshot() -> int:
	return _rng.state


func restore(saved_state: int) -> void:
	_rng.state = saved_state
