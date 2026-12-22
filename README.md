# Squeezeworks

A 3D RTS / factory hybrid on floating voxel islands, made with Godot 4.8
(GDScript, Compatibility renderer so it runs in the browser). Clean, toy-like
and bright like a box of plastic toys: berries go in, juice comes out.

Right now: a 16x16 floating grass island with berry bushes and a shipping
dock, and a build menu for the first factory: juicers, pipes, tanks and
distilleries for fluid, bottlers to bottle it, belts to carry the bottles,
and docks that ship them for coins, which pay for building. Drag empty space to
orbit the camera (horizontal drag spins, vertical drag tilts between 20° and
80°). Zoom with the mouse wheel, a trackpad pinch or a two-finger pinch.

## Playing

The tray of keys at the bottom picks what a tap does (a yellow carriage
slides along the rail under the chosen key):

| Tool | Tap | Drag from a block |
| --- | --- | --- |
| **Look** | Opens the block's menu (below) | Nothing |
| **Juicer** | Puts a juicer on a berry bush | Nothing |
| **Pipe** | Puts a pipe on the face you tap | Lays a straight line of pipes (up to 64) |
| **Tank** | Puts a tank on the face you tap | Nothing |
| **Distillery** | Puts a distillery (two blocks tall) on the face you tap | Nothing |
| **Bottler** | Puts a bottler on the face you tap | Nothing |
| **Belt** | Puts a belt on the face you tap, facing away from you; tapping a belt turns it a quarter turn | Lays a straight line of belts running the way you drag |
| **Dock** | Puts a dock on the face you tap | Nothing |
| **Remove** | Removes what you built (a juicer gives its bush back) and gives back what it cost | Nothing |

A white box shows where the block will go; a red dashed one means it can't go
there, or that the coins run out before it. Dragging empty space always
orbits, whatever the tool.

### Coins

The island starts with **150 coins** and one dock at its edge; the count is
on a sticker in the top-right corner. Every build key wears its price
(Juicer 25, Pipe 1, Tank 20, Distillery 120, Bottler 50, Belt 1, Dock 30),
red while you can't afford it. Building pays the price and removing gives all
of it back, so moving things costs nothing; the starting dock was never paid
for, so it gives nothing back. Coins come from shipping bottles: a dock pays
**1** for a bottle of Water, **5** for Berry Juice and **60** for Berry
Concentrate, and a "+5" floats up from it each time. A bottle of juice
distilled first is worth 6.9 (a tenth of a concentrate bottle and nine
tenths of a water bottle), so the distillery pays for itself.

A juicer is a berry bush in a yellow tub with a blue press above it. It makes
2 ml of berry juice per tick (20 ticks a second, so 40 ml/s) forever, and
holds 100 ml itself; its press works up and down while it can. A tank holds
100 L and shows how full it is; a pipe holds 100 ml, and bands of juice flow
along its window away from the machine feeding it while juice is moving.

A distillery is a two-block column: a wide glass drum of juice below, a
narrow glass column in a blue condenser coil above, and a blue plate that
works up and down inside while it runs. It splits Berry Juice into **Berry
Concentrate** (plum) and **Water** (aqua), 1 part to 9: it takes up to 10 ml
of juice a tick (200 ml/s, the output of five juicers) and makes 1 ml of
concentrate and 9 ml of water for every 10 ml. It keeps juice, concentrate and
water apart, holding up to 1 L of each, and waits when either product has
no room. Tapping either of its cells acts on the whole distillery.

A bottler is a yellow stand with a glass reservoir on top and a bottle on a
turntable below, where a blue nozzle works while it fills. It holds 1 L of
any one fluid and pours 25 ml a tick (2 bottles a second) into 250 ml
bottles: Water, Berry Juice or Berry Concentrate, whichever it holds. It
keeps up to two bottles waiting to go out and stops while they have nowhere
to go. A belt carries bottles one way, the way its arrow points, about a
block a second, up to three on a belt; it takes them in from its back and
sides, never its front, and the front bottle waits at the edge until the
next belt or machine takes it. A dock is a crate with a funnel, a mast and
a life ring; it ships whatever comes in, one item a tick.

### Ports

