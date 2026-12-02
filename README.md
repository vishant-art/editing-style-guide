# editing-style-guide

Measures an old ad against a reference, ranks the gaps, and writes the brand's editing rules as numbers, with build steps and a QC checklist.

A Claude Code skill. It is part of [cosmisk-skills](https://github.com/vishant-art/cosmisk-skills), a set of skills for running Meta ads for D2C brands. The lessons come from Smashed, our performance marketing agency. Published by [Cosmisk](https://cosmisk.com).

## Install

```bash
git clone https://github.com/vishant-art/editing-style-guide ~/.claude/skills/editing-style-guide
```

Start a new Claude Code session and the skill loads. To use it in one project only, clone it into that project's `.claude/skills/` folder.

## Needs

- ffmpeg with ffprobe, and awk (`brew install ffmpeg` on macOS, `sudo apt install ffmpeg` on Ubuntu).
- The original video files: the old ad and the reference, or all the approved ads. Screen recordings measure wrong.
- The brand kit (licensed font files, logo, colours) if one exists.

## First run

Make a 7-second test ad that ends on a 3-second frozen card, then measure it and sample its colour:

```bash
ffmpeg -y -f lavfi -i "testsrc=size=1080x1920:rate=25:duration=4" -f lavfi -i "color=c=0xE8DCC4:size=1080x1920:rate=25:duration=3" -f lavfi -i "sine=frequency=330:duration=7" -filter_complex "[0][1]concat=n=2:v=1:a=0[v]" -map "[v]" -map 2:a -c:v libx264 -pix_fmt yuv420p -c:a aac test_ad.mp4
bash ~/.claude/skills/editing-style-guide/scripts/measure_video.sh test_ad.mp4
bash ~/.claude/skills/editing-style-guide/scripts/sample_color.sh test_ad.mp4 5.5 300 220
```

The first script prints 1080x1920 at 25 fps, 7.0 s, 1 hard cut, "Frozen end card: 3.0 s (43% of runtime)", the loudness, and a markdown table. The second prints a hex close to #E6DAC3 with its hue, saturation and brightness. Then run `measure_video.sh old_ad.mp4 reference.mp4` on your own files, or tell Claude "write an editing style guide from these ads".

## Inside

- `SKILL.md`: the method and the rules, with the reason for each.
- `scripts/`: helper scripts. Run any of them with `--help` first.

## Use with care

Read the rules in SKILL.md and check what Claude produces before you use it. Example numbers are labelled as examples. Nothing here promises a result.

## Licence

MIT. See [LICENSE](LICENSE).
