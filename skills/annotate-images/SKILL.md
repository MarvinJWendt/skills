---
name: annotate-images
description: "Mark up a screenshot or image with boxes, arrows, text labels and redactions. Use when an image has to point at something (a failing line, a wrong value, a button to click) before it goes into an issue, a PR, docs or a chat, and when something private in an image must be blacked out."
---

# Annotate images

The script beside this file draws with ImageMagick and takes any number of shapes in one call. `--help` has the full syntax:

```sh
~/.agents/skills/annotate-images/scripts/annotate.sh --scale 1.92 shot.png shot-annotated.png \
  box 355,265,1350,368 'Issue title' \
  arrow 1330,760,1135,858 'Fails here' \
  redact 10,80,180,175
```

- **Look at the image first.** Open it with your file-reading tool, so you know what is in it and where.
- **Coordinates come from the preview.** Your image viewer shows a large image downscaled and states the factor ("multiply by 1.92"). Read positions off what you see and pass that factor as `--scale`, so you never convert by hand. Pad boxes by a few pixels; a border that touches the text hides it.
- **Mark few things.** One to three marks, each with a short label naming what is wrong or where to look. Arrows point from empty space toward the target, so their label pill sits where it covers nothing.
- **`redact` paints solid black.** Use it, never a blur, for anything private the image must not show: a blur can be partly reversed and still shows the shape of what it hides.
- **View the result.** Look for a label that covers something the reader needs, a box that misses its target, and a redaction that leaves an edge of the secret showing. Adjust the coordinates and run it again until it reads right.

Where `agent-desktop` is installed, `agent-desktop screenshot --app <app> <file>` takes the screenshot of a desktop app.
