# Source provenance

Each module's `.source/` folder holds the canonical Cradle script source(s) it's extracted from
(`en-US.common.restext` alongside it is hand-maintained, not part of this).

These `.cs` files — currently `cost-of-disease/.source/TheCostofDisease_Eng_v10.cs` — come from
Renegade Game Studios' own community-resources release for *My Father's Work*, the same release
and the same archive/link that `Masterwork` (the code repo)'s
`src/Masterwork.App.Theme.MyFathersWork/NOTICE.md` documents for the app's visual theme assets:

<https://renegadegamestudios.com/blog/my-fathers-work-app-update-community-resources/>

The release page names no licence. It says the files are released "so that interested community
members can continue companion app development efforts independently". Until Renegade Game Studios
states terms, this project treats the material as CC BY-NC-SA 4.0: credited, non-commercial and shared
alike. That is this project's own working assumption, not a licence Renegade Game Studios has given.

This repo keeps each module's own copy of just the script(s) it's extracted from, not the full archive.

The official scenarios' passages and English text were converted from those scripts, so they derive
from the release too, as do the official French in `fr.restext` (see French text below), the audio (see
Audio assets below) and the game's artwork. The conversion to MWS, later edits, hand-authored passages
and layouts, and translations written for this project are its own work, but that gives it no rights to
the text and art underneath, which belong to their respective owners. `LICENSE.md` gives the
licence for this project's own work. `.mwm` bundles never include
`.source/` (see `ModulePackage.WriteToBytes` in the code repo), so a packaged module never
redistributes the Cradle script itself, only Masterwork's own MWS conversion of it.

## French text (`fr.restext`)

Each official scenario's starting `fr.restext` is the official French of its Cradle script, from
the same Renegade Game Studios community-resources release:

<https://renegadegamestudios.com/blog/my-fathers-work-app-update-community-resources/>

| Module | Original release file |
|---|---|
| `a-time-of-war/fr.restext` | `Assets/Scripts/StoryScript/French/ATimeofWarFrench.cs` |
| `cost-of-disease/fr.restext` | `Assets/Scripts/StoryScript/French/TheCostofDiseaseFrench.cs` |
| `fear-of-the-unknown/fr.restext` | `Assets/Scripts/StoryScript/French/FearoftheUnknownFrench.cs` |

The strings were imported once with `Masterwork.Extractor reconcile` (see `docs/extractor.md` in the
code repo), which pairs each French script's strings with the module's English restext keys. The
French scripts themselves aren't kept in this repo. Only their extracted strings are, under this
project's keys. Each string's `# origin:` comment says where it came from (the vocabulary is in
`docs/mws-format-latest.md` §3 in the code repo): `official` and `draft` strings are the release's
French as imported, and any other origin marks a string this project's translate-verify pass revised
or wrote. Each scenario's `.source/_reconcile-report.fr.md` lists the keys the import left without
French.

The release's French is European French (the French edition is Origames' *Le Secret de mon père*)
with no regional vocabulary, so it is served as the generic `fr` culture for every French reader,
not a regional variant.

## Audio assets

Real audio comes from the same Renegade Game Studios community-resources release as the Cradle
source above, not a separate source:

<https://renegadegamestudios.com/blog/my-fathers-work-app-update-community-resources/>

Split the same way the "split ownership" convention already documented in each module's own
`README.md` splits every other asset type: `assets/audio/sfx/` and
`assets/audio/bgm/` are template-canonical (present identically in
`my-fathers-work-template/assets/audio/` and copied verbatim into all three official modules — a
module can still carry its own additional bgm files alongside these, they're just never deleted or
overwritten unless the filename collides). Narration isn't in any module: each scenario's ships in its
own voice pack (see Voiceover below).

