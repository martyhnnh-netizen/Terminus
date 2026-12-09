extends NavigationRegion2D



func _on_timer_timeout() -> void:
	if is_baking(): await bake_finished
	bake_navigation_polygon()
