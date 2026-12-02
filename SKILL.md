---
name: editing-style-guide
description: Write a measured editing style guide for a brand's video ads, so any editor delivers the same look. Measures the old ad and the reference (frame rate, cuts, frozen end card share, loudness, colours sampled off pixels), ranks the gaps by impact, then locks a style system with exact numbers (palette, type scale, caption modes, motion in frames, pacing, audio targets), build recipes, a reusable shot template, a QC checklist and a change log. Use for "editing style guide", "make our ads look like this reference", "editor SOP", "house style for reels".
---

# Editing style guide

A style guide is useful when two different editors, given the same script, hand back ads that look like they came from the same edit suite. That only happens when every rule is a number someone can check: hex values, pixel sizes, frames, LUFS. "Clean, premium, energetic" lets every editor do something different.

There are two jobs this skill covers:

- **New direction**: the client sends an old ad and a reference they like ("I am seeing a watercolour look and some font wobble"). You work out what the reference is actually doing, measure the gap, and write the new style.
- **House style lock**: the client has approved several ads that agree in spirit but drift in specs (several caption looks, mixed frame rates, a wide loudness spread). You pick one master, lock its specs and write the SOP every editor follows.

Most guides do some of both. The method is the same: measure first, then write rules with numbers.

## When to use

- A brand is moving to a new edit style and the editor needs a spec, not a mood board.
- Several freelancers edit for one account and the output drifts.
- A client keeps giving the same feedback ("too quiet", "skin looks orange", "captions keep changing").

For editing one talking-head ad end to end, use the talking-head-ad-edit skill. For planning one ad second by second, use ad-storyboard-page.

## Inputs you need

