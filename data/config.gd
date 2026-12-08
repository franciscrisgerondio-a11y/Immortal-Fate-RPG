class_name Config
extends RefCounted

const SAVE_PATH: String = "user://save.json"
const SAVE_VERSION: int = 2
const ASSET_MANIFEST_PATH: String = "res://assets/assetManifest.json"

const VILLAGE_DISPATCH_REWARD: int = 15
const TILE_SIZE: int = 16
const VIEWPORT_WIDTH: int = 1920
const VIEWPORT_HEIGHT: int = 1080
const WORLD_RENDER_SCALE: int = 1
const WORLD_CAMERA_ZOOM: float = 4.0
const WORLD_CLICK_RANGE: int = 24
const WORLD_CLICK_SEARCH_LIMIT: int = 400
const WORLD_TICKS_PER_SECOND: float = 60.0
const BUILDING_FADE_SEC: float = 0.25
const GRID_COLS: int = 20
const GRID_ROWS: int = 15

const TURN_DURATION_SEC: float = 4.0 / WORLD_TICKS_PER_SECOND
const WALK_STEP_SEC: float = 16.0 / WORLD_TICKS_PER_SECOND
const RUN_STEP_SEC: float = 8.0 / WORLD_TICKS_PER_SECOND
const FADE_DURATION_SEC: float = 0.25
const TRAINER_LOS_TILES: int = 4
const TRAINER_ALERT_SEC: float = 0.40
const TYPEWRITER_CHARS_PER_SEC: float = 45.0

const GRASS_SAFE_STEPS: int = 4
const GRASS_ENCOUNTER_CHANCE: float = 0.10

const REALM_COUNT: int = 9
const STAGES_PER_REALM: int = 3
const SLOTS_PER_DAY: int = 3
const DAYS_PER_MONTH: int = 30
const TRIBULATION_RETRY_DAYS: int = 1

const STAT_BASE_COEFF: float = 80.0
const STAT_STAGE_EXP: float = 1.22
const STAT_HP_MULT: float = 40.0
const STAT_ATK_MULT: float = 4.0
const STAT_DEF_MULT: float = 8.0
const DEFAULT_SHARE_A: float = 0.25
const DEFAULT_SHARE_B: float = 0.25
const DEFAULT_SHARE_C: float = 0.25
const DEFAULT_SHARE_D: float = 0.25
const QI_REGEN_BASE: int = 2
const QI_REGEN_D_BASE: float = 0.15
const QI_REGEN_D_SCALE: float = 10.0
const MAX_QI_BASE: int = 6

const HAND_SIZE: int = 5
const MAX_CARDS_PER_TURN: int = 6
const DECK_SIZE_REALM_1: int = 8
const MAX_COPIES_PER_CARD: int = 2

const BASIC_STRIKE_POWER: float = 0.40
const END_TURN_QI_GAIN: int = 2
const END_TURN_DRAW_GAIN: int = 1

const SECOND_PLAYER_OPENING_SHIELD: float = 0.125
const SHIELD_DECAY_RATIO: float = 0.50
const DR_CAP: float = 0.60
const DR_DENOM_B_MULT: float = 10.0
const PER_CARD_HP_CAP_RATIO: float = 0.40
const BUFF_CLAMP_MIN: float = 0.50
const BUFF_CLAMP_MAX: float = 2.00

const BLEED_MAX_STACKS: int = 8
const BLEED_ATK_PCT_PER_STACK: float = 0.035
const INTENT_MAX_STACKS: int = 6
const INTENT_DMG_PCT_PER_STACK: float = 0.06

const BREAKTHROUGH_BASE_CHANCE: float = 0.70
const BREAKTHROUGH_FAIL_BONUS: float = 0.10
const BREAKTHROUGH_MAX_CHANCE: float = 1.00
const BREAKTHROUGH_FAIL_XP_PENALTY: float = 0.10
const BREAKTHROUGH_STONE_COST_BASE: int = 25
const BREAKTHROUGH_PILL_COST: int = 1

const BASE_STAGE_XP: int = 100
const STAGE_XP_GROWTH: float = 1.35
const MEDITATE_XP_GAIN: int = 35
const STARTING_STONES: int = 50
const STARTING_PILLS: int = 3

