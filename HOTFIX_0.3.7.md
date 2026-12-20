# Kanicraft 0.3.7 — inventory, placement and localization update

- Fixed creative inventory classification so chestplates and other armor are categorized under Tools rather than Decorations.
- Block placement now resolves the active held block item to its real block definition and consumes the matching stack, including blocks held from the item inventory.
- Preserved dimension switching behavior: the outgoing dimension's block map and generated-structure state are snapshotted before clearing, and the destination snapshot is restored when returning. Overworld edits are retained during the same play session.
- Added language selection and separate locale files for Japanese (`ja_jp`), English (`en_us`) and Simplified Chinese (`zh_cn`). The locale framework covers core UI labels and the included armor/beacon/emerald item names; untranslated strings currently fall back to Japanese.
- Added/verified beacon crafting recipe and reciprocal emerald-block packing/unpacking recipes.
- Added armor icon aliases and readable fallback glyphs for hotbar entries.

## Validation

Run `bash scripts/qa-0.3.7.sh` and `bash scripts/validate.sh` from this directory.

Browser interaction and visual rendering still require an actual browser session; static checks do not prove mouse/touch behavior or the door appearance on every device.
