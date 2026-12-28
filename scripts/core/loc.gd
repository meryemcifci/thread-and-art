class_name Loc
extends RefCounted

## Lightweight offline TR / EN localization helper for THREAD & ART.

static var lang: String = "tr"

const STRINGS := {
	"tr": {
		"loading": "Yükleniyor...",
		"subtitle": "Örgü & Sanat Bulmacası",
		"level_n": "Seviye %d",
		"tutorial_short": "Eğitim",
		"settings": "Ayarlar",
		"sound": "Ses",
		"music": "Müzik",
		"vibration": "Titreşim",
		"language_btn": "Dil",
		"home": "Ana Sayfa",
		"retry": "Tekrar Dene",
		"confirm_title": "Emin misin?",
		"confirm_body": "Bu işlemden sonra 1 canın gidecek.\nDevam etmek istiyor musun?",
		"cancel": "Vazgeç",
		"yes_lose_life": "Evet (-1 Can)",
		"play": "OYNA",
		"tab_quests": "Görevler",
		"tab_home": "Ana Sayfa",
		"tab_collections": "Koleksiyon",
		"quests_title": "Görevler & Coin Ödülleri",
		"collections_title": "Sanat Koleksiyonları & Bölümler",
		"home_sub": "Örgü tablolarını çöz, sanat koleksiyonunu büyüt!",
		"great": "Harika!",
		"claim_next": "+%d Coin Al & Devam Et",
		"claim_home": "+%d Coin Al & Ana Sayfa",
		"replay": "Tekrar Oyna",
		"game_over_title": "İplikler Düğümlendi!",
		"game_over_reason": "Canların bitti!",
		"game_over_tip": "İpucu: Halının alt kenarındaki açık renkleri önce seç ve 3 yuvayı dengeli kullan.",
		"restart_level": "Seviyeyi Yeniden Başlat",
		"merge_title": "Eğitim",
		"merge_desc": "Üç normal makarayı bir gelişmiş makarada birleştir.\nGelişmiş makaralar 2 kat hızlı sarar!",
		"confirm_ok": "Onayla",
		"tap_hint": "Dokun!",
		"toast_start": "Ön sıradaki bir makaraya dokun, alt ilmekleri çöz!",
		"toast_retry": "Seviye yeniden başlatıldı (-1 can).",
		"gallery_unlocked": "Galeri Açıldı: %s",
		"progress_fmt": "İlerleme: %d / %d",
		"claimed": "Alındı ✓",
		"claim_reward": "+%d Coin Al",
		"play_btn": "Oyna",
		"locked_fmt": "Kilitli — Açmak için %d bölüm tamamla (%d/%d)",
		"extra_slot_bought": "Anahtarla yeni yuva açıldı! (%d yuva)",
		"special_challenges_title": "Özel Zorluk Modları",
		"special_challenges_sub": "Ekstra kurallı usta meydan okumaları · Yüksek Coin ödülü!",
		"challenge_short": "Özel Zorluk",
		"moves_left_fmt": "Kalan Hamle: %d"
	},
	"en": {
		"loading": "Loading...",
		"subtitle": "Knitted Art Puzzle",
		"level_n": "Level %d",
		"tutorial_short": "Tutorial",
		"settings": "Settings",
		"sound": "Sound",
		"music": "Music",
		"vibration": "Vibration",
		"language_btn": "Language",
		"home": "Home",
		"retry": "Retry",
		"confirm_title": "Are you sure?",
		"confirm_body": "You will lose 1 life.\nDo you want to continue?",
		"cancel": "Cancel",
		"yes_lose_life": "Yes (-1 Life)",
		"play": "PLAY",
		"tab_quests": "Quests",
		"tab_home": "Home",
		"tab_collections": "Gallery",
		"quests_title": "Quests & Coin Rewards",
		"collections_title": "Art Collections & Levels",
		"home_sub": "Unravel knitted art and grow your gallery!",
		"great": "Awesome!",
		"claim_next": "Claim +%d Coins & Next",
		"claim_home": "Claim +%d Coins & Home",
		"replay": "Replay",
		"game_over_title": "Tangled Up!",
		"game_over_reason": "You ran out of lives!",
		"game_over_tip": "Tip: Pick colors exposed at the bottom edge first and balance your 3 slots.",
		"restart_level": "Restart Level",
		"merge_title": "Tutorial",
		"merge_desc": "Combine three normal spools into one upgraded spool.\nUpgraded spools wind 2x faster!",
		"confirm_ok": "Got it",
		"tap_hint": "Tap!",
		"toast_start": "Tap a front spool to unravel matching bottom stitches!",
		"toast_retry": "Level restarted (-1 life).",
		"gallery_unlocked": "Gallery Unlocked: %s",
		"progress_fmt": "Progress: %d / %d",
		"claimed": "Claimed ✓",
		"claim_reward": "Claim +%d",
		"play_btn": "Play",
		"locked_fmt": "Locked — Complete %d levels to unlock (%d/%d)",
		"extra_slot_bought": "Extra slot unlocked with key! (%d slots)",
		"special_challenges_title": "Special Challenge Modes",
		"special_challenges_sub": "Master puzzles with extra rules · High Coin rewards!",
		"challenge_short": "Challenge",
		"moves_left_fmt": "Moves Left: %d"
	}
}


static func set_lang(new_lang: String) -> void:
	lang = "en" if new_lang == "en" else "tr"


static func t(key: String) -> String:
	var table: Dictionary = STRINGS.get(lang, STRINGS["tr"])
	return String(table.get(key, key))
