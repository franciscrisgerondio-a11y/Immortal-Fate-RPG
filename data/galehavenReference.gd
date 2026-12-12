class_name GalehavenReference
extends RefCounted

# Native reference pixels. Keep the coordinate transform shared by artwork,
# doors, walkability, and the in-game anchor overlay.
const ART_BOUNDS := Rect2i(0, 8, 64, 48)
const SOURCE_WIDTH := 1448.0
const CELL := SOURCE_WIDTH / 64.0

const ROUTES: Array[Array] = [
	# Four avenues and the bypasses around the mansion.
	[2, [Vector2i(45, 553), Vector2i(1400, 553)]],
	[2, [Vector2i(727, 197), Vector2i(727, 1080)]],
	[1, [Vector2i(727, 77), Vector2i(585, 77), Vector2i(585, 153), Vector2i(619, 202), Vector2i(727, 211)]],
	[1, [Vector2i(727, 77), Vector2i(852, 77), Vector2i(852, 163), Vector2i(815, 205), Vector2i(727, 211)]],
	# North estate road, civic terrace, tower stairs.
	[1, [Vector2i(92, 222), Vector2i(532, 222), Vector2i(612, 218), Vector2i(727, 218)]],
	[1, [Vector2i(727, 221), Vector2i(907, 221), Vector2i(1348, 220)]],
	[0, [Vector2i(92, 220), Vector2i(85, 161), Vector2i(104, 84), Vector2i(584, 84)]],
	[0, [Vector2i(1348, 220), Vector2i(1370, 142), Vector2i(1317, 84), Vector2i(850, 84)]],
	[1, [Vector2i(87, 280), Vector2i(1352, 280)]],
	[0, [Vector2i(360, 225), Vector2i(360, 280)]],
	[0, [Vector2i(1086, 223), Vector2i(1086, 280)]],
	# Western caves, library, and arena.
	[0, [Vector2i(127, 324), Vector2i(193, 355), Vector2i(244, 393), Vector2i(245, 436)]],
	[0, [Vector2i(113, 407), Vector2i(165, 430), Vector2i(213, 480), Vector2i(236, 541)]],
	[0, [Vector2i(245, 436), Vector2i(225, 474), Vector2i(237, 539)]],
	[0, [Vector2i(321, 487), Vector2i(321, 551)]],
	[0, [Vector2i(448, 433), Vector2i(451, 457), Vector2i(399, 491), Vector2i(398, 548)]],
	[0, [Vector2i(452, 456), Vector2i(572, 447), Vector2i(635, 463), Vector2i(645, 520)]],
	[0, [Vector2i(546, 350), Vector2i(548, 447)]],
	# Eastern alchemy, formation, garden and stable courts.
	[0, [Vector2i(1034, 282), Vector2i(1053, 380), Vector2i(1002, 421), Vector2i(923, 421), Vector2i(923, 400)]],
	[0, [Vector2i(845, 403), Vector2i(851, 474), Vector2i(842, 553)]],
	[0, [Vector2i(951, 501), Vector2i(951, 548)]],
	[0, [Vector2i(1035, 484), Vector2i(1040, 550)]],
	[0, [Vector2i(1110, 282), Vector2i(1112, 377), Vector2i(1204, 381), Vector2i(1357, 382)]],
	[0, [Vector2i(1175, 542), Vector2i(1176, 422), Vector2i(1204, 381)]],
	[0, [Vector2i(1353, 381), Vector2i(1369, 470), Vector2i(1366, 551)]],
	[0, [Vector2i(1175, 423), Vector2i(1235, 423)]],
	[0, [Vector2i(1328, 550), Vector2i(1371, 553)]],
	# Market loops and shared residential frontages.
	[1, [Vector2i(309, 554), Vector2i(309, 686), Vector2i(108, 691), Vector2i(79, 730),
		Vector2i(77, 839), Vector2i(115, 909), Vector2i(577, 909), Vector2i(645, 871), Vector2i(727, 869)]],
	[0, [Vector2i(309, 686), Vector2i(562, 686), Vector2i(572, 804), Vector2i(577, 909)]],
	[1, [Vector2i(81, 799), Vector2i(569, 801)]],
	[0, [Vector2i(208, 695), Vector2i(205, 800), Vector2i(243, 861), Vector2i(243, 906)]],
	[0, [Vector2i(383, 688), Vector2i(383, 905)]],
	[0, [Vector2i(511, 686), Vector2i(513, 801)]],
	[0, [Vector2i(637, 677), Vector2i(661, 864), Vector2i(727, 849)]],
	[0, [Vector2i(727, 682), Vector2i(872, 680), Vector2i(885, 725), Vector2i(858, 843), Vector2i(728, 843)]],
	# Clinic, well and the dock walkways over water.
	[1, [Vector2i(1182, 554), Vector2i(1182, 654), Vector2i(1114, 699), Vector2i(1020, 721),
		Vector2i(939, 728), Vector2i(873, 709), Vector2i(726, 682)]],
	[0, [Vector2i(945, 727), Vector2i(940, 775), Vector2i(899, 833), Vector2i(869, 881), Vector2i(726, 900)]],
	[0, [Vector2i(930, 788), Vector2i(969, 785), Vector2i(1013, 794), Vector2i(1101, 837),
		Vector2i(1192, 788), Vector2i(1275, 791), Vector2i(1350, 753)]],
	[0, [Vector2i(1101, 837), Vector2i(1128, 875), Vector2i(1126, 914), Vector2i(993, 918), Vector2i(947, 879), Vector2i(913, 837)]],
]

