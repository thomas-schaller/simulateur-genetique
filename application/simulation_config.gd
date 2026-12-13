class_name SimulationConfig
extends RefCounted

var initial_count: int = 100
var births_per_turn: int = 25
var lifespan: int = 4
var mutation_rate: float = 0.1


func validation_error() -> String:
	if initial_count < 2 or initial_count > 1000:
		return "La population initiale doit être comprise entre 2 et 1 000."
	if births_per_turn < 2 or births_per_turn > 1000:
		return "Le nombre de descendants doit être compris entre 2 et 1 000."
	if lifespan < 1 or lifespan > 20:
		return "La durée de vie doit être comprise entre 1 et 20 tours."
	if not is_finite(mutation_rate) or mutation_rate < 0.0 or mutation_rate > 1.0:
		return "Le taux de mutation doit être compris entre 0 et 100 %."
	return ""


func copy() -> SimulationConfig:
	var result := SimulationConfig.new()
	result.initial_count = initial_count
	result.births_per_turn = births_per_turn
	result.lifespan = lifespan
	result.mutation_rate = mutation_rate
	return result
