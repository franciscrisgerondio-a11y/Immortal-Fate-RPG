class_name Config
extends RefCounted

# DISPLAY
const WINDOW_WIDTH: int = 960
const WINDOW_HEIGHT: int = 544

# GRID
const TILE_SIZE: int = 32
const VIEW_TILES_X: int = 30
const VIEW_TILES_Y: int = 17
const MAP_W: int = 45
const MAP_H: int = 30

# MOVEMENT
const TURN_DELAY_MS: int = 100
const WALK_MS: int = 200
const RUN_MS: int = 100

# ENCOUNTER
const CHANCE: float = 0.10
const MIN_SAFE_STEPS: int = 4
const TRAINER_SIGHT_TILES: int = 4

# TIME
const SLOTS_PER_DAY: int = 3
const DAYS_PER_MONTH: int = 30

# BATTLE
const HAND_SIZE: int = 5
const MAX_PLAYS: int = 6
const MAX_HAND: int = 7
const DECK_SIZE_REALM1: int = 8
const MAX_COPIES: int = 2
const DAMAGE_CAP: float = 0.40
const DR_CAP: float = 0.60
const DOT_CAP: float = 0.10
const SHIELD_DECAY: float = 0.50
const BASIC_STRIKE_POWER: float = 0.40
const MEDITATE_QI: int = 2

# WRATH
const START_ROUND: int = 12
const SLOPE: float = 0.04
const BACKSTOP_ROUND: int = 20

# STATS
const B_BASE: int = 80
const B_GROWTH: float = 1.22
const HP_MULT: int = 40
const ATK_MULT: int = 4
const DEF_MULT: int = 8
const SHARE_MIN: float = 0.15
const SHARE_MAX: float = 0.40
const MAX_QI_BASE: int = 6
const MAX_QI_CAP: int = 18

# CULTIVATION
const REALM_COUNT: int = 9
const STAGES_PER_REALM: int = 3
const PITY_START: float = 0.70
const PITY_STEP: float = 0.10
const FAIL_XP_LOSS: float = 0.10
const TRIBULATION_RETRY_DAYS: int = 1

# PACING
const STAGE_XP_BASE: int = 100
const STAGE_XP_GROWTH: float = 1.22
const BATTLES_PER_STAGE: int = 14
const MEDITATE_XP_FRACTION: float = 0.025
const SECONDS_PER_BATTLE: int = 55
const SECONDS_PER_TRIBULATION: int = 240
const MIN_STRAIGHT_PLAY_SECONDS: int = 18000
const PILL_PRICE_BASE: int = 30
const STONES_PER_BATTLE_FRACTION: float = 0.15


# EXISTING SCAFFOLD API
const SAVE_VERSION: int = 1
const TURN_DURATION_SEC: float = TURN_DELAY_MS / 1000.0
const WALK_STEP_SEC: float = WALK_MS / 1000.0
const RUN_STEP_SEC: float = RUN_MS / 1000.0
const FADE_DURATION_SEC: float = 0.25
const TRAINER_LOS_TILES: int = TRAINER_SIGHT_TILES
const TRAINER_ALERT_SEC: float = 0.40
const TYPEWRITER_CHARS_PER_SEC: float = 45.0
const GRASS_SAFE_STEPS: int = MIN_SAFE_STEPS
const GRASS_ENCOUNTER_CHANCE: float = CHANCE
const STAT_BASE_COEFF: float = float(B_BASE)
const STAT_STAGE_EXP: float = B_GROWTH
const STAT_HP_MULT: float = float(HP_MULT)
const STAT_ATK_MULT: float = float(ATK_MULT)
const STAT_DEF_MULT: float = float(DEF_MULT)
const DEFAULT_SHARE_A: float = 0.25
const DEFAULT_SHARE_B: float = 0.25
const DEFAULT_SHARE_C: float = 0.25
const DEFAULT_SHARE_D: float = 0.25
const QI_REGEN_BASE: int = 2
const QI_REGEN_D_BASE: float = 0.15
const QI_REGEN_D_SCALE: float = 10.0
const MAX_CARDS_PER_TURN: int = MAX_PLAYS
const DECK_SIZE_REALM_1: int = DECK_SIZE_REALM1
const MAX_COPIES_PER_CARD: int = MAX_COPIES
const MEDITATE_QI_GAIN: int = MEDITATE_QI
const MEDITATE_DRAW_GAIN: int = 1
const SHIELD_DECAY_RATIO: float = SHIELD_DECAY
const DR_DENOM_B_MULT: float = 10.0
const PER_CARD_HP_CAP_RATIO: float = DAMAGE_CAP
const BUFF_CLAMP_MIN: float = 0.50
const BUFF_CLAMP_MAX: float = 2.00
const BLEED_MAX_STACKS: int = 8
const BLEED_ATK_PCT_PER_STACK: float = 0.02
const INTENT_MAX_STACKS: int = 6
const INTENT_DMG_PCT_PER_STACK: float = 0.04
const BREAKTHROUGH_BASE_CHANCE: float = PITY_START
const BREAKTHROUGH_FAIL_BONUS: float = PITY_STEP
const BREAKTHROUGH_MAX_CHANCE: float = 1.00
const BREAKTHROUGH_FAIL_XP_PENALTY: float = FAIL_XP_LOSS
const BREAKTHROUGH_STONE_COST_BASE: int = 25
const BREAKTHROUGH_PILL_COST: int = 1
const BASE_STAGE_XP: int = STAGE_XP_BASE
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


static func stage_xp(k: int) -> int:
	return roundi(STAGE_XP_BASE * pow(STAGE_XP_GROWTH, k - 1))


static func battle_xp(k: int) -> int:
	return roundi(float(stage_xp(k)) / BATTLES_PER_STAGE)


static func pill_price(k: int) -> int:
	return roundi(PILL_PRICE_BASE * pow(STAGE_XP_GROWTH, k - 1))


static func stat_budget(k: int) -> float:
	return B_BASE * pow(B_GROWTH, k - 1)


static func estimated_straight_play_seconds() -> int:
	const STAGE_TRANSITIONS: int = REALM_COUNT * STAGES_PER_REALM - 1
	const REALM_TRANSITIONS: int = REALM_COUNT - 1
	return (
		STAGE_TRANSITIONS * BATTLES_PER_STAGE * SECONDS_PER_BATTLE
		+ REALM_TRANSITIONS * SECONDS_PER_TRIBULATION
	)
