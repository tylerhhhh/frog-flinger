class_name ItemData
extends Resource

@export var item_name : String
@export var description : String
@export var icon : Texture2D
@export var price : int

@export var effects : Array[ItemEffect] = []
@export var actions : Array[ItemActionData] = []
