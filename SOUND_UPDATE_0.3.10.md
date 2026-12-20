# Kanicraft v0.3.10 — Sound update

## Creature voices

Replaced generic aliases and slow pitch-down playback with dedicated original 24 kHz mono WAV assets for 26 creature profiles and four event types (ambient, hurt, attack, death). The generated voices use a source/filter-inspired construction: irregular glottal pulse trains, moving formant bands, turbulent breath/noise, event-specific envelopes, and creature-specific transient layers. Zombie-family sounds use broken, breath-led multi-part groans with rough vocal texture rather than one sustained rounded vowel. Skeletons use dry brittle clicks and creaks; creepers use a non-tonal hiss; animals have separate pitch/formant ranges and event contours.

These are procedural original sound assets, not field recordings or licensed actor recordings. Regenerate with:

```bash
node scripts/generate-creature-voices.mjs
```

## Block and movement Foley

Replaced material impacts with dedicated transient/resonance designs: stone fracture-like attack, wood body thump, inharmonic metal ring with a short noisy strike, glassy high-frequency fragments, granular sand/gravel, leaf rustle, and separate grass/stone footfalls. Regenerate with:

```bash
node scripts/generate-block-foley.mjs
```

## Playback

Creature samples are no longer globally slowed to 0.72–0.94×. Playback uses native speed with small volume variation, preserving the designed pitch contour and transients. Block placement routes by material family.

## Research references used

- Oxford phonetics, *The Source-Filter Model of Speech Production*: voiced-fold vibration and turbulent airflow are distinct sound sources; aspiration/frication and resonant formants shape the result. https://www.phon.ox.ac.uk/jcoleman/source_filter
- Tokuda, *Non-linear dynamics in mammalian voice production*, Anthropological Science 126(1), 2018: animal calls include harmonic and irregular/atonal behavior, subharmonics, biphonation, and source-filter interaction. https://doi.org/10.1537/ase.171130
- Cho et al., *Unleash Your Inner Monster: A Demonstration of High-Fidelity Human to Non-Human Voice Conversion*, Interspeech 2025: monster voices combine voice-like information with unvoiced breathing/extreme expressions; the documented production pipeline defines a target timbre, records a performed seed voice, then applies processing/modulation. https://www.isca-archive.org/interspeech_2025/cho25c_interspeech.pdf
- Twenty Thousand Hertz, *Creature Speakers*: creature design commonly combines animal source recordings and voice performances, selected by emotional quality, then edited/layered. https://www.20k.org/episodes/creaturespeakers

The present game update applies a simplified procedural source/filter approximation. It does not claim to be a full biomechanical vocal-fold simulation or a trained human-to-monster voice-conversion model.
