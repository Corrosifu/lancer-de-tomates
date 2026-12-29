class_name CharacterData
extends Resource
## Un personnage. Toutes ses images partagent un canevas de 440 x 760, pieds en bas au centre.

enum Move { BACK_AND_FORTH, RANDOM }
enum Gag { NONE, DROP_ACCESSORY, VANISH_IN_CLOUD }

@export var id: StringName
@export var display_name: String

@export_group("Visuel")
@export var body: Texture2D
@export var face_neutral: Texture2D
@export var face_hit: Texture2D
@export var face_angry: Texture2D
@export var accessory: Texture2D
## Pancarte posée devant le personnage, vide pour aucune.
@export var sign_text := ""

@export_group("Zones", "zone_")
## Rectangles relatifs aux pieds du personnage.
@export var zone_head := Rect2(-95, -690, 190, 200)
@export var zone_body := Rect2(-140, -490, 280, 450)

@export_group("Mouvement")
@export var move := Move.BACK_AND_FORTH
@export_range(0, 1500, 10) var speed := 250.0
## Arrêt à chaque extrémité (s).
@export_range(0.0, 3.0, 0.05) var pause := 0.0
## Sautillement en marchant (px).
@export_range(0, 60, 1) var bounce := 12.0
## Regarde toujours du côté opposé à l'objet que tient le joueur.
@export var looks_away := false

@export_group("Gag")
@export var gag := Gag.NONE
## Identifiant de l'objet qui déclenche le gag.
@export var gag_object: StringName
