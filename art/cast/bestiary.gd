extends RefCounted
## Boss numbers match the order of the migration. The same pose clock is
## used in the arena and in the inspection atlas.
const NAMES := ["Brine", "Flint", "Loom", "Prism", "Tempest"]
const RIGS := [preload("res://art/cast/brine.gd"), preload("res://art/cast/flint.gd"),
	preload("res://art/cast/loom.gd"), preload("res://art/cast/prism.gd"),
	preload("res://art/cast/tempest.gd")]

var index := -1
var keeper: RefCounted


func draw(c:CanvasItem, boss:int, foot:Vector2, size:float, time:float, pose:String, progress:float) -> void:
	if index != boss:
		index = boss
		keeper = RIGS[boss-2].new()
	keeper.render(c,foot,size,time,pose,progress)
