# Juice Game

A 3D RTS / factory hybrid on floating voxel islands, made with Godot 4.8
(GDScript, Compatibility renderer so it runs in the browser).

Right now: a 16x16 floating grass island with berry bushes. Drag empty space
to orbit the camera (horizontal drag spins, vertical drag tilts between 20°
and 80°). Zoom with the mouse wheel, a trackpad pinch or a two-finger pinch.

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
| `src/blocks/` | Concrete blocks with code: the berry bush model and state |
| `src/camera/`, `src/input/` | `OrbitCameraRig`; `PointerGestures` (mouse and touch become press, drag, pinch and wheel); `WorldPointerController` (dragging empty space orbits, pressing a block emits `block_pressed`) |
| `src/world_gen/` | `FloatingIslandGenerator` |
| `content/` | Block resources, the catalog, textures and materials |
| `shaders/` | Terrain (texture array, occlusion, soft light) and vertex-coloured models |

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
`WorldPointerController.block_pressed` is the hook for it.
