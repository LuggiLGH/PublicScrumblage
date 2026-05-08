extends Control


func slide_winner():
	var cs = get_node("CreditScroller")
	if cs != null:
		cs.roll()