Machines take fluid in and send it out through ports on their sides, all
drawn the same way at pipe height (and items through hatches, below): a **teal collar** takes fluid **in**, an
**orange collar** sends it **out**, and a small grey cap marks a side that
could have a port but is **off**. A juicer has a port on each of its four
sides, all Out to begin with; a tank has one on each side and on top, all In
to begin with. A distillery has one on each side of its lower block and one
on top of its tower: juice In at the back, Concentrate out on the left, Water
out on the right, the front and top off. Pipes have no ports: they join any
pipe next to them and any port facing them, and nothing else.

A machine that makes several fluids has one Out setting per fluid, so each
Out side sends one of them: a distillery's sides go Off, In, Concentrate,
Water. Its Out collars wear a band of the fluid they send.

Items go in and out through **square hatches** low on a machine's sides, at
belt height, in the same colours: a **teal hatch** takes items in, an
**orange hatch** sends them out, and a small grey plate marks one that is
off. The shape tells a hatch from a collar; the colour says which way things
go. A bottler has a fluid port on its left and right (In and Off) and a hatch
at its front and back (Out and Off); a dock has an In hatch on every side.
Pipes never join a hatch. A belt joins a hatch facing it: an Out hatch puts
items onto the belt, and a belt whose front faces an In hatch feeds it. An
Out hatch against another machine's In hatch passes items straight across.

Fluid only moves one way, from an Out to an In. Each run of connected pipes
carries fluid from the machines whose Out sides touch it to the machines
whose In sides touch it, sharing it fairly between them; a machine's Out
side directly against another's In side passes fluid straight across. Every
machine keeps its own contents, so a tank with an In and an Out is a buffer:
it fills from one side and drains from the other. A port moves at most
50 ml a tick (1 L/s).

### Menus

Tapping a block with Look opens its menu on the card in the top corner, made
of the sections that apply to it: a juicer shows what it makes, whether it
is working (or why it is waiting) and how full it is; a tank shows its
contents with a gauge; a bottler shows how fast it fills, whether it is
working or what it waits for, and the bottle it has started with a gauge; a
dock shows what it pays and what it has shipped; a belt shows what it is
carrying; a distillery shows what it splits, into what and how
fast, whether it is working (or what it waits for), and a gauge each for its
juice, concentrate and water; a pipe shows what its run of pipes carries and
whether it is flowing. Every machine with ports ends with the same row: a **Ports**
button and how many sides are In and Out.

**Ports** switches the card to ports mode: a chip floats beside each side
that can have a port, named as you see it (Front, Right, Back, Left, Top),
and tapping a chip switches that side Off, In, Out and round again (on a
distillery, Off, In, Concentrate, Water, with a dot of the fluid's colour). A
hatch's chip starts with a small square and says "Items In" or "Items Out". The
chips follow the camera as you orbit. **Done**, Escape or tapping another
block goes back to the menu.

## Running it

Open the folder in Godot 4.8 and press Play, or play the web build from the
repository's GitHub Pages site (published on every `v*` tag; see
[docs/building.md](docs/building.md)).

Tests (headless, about a second):

```bash
godot --headless --path . --import
godot --headless --path . --script res://tests/run_tests.gd
```

## How the voxel engine is put together

Every file does one job, and the pieces only meet in `src/main.gd`.

