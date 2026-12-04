class_name GeneticAlgorithm
extends RefCounted


func evolve_population(_seed_genomes: Array[EnemyGenome], _rng: RandomNumberGenerator) -> Array[EnemyGenome]:
	var result: Array[EnemyGenome] = []
	return result


func create_default_genome() -> EnemyGenome:
	var genome: EnemyGenome = EnemyGenome.new()
	genome.id = "stub_genome"
	genome.display_name = "Cultivator"
	genome.deck = ["sword_a1", "sword_a1", "sword_a2", "universal_qi_shield"]
	return genome
