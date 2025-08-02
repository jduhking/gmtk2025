extends WaterBlock


func _ready() -> void:
	GameManager.season_changed.connect(_on_season_changed)
