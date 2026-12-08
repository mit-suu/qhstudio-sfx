---
name: sfx
description: QH Studio's way to give a finished video its sound - real CC0 foley, ambience and one licensed music track placed on the picture's cue frames, mixed, QA-measured, mastered to -14 LUFS and muxed - using earshot real-sound + sfxwright through tools/audio/sfx. Use whenever the user asks, in Vietnamese or English, to "làm SFX", "làm âm thanh / tiếng động / foley / nhạc nền cho video", "lồng tiếng động", "thêm nhạc + SFX", "sound design", "chấm / sửa âm thanh video", or "làm giống video Phin", for any video in this workspace (channels/, clients/). Not for voice-over or TTS.
---

# sfx: soundtrack for a video in this workspace

The process is the earshot plugin's `real-sound` skill. Load it (Skill `earshot:real-sound`) and follow it; this skill
adds the studio's defaults, tooling and lessons on top. Worked example of every file: `channels/phin/`.

Read before starting: `tools/audio/sfx/README.md` (commands, job layout) and `tools/audio/sfx/BAI_HOC.md` (lessons;
each one cost a fix round on Phin). Talk to the user in Vietnamese.

## Defaults (the user's standing decisions; ask only what the request leaves open)

- Licences: **CC0 only**, from Freesound found through Openverse; read the licence on each item's own Freesound page.
  Other sources, CC BY, or any other download need the user's OK first.
- Gemini listening review (`earshot llm`): only when the user agrees to upload the audio, asked each time.
- Restraint: sound what has a visible cause; leave cuts, scene transitions and "end" marks silent unless asked. One
  material palette per film. Ask the music mood and the feel (calm / punchy) if the request does not say.
- Do not commit unless asked. Media under `audio/assets/` stays out of git.

## Steps

1. `bash tools/audio/sfx/sfx.sh doctor` - fix anything it reports before anything else.
2. Cues: HyperFrames `--silent` film -> write `audio/cue-map.json` (mark names -> kinds, pan, hero events) and run
   `sfx.sh cues <job>`. Other renderers -> write `out/cues.json` from the picture code's timing constants.
3. Decide a sound (or silence) per kind; name the hero moments.
4. Sourcing: one background agent per film (brief from real-sound `templates/prompts/sourcing.md`, plus the defaults
   above), writing `audio/assets/<cat>/`, `audio/assets/manifests/<cat>.json`, `audit.json`. Meanwhile choose and edit
   the music (`sfx.sh arrange`, force `--bpm` when the detected tempo is off; splice phrase start to phrase start) and
   give it a manifest too.
5. Design fragments `audio/design/<cat>.json` (prefixed names), include them in `audio/sounddesign.json`, then loop
   `sfx.sh mix` -> `sfx.sh qa --layers` -> fix until every section is OK (dump samples to read attack/peak; tame
   2-6 kHz; qa_ok only with a written reason).
6. Final picture render, `sfx.sh mux`, then measure: ffprobe (size, fps, AAC 48 kHz stereo), ebur128 (-14 LUFS,
   peak <= -1.5), blackdetect, `earshot timeline --cues out/qa/cues_sounded.json` (sharp foley within one frame),
   `earshot sheet`, `sfx.sh audit` (exit 0, nothing blocked), `sfx.sh credits`.
7. Report the measured numbers, what is silent on purpose, and any substitute sounds (e.g. popcorn for roasting) to
   the user. Add any new lesson to `tools/audio/sfx/BAI_HOC.md`.
