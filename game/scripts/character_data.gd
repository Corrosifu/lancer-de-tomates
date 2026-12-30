class_name CharacterData
extends Resource
## Un personnage. Toutes ses images partagent un canevas de 540 x 738, décrit dans art/make_svg.py.

enum Move { BACK_AND_FORTH, RANDOM }
enum Gag { NONE, DROP_ACCESSORY, VANISH_IN_CLOUD }
## REPEL : repousse les objets. DECOY : laisse un double en carton. SMOKE : fumée devant la scène.
enum Special { NONE, REPEL, DECOY, SMOKE }

@export var id: StringName
@export var display_name: String

@export_group("Visuel")
## Couche dessinée derrière le corps, vide si les bras font partie du corps.
@export var arms: Texture2D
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
## Bras levés : comptent comme le corps. Vide pour aucun.
@export var zone_arms := Rect2()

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

@export_group("Attaque spéciale")
## Lancée quand le personnage est furieux.
@export var special := Special.NONE
@export var special_name := ""
