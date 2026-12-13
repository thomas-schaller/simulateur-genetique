class_name GeneticOperators
extends RefCounted


static func random_genome(rng: GeneticRandomSource) -> GeneticGenome:
	return GeneticGenome.new(GenomeCodec.encode(
		rng.integer(0, 255), rng.integer(0, 3), rng.integer(0, 0xFFFFFF)))


static func cross_at(a: GeneticGenome, b: GeneticGenome, cut: int) -> GeneticGenome:
	if a == null or b == null or cut < 1 or cut > 8:
		return null
	if not GenomeCodec.is_valid(a.code) or not GenomeCodec.is_valid(b.code):
		return null
	return GeneticGenome.new(a.code.substr(0, cut) + b.code.substr(cut))


static func different_value(current: int, count: int, rng: GeneticRandomSource) -> int:
	var draw: int = rng.integer(0, count - 2)
	return draw if draw < current else draw + 1


static func mutate(genome: GeneticGenome, rate: float, rng: GeneticRandomSource) -> GeneticGenome:
	if genome == null or not GenomeCodec.is_valid(genome.code) or not is_finite(rate) or rate < 0.0 or rate > 1.0:
		return null
	var draw: float = rng.probability()
	if draw >= rate:
		return genome.copy()
	var values: Dictionary = GenomeCodec.decode(genome.code)
	match rng.integer(0, 2):
		0:
			values.size_value = different_value(values.size_value, 256, rng)
		1:
			values.shape = different_value(values.shape, 4, rng)
		2:
			values.rgb = different_value(values.rgb, 0x1000000, rng)
	return GeneticGenome.new(GenomeCodec.encode(values.size_value, values.shape, values.rgb))


static func parent_indices(count: int, rng: GeneticRandomSource) -> Vector2i:
	var first: int = rng.integer(0, count - 1)
	var second: int = rng.integer(0, count - 2)
	if second >= first:
		second += 1
	return Vector2i(first, second)
