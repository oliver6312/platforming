class_name TargetedEffect extends Resource

@export var target_self: bool
@export var area_of_effect: bool

@export var terrain_element_requirement: MonsterElement.Element
@export var target_condition_requirement: ConditionResource
@export var doer_condition_requirement: ConditionResource


func _do(doer: Monster, target: Monster, source: Object, battle_state: BattleState, crit: bool):
	return