1. The files: the old ad(s) and the reference(s), or all the approved ads. Originals, not screen recordings.
2. The brand kit if one exists: licensed font files, logo lockups, colour values. Ask for it before you build; matching a font by eye shows.
3. Any compliance text the ads must carry (a regulator's disclaimer, licence numbers).
4. Where the ads run and the main size (usually 9:16 for Reels and Stories).

## Method

### 1. Measure every file

```bash
scripts/measure_video.sh old_ad.mp4 reference.mp4
```

It prints resolution, frame rate, length, hard cuts, cuts in the first 10 seconds, average shot length, the frozen end card length and its share of runtime, and loudness (integrated LUFS, loudness range, true peak), plus a markdown table you paste into the guide. Check a few of the detected cuts by eye; lower `--scene` if it misses soft cuts.

Then pull frames at about 2 per second across each file, and at full frame rate around every transition and every text entry. You will time moves in frames from these.

Why: "the reference feels more energetic" is not something an editor can act on. "The old ad spends 10.5 s, 35% of its runtime, on a frozen end card; the reference sits at −14.5 LUFS and the old ad at −22" is (example numbers).

### 2. Sample colours off the pixels

```bash
scripts/sample_color.sh reference.mp4 17.4 300 220      # paper background
scripts/sample_color.sh approved_reel.mp4 4.2 610 880   # lit cheek, skin check
```

Sample each brand colour where it appears (logo, headline word, background, grid line, card). Sample skin on a lit cheek, away from forehead shine, on 3 frames per file. Record hex, RGB, hue, saturation and brightness.

Why: eyeballed hex values are usually off by enough to make the new ads look slightly wrong next to the old ones. Sampled values are what the brand actually ships.

### 3. Identify the type

If the type in the reference is the brand's own font, list 4 to 6 letterform tells an editor can check a font file against (double-storey a, the cut of the t, the flag on the 1, circular o, the % sign). Ask the client for the licensed file. If you must stand in, name the closest free font and the tells it passes.

### 4. Write the beat map of each file

For each file, a table: time range, shot, treatment. Then an inventory of what is on screen: backgrounds, graphic devices, caption system, transitions, audio, end card. Describe what is there in specifics ("flat cream fill, machine-ruled grid at about 160 px, no texture"), not in judgements.

### 5. Name the effects worth taking and measure them

For each effect in the reference that you want to keep, write what it is in measurable terms. Example set from a paper-explainer style:

- real scanned paper texture, not a flat fill; a hand-ruled grid whose lines bow;
- a marker ellipse that draws on over 12 frames, ease-out, and overshoots its start so the tail crosses;
- a word entry that arrives blurred and 112% scale and snaps sharp in 3 frames (this is often what clients call "font wobble");
- a split screen that keeps the speaker on screen while a diagram builds;
- one light-leak flash, used once, on the turn from argument to call to action;
- a call-to-action bar that arrives at 60% of the runtime and stays.

For a house-style lock, do the same for each approved file and mark which one is the master template: the one that combines the most approved elements.

### 6. Rank the gaps

A table: number, problem in the old ad, what it costs, fix. Order by impact on results, not by how easy it is. Typical top items: frozen end card eating a third of the runtime, audio several LU below feed level, no claim on screen in the first 1.5 seconds, a template-looking background, captions colliding with headline copy.

State plainly when none of the fixes need a reshoot. That is usually the case, and it changes how fast the client says yes.

### 7. Write the style system with numbers

Sections, each a short table or list:

- **Canvas and delivery**: master size and frame rate (pick one; 25 fps makes 3 and 12 frame timings land exactly), how other ratios are cut from it, the safe zones (for example nothing above 12% or below 88% of frame height, critical type inside a centre square so a 1:1 crop keeps it).
- **Palette**: role, hex, where it appears, rule. Include the one exception (a red used only for strike-outs).
- **Type scale**: role, weight, size on the master canvas, colour; tracking and leading.
- **Captions**: at most two modes, each with font, size, colour, position in pixels, length in words, timing, and where it is never used.
- **Motion**: every move in frames (word entry 3 f, line stack 6 f apart, annotation 12 f, icon entry 8 f, panel slide 10 f, nothing over 12 to 15 f except a typewriter), the easing, and one rule on idle motion.
- **Pacing**: claim on screen by a set time, average shot length targets, a visual change at least every 1.5 s, where the call-to-action bar arrives, end card length (3 to 4 s, and it moves).
- **Audio**: −14 LUFS integrated, true peak −1 dBTP, music bed ducked a set number of dB under the voice, one sound effect per graphic beat (or a stated maximum), and a muted-viewing rule.
- **Grade** (for talking heads): target brightness of a lit cheek on the waveform, target RGB box and hue range, the order of grading steps, and no skin smoothing beyond a set amount.

Why: each line is something an editor or a QC reviewer can check against the export.

### 8. Write the build recipes

For each reusable piece, step-by-step settings in the editor's software: the paper background comp, the word entry, the annotation stroke, the icon style, the split screen, the transition, the call-to-action bar. Say which pieces to build once and never rebuild (rebuilding per project is how a style drifts), and how to package them as templates so later ads are swaps.

### 9. Give a shot template and the variant slots

A reusable structure for a typical ad length: time, beat (hook, tension, wrong answers, the turn, how it works, proof, the number, objection, why us, call to action, end card), shot, treatment. Then list the slots that can be swapped to make new ads cheaply: hook block, proof panel, number stack, talent.

### 10. Add Do, Don't, the QC checklist and the test

- **Do** and **Don't**: 8 to 10 lines each, every line checkable.
- **QC checklist**: grouped by specs, opening, captions, picture, sound, ending; ticked on the exported file, not the timeline. End with a side-by-side check against the master reference on a phone.
- **Test first** (new direction): one controlled test, same script and talent, old edit versus new style. Judge on 3-second hold rate and hold to 50% first; cost per result moves later.
- **Change log** (house style): date, change, approved by. Only the lead editor edits the rules.
- **Open questions** for the client: brand kit, font licence, compliance text.

## Common traps

- **Mood words in the rules.** Every rule needs a number or a named file.
- **Measuring one file.** The gap only shows when the old ad and the reference are measured the same way.
- **Copying the reference's brand.** Take the craft; keep the client's colours, type and logo. If the reference is another brand, list what to drop.
- **Too many devices.** One transition type, one annotation colour, one accent colour. Reuse is what makes it a style.
- **Imperfect type.** Hand-made illustration can wobble; the type stays on its baseline. A fintech or health brand loses trust when the type looks sloppy.
- **Shrinking compliance text** to make room. It stays readable for the full end card.
- **Silent motion graphics.** Moves with no sound read as cheap; give each graphic beat a sound or set a deliberate maximum.

## Worked example (made-up brand, shortened)

Example brand: Northleaf Bonds, a bond investing app. The client sends Old_Ad.mp4 and Reference.mp4.

Measurement (example numbers):

| File | Frame | fps | Length | Hard cuts | Frozen end card | LUFS | LRA |
|---|---|---|---|---|---|---|---|
| Old_Ad.mp4 | 1920x1080 | 29.97 | 30.0 s | 9 | 10.5 s (35%) | −22.0 | 5.0 |
| Reference.mp4 | 1080x1920 | 25 | 58.0 s | 12 | 10.0 s (17%) | −14.5 | 8.0 |

Top three gaps (example):

| # | Problem | Cost | Fix |
|---|---|---|---|
| 1 | 10.5 s frozen end card | 35% of runtime with nothing moving | Cut to 4 s and move the offer to a bar that arrives at 60% |
| 2 | Audio 8 LU below feed level | Sounds quiet next to the feed | Master to −14 LUFS, bed and one effect per graphic beat |
| 3 | No claim in the first 3 s | Opens on a name card | Claim on screen by 1.2 s |

One motion rule (example): word entry over 3 frames at 25 fps: opacity 0 to 100, scale 112 to 103 to 100, blur 40 to 6 to 0.

## What good output looks like

- Every number in the guide came from a measurement or a stated decision.
- An editor can build the first ad from the guide alone; a reviewer can pass or fail an export against the checklist.
- The gap table is ranked by impact and says which fixes need no reshoot.
- The style keeps the client's brand and takes only the craft from the reference.
- A controlled test is proposed before the whole library is rebuilt.

## Scripts

- `scripts/measure_video.sh`: frame, fps, length, cuts, average shot, frozen end card share, LUFS, LRA, true peak for each file, plus a comparison table. Needs ffmpeg (ffprobe comes with it). Run with `--help`.
- `scripts/sample_color.sh`: average colour of a small patch at a given time, as hex, RGB, hue, saturation, brightness and a G minus B skin check. Needs ffmpeg. Run with `--help`.
- `templates/style-guide-outline.md`: the section order for the guide, ready to fill.
