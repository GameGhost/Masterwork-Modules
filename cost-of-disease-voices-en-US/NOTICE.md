# Provenance

The narration in this voice pack, `assets/audio/vo/en-US/male/` and `assets/audio/vo/en-US/female/`,
is the original English voice-over for *The Cost of Disease*, from Renegade Game Studios' own community-resources
release for *My Father's Work*:

<https://renegadegamestudios.com/blog/my-fathers-work-app-update-community-resources/>

The release page names no licence. It says the files are released "so that interested community
members can continue companion app development efforts independently". Until Renegade Game Studios
states terms, this project treats the material as CC BY-NC-SA 4.0: credited, non-commercial and shared
alike. That is this project's own working assumption, not a licence Renegade Game Studios has given.

- `male/<slug>.ogg` comes from `Assets/SFX/Male VO oggs/<clip>.ogg` in that release.
- `female/<slug>.ogg` comes from `Assets/SFX/female Takes VO oggs/<clip>.ogg`.

Each file is named after the narration slug its passage plays (`audio://vo/<slug>`); `audio-map.json`
at the Masterwork-Modules repo root maps each slug to its passage.

One exception: `female/gloomywolvesintro.ogg` comes from `Assets/SFX/Male VO oggs/GloomeyWolvesIntro-The Order Revealed.ogg`.
Despite its folder, that clip is the female reading of the passage.

## Re-encoding

These files are not the release's own encodes. `scripts/encode-voices.cs` makes them from the release's
original clips, which `scripts/voice-sources.json` names with their SHA-256: mono Ogg Vorbis at libvorbis
quality 0 (about 49 kbit/s), 44.1 kHz as in the originals, with no cuts, trimming or dynamic processing.
Every male file is turned down by 4.1 to 5.1 dB, so its true peak stays at or below −1 dBTP; the
originals peak above 0 dBFS. Female `gloomywolvesintro` is turned down 1.9 dB to match the other female
files, and female `gloomyhunterintro` 0.6 dB to keep its true peak at or below −1 dBTP.
The exact gain for each file is in `scripts/voice-sources.json`.
