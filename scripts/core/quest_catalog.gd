class_name QuestCatalog
extends RefCounted

## Progressive multi-tier quest catalog for THREAD & ART.
## As the player completes and claims quests, higher-tier quests automatically unlock!
## Also tracks newly completed quests for in-game top slide-down notifications.

const CHAINS := [
	{
		"chain_id": "coins",
		"badge_tr": "HAZİNE",
		"badge_en": "TREASURE",
		"accent": Color("#F2A829"),
		"min_levels": 0,
		"tiers": [
			{"id": "q_coins_25", "title_tr": "İlk 25 Coin Kazan", "title_en": "Earn 25 Coins", "icon": "coins_small", "type": "coins", "target": 25, "reward": 15},
			{"id": "q_coins_50", "title_tr": "Toplam 50 Coin Kazan", "title_en": "Earn 50 Coins", "icon": "coins_big", "type": "coins", "target": 50, "reward": 25},
			{"id": "q_coins_150", "title_tr": "150 Coin Biriktir", "title_en": "Earn 150 Coins", "icon": "coins_big", "type": "coins", "target": 150, "reward": 45},
			{"id": "q_coins_400", "title_tr": "400 Coin Hazine Avcısı", "title_en": "Earn 400 Coins", "icon": "coins_big", "type": "coins", "target": 400, "reward": 80},
			{"id": "q_coins_1000", "title_tr": "1000 Coin Altın Ustası", "title_en": "Earn 1000 Coins", "icon": "coins_big", "type": "coins", "target": 1000, "reward": 150}
		]
	},
	{
		"chain_id": "levels",
		"badge_tr": "SANATÇI",
		"badge_en": "ARTIST",
		"accent": Color("#4E94D4"),
		"min_levels": 0,
		"tiers": [
			{"id": "q_levels_1", "title_tr": "1 Örgü Tablo Tamamla", "title_en": "Complete 1 Artwork", "icon": "framed_cat", "type": "levels", "target": 1, "reward": 20},
			{"id": "q_levels_3", "title_tr": "3 Farklı Tablo Tamamla", "title_en": "Complete 3 Artworks", "icon": "canvases", "type": "levels", "target": 3, "reward": 50},
			{"id": "q_levels_6", "title_tr": "6 Tablo · İlk Koleksiyon", "title_en": "Complete 6 Artworks", "icon": "canvases", "type": "levels", "target": 6, "reward": 85},
			{"id": "q_levels_12", "title_tr": "12 Tablo · Galeri Küratörü", "title_en": "Complete 12 Artworks", "icon": "canvases", "type": "levels", "target": 12, "reward": 120},
			{"id": "q_levels_18", "title_tr": "18 Tablo · Usta Dokumacı", "title_en": "Complete 18 Artworks", "icon": "canvases", "type": "levels", "target": 18, "reward": 160},
			{"id": "q_levels_24", "title_tr": "24 Tablo · Efsane Sanatçı", "title_en": "Complete All 24 Artworks", "icon": "canvases", "type": "levels", "target": 24, "reward": 250}
		]
	},
	{
		"chain_id": "merges",
		"badge_tr": "BİRLEŞTİR",
		"badge_en": "MERGE",
		"accent": Color("#9B6BD6"),
		"min_levels": 0,
		"tiers": [
			{"id": "q_merge_1", "title_tr": "3 Makarayı Birleştir", "title_en": "Merge 3 Yarn Spools", "icon": "spools", "type": "merges", "target": 1, "reward": 30},
			{"id": "q_merge_3", "title_tr": "3 Kez Süper Makara Yap", "title_en": "Perform 3 Spool Merges", "icon": "spools", "type": "merges", "target": 3, "reward": 55},
			{"id": "q_merge_8", "title_tr": "8 Kez Birleştirme Ustası", "title_en": "Perform 8 Spool Merges", "icon": "spools", "type": "merges", "target": 8, "reward": 95}
		]
	},
	{
		"chain_id": "stars",
		"badge_tr": "YILDIZ",
		"badge_en": "STARS",
		"accent": Color("#E88D2A"),
		"min_levels": 0,
		"tiers": [
			{"id": "q_stars_6", "title_tr": "6 Yıldız Topla", "title_en": "Collect 6 Stars", "icon": "coins_small", "type": "stars", "target": 6, "reward": 35},
			{"id": "q_stars_18", "title_tr": "18 Yıldız Parıltısı", "title_en": "Collect 18 Stars", "icon": "coins_big", "type": "stars", "target": 18, "reward": 75},
			{"id": "q_stars_45", "title_tr": "45 Yıldız Koleksiyoncusu", "title_en": "Collect 45 Stars", "icon": "coins_big", "type": "stars", "target": 45, "reward": 140}
		]
	},
	{
		"chain_id": "challenges",
		"badge_tr": "MEYDAN OKUMA",
		"badge_en": "CHALLENGE",
		"accent": Color("#D9483B"),
		"min_levels": 1,
		"tiers": [
			{"id": "q_challenge_1", "title_tr": "1 Özel Zorluk Tamamla", "title_en": "Beat 1 Special Challenge", "icon": "framed_cat", "type": "challenges", "target": 1, "reward": 60},
			{"id": "q_challenge_3", "title_tr": "3 Özel Zorluk Tamamla", "title_en": "Beat 3 Special Challenges", "icon": "framed_cat", "type": "challenges", "target": 3, "reward": 120},
			{"id": "q_challenge_5", "title_tr": "Tüm Özel Zorlukları Yen", "title_en": "Beat All 5 Challenges", "icon": "canvases", "type": "challenges", "target": 5, "reward": 200}
		]
	}
]


