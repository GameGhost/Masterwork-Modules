# Provenance

The narration in this voice pack, `assets/audio/vo/en-US/male/` and `assets/audio/vo/en-US/female/`,
is the original English voice-over for *The Cost of Disease*, from Renegade Game Studios' own community-resources
release for *My Father's Work*:

<https://renegadegamestudios.com/blog/my-fathers-work-app-update-community-resources/>

Per that release, individual files may be copied and modified as needed.

- `male/<slug>.ogg` comes from `Assets/SFX/Male VO oggs/<clip>.ogg` in that release.
- `female/<slug>.ogg` comes from `Assets/SFX/female Takes VO oggs/<clip>.ogg`.

Each file is named after the narration slug its passage plays (`audio://vo/<slug>`); `audio-map.json`
at the Masterwork-Modules repo root maps each slug to its passage.

The female track has no `gloomywolvesintro`. The release's female take for that passage is a mismatched
file in the male folder, not a distinct recording, so it was left out rather than guessed at. The
passage plays no narration on the female track.
