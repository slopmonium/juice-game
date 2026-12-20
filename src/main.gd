extends Node3D
## Builds the starting world and connects the game's systems and views.

@export var catalog: BlockCatalog
@export var island: FloatingIslandGenerator

@onready var _clock: SimulationClock = $SimulationClock
@onready var _renderer: VoxelWorldRenderer = $World
@onready var _fluid_levels: FluidLevelRenderer = $FluidLevels
@onready var _fluid_flow: FluidFlowRenderer = $FluidFlow
@onready var _machines: MachineAnimator = $Machines
@onready var _transitions: BlockTransitions = $Transitions
@onready var _highlighter: CellHighlighter = $Highlighter
@onready var _camera_rig: OrbitCameraRig = $CameraRig
@onready var _pointer: WorldPointerController = $PointerController
@onready var _tools: ToolController = $ToolController
@onready var _toolbar: ToolTray = $UI/Toolbar
@onready var _info_panel: BlockInfoPanel = $UI/InfoPanel
@onready var _port_chips: PortChips = $UI/PortChips

var world: VoxelWorld
var fluids: FluidSystem
var motion := MotionSettings.from_system()


func _ready() -> void:
	var theme := GameTheme.build()
	for control in $UI.get_children():
		(control as Control).theme = theme
	world = VoxelWorld.new(BlockRegistry.new(catalog))
	island.generate(world)
	fluids = FluidSystem.new(world)
	_clock.ticked.connect(func(_tick: int) -> void: fluids.tick())

	var builder := BlockBuilder.new(world)
	var visibility := CellVisibility.new()
	_renderer.show_world(world, visibility)
	_fluid_levels.show_fluids(world, fluids, visibility, motion)
	_fluid_flow.setup(world, fluids, visibility, motion)
	_machines.setup(world, _renderer.mesher, visibility, motion, fluids.is_working)
	_transitions.setup(world, _renderer.mesher, visibility, motion, builder)
	_highlighter.motion = motion
	_toolbar.motion = motion
	_camera_rig.position = island.get_center()
	_pointer.picker = VoxelPicker.new(world, _camera_rig.camera)

	var context := ToolContext.new()
	context.world = world
	context.builder = builder
	context.camera = _camera_rig.camera
	context.highlighter = _highlighter
	context.selection = BlockSelection.new()
	_tools.setup(context)
	var port_editing := PortEditing.new(context.selection)
	_info_panel.bind(context.selection, BlockDescriber.standard(world, fluids), _clock, port_editing)
	_port_chips.setup(world, _camera_rig.camera, port_editing)
	_toolbar.inspect_selected.connect(func() -> void: _tools.use_tool(InspectTool.new()))
	_toolbar.build_selected.connect(func(item: BuildItem) -> void: _tools.use_tool(BuildTool.new(item)))
	_toolbar.remove_selected.connect(func() -> void: _tools.use_tool(RemoveTool.new()))
