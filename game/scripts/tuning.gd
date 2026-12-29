class_name Tuning
extends Resource
## Tous les réglages de sensation du jeu. Fichier à modifier : res://data/tuning.tres

@export_group("Lancer")
## Vitesse du doigt (px/s) sous laquelle l'objet revient dans la main.
@export_range(100, 1500, 10) var swipe_min_speed := 450.0
## Vitesse du doigt (px/s) qui donne la puissance maximale. Plus bas : lancer plus facile.
@export_range(1500, 9000, 50) var swipe_max_speed := 4200.0
## Durée du geste prise en compte avant le relâcher (s).
@export_range(0.03, 0.25, 0.01) var swipe_window := 0.1
## Angle maximal par rapport à la verticale (degrés).
@export_range(20, 80, 1) var max_angle := 65.0
## Temps de vol à puissance nulle (s).
@export_range(0.2, 1.2, 0.01) var flight_time_slow := 0.55
## Temps de vol à puissance maximale (s).
@export_range(0.1, 0.8, 0.01) var flight_time_fast := 0.28
## Hauteur de la cloche (px).
@export_range(0, 500, 5) var arc_height := 130.0
## Attente avant l'objet suivant (s).
@export_range(0.0, 1.0, 0.01) var reload_time := 0.12
## Marge de tolérance autour de la cible (px).
@export_range(0, 120, 1) var hit_tolerance := 42.0

@export_group("Impact")
## Arrêt sur image (s).
@export_range(0.0, 0.2, 0.005) var hit_stop := 0.055
## Amplitude du tremblement (px).
@export_range(0, 60, 1) var shake_strength := 14.0
@export_range(0.05, 0.8, 0.01) var shake_time := 0.22
## Recul du personnage touché (px), multiplié par la masse de l'objet.
@export_range(0, 200, 1) var knockback := 46.0

@export_group("Score et combo")
@export_range(10, 1000, 10) var body_points := 100
@export_range(10, 2000, 10) var head_points := 200
@export_range(0, 5000, 50) var bomb_points := 1000
## Touches d'affilée qui déclenchent la bombe de farine.
@export_range(2, 30, 1) var combo_max := 7

@export_group("Répliques")
## Délai minimal entre deux répliques (s).
@export_range(0.0, 8.0, 0.1) var line_delay := 2.0
@export_range(0.5, 6.0, 0.1) var bubble_time := 2.4

@export_group("Manche")
@export_range(5, 180, 1) var round_time := 45.0
## Touches avant que le personnage devienne furieux.
@export_range(1, 20, 1) var hits_to_anger := 3
