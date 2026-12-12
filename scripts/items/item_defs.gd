class_name ItemDefs
extends RefCounted
## Item-Definitionen und Balancing-Werte (ADR 0004).

const APPLE := "apple"
const GOLD := "gold"
const CHILI := "chili"
const ICE := "ice"
const SCISSORS := "scissors"
const MAGNET := "magnet"
const GHOST := "ghost"
const BOMB := "bomb"

## Schaltbare Sonder-Items (der Apfel ist immer aktiv).
const SPECIALS: Array[String] = [GOLD, CHILI, ICE, SCISSORS, MAGNET, GHOST, BOMB]

## weight: Spawn-Gewicht, lifetime: Sekunden auf dem Feld, effect: Effektdauer in Sekunden
const DATA := {
	GOLD: {"weight": 3, "lifetime": 5.0},
	CHILI: {"weight": 2, "lifetime": 8.0, "effect": 5.0},
	ICE: {"weight": 2, "lifetime": 8.0, "effect": 5.0},
	SCISSORS: {"weight": 2, "lifetime": 8.0},
	MAGNET: {"weight": 2, "lifetime": 8.0, "effect": 8.0},
	GHOST: {"weight": 2, "lifetime": 8.0, "effect": 5.0},
	BOMB: {"weight": 3, "lifetime": 10.0},
}

## Items mit zeitlich begrenzter Wirkung (werden im HUD angezeigt)
const EFFECTS: Array[String] = [CHILI, ICE, MAGNET, GHOST]

const SPAWN_DELAY_MIN := 4.0
const SPAWN_DELAY_MAX := 9.0
const MAX_SPECIALS := 2
const MAGNET_RADIUS := 5
const GOLD_POINTS := 5
const SCISSORS_CUT := 3
const BOMB_CUT := 2
const BOMB_PENALTY := 3
const MIN_LENGTH := 3
const CHILI_SPEED := 0.6
const ICE_SPEED := 1.6


static func lifetime(type: String) -> float:
	return float(DATA.get(type, {}).get("lifetime", 0.0))


static func effect_duration(type: String) -> float:
	return float(DATA.get(type, {}).get("effect", 0.0))


static func name_key(type: String) -> String:
	return "ITEM_" + type.to_upper()


static func desc_key(type: String) -> String:
	return "ITEM_" + type.to_upper() + "_DESC"