# Each entry is the front door and a nearby point on its visible frontage.
# Story room indices come from the existing service catalog.
const DOORS: Dictionary = {
	"Noble Clan Mansion": [Vector2i(162, 132), Vector2i(160, 215)],
	"Ancestral Hall": [Vector2i(180, 203), Vector2i(180, 223)],
	"Hall of Laws and Punishments": [Vector2i(596, 263), Vector2i(596, 280)],
	"Command Tower": [Vector2i(968, 166), Vector2i(968, 222)],
	"Tribulation Tower": [Vector2i(484, 167), Vector2i(484, 222)],
	"Noble Clan Estate": [Vector2i(1263, 126), Vector2i(1285, 221)],
	"City Lord's Mansion": [Vector2i(726, 157), Vector2i(726, 212)],
	"Secluded Cultivation Caves": [Vector2i(128, 309), Vector2i(127, 325)],
	"Spirit Gathering Pavilion": [Vector2i(221, 461), Vector2i(213, 480)],
	"Pillar Hall": [Vector2i(339, 203), Vector2i(338, 224)],
	"School Hall": [Vector2i(859, 256), Vector2i(860, 280)],
	"Herb Gardens": [Vector2i(1171, 340), Vector2i(1172, 380)],
	"Spiritual Plantation": [Vector2i(1316, 356), Vector2i(1315, 382)],
	"Scripture and Dao Pavilion": [Vector2i(442, 404), Vector2i(445, 447)],
	"Meditation Hall": [Vector2i(539, 350), Vector2i(548, 411)],
	"Breakthrough Altar": [Vector2i(571, 433), Vector2i(574, 449)],
	"Alchemy House": [Vector2i(923, 387), Vector2i(923, 419)],
	"Pill Pavilion": [Vector2i(1048, 324), Vector2i(1053, 379)],
	"Alchemy Hall": [Vector2i(1054, 362), Vector2i(1053, 384)],
	"Sparring Ring": [Vector2i(322, 480), Vector2i(321, 550)],
	"Enlightenment Stone Forest": [Vector2i(465, 497), Vector2i(453, 548)],
	"Stele Garden": [Vector2i(509, 504), Vector2i(507, 547)],
	"Artifact Forging Pavilion": [Vector2i(1097, 478), Vector2i(1097, 551)],
	"Array and Formation Hall": [Vector2i(1025, 470), Vector2i(1040, 518)],
	"Spirit Beast Sanctuary": [Vector2i(1251, 476), Vector2i(1249, 548)],
	"Grand Auction House": [Vector2i(181, 659), Vector2i(180, 689)],
	"Myriad Treasures Hall": [Vector2i(353, 672), Vector2i(351, 688)],
	"Spirit Stone Exchange": [Vector2i(476, 670), Vector2i(479, 685)],
	"Clinic": [Vector2i(1020, 708), Vector2i(1020, 725)],
	"Spirit Vein Well": [Vector2i(984, 827), Vector2i(982, 789)],
	"Healing Pools": [Vector2i(1007, 888), Vector2i(1009, 915)],
	"General Shop": [Vector2i(127, 747), Vector2i(116, 789)],
	"Immortal Tavern": [Vector2i(147, 885), Vector2i(147, 910)],
	"Restaurant": [Vector2i(279, 880), Vector2i(280, 909)],
	"Talisman Guild": [Vector2i(948, 502), Vector2i(950, 542)],
	"Spirit Beast Stables": [Vector2i(1309, 466), Vector2i(1328, 550)],
	"Flying Boat Docks": [Vector2i(1252, 758), Vector2i(1252, 790)],
	"Spirit Teahouse": [Vector2i(374, 878), Vector2i(382, 908)],
	"Inn": [Vector2i(423, 769), Vector2i(425, 802)],
	"Bounty and Mercenary Hall": [Vector2i(501, 869), Vector2i(502, 907)],
	"House 7": [Vector2i(824, 716), Vector2i(871, 720)],
	"Dormitory East": [Vector2i(1060, 642), Vector2i(1060, 666)],
	"Sky Port": [Vector2i(1250, 796), Vector2i(1191, 790)],
	"Immortal Guesthouse": [Vector2i(252, 746), Vector2i(252, 799)],
	"Dormitory West": [Vector2i(414, 620), Vector2i(415, 682)],
	"House 1": [Vector2i(608, 731), Vector2i(659, 736)],
	"House 2": [Vector2i(608, 776), Vector2i(661, 777)],
	"House 3": [Vector2i(610, 840), Vector2i(662, 840)],
	"House 4": [Vector2i(826, 837), Vector2i(866, 846)],
	"House 5": [Vector2i(295, 772), Vector2i(295, 801)],
	"House 6": [Vector2i(484, 772), Vector2i(485, 800)],
	"House 8": [Vector2i(826, 775), Vector2i(881, 774)],
	"House 9": [Vector2i(932, 657), Vector2i(943, 722)],
	"Alchemist": [Vector2i(1234, 418), Vector2i(1204, 421)],
}


static func tile(pixel: Vector2i) -> Vector2i:
	return ART_BOUNDS.position + Vector2i(Vector2(pixel) / CELL)
