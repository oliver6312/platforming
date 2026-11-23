extends Resource
class_name SpeciesResource

@export var name: String
@export var description: String
@export var starter_moves: Array[MoveResource]
@export var move_classes: Array[MoveGroupResource]
#@export var minimal_height: int
#@export var maximal_height: int
#@export var minimal_weight: int
#@export var maximal_weight: int

@export var base_max_hp: int = 40
@export var base_defense: int = 20
@export var base_speed: int = 20
@export var base_melee_damage: int = 20
@export var base_range_damage: int = 20

@export var element_one: MonsterElement.Element
@export var element_two: MonsterElement.Element

@export var image: Texture2D
