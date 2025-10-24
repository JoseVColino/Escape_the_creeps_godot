extends Node

@export var mob_scene: PackedScene
var score
var high_score = 0
var font = preload("res://fonts/Xolonium-Regular.ttf")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$HTTPRequest.get_leaderboard()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func game_over() -> void:
	high_score = max(high_score, score)
	if $HUD/NameLeaderboard.text != '':
		$HTTPRequest.submit_score($HUD/NameLeaderboard.text, score)

	$ScoreTimer.stop()
	$MobTimer.stop()
	$HUD.update_high_score(high_score)
	$HUD.show_game_over()
	$Music.stop()
	$DeathSound.play()
	
func game_start()->void:
	score = 0
	$Player.start($StartPosition.position)
	$StartTimer.start()
	$HUD.update_score(score)
	$HUD.show_message("Get Ready")
	$HUD/HighScoreLabel.hide()
	$Music.play()
	get_tree().call_group("mobs", "queue_free")


func _on_mob_timer_timeout() -> void:
	var mob = mob_scene.instantiate()
	
	var mob_spawn_location = $MobPath/MobSpawnLocation
	mob_spawn_location.progress_ratio = randf()
	
	mob.position = mob_spawn_location.position
	
	var direction = mob_spawn_location.rotation + PI / 2
	
	direction += randf_range(-PI / 4, PI / 4)
	mob.rotation = direction
	
	var velocity = Vector2(randf_range(150.0, 250.0), 0)
	mob.linear_velocity = velocity.rotated(direction)

	add_child(mob)

func _on_score_timer_timeout() -> void:
	score +=1
	$HUD.update_score(score)


func _on_start_timer_timeout() -> void:
	$MobTimer.start()
	$ScoreTimer.start()


func _on_http_request_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	if response_code != 200:
		print('Error on request: ', response_code)
	
	var text = body.get_string_from_utf8()
	print(text)


func _on_hud_leaderboard_request() -> void:
	$HTTPRequest.get_leaderboard()


func _on_http_request_leaderboard_received(data) -> void:
	print("Got leaderboard data:", data)
	
	update_leaderboard_display(data)

func update_leaderboard_display(data):
	for child in $HUD/LeaderboardContainer.get_children():
		child.queue_free()
		
	for entry in data:
		var name = entry.get('player_name')
		var score = entry.get('player_score')
		
		var label = Label.new()
		label.text = "%s Score: %d" % [name, score]
		label.add_theme_font_override("font", font)
		label.add_theme_font_size_override("font_size", 24)
		$HUD/LeaderboardContainer.add_child(label)

func _on_http_request_score_submitted(data) -> void:
	print("Score submission result:", data)
