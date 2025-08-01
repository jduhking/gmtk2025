extends Block

enum PlantPart { SEED, TOP, STEM }

@export var current_part : PlantPart = PlantPart.SEED
@export var direction : Vector2 = GameManager.DIRECTION.UP
