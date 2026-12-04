class_name Config
extends RefCounted

const SAVE_PATH: String = "user://save.json"
const SAVE_VERSION: int = 1
const ASSET_MANIFEST_PATH: String = "res://data/assetManifest.json"

const TILE_SIZE: int = 32
const VIEWPORT_WIDTH: int = 640
const VIEWPORT_HEIGHT: int = 480
const GRID_COLS: int = 20
const GRID_ROWS: int = 15

const TURN_DURATION_SEC: float = 0.10
const WALK_STEP_SEC: float = 0.20
const RUN_STEP_SEC: float = 0.10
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
const MEDITATE_QI_GAIN: int = 2
const MEDITATE_DRAW_GAIN: int = 1

const SHIELD_DECAY_RATIO: float = 0.50
const DR_CAP: float = 0.60
const DR_DENOM_B_MULT: float = 10.0
const PER_CARD_HP_CAP_RATIO: float = 0.40
const BUFF_CLAMP_MIN: float = 0.50
const BUFF_CLAMP_MAX: float = 2.00

const BLEED_MAX_STACKS: int = 8
const BLEED_ATK_PCT_PER_STACK: float = 0.02
const INTENT_MAX_STACKS: int = 6
const INTENT_DMG_PCT_PER_STACK: float = 0.04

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