const WILD_XP_BASE: int = 45
const WILD_STONES_BASE: int = 18
const TRAINER_XP_BASE: int = 75
const TRAINER_STONES_BASE: int = 35
const BOSS_XP_BASE: int = 150
const BOSS_STONES_BASE: int = 100

const EVENT_ANIM_SHORT_MS: int = 150
const EVENT_ANIM_MEDIUM_MS: int = 250
const EVENT_ANIM_LONG_MS: int = 350

const AI_MAX_TURN_SAFETY: int = 60
const DEFAULT_GAME_SEED: int = 20260403

const BATTLES_PER_STAGE: int = 14
const SECONDS_PER_BATTLE: int = 55
const SECONDS_PER_TRIBULATION: int = 240
const MIN_STRAIGHT_PLAY_SECONDS: int = 18000
const MEDITATE_XP_FRACTION: float = 0.025
const STONES_PER_BATTLE_PER_K: int = 5
const PILL_PRICE_PER_K: int = 15
const WILD_XP_MULT: float = 1.0
const TRAINER_XP_MULT: float = 2.0
const BOSS_XP_MULT: float = 0.0
const BOSS_STONE_MULT: int = 3
const WOLF_WEIGHT: int = 50
const APE_WEIGHT: int = 30
const SERPENT_WEIGHT: int = 20

const WRATH_ENABLED: bool = true
const WRATH_START_ROUND: int = 12
const WRATH_SLOPE: float = 0.04
const WRATH_BACKSTOP_ROUND: int = 20

const OUTDOOR_MAP_SIZE: Vector2i = Vector2i(45, 30)
const INTERIOR_MAP_SIZE: Vector2i = Vector2i(GRID_COLS, GRID_ROWS)
const INTERIOR_DOOR_SPAWN: Vector2i = Vector2i(9, 13)

const DECK_EDITING_ENABLED: bool = true
const MAX_OWNED_COPIES: int = 3
const MAX_UPGRADE_LEVEL: int = 3
const UPGRADE_STONE_PER_LEVEL: int = 25
const LOOT_CHANCE: float = 0.50
const MAX_QI_CAP: int = 18
const AI_BEAM_WIDTH: int = 12
const AI_SAMPLES: int = 4
const AI_BOSS_SAMPLES: int = 6
const AI_BUDGET_MSEC: int = 150
const AI_NODE_CAP: int = 20000
const ARENA_AI_NODE_CAP: int = 16000
const AI_ROOT_PLANS: int = 6
const AI_REPLY_PLANS: int = 3
const AI_FOLLOWUP_BEAM: int = 4
const DECK_SIZE_REALMS_2_TO_3: int = 10
const DECK_SIZE_REALM_4_PLUS: int = 12
const MIN_LOW_COST_CARDS: int = 3
const LOW_COST_QI_MAX: int = 1
const HEAVY_ATTACK_QI_MIN: int = 2


static func stage_xp(k: int) -> int:
	return roundi(BASE_STAGE_XP * pow(STAGE_XP_GROWTH, k - 1))


static func battle_xp(k: int) -> int:
	return maxi(1, roundi(float(stage_xp(k)) / BATTLES_PER_STAGE))


static func meditate_xp(k: int) -> int:
	return maxi(1, roundi(stage_xp(k) * MEDITATE_XP_FRACTION))


static func battle_stones(k: int) -> int:
	return STONES_PER_BATTLE_PER_K * k


static func pill_price(k: int) -> int:
	return PILL_PRICE_PER_K * k


static func stage_stone_cost(k: int) -> int:
	return BREAKTHROUGH_STONE_COST_BASE * k


static func estimated_straight_play_seconds() -> int:
	return (
		(REALM_COUNT * STAGES_PER_REALM - 1) * BATTLES_PER_STAGE * SECONDS_PER_BATTLE
		+ (REALM_COUNT - 1) * SECONDS_PER_TRIBULATION
	)


static func deck_size(realm_index: int) -> int:
	if realm_index == 0:
		return DECK_SIZE_REALM_1
	if realm_index < 3:
		return DECK_SIZE_REALMS_2_TO_3
	return DECK_SIZE_REALM_4_PLUS
