# Building and releasing

`.github/workflows/build.yml` builds the web version with a size-optimised
Godot export template compiled from source (pinned Godot 4.8-stable,
Emscripten and SCons; every download is checked against a hash in
`build/versions.env` / `build/requirements.txt`). It:

1. runs `tests/run_tests.gd` headless and checks that `build/juice_game.gdbuild`
   is current;
2. builds the web template (`build/build-template.sh web`), or restores it
   from the cache when none of its inputs changed;
3. exports the game with the official editor and smoke-tests it in headless
   Chrome (`build/web-smoke-test.mjs`);
4. on a `v*` tag, creates a GitHub release with the web build zip and
   publishes the game to GitHub Pages.

Start it by hand from **Actions > Build > Run workflow** to try a build
without releasing. Its build is attached to the run.

## One-time setup on GitHub

- **Settings > Pages > Source:** GitHub Actions.
- **Settings > Environments > github-pages > Deployment branches and tags:**
  add a tag rule `v*` (otherwise only the default branch may deploy).

## Releasing

Create a release with a new `vX.Y.Z` tag on GitHub. The workflow adds its
files to that release and deploys the web version to Pages.

## When the game changes

- **It uses a new engine class** (a node or resource type): regenerate the
  build profile and commit it, or the first CI job fails.

  ```bash
  EDITOR=$(bash build/get-godot-editor.sh /tmp/godot)
  $EDITOR --headless --path . --import
  $EDITOR --headless --path . --script res://build/detect_classes.gd -- build/juice_game.gdbuild
  ```

- **It uses a new engine feature** that `build/custom.py` switches off,
  turn that option back on. Nothing detects this automatically, so play the
  exported build after adding such a feature. Currently off: 2D and 3D physics
  (picking uses `VoxelRaycast`), navigation, audio, gamepads, XR.

## Building the template locally

```bash
pip install --require-hashes --only-binary :all: --no-deps -r build/requirements.txt
source "$(bash build/get-emsdk.sh ../emsdk)"
bash build/build-template.sh web ../godot-build build/templates
godot --headless --path . --export-release Web dist/web/index.html
```

To export with Godot's standard templates instead, clear
**Custom Template > Release** in the Web export preset.

The cache keeps templates for 7 days without use; a scheduled run twice a
week keeps it warm. GitHub disables scheduled workflows after 60 days
without repository activity, and the next tag then rebuilds the template
from scratch, which is harmless.
