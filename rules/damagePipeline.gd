class_name DamagePipeline
extends RefCounted


static func compute_stage_b(stage_index_k: int) -> float:
	return Config.STAT_BASE_COEFF * pow(Config.STAT_STAGE_EXP, float(stage_index_k - 1))


static func compute_hp(base_b: float, share_a: float) -> int:
	return maxi(1, int(round(Config.STAT_HP_MULT * base_b * share_a)))


static func compute_atk(base_b: float, share_b: float) -> int:
	return maxi(1, int(round(Config.STAT_ATK_MULT * base_b * share_b)))


static func compute_def(base_b: float, share_c: float) -> int:
	return maxi(0, int(round(Config.STAT_DEF_MULT * base_b * share_c)))


static func compute_qi_regen(share_d: float) -> int:
	return Config.QI_REGEN_BASE + int(floor(Config.QI_REGEN_D_SCALE * (share_d - Config.QI_REGEN_D_BASE) + 0.5))


static func compute_max_qi(realm_one_based: int) -> int:
	return Config.MAX_QI_BASE + realm_one_based


static func defense_reduction(target_def: int, target_base_b: float) -> float:
	var denominator: float = float(target_def) + Config.DR_DENOM_B_MULT * target_base_b
	return float(target_def) / denominator if denominator > 0.0 else 0.0


static func calculate_damage(
	power: float,
	attacker_atk: int,
	buffs: float,
	target_def: int,
	target_base_b: float,
	target_max_hp: int,
	target_shield: int,
	target_hp: int
) -> Dictionary:
	var raw: float = power * float(attacker_atk) * clampf(1.0 + buffs, Config.BUFF_CLAMP_MIN, Config.BUFF_CLAMP_MAX)
	var dr: float = minf(Config.DR_CAP, defense_reduction(target_def, target_base_b))
	var after_dr: float = raw * (1.0 - dr)
	var cap: float = Config.PER_CARD_HP_CAP_RATIO * float(target_max_hp)
	var capped: float = minf(after_dr, cap)
	var final_damage: int = int(round(capped))
	if power > 0.0 and final_damage < 1:
		final_damage = 1
	var absorbed: int = mini(target_shield, final_damage)
	var hp_damage: int = final_damage - absorbed
	var new_shield: int = target_shield - absorbed
	var new_hp: int = maxi(0, target_hp - hp_damage)
	return {
		"raw": raw,
		"dr": dr,
		"final_damage": final_damage,
		"absorbed": absorbed,
		"hp_damage": hp_damage,
		"new_shield": new_shield,
		"new_hp": new_hp,
	}
