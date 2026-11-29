extends Node

func setup_tilemap(tilemap_node: Node, tileset_path: String, tile_size: Vector2i) -> void:
    var tilemap = tilemap_node
    if not tilemap:
        return
    var tileset = TileSet.new()
    var atlas = TileSetAtlasSource.new()
    atlas.texture = load(tileset_path)
    atlas.tile_size = tile_size
    atlas.name = "ruins_atlas"
    tileset.add_source(atlas)
    tilemap.tile_set = tileset
    tilemap.layer = 0
    print("[TILEMAP] TileSet carregado: %s" % tileset_path)