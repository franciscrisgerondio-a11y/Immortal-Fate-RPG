class_name TerrainGenerator
extends RefCounted

var _world_seed: String


func _init(world_seed: int) -> void:
	_world_seed = str(world_seed)


func layer_seed(biome: String, layer: String) -> int:
	# FNV-1a over the full seed text, followed by a 32-bit avalanche.
	var value: int = 2166136261
	for byte: int in ("%s/%s/%s" % [_world_seed, biome, layer]).to_utf8_buffer():
		value = ((value ^ byte) * 16777619) & 0xffffffff
	value = ((value ^ (value >> 16)) * 0x27d4eb2d) & 0xffffffff
	return (value ^ (value >> 15)) & 0x7fffffff


func noise_layer(biome: String, layer: String, frequency: float, warp: float = 0.0) -> FastNoiseLite:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.seed = layer_seed(biome, layer)
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 3
	noise.frequency = frequency
	if warp > 0.0:
		noise.domain_warp_enabled = true
		noise.domain_warp_amplitude = warp
		noise.domain_warp_frequency = frequency
		noise.domain_warp_fractal_octaves = 1
	return noise
