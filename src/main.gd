extends Node3D
## Builds the starting world and connects it to the view.

@export var catalog: BlockCatalog
@export var island: FloatingIslandGenerator

@onready var _renderer: VoxelWorldRenderer = $World
@onready var _camera_rig: OrbitCameraRig = $CameraRig
@onready var _pointer: WorldPointerController = $PointerController

var world: VoxelWorld


func _ready() -> void:
	world = VoxelWorld.new(BlockRegistry.new(catalog))
	island.generate(world)
	_renderer.show_world(world)
	_camera_rig.position = island.get_center()
	_pointer.picker = VoxelPicker.new(world, _camera_rig.camera)
