extends Node3D
## Builds the starting world and connects the game's systems and views.

@export var catalog: BlockCatalog
@export var island: FloatingIslandGenerator
@export var item_catalog: ItemCatalog
@export var starting_coins := 150
@export var coin_icon: Texture2D

@onready var _clock: SimulationClock = $SimulationClock
@onready var _renderer: VoxelWorldRenderer = $World
@onready var _fluid_levels: FluidLevelRenderer = $FluidLevels
@onready var _fluid_flow: FluidFlowRenderer = $FluidFlow
@onready var _items_view: ItemRenderer = $Items
@onready var _machines: MachineAnimator = $Machines
@onready var _transitions: BlockTransitions = $Transitions
@onready var _highlighter: CellHighlighter = $Highlighter
@onready var _camera_rig: OrbitCameraRig = $CameraRig
@onready var _pointer: WorldPointerController = $PointerController
@onready var _tools: ToolController = $ToolController
@onready var _toolbar: ToolTray = $UI/Toolbar
@onready var _info_panel: BlockInfoPanel = $UI/InfoPanel
@onready var _port_chips: PortChips = $UI/PortChips
@onready var _coins: CoinCounter = $UI/Coins
@onready var _popups: ShippingPopups = $UI/ShippingPopups

var world: VoxelWorld
var fluids: FluidSystem
var items: ItemSystem
var wallet: Wallet
var motion := MotionSettings.from_system()


func _ready() -> void:
	var theme := GameTheme.build()
	for control in $UI.get_children():
		(control as Control).theme = theme
	world = VoxelWorld.new(BlockRegistry.new(catalog))
	island.generate(world)
	fluids = FluidSystem.new(world)
	items = ItemSystem.new(world, fluids.get_vessel)
	wallet = Wallet.new(starting_coins)
	items.shipped.connect(func(item: ItemType, _at: Vector3i) -> void: wallet.earn(item.value))
	_clock.ticked.connect(func(_tick: int) -> void: fluids.tick())
	_clock.ticked.connect(func(_tick: int) -> void: items.tick())

	var builder := BlockBuilder.new(world)
	var visibility := CellVisibility.new()
	_renderer.show_world(world, visibility)
	_fluid_levels.show_fluids(world, fluids, visibility, motion)
	_fluid_flow.setup(world, fluids, visibility, motion)
	_items_view.setup(items, _clock, _renderer.mesher, visibility)
	_machines.setup(world, _renderer.mesher, visibility, motion,
			func(cell: Vector3i) -> bool: return fluids.is_working(cell) or items.is_working(cell))
	_transitions.setup(world, _renderer.mesher, visibility, motion, builder)
	_highlighter.motion = motion
	_toolbar.motion = motion
	_toolbar.bind_wallet(wallet)
	_coins.motion = motion
	_coins.bind(wallet)
	_camera_rig.position = island.get_center()
	_pointer.picker = VoxelPicker.new(world, _camera_rig.camera)

	var context := ToolContext.new()
	context.world = world
	context.builder = builder
	context.purchases = Purchases.new(world, builder, wallet)
	context.camera = _camera_rig.camera
	context.highlighter = _highlighter
	context.selection = BlockSelection.new()
	_tools.setup(context)
	var port_editing := PortEditing.new(context.selection)
	_info_panel.bind(context.selection, BlockDescriber.standard(world, fluids, items, item_catalog), _clock, port_editing)
	_port_chips.setup(world, _camera_rig.camera, port_editing)
	_popups.setup(items, _camera_rig.camera, coin_icon, motion)
	_toolbar.inspect_selected.connect(func() -> void: _tools.use_tool(InspectTool.new()))
	_toolbar.build_selected.connect(func(item: BuildItem) -> void: _tools.use_tool(BuildTool.new(item)))
	_toolbar.remove_selected.connect(func() -> void: _tools.use_tool(RemoveTool.new()))