| Folder | What it does |
| --- | --- |
| `src/voxel/blocks/` | Block definitions: `BlockType` (data), `BlockAppearance` (how a block becomes geometry: `CubeAppearance` or `ModelAppearance`), `BlockModel` (base for custom models), `BlockState` (per-block runtime state), `BlockCatalog` / `BlockRegistry` (numeric ids; 0 is air), `Footprints` / `PartState` (blocks bigger than one cell) |
| `src/voxel/world/` | `VoxelWorld`: block ids and states in 16³ `ChunkData`, announcing changes through `block_changed`. `VoxelRaycast` / `VoxelPicker`: grid raycasts for pointer picking, with no physics engine |
| `src/voxel/meshing/` | `ChunkMesher` asks each block's appearance to add its geometry to a `MeshBatch` (one surface per material). `RoundedCubeBuilder` makes the rounded cubes. `BlockTextureArray` packs every cube texture into one texture array, so all cubes share one material. `VoxelWorldRenderer` keeps a mesh per chunk and rebuilds changed ones |
| `src/blocks/` | Concrete blocks with code: the berry bush model and state, the juicer, pipe, tank, distillery, bottler, belt and dock models, `PortCollarModel` (a machine's fluid collars) and `PortHatchModel` (its item hatches) |
| `src/simulation/` | `SimulationClock`: a fixed 20 ticks a second, separate from the frame rate (`advance(n)` runs ticks at once, for tests) |
| `src/ports/` | What every kind of port shares: `PortLayout` (a block type's ports of one kind and what they can be set to), `Ports` (reading, setting and cycling any port) and `PortState` (the player's settings) |
| `src/fluids/` | `FluidType` (a liquid), `FluidBlockSpec` (what a block holds and makes; its fluid `PortLayout`), `FluidPorts` (its fluid ports on their own), `FluidConnections` (what joins what), `FluidMachine` (a machine's `FluidVessel`s and what its ports fill and draw from), `FluidProcess` in `processes/` (`ProduceProcess`, `SplitProcess`), `FluidNetwork` (a run of pipes, or a direct link, moving fluid from Out sides to In sides, with `FluidShare` splitting it fairly), `FluidSystem` (builds them and runs each tick), `FluidLevelRenderer` (the fill level inside tanks and the distillery's drum), `FluidFlow` (how far each pipe is from the port feeding it) and `FluidFlowRenderer` (the moving bands in pipe windows) |
| `src/items/` | `ItemType` (a bottle of something, its value and look), `ItemCatalog`, `ItemBlockSpec` (a belt, or a machine's item `PortLayout` and process), `ItemPorts` (its hatches on their own), `ItemMachine` (what a machine took in and made), `ItemProcess` in `processes/` (`BottleProcess`, `ShipProcess`), `BeltLane` (the items on one belt), `ItemSystem` (runs them each tick), `BeltPath` and `ItemRenderer` (bottles drawn gliding along belts), and the `BottleModel` |
| `src/economy/` | `Wallet` (the coins), `Purchases` (building for coins and refunds), `CoinCounter` (the corner sticker) and `ShippingPopups` (the "+5"s) |
| `src/building/` | `BuildMenu` / `BuildItem` (what the toolbar offers and its price), `PlacementRule` (`AdjacentPlacement`: in front of a face; `ReplacePlacement`: swaps one block for another), `BlockBuilder` (checks and applies building, turning and removing), `BuildLine` (cells of a dragged line), `Facings` |
| `src/tools/` | One class per tool (`InspectTool`, `BuildTool`, `RemoveTool`, all `WorldTool`s); `ToolController` forwards pointer events to the active one |
| `src/view/` | `CellHighlighter` (preview boxes), `BlockSelection`, `BlockDescriber` (a block's menu as a `BlockDescription`, from the `MenuSection`s in `menu/`), `PortEditing` (whether ports mode is open), `SideNames` (camera-relative side names), the motion pieces (below) and `SkyBackdrop` |
| `src/ui/` | `GameTheme` (fonts and panel styles), `ToolTray` (`ToolKey`s and a `ToolRail`), `BlockInfoPanel` (the menu card) with a `MenuBody` of lines and `FillGauge`s, and `PortChips` (a `PortChip` beside each side in ports mode) |
| `src/style/` | `Palette`: the Squeezeworks colours, the only place colours are defined |
| `src/camera/`, `src/input/` | `OrbitCameraRig`; `PointerGestures` (mouse and touch become press, drag, pinch and wheel); `WorldPointerController` (dragging empty space orbits, pressing, dragging and releasing on a block go to the active tool) |
| `src/world_gen/` | `FloatingIslandGenerator` (the island, its bushes and the blocks it starts with) |
| `content/` | Block and item resources, the catalogs, textures, materials, icons, the brand mark and the Nunito font |
| `shaders/` | Terrain (texture array, occlusion, soft light), vertex-coloured models, flowing juice bands and the sky gradient |

### Look

The game follows the Squeezeworks style guide: bright toy colours from `Palette`,
flat colour with a soft shadow, no outlines in 3D, and a sky that fades
from deeper at the top to lighter at the bottom. Text is Nunito (`content/fonts/`, SIL Open Font
License), set up by `GameTheme`: the theme is given to each top-level control
under the `UI` layer, because a window's theme doesn't reach a `CanvasLayer`.

`tools/generate_brand_assets.py` draws the logo, the mark and the tool icons
as SVG (it needs `fonttools` and `uharfbuzz`); `content/brand/squeezeworks-mark.png`
and `icon.png` are the mark rendered at 512 px. `tools/generate_block_textures.py`
makes the cube textures.

### Motion

Everything moves like a well-oiled machine on a track: steady glides with an
ease-in-out, never a bounce or a squash.

- **Building:** `BlockTransitions` slides a new block down a rail into its
  cell, and a removed block up and out. While it does, `CellVisibility` hides
  the cell from the chunk mesh, the fill level and the flow bands, and the
  block is drawn on its own from `ChunkMesher.build_cell`.
- **Machines:** a block type's `moving_part` (`MovingPart`: a model, how far
  it travels and how long a stroke takes) is drawn by `MachineAnimator`, which
  works it while the machine is making fluid and lets it finish its
  stroke and rest when it stops. Tank levels glide to their new height.
- **Interface:** keys press straight down, the carriage slides along the
  tray's rail and the preview box glides from cell to cell.

`MotionSettings` reads the browser's *reduce motion* setting; when it is on,
blocks appear in place, parts rest, and levels and boxes snap.

### Rounded cubes

Cube edges that face air are rounded, and cubes that touch merge into one
smooth surface, so only the outline of a group of blocks is rounded. Each
exposed face is a grid whose points are pulled onto a rounded box. Concave
outline corners get small caps so there are no holes, which the tests check.
Ambient occlusion is baked into the vertex colours. Edge radius and
smoothness are set on the `World` node (`edge_radius`, `edge_segments`).

### Adding a block

1. **A textured cube:** create a `BlockType` resource in `content/blocks/`,
   set `appearance` to a new `CubeAppearance` with top, bottom and side
   textures (per-side overrides are optional), and append it to
   `content/block_catalog.tres`. All block textures must be the same size;
   `tools/generate_block_textures.py` makes the current flat-colour ones.
2. **A custom model:** subclass `BlockModel`, override `build(context)` and
   add triangles to `context.batch.surface(material)` at `context.origin`
   (see `MeshShapes` for helpers, and `BerryBushModel` for an example). Use a
   `ModelAppearance`, and set `occludes = false` and `pick_bounds` on the
   block type.
3. **Per-block state:** subclass `BlockState`, call `emit_changed()` when
   something visible changes (the block is re-meshed), and set an instance as
   the block type's `state_template`.

Only add new blocks at the end of the catalog once saves exist: ids follow
catalog order.

### Berry bushes

`BerryBushState` holds which berries are left (`pick_berry()`,
`remove_berry(slot)`, `regrow()`). Removing a berry re-meshes the bush, and
the other berries stay where they were. Nothing calls this from the UI yet:
a future tool can call it.

### Big blocks

A block type's `footprint_size` says how many cells it fills (the
distillery is `Vector3i(1, 2, 1)`). Its own cell, the base, is the lowest
corner; `BlockBuilder` fills the other cells with `part` blocks whose
`PartState` points back to the base, builds only when they are all free, and
removes them all together. `Footprints` finds a cell's base, so picking,
selecting, removing, describing and fluid ports work from any cell of the
block, and the highlight boxes cover all of it. The base's model draws the
whole block.

### Fluids

Each machine with a `fluid` spec (`FluidBlockSpec`) has a `FluidMachine`:
the `FluidVessel` its In ports fill and the vessels its Out ports draw from.
A tank or a juicer has one vessel for both; a machine whose process takes
fluid in keeps that apart from each fluid it makes, each vessel only taking
its own fluid. The spec's `process` (`FluidProcess`) is what the machine does
each tick: `ProduceProcess` makes a fluid from nothing (a juicer),
`SplitProcess` splits one into several by a recipe (a distillery). Pipes (specs with `conduit` set) join into `FluidNetwork`s,
which pool what their pipes hold; a network's sources are the vessels whose
Out ports touch it and its sinks those whose In ports do. Each tick, machines
run their processes, then each network gives what it holds to
its sinks and takes what it has room for from its sources, both split fairly
by `FluidShare` and limited by each port's rate. An Out port against another
machine's In port is a network with no pipes, which passes fluid straight
across. Amounts are whole millilitres, so nothing is lost to rounding. A
vessel or network holds one fluid and never takes another.

Networks are rebuilt when a fluid block is built or removed, or a port is
switched. Machines keep their contents through a rebuild; pipes keep their
share of what their old network held, and a new block starts empty.

A port's side and its setting live in data: the spec's `ports` names each
port by the cell just outside it, as an offset from the base (for a one-cell
machine, the side's direction; a distillery's top port is `Vector3i(0, 2,
0)`), with the setting it starts with. Settings are 0 Off, 1 In, then 2, 3...
Out for each of the machine's outputs in order. The block's `PortState`
(its `state_template`) keeps the player's changes. `FluidBlockSpec` is a
`PortLayout`, as is `ItemBlockSpec`: `Ports` reads, sets and cycles a port of
any kind, and `FluidPorts` sees only the fluid ones (a hatch is Off to
fluid). Switching a port announces a block change, which re-meshes the
collars and rebuilds the networks.

### Items

Each machine with an `items` spec (`ItemBlockSpec`) has an `ItemMachine`: an
inbox of what came in through its In hatches and an outbox of what it made.
Its `process` (`ItemProcess`) runs each tick: `BottleProcess` pours from the
machine's own fluid vessel (the item system is handed `FluidSystem.get_vessel`
and knows nothing else of fluids) into the bottle `ItemType` that holds it,
and `ShipProcess` empties the inbox, and the `ItemSystem` reports each item
through `shipped`; the game pays its `value` into the `Wallet`. A belt (a
spec with `conveyor` set) has a `BeltLane`: items in order, each so many
steps along it (20 to a belt, 1 a tick, at least 7 apart). Each tick
machines run, each Out hatch puts its next item onto the belt or In hatch it
faces, then every belt moves its items and hands the front one on if the
next belt or In hatch takes it. A belt's way is its `FacingState`, set from
the drag when built and turned by `BlockBuilder.turn`. Items are the same
objects as they move from belt to belt, so `ItemRenderer` can draw each
gliding between where it was at the last tick and where it is now.

