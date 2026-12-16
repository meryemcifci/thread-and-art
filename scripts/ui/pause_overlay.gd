class_name PauseOverlay
extends Control

## Pause overlay with Resume and Restart Level actions.

signal resume_requested()
signal restart_requested()

@onready var resume_button: Button = %ResumeButton
@onready var restart_button: Button = %RestartButton


func _ready() -> void:
	visible = false
	resume_button.pressed.connect(func() -> void: resume_requested.emit())
	restart_button.pressed.connect(func() -> void: restart_requested.emit())
