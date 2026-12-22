# Feedback

Short sounds and haptics for taps, notches and successes.

| Cue | Sound | Haptic | Used for |
|---|---|---|---|
| `thock` | low 135→48 Hz knock | light impact | pressing a button (`Pusher`) |
| `detent` | short 1850→640 Hz tick | selection click | a choice snapping into place, slider notches |
| `click` | short 2200→900 Hz tick | none | waiting steps (scanning) |
| `chime` | C-E-G triad | medium impact | success: paired, sent, setup complete |

- `assets/sounds/*.wav` are made by `dart run tool/synth_sounds.dart` from the
  same oscillator settings as the mockup. Change the tool, not the files.
- Sound plays only when the wearer's "Sounds" preference is on
  (`AppPreferences.soundOn`). Haptics follow the phone's own setting.
- Playback mixes with other audio and respects the silent switch, so music
  keeps playing and a muted phone stays quiet.
- Widgets call `FeedbackScope.cue(context, cue: ...)`; with no scope above
  them (widget tests), nothing plays.
