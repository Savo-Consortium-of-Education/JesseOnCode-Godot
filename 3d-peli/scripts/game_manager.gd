extends Node

@onready var score_label: Label = %ScoreLabel

@export var win_treshold = 0.5 # 50% blocks need to fall

var victory_reached = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	victory_reached = false
	
	
func _physics_process(delta: float) -> void:
	
	var blocks = get_tree().get_nodes_in_group("tower_blocks")
	var total_block_amount : float = blocks.size()
	
	var current_score: int = 0;
	
	
	# calculate fallen blocks
	var num_blocks_fallen : float = 0;
	for b in blocks:
		if b.has_fallen():
			num_blocks_fallen += 1
			current_score += b.score
	
	score_label.text = "Score: " + str(current_score)
	
	
	# end game if a set amount of blocks have fallen
	if num_blocks_fallen / total_block_amount > win_treshold:
		if victory_reached:
			return
		victory_reached = true
		print("VICTORY!")