static func get_progress_value(save: SaveManager, q_type: String) -> int:
	if save == null:
		return 0
	match q_type:
		"coins":
			return save.get_total_coins_earned()
		"levels":
			return save.get_completed_level_count()
		"merges":
			return save.get_merges_done()
		"stars":
			return save.get_total_stars()
		"challenges":
			return save.get_completed_challenge_count()
	return 0


static func get_visible_quests(save: SaveManager) -> Array[Dictionary]:
	## Returns the active (unclaimed) tier from each unlocked chain, plus completed final tiers.
	## Sorted so claimable ("AL!") quests always surface at the top!
	var out: Array[Dictionary] = []
	var lvls := save.get_completed_level_count() if save != null else 0
	for chain in CHAINS:
		if lvls < int(chain.get("min_levels", 0)):
			continue
		var tiers: Array = chain["tiers"]
		var chosen_idx := tiers.size() - 1
		for ti in range(tiers.size()):
			var qid := String(tiers[ti]["id"])
			if save == null or not save.is_quest_claimed(qid):
				chosen_idx = ti
				break
		var q: Dictionary = tiers[chosen_idx].duplicate(true)
		q["chain_badge_tr"] = chain["badge_tr"]
		q["chain_badge_en"] = chain["badge_en"]
		q["accent"] = chain["accent"]
		q["tier_num"] = chosen_idx + 1
		q["tier_total"] = tiers.size()
		var cur := get_progress_value(save, String(q["type"]))
		var tgt := int(q["target"])
		var claimed := save.is_quest_claimed(String(q["id"])) if save != null else false
		q["current"] = cur
		q["claimed"] = claimed
		q["ready"] = (cur >= tgt and not claimed)
		out.append(q)

	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var sa := (0 if bool(a["ready"]) else (2 if bool(a["claimed"]) else 1))
		var sb := (0 if bool(b["ready"]) else (2 if bool(b["claimed"]) else 1))
		return sa < sb
	)
	return out


static func get_summary(save: SaveManager) -> Dictionary:
	var total := 0
	var claimed := 0
	var ready := 0
	for chain in CHAINS:
		for t in chain["tiers"]:
			total += 1
			var qid := String(t["id"])
			if save != null and save.is_quest_claimed(qid):
				claimed += 1
			elif save != null and get_progress_value(save, String(t["type"])) >= int(t["target"]):
				ready += 1
	return {"total": total, "claimed": claimed, "ready": ready}


static func pop_newly_completed_quests(save: SaveManager) -> Array[Dictionary]:
	## Checks all currently active quests; returns any that just reached target and haven't been toasted yet!
	if save == null:
		return []
	var notified: Array = save.data.get("notified_quests", [])
	var newly_done: Array[Dictionary] = []
	for q in get_visible_quests(save):
		var qid := String(q["id"])
		if bool(q["ready"]) and not notified.has(qid):
			notified.append(qid)
			newly_done.append(q)
	if not newly_done.is_empty():
		save.data["notified_quests"] = notified
		save.save_to_disk()
	return newly_done
