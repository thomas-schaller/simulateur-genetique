class_name GeneticRandomSource
extends RefCounted
## Contrat minimal pour les tirages, indépendant des scènes et des adaptateurs.


func integer(_from: int, _to: int) -> int:
	assert(false, "Implémenter integer")
	return 0


func probability() -> float:
	assert(false, "Implémenter probability")
	return 0.0


func snapshot() -> int:
	assert(false, "Implémenter snapshot")
	return 0


func restore(_saved_state: int) -> void:
	assert(false, "Implémenter restore")
