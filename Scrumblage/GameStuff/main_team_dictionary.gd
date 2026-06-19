extends Node

# probably super messy, but hopefully it's less time consuming then before? - luggi
# with how its coded atm team names can be either all lower case or upper case
# this should probably become a global class so people can append to it like a custom status


var ballColors = {
	"AXOM" : Color("a65253"),
	"HONG" : Color("c82633ff"),
	"KORDELL" : Color("0261e7"),
	"OKINA" : Color("6ed59eff"),
	"JANE" : Color("b6725b"),
	"SOMNIA" : Color("7aaeff"),
	"THONG" : Color("97e3f6"),
	"VEE" : Color("ab679b"),
	"HIRO" : Color("cc2f49ff"),
	"BETA" : Color("619153"),
	"T7" : Color("75ff99"),
	"MR.POOTIS" : Color("980e1aff"),
	"HC8" : Color("878787"),
	"01":Color("6e967d"),
	"HYLA":Color("75ee84ff"),
	"PAPRIKA":Color("9a76bc"),
	"MANDALYN":Color("8f28c7")
}







var teamData = {
	["res://Balls/Fighters/Somnia/ball_somnia.tscn","res://Balls/Fighters/Jane/ball_jane.tscn"]: {
		"team_name" : "MS.SANDMEN",
		"team_audio" : "res://Balls/Teams/mssandmen_teamname.wav",
		"p1_text_color": ballColors["JANE"],
		"p2_text_color": ballColors["SOMNIA"],
		"line_amount": 2, 
		"lines": [
			{
				"line": "\"Ya know, I could always use another merc for hire <3\"",
				"color": "p2_text_color"
			},
			{
				"line": "\"If you keep making my job this easy, I’m all yours.\"",
				"color": "p1_text_color"
			},
		]
	},
	["res://Balls/Fighters/Kordell/ball_kordell.tscn","res://Balls/Fighters/Okina/ball_okina.tscn"]: {
		"team_name" : "PARTICLEACCELERATOR",
		"team_audio" : "res://Balls/Teams/particleaccelerator_teamname.wav",
		"p1_text_color": ballColors["KORDELL"], # KORDELL
		"p2_text_color": ballColors["OKINA"], # OKINA
		"line_amount": 2, 
		"lines": [
			{
				"line": "\"Surprised you could keep up\"",
				"color": "p2_text_color"
			},
			{
				"line": "\"Now where's the fun in slowing down?\"",
				"color": "p1_text_color"
			},
		]
	},
	["res://Balls/Fighters/Axom/ball_axom.tscn","res://Balls/Fighters/Hong/ball_hong.tscn"]: {
		"team_name" : "BAYWATCH",
		"team_audio" : "res://Balls/Teams/baywatch_teamname.wav",
		"p1_text_color": ballColors["AXOM"], # AXOM
		"p2_text_color": ballColors["HONG"], # HONG
		"line_amount": 2, 
		"lines": [
			{
				"line": "\"Nice weapon.. can I use it as a fork for the BBQ?\"",
				"color": "p1_text_color"
			},
			{
				"line": "\"Watch it! Do NOT interrupt the grill master!\"",
				"color": "p2_text_color"
			},
		]
	},
	["res://Balls/Fighters/Kordell/ball_kordell.tscn","res://Balls/Fighters/Jane/ball_jane.tscn"]: {
		"team_name" : "BIGEARNERS",
		"team_audio" : "res://Balls/Teams/bigearners_teamname.wav",
		"p1_text_color": ballColors["KORDELL"], # KORDELL
		"p2_text_color": ballColors["JANE"], # JANE
		"line_amount": 2, 
		"lines": [
			{
				"line": "\"HAHA cant catch watcha can't see! Right Jane?\"",
				"color": "p1_text_color"
			},
			{
				"line": "\"...I'll pull your hair out.\"",
				"color": "p2_text_color"
			},
		]
	},
	["res://Balls/Fighters/Paprika/ball_paprika.tscn","res://Balls/Fighters/Axom/ball_axom.tscn"]: {
		"team_name" : "FEEDINGGROUNDS",
		"team_audio" : "res://Balls/Teams/feedinggrounds_teamname.wav",
		"p1_text_color": ballColors["PAPRIKA"], # PAPRIKA
		"p2_text_color": ballColors["AXOM"], # AXOM
		"line_amount": 2, 
		"lines": [
			{
				"line": "\"Good work glubby!  Have some fish flakes.\"",
				"color": "p1_text_color"
			},
			{
				"line": "\"OM NOM NOM-.\"",
				"color": "p2_text_color"
			},
		]
	},
	["res://Balls/Fighters/Mandalyn/ball_mandalyn.tscn","res://Balls/Fighters/Vee/ball_vee.tscn"]: {
		"team_name" : "FISTERSISTERS",
		"team_audio" : "res://Balls/Teams/fistersisters_teamname.wav",
		"p1_text_color": ballColors["MANDALYN"], # MANDALYN
		"p2_text_color": ballColors["VEE"], # VEE
		"line_amount": 2, 
		"lines": [
			{
				"line": "\"Nice fighting lefty.\"",
				"color": "p1_text_color"
			},
			{
				"line": "\"...I'll pull your hair out.\"",
				"color": "p2_text_color"
			},
		]
	},
	["res://Balls/Fighters/T7/ball_t7.tscn","res://Balls/Fighters/Beta/ball_beta.tscn"]: {
		"team_name" : "FISTSOFSTEEL",
		"team_audio" : "res://Balls/Teams/fistsofsteel_teamname.wav",
		"p1_text_color": ballColors["T7"], # T7
		"p2_text_color": ballColors["BETA"], # BETA
		"line_amount": 2, 
		"lines": [
			{
				"line": "\"Dude, how did you get so huge?\"",
				"color": "p1_text_color"
			},
			{
				"line": "\"I learned that to beat a bear, is to become bigger than them.\"",
				"color": "p2_text_color"
			},
		]
	},
	["res://Balls/Fighters/Vee/ball_vee.tscn","res://Balls/Fighters/Pootis/ball_pootis.tscn"]: {
		"team_name" : "HEAVENLYBUSTERS",
		"team_audio" : "res://Balls/Teams/heavenlybusters_teamname.wav",
		"p1_text_color": ballColors["VEE"], # VEE
		"p2_text_color": ballColors["MR.POOTIS"], # MR POOTIS
		"white": Color("e3e3e3ff"),
		"line_amount": 3, 
		"lines": [
			{
				"line": "\"VEE!\"",
				"color": "p1_text_color"
			},
			{
				"line": "\"POOTIS!\"",
				"color": "p2_text_color"
			},
			{
				"line": "\"BUSTER!!\"",
				"color": "white"
			},
		]
	},
	["res://Balls/Fighters/Hong/ball_hong.tscn","res://Balls/Fighters/Thong/ball_thong.tscn"]: {
		"team_name" : "HONGTHONG",
		"team_audio" : "res://Balls/Teams/hongthong_teamname.wav",
		"p1_text_color": ballColors["THONG"], # THONG
		"p2_text_color": ballColors["HONG"], # HONG
		"line_amount": 4, 
		"lines": [
			{
				"line": "\"Wooow, love how big your sword is!\" ❤️",
				"color": "p1_text_color"
			},
			{
				"line": "\"Dude im so hard rn.\"",
				"color": "p2_text_color"
			},
			{
				"line": "\"What?\"",
				"color": "p1_text_color"
			},
			{
				"line": "\"What?\"",
				"color": "p2_text_color"
			},
		]
	},
	["res://Balls/Fighters/Paprika/ball_paprika.tscn","res://Balls/Fighters/Hiro/ball_hiro.tscn"]: {
		"team_name" : "PAPIRO",
		"team_audio" : "res://Balls/Teams/papiro_teamname.wav",
		"p1_text_color": ballColors["HIRO"], # HIRO
		"p2_text_color": ballColors["PAPRIKA"], # PAPRIKA
		"line_amount": 2, 
		"lines": [
			{
				"line": "\"It's hard not hitting your little... 'yous' with my sword!\"",
				"color": "p1_text_color"
			},
			{
				"line": "\"It won't get easier anytime soon!\"",
				"color": "p2_text_color"
			},
		]
	},
	["res://Balls/Fighters/Hyla/ball_hyla.tscn","res://Balls/Fighters/Kordell/ball_kordell.tscn"]: {
		"team_name" : "QUICKYBOUNCIES",
		"team_audio" : "res://Balls/Teams/quickbouncies_teamname.wav",
		"p1_text_color": ballColors["HYLA"], # HYLA
		"p2_text_color": ballColors["KORDELL"], # KORDELL
		"line_amount": 2, 
		"lines": [
			{
				"line": "\"Boom chicka boom boom!\"",
				"color": "p1_text_color"
			},
			{
				"line": "\"What she said!\"",
				"color": "p2_text_color"
			},
		]
	},
	["res://Balls/Fighters/HC8/ball_hc8.tscn","res://Balls/Fighters/01/ball_01.tscn"]: {
		"team_name" : "SEVEREDWIRES",
		"team_audio" : "res://Balls/Teams/severedwires_teamname.wav",
		"p1_text_color": ballColors["HC8"], # HC8
		"p2_text_color": ballColors["01"], # 01
		"line_amount": 3, 
		"lines": [
			{
				"line": "\"Your laser's energy output is impressive.\"",
				"color": "p1_text_color"
			},
			{
				"line": "\"Thanks, it hurts to do.\"",
				"color": "p2_text_color"
			},
			{
				"line": "\"I must surpass it. Shoot me.\"",
				"color": "p1_text_color"
			},
		]
	},
	["res://Balls/Fighters/Somnia/ball_somnia.tscn","res://Balls/Fighters/Thong/ball_thong.tscn"]: {
		"team_name" : "SOMNOPHILIA",
		"team_audio" : "res://Balls/Teams/somnophilia_teamname.wav",
		"p1_text_color": ballColors["THONG"], # THONG
		"p2_text_color": ballColors["SOMNIA"], # SOMNIA
		"line_amount": 2, 
		"lines": [
			{
				"line": "\"That was exhausting! I sure could use a nap right now~\"",
				"color": "p1_text_color"
			},
			{
				"line": "\"Quit batting your eyes at me!\"",
				"color": "p2_text_color"
			},
		]
	},
	["res://Balls/Fighters/Beta/ball_beta.tscn","res://Balls/Fighters/Hiro/ball_hiro.tscn"]: {
		"team_name" : "SWORD&STONE",
		"team_audio" : "res://Balls/Teams/swordnstone_teamname.wav",
		"p1_text_color": ballColors["BETA"], # BETA
		"p2_text_color": ballColors["HIRO"], # HIRO
		"line_amount": 2, 
		"lines": [
			{
				"line": "\"Apologies if I was too harsh with my punching...\"",
				"color": "p1_text_color"
			},
			{
				"line": "\"No, Beta! You're supposed to pose after winning!\"",
				"color": "p2_text_color"
			},
		]
	},
	["res://Balls/Fighters/T7/ball_t7.tscn","res://Balls/Fighters/Vee/ball_vee.tscn"]: {
		"team_name" : "VEE-7",
		"team_audio" : "res://Balls/Teams/vee7_teamname.wav",
		"p1_text_color": ballColors["T7"], # T7
		"p2_text_color": ballColors["VEE"], # VEE
		"line_amount": 2, 
		"lines": [
			{
				"line": "\"I'm surprised you could keep up!\"",
				"color": "p1_text_color"
			},
			{
				"line": "\"I'm as surprised as you are.\"",
				"color": "p2_text_color"
			},
		]
	},
	
}

## TEMPLATES ##
# for anything more than 3 lines you can just add onto it and change line_amount to the appropiate amount
	#"2LINETEAM": {
	#"p1_text_color": Color("000000ff"), # CHAR 1
	#"p2_text_color": Color("000000ff"), # CHAR 2
		#"line_amount": 2, 
		#"lines": [
			#{
				#"line": "\"TEXT\"",
				#"color": "p1_text_color"
			#},
			#{
				#"line": "\"TEXT\"",
				#"color": "p2_text_color"
			#},
		#]
	#},
#"3LINETEAM": {
	#"p1_text_color": Color("000000ff"), # CHAR 1
	#"p2_text_color": Color("000000ff"), # CHAR 2
		#"line_amount": 3, 
		#"lines": [
			#{
				#"line": "\"TEXT\"",
				#"color": "p1_text_color"
			#},
			#{
				#"line": "\"TEXT\"",
				#"color": "p2_text_color"
			#},
			#{
				#"line": "\"TEXT\"",
				#"color": "p1_text_color"
			#},
		#]
	#},
