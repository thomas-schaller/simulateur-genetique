class_name TurnResult
extends RefCounted

var error: String = ""
var born: Array[int] = []
var died: Array[int] = []


func succeeded() -> bool:
	return error.is_empty()
