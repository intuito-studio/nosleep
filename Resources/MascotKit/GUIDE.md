# Make a NoSleep mascot

This folder has everything needed to make a mascot for NoSleep, the Mac menu
bar app.

- `GUIDE.md`: this guide, written for you and your AI agent.
- `mascot.json`: a blank mascot to fill in.
- `example-sprout.json`: a finished one, to see how the parts fit.

## For you

1. Give this whole folder to your AI agent (Claude, or any other that can read
   and write files) and say something like:

   > Read GUIDE.md and fill in mascot.json with a mascot of my own: a sleepy
   > red panda with a striped forehead. Show me a preview before you finish.

2. In NoSleep, open **Settings… → Mascot → Import…** and choose the finished
   `mascot.json`.
3. If NoSleep says something is wrong with the file, paste that message back to
   your agent. Importing a mascot with the same name replaces the old one.

The file stays on your Mac. NoSleep never uploads it.

Use a character you made or have permission to use.

## For the AI agent

Fill in `mascot.json`. It is one JSON file, with no images: every shape is SVG
path data. NoSleep draws the head in three places, so it has to work in all of
them:

- **The menu bar**, 16 points tall, in one colour. Only the head's outline, the
  eyes, and markings with `"menuBar": true` show.
- **The panel**, 20 points tall, in full colour.
- **The whole screen**, as the lid closes: the head rises from the bottom edge
  in tinted glass, its eyes following the pointer.

### The grid

Everything is on a grid 230 wide and 200 tall. `0,0` is the top left and **y
goes down**. On the big screen, everything below about y 174 is under the bottom
edge, and two paws cover the bottom corners. Keep the face above y 165.

### The fields

| Field | What it is |
| --- | --- |
| `format` | Always `1`. |
| `name` | 1 to 40 characters. Shown in Settings. |
| `head` | SVG path data for the whole outline, ears and horns included. It has to stay on the grid and be at least 100 × 100. Aim to fill the grid. |
| `eyes.left`, `eyes.right` | The centre of each eye, `x` and `y`. Left means left on the grid. Each centre has to be inside the head. |
| `eyes.width`, `eyes.height` | The size of each eye, 16 to 100. The eyes can't overlap or reach below y 170. |
| `eyes.shape` | `round` or `square`. |
| `eyes.pupil` | `round`, `slit`, `square`, or `none` for eyes that are lamps, such as a robot's. `round` and `square` pupils are big, about three quarters of the eye. |
| `colors.body` | The coat at the top of the head. It fades down into `shade`. |
| `colors.shade` | The coat at the chin, and the paws. A darker version of `body`. |
| `colors.eyes` | The ring of colour round the pupil. The screen fills with this colour as the lid shuts. |
| `colors.pupils` | The pupils. Very dark, tinted towards the coat rather than pure black. |
| `colors.paws` | Optional. The paws, if they aren't the colour of `shade`: a person's hands, for example. |
| `markings` | Up to 64 shapes on the face, drawn in order, cut off at the head's outline. `[]` for none. |
| `paws` | What grips the screen's edge and swats at the pointer: `paw`, `claw`, `hand` or `mitten`. |
| `tail` | What lashes when the Mac is slapped twice: `slim`, `tapered` or `none`. |

Every colour is `#` and six hex digits, such as `#4a3726`.

Each marking has:

| Field | What it is |
| --- | --- |
| `path` | SVG path data. |
| `color` | Its colour. |
| `fade` | Optional. A second colour the marking fades into, top to bottom. |
| `line` | Optional, 1 to 40. Draws the path as a line this wide with round ends, for a mouth or whiskers. Leave it out to fill the path. |
| `opacity` | Optional, 0.05 to 1. |
| `blur` | Optional, 0 to 20. Softens the edge, for blush, a sheen or a shadow. Above 8 it shows only on the big screen, not in the small icons. |
| `menuBar` | Optional. `true` also cuts the marking out of the menu bar icon. Use it for one or two features that say who this is, such as a nose or a mouth, at least 5 units thick. |

### Paths

All SVG path commands work: `M L H V C S Q T A Z`, in capitals or lower case.
Start with `M`. There is no `transform`, no `<svg>` tag, and no units. Use at
most 4000 commands in a path; a good head needs 10 to 30. The file can be up to
256 KB.

If the head is made of several shapes, draw them all in the same direction
(all clockwise), or they cut holes where they overlap.

### What makes a good one

- Judge the outline alone first. Filled in black at 16 pixels tall, it should
  still say what it is. Ears, horns, hair, leaves or an antenna do this work.
- Copy the proportions of the ones that ship, so yours belongs with them: a
  wide, soft, rounded head; eyes about 44 × 54, low on the face near `y` 116 and
  wide apart near `x` 74 and 156; a tiny mouth near `y` 146, between the eyes
  rather than far below them.
- Leave the light in the eyes to NoSleep. It adds the glints.
- Give it depth with a little shading: `fade` on the big markings, one soft
  white sheen near the top (`opacity` 0.4, `blur` 9), and a blurred blush under
  each eye (`opacity` 0.6, `blur` 4).
- Pick clear, warm colours: one for the coat, one that contrasts for a detail.
  Avoid grey and muddy brown. For `shade`, shift the hue a little as well as
  going darker.
- Keep it symmetrical unless the character isn't. For a point at `x`, the
  mirrored one is at `230 - x`.
- Use a few bold markings rather than many small ones.
- NoSleep draws the eyes, open and shut. Don't draw eyes or eyelids as markings.
- Make an original character. Don't copy one from a film, game, show or brand
  unless the person has the rights to it.

### Before you hand it over

1. Check that the file is valid JSON and every field above is filled in.
2. Draw a preview and look at it: an SVG with `viewBox="0 0 230 200"`, the head
   filled with a gradient from `colors.body` to
   `colors.shade`, then the markings, the eyes and the pupils. Draw
   it again in solid black, 16 pixels tall, with the eyes cut out.
3. Check that no part of the head is outside the grid. Curves can bulge past
   their end points.
4. Show the person the preview, and give them the finished `mascot.json`.
