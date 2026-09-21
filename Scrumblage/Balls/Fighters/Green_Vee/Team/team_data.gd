extends Node

var ballInfo = {
	"res://Balls/Fighters/Green_Vee/ball_green_vee.tscn":"GREEN_VEE",
}

var colorInfo = {
	"GREEN_VEE": Color("67ab76"),
}

var teamData = {
	["GREEN_VEE","VEE"]: {
		"team_name" : "CHROM IMMOLATION",
		"team_audio" : "res://Balls/Fighters/Green_Vee/Team/team_chromaticimmolation.wav",
		"lines": [
			{
				"line": "\"Nice fighting, stranger.\"",
				"color": "VEE"
			},
			{
				"line": "\"I could say the same to you, good lookin'.\"",
				"color": "GREEN_VEE"
			},
		]
	},
}

func _enter_tree() -> void:
	TeamDictionary.ballInfo.merge(ballInfo)
	TeamDictionary.colorInfo.merge(colorInfo)
	TeamDictionary.teamData.merge(teamData)
