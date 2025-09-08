class_name Slot
extends Node2D

enum Size 
{ 
	SMALL = 1, #Start at 1 instead of 0 to use it in the formula of the slot dimension. (SquareDimension * Size)
	MEDIUM = 2, 
	LARGE = 3
}

@export var slot_id: int = 0
