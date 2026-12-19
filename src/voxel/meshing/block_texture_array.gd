class_name BlockTextureArray
extends RefCounted
## Packs every cube texture used by the registered blocks into one
## Texture2DArray, so all cube blocks share a single material and draw call.
## Each vertex picks its layer through UV2.x.

var texture_array: Texture2DArray
var _layers: Dictionary[Texture2D, int] = {}
var _face_layers: Dictionary[CubeAppearance, PackedInt32Array] = {}
var _covered_face_layers: Dictionary[CubeAppearance, PackedInt32Array] = {}


func _init(registry: BlockRegistry) -> void:
	var images: Array[Image] = []
	var size := Vector2i.ZERO
	for type in registry.get_types():
		if type.appearance == null:
			continue
		for texture in type.appearance.get_textures():
			if _layers.has(texture):
				continue
			var image := texture.get_image()
			if image.is_compressed():
				image.decompress()
			if size == Vector2i.ZERO:
				size = image.get_size()
			elif image.get_size() != size:
				push_warning("%s is not %s; resizing." % [texture.resource_path, size])
				image.resize(size.x, size.y)
			image.convert(Image.FORMAT_RGBA8)
			image.generate_mipmaps()
			_layers[texture] = images.size()
			images.append(image)
	if not images.is_empty():
		texture_array = Texture2DArray.new()
		texture_array.create_from_images(images)


func layer_of(texture: Texture2D) -> int:
	return _layers.get(texture, 0)


## The texture layer of each face of a cube appearance, indexed by
## [BlockFace]. [param covered]: a cube sits on top of the block.
func face_layers(appearance: CubeAppearance, covered := false) -> PackedInt32Array:
	var cache := _covered_face_layers if covered else _face_layers
	var layers: PackedInt32Array = cache.get(appearance, PackedInt32Array())
	if layers.is_empty():
		layers.resize(BlockFace.COUNT)
		for face in BlockFace.COUNT:
			layers[face] = layer_of(appearance.texture_for_face(face, covered))
		cache[appearance] = layers
	return layers
