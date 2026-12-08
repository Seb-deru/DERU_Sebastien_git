class_name Kana
extends Resource

enum KANA_TYPE {HIRAGANA, KATAKANA, KANJI}

@export var kana: String
@export var romaji: String
@export var type: KANA_TYPE = KANA_TYPE.HIRAGANA
@export var score: int = 1
