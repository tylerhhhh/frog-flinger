class_name State
extends Node

var machine: StateMachine
var character: CharacterBase

func enter() -> void: pass
func exit() -> void: pass
func process_update(delta:float): pass
func physics_update(delta:float): pass
func handle_input(event : InputEvent): pass
