# Six-face cubemap — Kanicraft v0.3.10

The developer studio captures six 90-degree cube faces at 1024×1024 and allows each face to be rotated or flipped before download.

| File | Direction |
|---|---|
| `0.png` | +X / right |
| `1.png` | -X / left |
| `2.png` | +Y / up |
| `3.png` | -Y / down |
| `4.png` | +Z / front |
| `5.png` | -Z / back |

To install the edited files, copy the six downloaded images into this folder and rename them `0.png` through `5.png`. They must be square PNGs of equal dimensions. The title background loader reads them in the order above and rotates the cube panorama continuously.