| File | Original release file |
|---|---|
| `my-fathers-work-template/assets/audio/sfx/click.ogg` (+ verbatim copy in all 3 modules) | `Assets/New SFX/click-to-continue.ogg` |
| `.../sfx/popup_open.ogg` (+ verbatim copy in all 3 modules) | `Assets/New SFX/Fathers work SFX pt 2/Set up-window appear.ogg` |
| `.../sfx/popup_close.ogg` (+ verbatim copy in all 3 modules) | `Assets/New SFX/Fathers work SFX pt 2/End of round.ogg` |
| `.../sfx/reveal.ogg` (+ verbatim copy in all 3 modules) | `Assets/New SFX/Fathers work SFX pt 2/Reveal.ogg` (the `reveal` layout is shared template chrome, used across all three scenarios — not module-specific, hence template-level rather than module-local) |
| `.../sfx/special_event.ogg` (+ verbatim copy in all 3 modules) | `Assets/New SFX/Fathers work SFX pt 2/Special Event-words appear.ogg` — matches `ViewSpecialEvent.clip` in the reference app, fired the instant its overlay appears. Synthesized as every special-event-marked passage's `audio.on_display` automatically by the extractor (`V2Serializer.HasSpecialEventMarker`, no `--audio-map`-style JSON needed); see `docs/extractor.md` § Special-Event On-Display SFX (code repo) |
| `my-fathers-work-template/assets/audio/bgm/setup_theme.ogg` (+ verbatim copy in all 3 modules) | `Assets/SFX/Fathers work Title theme.ogg` — same source file as the app theme's own `main-menu-theme.ogg` (`Masterwork/src/Masterwork.App.Theme.MyFathersWork/NOTICE.md`), copied separately here since module `audio://` resolution never reaches into the app theme project's own assets. Used as every onboarding (`Setup_0N`) passage's own `audio.music` override |
| `.../bgm/cost_of_disease_theme.ogg` (+ verbatim copy in all 3 modules) | `Assets/SFX/New_8_April/My Fathers Work-OST/Cost of disease theme loop-louder.ogg` |
| `.../bgm/chronicle_part_1.ogg` (+ verbatim copy in all 3 modules) | `Assets/SFX/New_8_April/My Fathers Work-OST/Chronicle Part one_1-2.ogg` |
| `.../bgm/chronicle_part_2.ogg` (+ verbatim copy in all 3 modules) | `Assets/SFX/New_8_April/My Fathers Work-OST/Chronicle Part Two_2-2.ogg` |
| `.../bgm/chronicle_part_3.ogg` (+ verbatim copy in all 3 modules) | `Assets/SFX/New_8_April/My Fathers Work-OST/Chronicle Part  Three.ogg` |

The four `bgm/` tracks above are each module's real `audio.music.default_tracks` (`order: 'sequence'`)
— identical across all three official modules, since none of them had a confirmed distinct
per-scenario theme of their own in the reference project's static `Main.unity` clip mapping. In the
original app these same four files played together as `ViewGenerationEnding`'s own end-of-generation
playlist; used here as each module's general default instead, not scoped to any one popup type.

**Voiceover: the three `<scenario>-voices-en-US/` voice packs.** Each scenario's English narration
is one voice pack with a `male` and a `female` track, at `assets/audio/vo/en-US/<track>/<slug>.ogg`.
Each pack's own `NOTICE.md` gives its provenance. `audio-map.json` (repo root) maps each narrated
passage to its slug: 28 passages, 11 in *A Time of War*, 9 in *The Cost of Disease* and 8 in *Fear of
the Unknown*. Each male file comes from `Assets/SFX/Male VO oggs/<clip>.ogg` and each female file from
`Assets/SFX/female Takes VO oggs/<clip>.ogg` in the community-resources release. The files are
re-encoded from those clips to mono Ogg Vorbis at about 49 kbit/s, with a per-file gain, by
`scripts/encode-voices.cs` (see each pack's `NOTICE.md`).

One exception: *The Cost of Disease*'s female `gloomywolvesintro` comes from the male-take folder,
`Assets/SFX/Male VO oggs/GloomeyWolvesIntro-The Order Revealed.ogg`. Despite its folder and name,
that clip is the female reading of `GloomyWolvesIntro`.

No non-English voiceover exists anywhere in the source material.

**No confirmed per-scenario theme music for *A Time of War* or *Fear of the Unknown*** — unlike
*The Cost of Disease*'s own `cost_of_disease_theme.ogg`, the reference project's static
`Main.unity` clip mapping (`audio-inventory.md` §3/§4) didn't resolve a distinct theme track for
either of the other two scenarios, so their manifests currently have no `audio.music.default_tracks`
entry rather than a guessed one.

Source file paths above are relative to the community-resources release's Unity project root
(`Assets/`). See `docs/mws-format-latest.md` §6 in the code repo for the `audio://` URI scheme these
files are addressed by (`bgm`/`sfx`/`vo` are folder-naming conventions, not enforced categories).
