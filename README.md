# Babylon Editor

A Visual Studio Code extension that renders 3D model files directly inside the editor using [Babylon.js](https://www.babylonjs.com/). Open a model to inspect it in an interactive viewport, then edit its nodes, materials, bones, animations and vertices and save it back — no external tools or web server required.

## Open source

Babylon Editor is an open source project under the [MIT license](LICENSE). Its source code is on GitHub: **[github.com/NineBitsLTD/babylon-editor](https://github.com/NineBitsLTD/babylon-editor)**.

The requirements and how to install the extension or build it from source are described after the features: [Requirements](#requirements), [Getting started (development)](#getting-started-development), [Packaging and installing](#packaging-and-installing).

## Features

- **3D view** — open a supported model file and it renders immediately in an interactive Babylon.js viewport, with camera auto-orbit (off on open, toggle in the playback bar at the bottom of the view). Drag with the left button to rotate, with the right button to move the model, scroll to zoom; the home button in the view bar at the top resets the view.
- **Animations** — pick a clip in the model tree; the inspector lists all animated bones with their position, rotation or scaling (switch above the table) at a selected frame, as a table or as graphs (curves per frame with draggable keys, horizontal and vertical zoom) (the first frame by default; step with **Prev** / **Next**). Edit a value to change the pose at that frame — a key is created if the frame has none (◆ marks existing keys). **Play** plays the clip and turns into **Pause** while it plays; the playback bar at the bottom of the view has play/pause and a seek slider, with tags of the mesh, the skeleton and the current clip above it; click a tag to open its object in the inspector and select it in the model tree. glTF animation groups and the named animation ranges of `.babylon` skeletons are both listed.
- **Cursor modes** — the toolbar (next to the layouts) switches what the left button does in every view: **View** (V, turns the camera) and **Edit** — the left button selects (a click or a rectangle; Shift adds, Option / Alt takes out) and the camera turns with the middle button. A click or a rectangle on bones or on vertices of any visible mesh opens their skeleton or mesh in the inspector with them selected. The tools **Move** (W), **Rotate** (E) and **Scale** (R) show a gizmo at the centre of the selection, as in 3ds Max: selected vertices move where they are drawn (also on an animated mesh), selected bones change the pose of the inspector — the rest or bind pose of the skeleton inspector, a key at the shown frame of the clip inspector. The normals around moved vertices are made again. **Local axes** (X) turns the gizmo to the axes of the first selected bone (or of the mesh) instead of the world axes. Each drag is one undo step.
- **Selection rectangle** — in Edit the left button draws a selection rectangle: it selects the bones whose joints it holds while a skeleton is shown, else the vertices of the mesh shown in the inspector that no polygon hides (all of them in the lines view). Shift adds to the selection, Option / Alt takes out — also for a click on a bone or a vertex.
- **Vertices** — while a mesh is shown in the inspector, a click on one of its vertices in the 3D view selects it in the vertex table; Shift+click (there or in the table) selects several. A right click on the selection deletes the vertices (with the triangles that use them) or merges them into one at their centre.
- **Remove hidden geometry** — the mesh inspector (and the inspector of a node above meshes, for each of them) removes the triangles the outside air never reaches — walls inside the solid, shells inside shells, closed voids — and the vertices no triangle uses. The mesh is put into a grid and the air is flooded in from outside, so a hole of any shape (a spiral, a cavity with an opening) stays a surface; openings narrower than about two cells of the grid (asked, 256 along the longest side by default) count as closed. Each mesh is tested alone, in the positions of the file. One undo step.
- **Merge meshes** — the inspector of a node above several meshes merges them into the first one (`.babylon` documents): one sub-mesh per material, a multi-material when there are several; skinned meshes must share the skeleton and the space, meshes with morph targets are not merged. One undo step.
- **Weld vertices** — the mesh inspector (and, for all meshes at once, the inspector of a node above them: **Weld vertices of N meshes**, one undo step) asks a distance in the coordinates of its vertex table (0 by default: only points at the same position) and merges the vertices no farther apart into one (as low-poly, flat-shaded models repeat them per face) and gives them smooth normals; texture seams keep their vertices, and so do vertices a morph target moves apart; the morph targets are welded with the mesh. One undo step.
- **Skeleton mode** — selecting a skeleton or a clip shows the bones as pyramids pointing from each joint to its child joints (the selected bone is highlighted; click a bone to select it in the inspector, click it again to deselect). The skeleton inspector lists all bones as a table (bones are not listed in the tree) with a **Rest | Bind** switch: the rest pose is editable; the bind pose (where the joints sit relative to the mesh) is editable too, with a warning that it changes how every animation deforms the mesh, and a **Move children** toggle (move the child joints with the edited bone or keep them in place). The **Rest pose** / **Bind pose** button next to the switch stops the animation and the auto-orbit and shows that pose. Double-click a bone name to rename it. **Bind to current pose** binds the meshes in the pose shown (a rest pose or a frame of a clip): they keep their shape in it and the animations deform them from it. **Automatic weights** gives every vertex the nearest bones (up to 4, by distance; IK and pole target bones are left out). The Skin cells of the vertex table are edited as `<bone> <weight>`; the other weights of the vertex are scaled to add up to 1. **Rest from bind** makes the bind pose of every bone its rest pose (animations are not changed). Shift+click selects several bones (in the table or on the bones in the 3D view); a right click on the selection hides, shows or deletes them all at once. A right click on a bone in the table gives its commands: **Rename…**, **Hide / Show in the 3D view** and **Delete bone** (its child bones and nodes hang from its parent and keep their place and their animation, its vertex weights go to its parent; one undo step; `.babylon` text and converted models). Toggles in the view bar at the top of the model view show or hide the mesh and the bones (both are shown by default); they are there whenever the current clip animates a skeleton and show its bones outside skeleton mode.
- **Tree editing** — right-click a section to add an object (mesh, material, texture, skeleton, clip, camera, light), right-click an object to rename or delete it. **Copy** / **Paste** in the context menu copy a node, a skeleton or a clip to the same or another model, also in another window: right-click it → **Copy**, right-click **Nodes**, **Skeletons** or **Animations** → **Paste**. A clip finds its bones and nodes by name: a frame range of a `.babylon` timeline is appended to the end of the timeline of the chosen skeleton as a new range, a glTF animation group becomes a new group. A model keeps one kind of clips, so a clip of the other kind is converted: a glTF group becomes bone matrices keyed on every frame, a frame range becomes position / rotation / scaling tracks of the joint nodes; Paste mirrors the motion between glTF's right-handed and Babylon's left-handed space. A clip pasted onto another skeleton (or converted) asks how to take it: **Retarget** applies it to a skeleton of other proportions, size, bone axes or rest pose — each bone turns from its own rest pose the way the source bone turns from its rest pose, the bone lengths stay those of the target and the moves (e.g. of the hips) are scaled to its size; for the best result the rest poses should match (both a T-pose, say) and the models face the same way; **all channels** takes the clip as it is, **rotations only** keeps the positions of the rest pose. Tracks without a matching bone or node are reported. A node is copied with the hierarchy below it; its meshes get their own vertices (positions, normals, UVs, bone weights); in the same file the copy shares the materials and the skeleton and keeps the parent, in another file it gets copies of them. A pasted skeleton (bones, bone animations, clip ranges) is bound to no mesh until a mesh picks it. Changed objects are colored like changed files (M / A) until the file is saved. Clicking a section only expands it; clicking the shown object again goes back to the file view (also the ← button in the inspector).
- **Model tree in the Explorer** — the **Babylon Model** view in the Explorer sidebar lists nodes, materials, textures, skeletons and animations of the active model; selecting an item opens it in the inspector. The tree lists root nodes only: the transform nodes and meshes below a node are the **Nodes** and **Parts** lists of its inspector, the textures of a material its **Textures** list (with the slot, e.g. diffuse / ambient). A list entry opens like an accordion (one at a time) with the main properties and **Open** (its own inspector, ← returns), **Rename…** and **Delete**.
- **File fields** — before an item is selected, the inspector shows the values of the file that are not in the tree: for `.babylon` all scene fields of the format (producer, autoClear, clearColor, gravity, collisions, physics, auto-animate, fog, …; editable — fields the file does not have yet are shown dimmed with Babylon's default and are added when set), for glTF the asset info and counts, for OBJ/STL/PLY their header.
- **All format fields** — every inspector also lists the other fields of the `.babylon` format for that object (mesh, material, texture, camera, light, shadow generator, skeleton), including those the file does not set.
- **Cameras and lights** — the tree lists the cameras and lights of the model (a light's shadow generator is its child) with editable properties.
- **Scale a skeleton** — **Scale…** in the skeleton inspector scales the skeleton and the meshes it deforms by a factor (e.g. 0.01 for centimeters to meters), baked into the bones, their animations and the vertices, with no scaling left in the hierarchy; one undo step. Morph targets are not scaled. To resize a character without changing its data, scale the mesh or (glTF) its parent node instead.
- **Skinning** — the mesh inspector picks the skeleton that deforms the mesh (one per mesh; skeletons with too few bones for its vertices are disabled), opens it with the button next to it, shows the bone influencers and, in the **Skin** group of the vertex table, the bones and weights of each vertex. The back button of an inspector returns to the inspector it was opened from.
- **Inspector** — always shown next to the 3D view: an inspector (drag its left edge to resize, double-click to reset) with editable properties: node name/transform/material, material colors and parameters, texture UV settings, bone rest pose, clip name and frame range, bone transforms per frame (edit, delete keys) and vertex positions/normals/UVs. The selection is highlighted in the 3D view. Undo/redo and dirty state work as in any VS Code editor.
- **One format for editing** — `.glb`, `.gltf`, `.obj` and `.stl` files are converted to a clean `.babylon` document when opened (`Street.obj.babylon`): the 3D editor, the raw text and the compact view work on it like on a `.babylon` file, and saving converts it back into the original file (`.gltf` cannot be written back: use Save Model As). Formats that cannot hold everything (OBJ and STL drop skeletons, animations, cameras and lights) are named once per session before saving.
- **Frames** — for models whose clips are ranges of one timeline, the first item of Animations shows all frames of all bones (table and graph) and plays the whole timeline; the graph marks every clip with a colored band. **Remove empty ranges** marks the runs of frames without keys (click one to keep it, it turns dark) and **Delete** removes the marked ones, moving the following frames and clips back. **Renumber** in a clip inspector removes the frames without keys of that clip.
- **Save Model As…** (Ctrl/Cmd+Shift+S, or the `…` menu of the editor title) — writes the model as `.babylon`, `.glb`, `.obj` or `.stl`, in every Babylon editor (also for models opened without conversion, e.g. very large ones). VS Code's own **File → Save As…** of such a model follows the extension of the chosen file too.
- **Smaller files** — the setting `babylonEditor.minifyBabylon` writes the `.babylon` documents the editor makes (converted models, Save Model As) without line breaks (about a quarter smaller). In the `…` menu of a `.babylon` model: **Round Numbers…** rounds every number with a fraction to N decimals (5 by default) and **Reduce Animation Keys…** removes the keys the others give back within a tolerance (0.0001 by default; keys at the edges of clips stay). On the wolf model of the tests all three make the file 58% smaller, the vertices moving at most about a millimetre in the clips. Both are one undo step; save the file to keep them.
- **View switch** — the toolbar shows the model, the inspector or both (Desktop). Desktop opens a menu of layouts: the inspector on the left or the right with one to four camera views. Each view shows the directions of the world axes (top left, turning with its camera) and a camera tag (top right): click it to choose the camera of the view; the view under the mouse is the one you move. A click on a view selects it (framed): the view bar at the top shows and changes its settings only — render mode (with textures, without textures, or as thin lines in a color that stands out from the background), vertices (points over any mode; points behind polygons are hidden), normals (a short line along the normal of every vertex), bone axes (X red, Y green, Z blue at each joint: how each bone is turned), mesh and bones; the settings belong to the camera and move with it; Top, Side and Front view start as lines with vertices — and the home button resets its camera. **Cameras** in the model tree lists the preview camera and the orthographic base cameras **Top view**, **Side view** and **Front view** (a layout of four views shows them all by default), the cameras of the file (pinned) and virtual cameras: **Add…** makes a virtual camera in memory (kept while the editor tab lives), and **Add to scene (file)** in its inspector puts it into the file — or takes a file camera out of the file, keeping it as a virtual one. Moving a camera of the file in a view does not change the file (edit it in the inspector). With more than one camera the Model button opens a menu of the camera to show the model alone with; the model view has a view bar at the top (the render mode: with textures, without textures or as lines; the mesh and bones toggles; reset view) and a playback bar at the bottom (auto-orbit, play/pause, seek slider) with the tags of the current clip, mesh and skeleton above it.
- **Parts and textures** — a part of a mesh can be hidden in the 3D view (eye button in the Parts list; the file is not changed); material texture slots are picked from the model's textures; the texture inspector shows a preview of the image.
- **Texture image menu** — click (or right-click) the texture preview for its commands:
  - **Save to disk…** — writes the image as a file (an embedded base64 image is decoded to its bytes; an image that exists only on the GPU, e.g. of a glTF buffer, is saved as PNG);
  - **Replace from disk…** / **Paste from clipboard** — replaces the image with a PNG, JPEG, WebP, GIF or BMP file, or with an image, a data url or bare base64 from the clipboard; the new image is stretched to the size of the texture and written in its type. In a `.babylon` document it is embedded as `base64String` in every material that uses the texture (one undo step; an external image file is not changed);
  - **Copy image** (as PNG) and **Copy base64** (as a `data:image/…;base64,…` url).
- **UV layout** — **Show UV layout** in the same menu lays the triangles of the meshes that use the texture over the preview and shades the areas no triangle maps; the line color is picked next to it (cyan, inverted cyan or any color). **Copy UV layout** copies that image as a PNG of the texture size with a transparent background, to lay over the texture in an image editor. Whether the layout is shown and its color are kept between sessions. The texture transform (scale, offset, rotation) is not applied; triangles of a repeated texture are moved into the first tile.
- **Saving** — `.babylon` documents are saved as their text. `.gltf` / `.gltf2` cannot be written back (use **Save Model As…**); `.ply`, `.splat` and `.spz` are view-only for now. A model too large to edit as text (over ~48 MB as `.babylon`) opens in the binary editor instead, which regenerates the file on save.
- **Local resource resolution** — external resources referenced by a model (textures, `.bin` buffers, `.mtl` files) are loaded from the model folder through the webview (the workspace folder is a local resource root), so multi-file glTF scenes and relative paths like `../textures/a.png` work out of the box.

### Supported formats

`.babylon`, `.glb`, `.gltf`, `.gltf2`, `.obj`, `.stl`, `.ply`, `.splat`, `.spz`

**One document, three views (`.babylon`)** — the 3D editor, the raw text and the compact text show the same document live: an edit in any of them appears in the others at once, Undo/Redo works across them, and saving writes the text as it is (the file is not regenerated). The 3D editor can be split into two views. While the text is broken (not valid JSON) the 3D view keeps the last model and shows a format error. **Ctrl/Cmd+S** first checks that the model loads and asks before saving a file that does not.

**Compact text view** — a `.babylon` file opened as text (**Reopen Editor With… → Text Editor**, or **Open as Compact Text** in the Explorer context menu / the editor title) is shown as small, fully highlighted JSON: vertex buffers, animation keys and embedded textures are replaced by `"…#12"` placeholders. Click **Expand** above a placeholder to insert its values and edit them; on save the remaining values are written back unchanged. **Open as Raw Text** shows the unchanged file; the title buttons **Open as Compact Text** / **Open as Raw Text** switch between the two views in the same tab, and **Open in Babylon Editor** replaces the text with the 3D editor (the 3D editor title has the two text buttons); the `babylonEditor.collapseTextEditor` setting turns the collapsed view off.

`.babylon`, `.gltf` and `.gltf2` are JSON: opened with **Reopen Editor With… → Text Editor** they get the JSON highlighting, formatting and validation of VS Code.

## Requirements

- Visual Studio Code `^1.107.0`
- Node.js (with `npm`) to build and package the extension from source

## Getting started (development)

The extension entry point is the **bundled** output in `dist/`, not `src/` — so you must build (or watch) before launching.

```bash
npm install        # install dependencies
npm run watch      # build once, then rebuild on change (esbuild + sass)
```

Then press **F5** in VS Code to launch the "Run Extension" configuration (`.vscode/` is not in the repository; create `.vscode/launch.json` once):

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Run Extension",
      "type": "extensionHost",
      "request": "launch",
      "args": ["--extensionDevelopmentPath=${workspaceFolder}"]
    }
  ]
}
```

This opens a second VS Code window (the Extension Development Host) with the extension loaded. In that window:

- open any supported model file → it opens in the **Babylon Editor** custom editor.

For a one-off production build without watchers:

```bash
npm run build      # clean → bundle extension + webview + css → copy codicons and assets into dist/
```

## Packaging and installing

```bash
npm install        # also installs @vscode/vsce (a dev dependency)
npm run pack       # vsce runs npm run build (vscode:prepublish), then packs babylon-editor-<version>.vsix into the project folder
```

Install the package in VS Code with **Extensions: Install from VSIX…** (Command Palette, the `…` menu of the Extensions view, or right-click the `.vsix` in the Explorer → **Install Extension VSIX**), then run **Developer: Reload Window**. Raise `version` in `package.json` before packaging an update.

> **Note:** viewing happens entirely inside VS Code webviews — there is no HTTP server or standalone browser mode. To inspect a model outside VS Code, use a hosted viewer such as the [Babylon.js Sandbox](https://sandbox.babylonjs.com/).

## Architecture

Source is authored as **ESM** and bundled with **esbuild** into two targets, each running in a different environment:

| Target | Source | Output | Runtime |
| --- | --- | --- | --- |
| Extension host | `src/extension.js` | `dist/extension.cjs` | Node (VS Code extension host) |
| Editor webview | `src/editor.js` | `dist/js/editor.js` | Browser sandbox — uses `@babylonjs/core` (raw `Engine` + `Scene`) |

Key pieces:

- **The text is the document (`.babylon`)** — `BabylonTextEditor` is a custom text editor: the raw `TextDocument` is the only state. A 3D edit is turned into patches of the values it changed (`BabylonJsonBinding`), written in place into the text through the JSON index of the document (`JsonIndex`) as one undo step; a text change is applied to the model in place, or reloads it when the structure changed. The compact view (`BabylonTextProvider`, `collapseBabylon`) is a live projection of the same text.
- **Converted models** — `ConvertedModels` serves `.glb`, `.gltf`, `.obj` and `.stl` files as `.babylon` documents (`babylon-model:` scheme): reading converts the model, saving converts it back. Conversions, exports and the save check run in a webview (`WebviewTasks`, `ModelConverter`), because they need the Babylon engine.
- **`BabylonDocument`** wraps the raw file bytes of the binary editor (view-only formats and very large models) and derives the file type, MIME type (magic-byte sniffing), and an exact copy of the bytes for the webview.
- **Host services** — `WebviewFiles` gives the webviews file dialogs, the text clipboard and notifications (`HostRequests` on the webview side).
- **`VSCodeFSProvider`** implements Babylon's `IOfflineProvider` over `vscode.workspace.fs`; it is not wired in (it imports `vscode`, so it cannot run in the webview).
- **Content Security Policy** — the webview pages run only their own scripts (by nonce) and Babylon's decoders from `cdn.babylonjs.com` (needed for Draco / meshopt / KTX2 compressed glTF); everything else is loaded from the extension and the model folder.
- The webview HTML is generated by a small **custom JSX runtime** (`src/utils/jsx-runtime.js`) that renders JSX to HTML strings — this project does **not** use React.

The webview receives file metadata via an injected `window.payload` object and the model bytes via `postMessage` (sent once the webview reports it is ready). Relative resources (textures, `.bin`, `.mtl`) are loaded from the model folder through its webview URI (`payload.rootUrl`).

## Project layout

```
src/
  extension.js              # extension entry point (activate / commands)
  editor.js                 # editor webview entry (@babylonjs/core): scene, views, model loading, host messages
  editor/                   # webview modules:
                            #   UI widgets: Toolbar, PropertyPanel, DataTable, CurveTable, PanelResizer, PopupMenu,
                            #   EditHistory (+ DocumentEditHistory), ModelTreeBridge, HostRequests
                            #   model logic: AnimationController, CameraController, SelectionHighlighter, SkeletonView,
                            #   ModelOutline, ModelProperties, ClipFrameEditor, ModelEdits, ModelSerializer, ModelConverter,
                            #   BabylonJsonBinding, BabylonFileSchema, FileInfo, TextureImage, UvLayout
  components/               # extension host: BabylonEditor (binary editor, webview setup), BabylonTextEditor (.babylon),
                            # BabylonTextProvider (compact view), ConvertedModels, JsonDocuments, ModelTreeProvider
                            # (Explorer view), WebviewTasks, WebviewFiles, BabylonDocument, VSCodeFSProvider
  utils/                    # parsers (glb/babylon/obj), JsonIndex, collapseBabylon, mime/extension/base64 helpers, jsx-runtime
  scss/                     # editor.scss → compiled to dist/css/
resources/                  # icon of the "Open in Babylon Editor" title button (light / dark); icon.png, the extension icon,
                            # made by scripts/make-icon.swift from its source icon-space.svg (the icon of the universe page of gw, kept in the package too) with the label BABYLON
scripts/                    # make-icon.swift (swift scripts/make-icon.swift, macOS)
dist/                       # bundled output loaded by VS Code (git-ignored)
```

## Build scripts

| Script | Purpose |
| --- | --- |
| `npm run build` | Full production build into `dist/` |
| `npm run watch` | Build once, then run all esbuild/sass watchers concurrently |
| `npm run pack` | Build, then pack the extension into a `.vsix` |
| `build:js` / `build:js-editor` / `build:css` | Rebuild a single target |

## License

MIT © 2026 NineBits LLC — see the `LICENSE` file.
