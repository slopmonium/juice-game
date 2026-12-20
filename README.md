# Squeezeworks

A 3D RTS / factory hybrid on floating voxel islands, made with Godot 4.8
(GDScript, Compatibility renderer so it runs in the browser). Clean, toy-like
and bright like a box of plastic toys: berries go in, juice comes out.

Right now: a 16x16 floating grass island with berry bushes, and a build menu
for the first factory parts: juicers, pipes and tanks. Drag empty space to
orbit the camera (horizontal drag spins, vertical drag tilts between 20° and
80°). Zoom with the mouse wheel, a trackpad pinch or a two-finger pinch.

## Playing

The tray of keys at the bottom picks what a tap does (a yellow carriage
slides along the rail under the chosen key):

| Tool | Tap | Drag from a block |
| --- | --- | --- |
| **Look** | Shows what a block holds (and its whole pipe network) | Nothing |
| **Juicer** | Puts a juicer on a berry bush | Nothing |
| **Pipe** | Puts a pipe on the face you tap | Lays a straight line of pipes (up to 64) |
| **Tank** | Puts a tank on the face you tap | Nothing |
| **Remove** | Removes a juicer (the bush comes back), pipe or tank | Nothing |

A white box shows where the block will go; a red dashed one means it can't go
there. Dragging empty space always orbits, whatever the tool. Building is
free.

A juicer is a berry bush in a yellow tub with a blue press above it. It makes
2 ml of berry juice per tick (20 ticks a second, so 40 ml/s) forever, and
holds 100 ml itself; its press works up and down while it can. A tank holds
100 L and shows how full it is; a pipe holds 100 ml, and bands of juice flow
along its window towards the tanks while juice is being made.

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
| `src/voxel/blocks/` | Block definitions: `BlockType` (data), `BlockAppearance` (how a block becomes geometry: `CubeAppearance` or `ModelAppearance`), `BlockModel` (base for custom models), `BlockState` (per-block runtime state), `BlockCatalog` / `BlockRegistry` (numeric ids; 0 is air) |
| `src/voxel/world/` | `VoxelWorld`: block ids and states in 16³ `ChunkData`, announcing changes through `block_changed`. `VoxelRaycast` / `VoxelPicker`: grid raycasts for pointer picking, with no physics engine |
| `src/voxel/meshing/` | `ChunkMesher` asks each block's appearance to add its geometry to a `MeshBatch` (one surface per material). `RoundedCubeBuilder` makes the rounded cubes. `BlockTextureArray` packs every cube texture into one texture array, so all cubes share one material. `VoxelWorldRenderer` keeps a mesh per chunk and rebuilds changed ones |
| `src/blocks/` | Concrete blocks with code: the berry bush model and state, and the juicer, pipe and tank models |
| `src/simulation/` | `SimulationClock`: a fixed 20 ticks a second, separate from the frame rate (`advance(n)` runs ticks at once, for tests) |
| `src/fluids/` | `FluidType` (a liquid), `FluidBlockSpec` (what a block holds or makes), `FluidSystem` (groups connected blocks into `FluidNetwork`s and runs production each tick), `FluidLevelRenderer` (the fill level inside tanks), `FluidFlow` (how far each block is from a working producer) and `FluidFlowRenderer` (the moving bands in pipe windows) |
| `src/building/` | `BuildMenu` / `BuildItem` (what the toolbar offers), `PlacementRule` (`AdjacentPlacement`: in front of a face; `ReplacePlacement`: swaps one block for another), `BlockBuilder` (checks and applies building and removing), `BuildLine` (cells of a dragged line) |
| `src/tools/` | One class per tool (`InspectTool`, `BuildTool`, `RemoveTool`, all `WorldTool`s); `ToolController` forwards pointer events to the active one |
| `src/view/` | `CellHighlighter` (preview boxes), `BlockSelection`, `BlockDescriber` (a `BlockDescription` of a block), the motion pieces (below) and `SkyBackdrop` |
| `src/ui/` | `GameTheme` (fonts and panel styles), `ToolTray` (`ToolKey`s and a `ToolRail`), `BlockInfoPanel` with a `FillGauge` |
| `src/style/` | `Palette`: the Squeezeworks colours, the only place colours are defined |
| `src/camera/`, `src/input/` | `OrbitCameraRig`; `PointerGestures` (mouse and touch become press, drag, pinch and wheel); `WorldPointerController` (dragging empty space orbits, pressing, dragging and releasing on a block go to the active tool) |
| `src/world_gen/` | `FloatingIslandGenerator` |
| `content/` | Block resources, the catalog, textures, materials, icons, the brand mark and the Nunito font |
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
  works it while the block's network is producing and lets it finish its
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

### Fluids

Every block whose type has a `fluid` spec (`FluidBlockSpec`) joins the fluid
network of the fluid blocks it touches. A network is one pool: what the
juicers in it make goes straight into it, and every block in it holds a
share in proportion to its capacity, so tanks fill evenly. Amounts are whole
millilitres, so nothing is lost to rounding. A network holds one fluid and
never merges with a network of another fluid.

Networks are rebuilt only when a fluid block is built or removed. Each new
network keeps the fluid its blocks held; a removed block takes its share with
it, and a new block starts empty.

### Adding a machine

1. Make a `BlockType` with a `ModelAppearance` (a `CompositeModel` can stack
   existing models, as the juicer does with its tub and the bush) and, if it holds or
   makes fluid, a `FluidBlockSpec` (`capacity_ml`, `production_ml_per_tick`,
   `produced_fluid`, and the `level_*` values to show a fill level). Set
   `removable`, and `removes_to` if removing it should leave a block behind.
2. Append it to `content/block_catalog.tres`.
3. Add a `BuildItem` for it to `content/build_menu.tres` with an icon
   (`tools/generate_brand_assets.py` draws the current ones; add a drawing
   there) and a placement rule. Take colours from `Palette`.
4. New fluids are `FluidType` resources in `content/fluids/`.
