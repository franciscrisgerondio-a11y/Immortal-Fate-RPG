class_name EnemyGenome
extends Resource

@export var id: String = ""
@export var display_name: String = ""
@export var realm: int = 0
@export var stage: int = 0
@export var share_a: float = 0.25
@export var share_b: float = 0.25
@export var share_c: float = 0.25
@export var share_d: float = 0.25
@export var deck: Array[String] = []
@export var main_school: String = "sword"
@export var schools: Array[String] = ["sword"]
@export var tactics: Array[float] = [1.0, 0.5, 0.3, 0.5, 1.2, 1.0]
@export var combo_priority: float = 1.0
@export var beam_width: int = Config.AI_BEAM_WIDTH
@export var evolved: bool = false
@export var xp_mult: float = Config.WILD_XP_MULT
@export var reward_xp: int = 45
@export var reward_stones: int = 18
@export var is_boss: bool = false
@export var armored: bool = false
@export var starting_hp_fraction: float = 1.0
@export var starting_shield_fraction: float = 0.0
@export var starting_qi: int = 0
@export var asset_id: String = ""
