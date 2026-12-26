class_name WishEngine
extends RefCounted
## Pure-logic engine for gentle "Mountain Wish Letters" (山间来信).
## No timers, no failure penalty — max 1 active letter at a time, triggered gently
## every few tile placements during Zen mode or after clearing a chapter.

const WISH_INTERVAL := 5

const TEMPLATES := [
	{
		"id": "wish_irrigate",
		"resident_id": "res_villager_basket",
		"metric": "irrigated_farms",
		"delta": 1,
		"title": "阿禾来信 · 想再引一畦清泉",
		"body": "「村东头的麦子长得真精神！要是能再让 1 块农田挨着溪水或荷塘灌溉，收成一定会更饱满呢。」",
		"reward": {"grain": 5, "bamboo": 2},
	},
	{
		"id": "wish_road",
		"resident_id": "res_traveler",
		"metric": "road_links",
		"delta": 1,
		"title": "远风来信 · 铺一段散步石路",
		"body": "「风这么轻，沿着青石板慢慢走最舒服啦。方便的话，再连通 1 段村落石路怎么样？」",
		"reward": {"bamboo": 4, "grain": 3},
	},
	{
		"id": "wish_scenic",
		"resident_id": "res_cat_orange",
		"metric": "scenic_homes",
		"delta": 1,
		"title": "团子留言 · 想找新屋檐打盹",
		"body": "「呼噜……花海和果林旁边晒太阳真暖和呀。再筑 1 处宜居风景宅，我以后轮流去睡午觉！」",
		"reward": {"tea": 5, "grain": 2},
	},
	{
		"id": "wish_harmony",
		"resident_id": "res_villager_tea",
		"metric": "harmony",
		"delta": 12,
		"title": "柳姨来信 · 添些暖意与茶香",
		"body": "「新泡好的茶还冒着热气。慢慢扩建村子，让和煦度再增长 12 点，大伙儿便来茶寮聚一聚。」",
		"reward": {"tea": 6, "bamboo": 3},
	},
	{
		"id": "wish_expand",
		"resident_id": "res_egret",
		"metric": "tile_count",
		"delta": 3,
		"title": "霜羽来信 · 往山坡外再展画卷",
		"body": "「飞高一点看，风息村越来越像一幅画了。不急，慢慢再添 3 块新地砖就好。」",
		"reward": {"grain": 4, "tea": 4, "bamboo": 4},
	},
]


static func maybe_create_wish(metrics: Dictionary, unlocked_residents: Array[String], tile_count_at_trigger: int) -> Dictionary:
	var pool: Array[Dictionary] = []
	for t in TEMPLATES:
		if unlocked_residents.has(String(t["resident_id"])):
			pool.append(t)
	if pool.is_empty():
		pool = [TEMPLATES[0], TEMPLATES[1], TEMPLATES[3], TEMPLATES[4]]

	var tmpl: Dictionary = pool[tile_count_at_trigger % pool.size()]
	var metric := String(tmpl["metric"])
	var base_val := int(metrics.get(metric, 0))
	return {
		"id": String(tmpl["id"]),
		"resident_id": String(tmpl["resident_id"]),
		"metric": metric,
		"baseline": base_val,
		"target_delta": int(tmpl["delta"]),
		"title": String(tmpl["title"]),
		"body": String(tmpl["body"]),
		"reward": (tmpl["reward"] as Dictionary).duplicate(true),
		"done": false,
		"current_delta": 0,
	}


static func refresh_wish(wish: Dictionary, metrics: Dictionary) -> Dictionary:
	if wish.is_empty():
		return wish
	var out := wish.duplicate(true)
	var metric := String(out.get("metric", "harmony"))
	var baseline := int(out.get("baseline", 0))
	var target_delta := int(out.get("target_delta", 1))
	var cur := maxi(0, int(metrics.get(metric, 0)) - baseline)
	out["current_delta"] = mini(cur, target_delta)
	out["done"] = cur >= target_delta
	return out


static func format_reward_text(reward: Dictionary) -> String:
	var labels := {"grain": "稻穗", "tea": "茶香", "bamboo": "竹木"}
	var parts: Array[String] = []
	for k in ["grain", "tea", "bamboo"]:
		var amt := int(reward.get(k, 0))
		if amt > 0:
			parts.append("%s +%d" % [String(labels[k]), amt])
	return " · ".join(parts)
