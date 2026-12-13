class_name SimulationState
extends RefCounted

var individuals: Dictionary[int, GeneticIndividual] = {}
var order: Array[int] = []
var selected: Dictionary[int, bool] = {}
var turn: int = 0
var last_births: int = 0
var last_deaths: int = 0
