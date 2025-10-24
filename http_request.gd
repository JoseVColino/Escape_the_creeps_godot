extends HTTPRequest

signal leaderboard_received(data)
signal score_submitted(data)
var current_request = ""
var api_root = "https://leaderboardpostgreapi-production-65c5.up.railway.app"
var can_call_get = true


func submit_score(name:String,score: int):
	var url = "%s/submit_score/?player_name=%s&score=%d" % [api_root, name.uri_encode(), score]
	current_request = 'post_score'
	var error = request(url,[],HTTPClient.METHOD_POST)
	if error != OK:
		print('RequestError: ', error)

func get_leaderboard():
	if can_call_get:
		current_request = 'get_leaderboard'
		var url = "%s/leaderboard/?limit=10" % [api_root]
		var error = request(url,[], HTTPClient.METHOD_GET)
		if error != OK:
			print('RequestError: ', error)
		can_call_get = false

func _on_request_completed(result, response_code, headers, body):
	
	var text = body.get_string_from_utf8()
	var json = JSON.new()
	json.parse(text)
	var data = json.data
	
	if response_code == 400:
		print("Bad request:", text)
		return

	match current_request:
		"get_leaderboard":
			leaderboard_received.emit(data)
		"post_score":
			score_submitted.emit(data)
		_:
			print("Unknown request")
			
	current_request = ""


func _on_get_timer_timeout() -> void:
	can_call_get = true
