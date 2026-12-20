# Kani Region (`.kar`) v1

`.kar` is a UTF-8 JSON container. It is intentionally text-readable and editable.

```json
{
  "format": "KAR",
  "formatName": "Kani Region",
  "version": 1,
  "encoding": "UTF-8 JSON / palette-index sparse block records",
  "seed": 1808,
  "dimension": "overworld",
  "palette": ["stone", "grass", "water"],
  "regions": {
    "-1,0": [[255, 4, 0, 0], [255, 5, 0, 2]],
    "0,0": [[0, 5, 0, 1]]
  }
}
```

- Region key `rx,rz` identifies a 256×256 horizontal block area.
- Each block tuple is `[localX, y, localZ, paletteIndex]`.
- Local X/Z are in `[0,255]`; Y is an integer block coordinate.
- Negative world coordinates use mathematical floor division for region selection.
- The palette avoids repeating block names in every tuple.
- Additional optional fields store player pose, health, hunger, hotbar, item stacks, chest contents, mobs, vehicles, and world clock.

Version 1 prioritizes inspectability and simple tooling. It is sparse JSON, not a binary or compressed streaming format. A later version can add chunk-local palettes, delta records, checksums, and append-only region journals without changing the `.kar` extension.

Kanicraft 0.2.1 stores world clock and weather in KAR metadata.

0.2.1 refreshes source texture tiles and rebuilds the atlas.

Kanicraft 0.2.2 keeps the UTF-8 JSON/palette KAR layout unchanged. The 0.2.2 control and item-art refresh does not change the on-disk region encoding.

## Kani Region (`.kar`) v2 — compressed transport

The current exporter writes a four-byte ASCII header followed by a GZIP stream:

- `KARZ`: GZIP-compressed UTF-8 JSON payload. This is the normal export when the browser supports `CompressionStream`.
- `KAR1`: uncompressed UTF-8 JSON payload, used as a compatibility fallback.

The decompressed JSON retains the palette-index region representation and uses `version: 2`. The importer accepts `KARZ`, `KAR1`, and legacy headerless version-1 JSON files. Version 2 also stores equipped armor durability and item durability values.

## 0.2.9 metadata extension

Version 2 block tuples may append optional fluid fields:

`[localX, y, localZ, paletteIndex, fluidLevel, falling, fluidSource]`

Older four-field tuples remain valid. `fluidLevel` is the horizontal flow distance (0–7); `falling` and `fluidSource` are boolean flags encoded as 0/1. Version 2 metadata also stores the remaining underwater air (`air`) alongside armor and tool durability. These fields preserve active fluid behavior, breathing progress, and equipment wear across `.kar` export/import.