Coins are not part of building's rules: tools build through `Purchases`,
which asks the `BlockBuilder`, pays the `BuildItem`'s `price` from the
`Wallet`, and remembers what each block cost to refund it.

### Adding a machine

1. Make a `BlockType` with a `ModelAppearance` (a `CompositeModel` can stack
   existing models, as the juicer does with its tub and the bush) and, if it holds or
   makes fluid, a `FluidBlockSpec` (`capacity_ml`, a `process`, and the
   `level_*` values to show a fill level). For ports, fill in `ports`, set
   `state_template` to a `PortState`, and add a `PortCollarModel` part
   to its `CompositeModel` (`body_reach` is how far its body reaches from the
   cell's centre). For a machine bigger than one cell, set
   `footprint_size`. Set `removable`, and `removes_to` if removing it should
   leave a block behind. A machine that handles items gets an
   `ItemBlockSpec` (a `process`, its hatches in `ports`) and a
   `PortHatchModel` part.
2. Append it to `content/block_catalog.tres`.
3. Add a `BuildItem` for it to `content/build_menu.tres` with an icon
   (`tools/generate_brand_assets.py` draws the current ones; add a drawing
   there), a placement rule and a `price`. Take colours from `Palette`.
4. New fluids are `FluidType` resources in `content/fluids/` (a
   `short_name` is used on port chips), with their colour in `Palette`.
   New ways of handling fluid are `FluidProcess` subclasses in
   `src/fluids/processes/`. New items are `ItemType` resources in
   `content/items/` listed in `content/item_catalog.tres`; new ways of
   handling items are `ItemProcess` subclasses in `src/items/processes/`.
5. Its menu comes from the `MenuSection`s that apply to it (what it makes
   or splits, what it holds, its ports). For something new to show, such as an
   extractor's rate, add a `MenuSection` in `src/view/menu/` and list it in
   `BlockDescriber.standard`.

## License

The game's code and art are under the [MIT License](LICENSE). The Nunito
font in `content/fonts/` keeps its own license, the SIL Open Font License
([OFL.txt](content/fonts/OFL.txt)).
