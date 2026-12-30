class_name ProjectileData
extends Resource

## STUN : coup à la tête, reste collé au visage. SLAP : fait tourner. WASH : nettoie les taches et calme.
enum Effect { NONE, STUN, SLAP, WASH }

@export var id: StringName
@export var display_name: String
## 1 = normal. Un objet lourd demande un geste plus vif et repousse davantage.
@export_range(0.5, 2.0, 0.05) var mass := 1.0
## Rotation en vol (tours par seconde).
@export_range(-6.0, 6.0, 0.1) var spin := 1.5
@export var texture: Texture2D
@export var splat: Texture2D
@export var color := Color.WHITE
## Variantes du bruitage d'impact.
@export var sounds: Array[AudioStream] = []
## Bruits de BD affichés à l'impact.
@export var noises: Array[String] = []
@export var effect := Effect.NONE
