# Developer Panorama Studio — Kanicraft v0.3.10

Open the title screen and press **「開発用：360°撮影・6面編集」**.

1. Press **「現在の視点から360°撮影（6面生成）」**. The active menu/game camera position is captured in six 90° directions.
2. Edit each face independently with 90° rotate, horizontal flip, or vertical flip.
3. Press the face's own save button to download it, or **「6面を個別ダウンロード」** to save all six files.

Exact output names:

- `v0.3.10-0.png` — +X / right
- `v0.3.10-1.png` — -X / left
- `v0.3.10-2.png` — +Y / up
- `v0.3.10-3.png` — -Y / down
- `v0.3.10-4.png` — +Z / front
- `v0.3.10-5.png` — -Z / back

The six images are 1024×1024 PNG cube faces. The capture studio is a developer tool opened from the title screen; it is not part of the normal gameplay HUD. The JavaScript API remains available as `window.kaniDevScreenshot(index)` for a single flat screenshot of the current canvas.
