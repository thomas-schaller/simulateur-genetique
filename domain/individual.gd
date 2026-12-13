class_name GeneticIndividual
extends RefCounted

var id: int
var genome: GeneticGenome
var age: int = 0
var birth_turn: int = 0
var generation: int = 0
var parent_a: int = -1
var parent_b: int = -1


func _init(identifier: int, genetic_value: GeneticGenome) -> void:
	id = identifier
	genome = genetic_value


func aged_copy() -> GeneticIndividual:
	var result := GeneticIndividual.new(id, genome.copy())
	result.age = age + 1
	result.birth_turn = birth_turn
	result.generation = generation
	result.parent_a = parent_a
	result.parent_b = parent_b
	return result
