extends Node3D
## Builds the starting world and connects the game's systems and views.

@export var catalog: BlockCatalog
@export var island: FloatingIslandGenerator

@onready var _clock: SimulationClock = $SimulationClock
@onready var _renderer: VoxelWorldRenderer = $World
@onready var _fluid_levels: FluidLevelRenderer = $FluidLevels
@onready var _highlighter: CellHighlighter = $Highlighter
@onready var _camera_rig: OrbitCameraRig = $CameraRig
@onready var _pointer: WorldPointerController = $PointerController
@onready var _tools: ToolController = $ToolController
@onready var _toolbar: BuildToolbar = $UI/Toolbar
@onready var _info_panel: BlockInfoPanel = $UI/InfoPanel

var world: VoxelWorld
var fluids: FluidSystem


func _ready() -> void:
	world = VoxelWorld.new(BlockRegistry.new(catalog))
	island.generate(world)
	fluids = FluidSystem.new(world)
	_clock.ticked.connect(func(_tick: int) -> void: fluids.tick())

	_renderer.show_world(world)
	_fluid_levels.show_fluids(world, fluids)
	_camera_rig.position = island.get_center()
	_pointer.picker = VoxelPicker.new(world, _camera_rig.camera)

	var context := ToolContext.new()
	context.world = world
	context.builder = BlockBuilder.new(world)
	context.camera = _camera_rig.camera
	context.highlighter = _highlighter
	context.selection = BlockSelection.new()
	_tools.setup(context)
	_info_panel.bind(context.selection, BlockDescriber.new(world, fluids), _clock)
	_toolbar.inspect_selected.connect(func() -> void: _tools.use_tool(InspectTool.new()))
	_toolbar.build_selected.connect(func(item: BuildItem) -> void: _tools.use_tool(BuildTool.new(item)))
	_toolbar.remove_selected.connect(func() -> void: _tools.use_tool(RemoveTool.new()))
