class_name TianxuCast
extends RefCounted

# Display names are story content; asset keys remain stable across renamed saves.
const DEFAULT_PLAYER_NAME: String = "Shen Yu"
const SCHOOLS: Dictionary = {
	"blade": ["Han Shouyi", "gu_han", "Ren Tiesong", "hu_kang"],
	"spear": ["Luo Chengyuan", "long_wei", "Cao Wenjin", "wen_rui"],
	"sword": ["Bai Qinglan", "lin_yue", "Tang Mingxia", "qiu_lan"],
	"fist": ["He Zhenyue", "shi_gang", "Xu Dingshi", "brother_tie"],
	"palm": ["Su Jinghe", "yun_shu", "Ji Suyue", "sister_bai"],
	"finger": ["Ning Xuanji", "mo_zhen", "Ke Zhilan", "yin_jie"],
	"fire": ["Zhu Hongying", "chi_yan", "Meng Chixia", "hong_lian"],
	"water": ["Jiang Suyun", "shui_lan", "Yu Lianshuang", "lan_xi"],
	"thunder": ["Qin Zhaoting", "lei_ao", "Wei Zhaowu", "zhao_dian"],
	"wind": ["Song Yanshu", "feng_xiao", "Nie Qingfeng", "xiao_yu"],
	"earth": ["Yue Chongshan", "tu_hou", "Qiao Yunshan", "old_shan"],
	"wood": ["Tao Ruoheng", "mu_qing", "Zeng Chunhe", "gardener_lu"],
}
const SUPPORT_ART: Dictionary = {
	"Ruan Qinghe": "su_lanqing", "Deng An": "city_guard", "Ji Mengyi": "clinic_healer",
	"Xu Yunniang": "farmer", "Xu Xiaoman": "",
	"Kharuz, the Furnace Colossus": "skarn", "Nhalira, the Fangspine Matriarch": "queen_vell",
	"Nhalira": "queen_vell", "Fangspine Trial Guardian": "depth_bone_dragon",
	"Vezhar, Keeper of Borrowed Voices": "orrun", "Ravak, the Myriad Beast God": "ravak",
	"Ravak": "ravak", "Elder Cheng": "mentor", "Bandit Wei": "mentor", "Bandit Qiao": "mentor",
}
const LEGACY_NAMES: Dictionary = {
	"Gu Han": "Han Shouyi", "Hu Kang": "Ren Tiesong",
	"Long Wei": "Luo Chengyuan", "Wen Rui": "Cao Wenjin",
	"Lin Yue": "Bai Qinglan", "Qiu Lan": "Tang Mingxia",
	"Shi Gang": "He Zhenyue", "Brother Tie": "Xu Dingshi",
	"Yun Shu": "Su Jinghe", "Sister Bai": "Ji Suyue",
	"Mo Zhen": "Ning Xuanji", "Yin Jie": "Ke Zhilan",
	"Chi Yan": "Zhu Hongying", "Hong Lian": "Meng Chixia",
	"Shui Lan": "Jiang Suyun", "Lan Xi": "Yu Lianshuang",
	"Lei Ao": "Qin Zhaoting", "Zhao Dian": "Wei Zhaowu",
	"Feng Xiao": "Song Yanshu", "Xiao Yu": "Nie Qingfeng",
	"Tu Hou": "Yue Chongshan", "Old Shan": "Qiao Yunshan",
	"Mu Qing": "Tao Ruoheng", "Gardener Lu": "Zeng Chunhe",
	"Skarn the Cinder Colossus": "Kharuz, the Furnace Colossus",
	"Queen Vell of the Fangspine": "Nhalira, the Fangspine Matriarch",
	"Orrun the Archivist": "Vezhar, Keeper of Borrowed Voices",
	"Elder Shen": "Elder Cheng", "Bandit Han": "Bandit Wei", "Bandit Lin": "Bandit Qiao",
}


static func mentor_name(school: String) -> String:
	return str(SCHOOLS.get(school, SCHOOLS["sword"])[0])


static func mentor_asset(school: String) -> String:
	return str(SCHOOLS.get(school, SCHOOLS["sword"])[1])


static func instructor_name(school: String) -> String:
	return str(SCHOOLS.get(school, SCHOOLS["sword"])[2])


static func instructor_asset(school: String) -> String:
	return str(SCHOOLS.get(school, SCHOOLS["sword"])[3])


static func asset_for_name(display_name: String) -> String:
	var current_name: String = rename_legacy(display_name)
	for school: String in SCHOOLS:
		if current_name == mentor_name(school):
			return mentor_asset(school)
		if current_name == instructor_name(school):
			return instructor_asset(school)
	if SUPPORT_ART.has(current_name):
		return str(SUPPORT_ART[current_name])
	for chapter: Dictionary in ChapterStory.CHAPTERS:
		if current_name == str(chapter["boss_name"]):
			return str(chapter["boss_asset"])
	return ""


static func rename_legacy(value: String) -> String:
	var renamed: String = value
	for old_name: String in LEGACY_NAMES:
		renamed = renamed.replace(old_name, str(LEGACY_NAMES[old_name]))
	return renamed
