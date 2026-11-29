extends Node

var tile_size: Vector2i = Vector2i(16, 16)
var tileset_path: String = "res://assets/tilesets/tileset_floating_ruins.png"

var terrain_tiles: Array = [
	# Chão principal
	Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0),
	Vector2i(5, 0), Vector2i(6, 0), Vector2i(7, 0), Vector2i(8, 0), Vector2i(9, 0),
	Vector2i(10, 0), Vector2i(11, 0), Vector2i(12, 0), Vector2i(13, 0), Vector2i(14, 0),
	Vector2i(15, 0), Vector2i(16, 0), Vector2i(17, 0), Vector2i(18, 0), Vector2i(19, 0),
	Vector2i(20, 0), Vector2i(21, 0), Vector2i(22, 0), Vector2i(23, 0), Vector2i(24, 0),
	Vector2i(25, 0), Vector2i(26, 0), Vector2i(27, 0), Vector2i(28, 0), Vector2i(29, 0),
	Vector2i(30, 0), Vector2i(31, 0), Vector2i(32, 0), Vector2i(33, 0), Vector2i(34, 0),
	Vector2i(35, 0), Vector2i(36, 0), Vector2i(37, 0), Vector2i(38, 0), Vector2i(39, 0),
	Vector2i(40, 0), Vector2i(41, 0), Vector2i(42, 0), Vector2i(43, 0), Vector2i(44, 0),
	Vector2i(45, 0), Vector2i(46, 0), Vector2i(47, 0), Vector2i(48, 0), Vector2i(49, 0),
	Vector2i(50, 0), Vector2i(51, 0), Vector2i(52, 0), Vector2i(53, 0), Vector2i(54, 0),
	Vector2i(55, 0), Vector2i(56, 0), Vector2i(57, 0), Vector2i(58, 0), Vector2i(59, 0),
	Vector2i(60, 0),
	# Plataforma 1
	Vector2i(10, 3), Vector2i(11, 3), Vector2i(12, 3), Vector2i(13, 3), Vector2i(14, 3),
	Vector2i(15, 3), Vector2i(16, 3), Vector2i(17, 3), Vector2i(18, 3), Vector2i(19, 3),
	Vector2i(20, 3),
	# Plataforma 2
	Vector2i(25, 4), Vector2i(26, 4), Vector2i(27, 4), Vector2i(28, 4), Vector2i(29, 4),
	Vector2i(30, 4), Vector2i(31, 4), Vector2i(32, 4),
	# Plataforma 3
	Vector2i(40, 3), Vector2i(41, 3), Vector2i(42, 3), Vector2i(43, 3), Vector2i(44, 3),
	Vector2i(45, 3), Vector2i(46, 3), Vector2i(47, 3), Vector2i(48, 3), Vector2i(49, 3),
	Vector2i(50, 3),
]

func _ready() -> void:
	var texture: Texture2D = load(tileset_path)
	var offset_y: float = 400.0
	for pos in terrain_tiles:
		var sprite: Sprite2D = Sprite2D.new()
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(0, 0, 16, 16)
		sprite.texture = atlas
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		# Usar o tile do atlas (região 16x16)
		# Como não podemos definir região facilmente sem AtlasTexture,
		# usamos a textura inteira com escala ajustada
		sprite.scale = Vector2(2, 2)
		sprite.position = Vector2(pos.x * 32, offset_y - pos.y * 32)
		add_child(sprite)
		
		# Colisão para tiles sólidos (chão e plataformas)
		if pos.y == 0 or pos.y == 3 or pos.y == 4:
			var body: StaticBody2D = StaticBody2D.new()
			body.position = Vector2(pos.x * 32, offset_y - pos.y * 32)
			var shape: RectangleShape2D = RectangleShape2D.new()
			shape.size = Vector2(32, 32)
			var col: CollisionShape2D = CollisionShape2D.new()
			col.shape = shape
			body.add_child(col)
			add_child(body)
	print("[TERRAIN] %d tiles visuais e colisão criados." % terrain_tiles.size())