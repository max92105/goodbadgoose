class_name Effect
extends Resource

@export var trigger_type: TriggerType.Types = TriggerType.Types.ONCE
@export var effect_type: EffectType.Types = EffectType.Types.DAMAGE

@export var effect_component: Array[EffectComponent] = []
