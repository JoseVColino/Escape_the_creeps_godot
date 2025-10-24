extends CanvasLayer
signal start_game 
signal leaderboard_request

func _ready() -> void:
	$FocusModeTSButton.modulate = Color(1,1,1, 0.4)

func show_message(text):
	$Message.text = text
	$Message.show()
	$MessageTimer.start()

func show_game_over():
	show_message("Game Over")
	$HighScoreLabel.show()
	
	await $MessageTimer.timeout
	
	$Message.text = "Escape the Creeps!"
	$Message.show()
	$NameLeaderboard.show()
	
	await get_tree().create_timer(1.0).timeout
	$LeaderboardButton.show()
	$StartButton.show()
	
func update_score(score):
	$ScoreLabel.text = str(score)
	
func update_high_score(highscore):
	$HighScoreLabel.text = 'High Score: ' + str(highscore)


func _on_start_button_pressed() -> void:
	$StartButton.hide()
	$NameLeaderboard.hide()
	$LeaderboardButton.hide()
	start_game.emit()


func _on_message_timer_timeout() -> void:
	$Message.hide()


func _on_back_leaderboard_button_pressed() -> void:
	$LeaderboardContainer.hide()
	$BackLeaderboardButton.hide()
	$StartButton.show()
	$HighScoreLabel.show()
	$Message.show()
	$ScoreLabel.show()
	$NameLeaderboard.show()
	$LeaderboardButton.show()


func _on_leaderboard_button_pressed() -> void:
	$StartButton.hide()
	$HighScoreLabel.hide()
	$Message.hide()
	$ScoreLabel.hide()
	$NameLeaderboard.hide()
	$LeaderboardButton.hide()
	$LeaderboardContainer.show()
	$BackLeaderboardButton.show()
	leaderboard_request.emit()
	

func _on_focus_mode_ts_button_pressed() -> void:
	$FocusModeTSButton.modulate = Color(0.8,0.8,0.8, 0.4)

func _on_focus_mode_ts_button_released() -> void:
	$FocusModeTSButton.modulate = Color(1,1,1, 0.4)
