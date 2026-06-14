extends Node

# probably super messy, but hopefully it's less time consuming then before? - luggi
# with how its coded atm team names can be either all lower case or upper case
# this should probably become a global class so people can append to it like a custom status

var teamData = {
	"BAYWATCH": {
		"p1_text_color": Color("a65253"), # AXOM
		"p2_text_color": Color("cc2835"), # HONG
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
	"BIGEARNERS": {
		"p1_text_color": Color("0261e7"), # KORDELL
		"p2_text_color": Color("b6725b"), # JANE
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
	"FEEDINGGROUNDS": {
		"p1_text_color": Color("9a76bc"), # PAPRIKA
		"p2_text_color": Color("a65253"), # AXOM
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
	"FISTERSISTERS": {
		"p1_text_color": Color("8f28c7"), # MANDALYN
		"p2_text_color": Color("ab679b"), # VEE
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
	"PUNCHDRUNK": {
		"p1_text_color": Color("8f28c7"), # MANDALYN
		"p2_text_color": Color("ab679b"), # VEE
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
	"FISTSOFSTEEL": {
		"p1_text_color": Color("75ff99"), # T7
		"p2_text_color": Color("619153"), # BETA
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
	"HEAVENLYBUSTERS": {
		"p1_text_color": Color("ab679b"), # VEE
		"p2_text_color": Color("cc2835"), # MR POOTIS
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
	"HONGTHONG": {
		"p1_text_color": Color("97e3f6"), # THONG
		"p2_text_color": Color("cc2835"), # HONG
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
	"PAPIRO": {
		"p1_text_color": Color("c92e48"), # HIRO
		"p2_text_color": Color("9a76bc"), # PAPRIKA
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
	"QUICKYBOUNCIES": {
		"p1_text_color": Color("68ef8d"), # HYLA
		"p2_text_color": Color("0261e7"), # KORDELL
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
	"SEVEREDWIRES": {
		"p1_text_color": Color("878787"), # HC8
		"p2_text_color": Color("6e967d"), # 01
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
	"SOMNOPHILIA": {
	"p1_text_color": Color("97e3f6"), # THONG
	"p2_text_color": Color("7aaeff"), # SOMNIA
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
	"SWORD&STONE": {
	"p1_text_color": Color("619153"), # BETA
	"p2_text_color": Color("c92e48"), # HIRO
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
	"VEE-7": {
	"p1_text_color": Color("75ff99"), # T7
	"p2_text_color": Color("ab679b"), # VEE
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
	"2LINETEAM": { # TEMPLATE
	"p1_text_color": Color("000000ff"), # CHAR 1
	"p2_text_color": Color("000000ff"), # CHAR 2
		"line_amount": 2, 
		"lines": [
			{
				"line": "\"TEXT\"",
				"color": "p1_text_color"
			},
			{
				"line": "\"TEXT\"",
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
