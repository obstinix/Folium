# Design

Rubrium looks to the printed book: black ink, white paper, and red for the one line that tells you where you are. The books bring the colour, so the interface stays quiet.

## Name and logo

A rubric is a heading in red, from the time when scribes and early printers set red headings over black text. The logo is a black woodpecker on the spine of a book: its red head is the rubric. `tool/make_icons.py` holds the drawing and writes every icon from it; icons under 50 pixels get a simpler version.

| | On light | On dark |
| --- | --- | --- |
| Ground | `#FFFFFF` | `#151417` |
| Bird, spine and name | `#151417` | `#F6F4F0` |
| Head | `#D92818` | `#FF4B3A` |

The name is set in Eczar (SIL Open Font License 1.1) and used as outlines, in `docs/images/logo-*.svg`. The app does not contain the font. Leave a quarter of the bird's height free around the logo, and do not recolour, tilt or outline it.

## Colour

| Role | Light | Dark | Use |
| --- | --- | --- | --- |
| Ground | `#F5F5F6` | `#111013` | Behind everything |
| Surface | `#FFFFFF` | `#1B1A1E` | Sheets, fields, menus |
| Ink | `#151417` | `#EFEDEA` | Text and icons |
| Muted | `#5D5A62` | `#A3A0A8` | Secondary text |
| Hairline | `#DBD9DF` | `#302E35` | Shelves, dividers, outlines |
| Accent | `#151417` | `#EFEDEA` | Actions and the current choice |
| Ribbon | `#D02414` | `#FF6A5A` | Your place in a book, bookmarks, and warnings. Nothing else. |

Pages have colours of their own, chosen by the reader. Eight of them add a second ink:

| Page | Paper | Ink | Second ink |
| --- | --- | --- | --- |
| Day | `#FFFFFF` | `#16191A` | |
| Linen | `#F1F2EC` | `#1E2421` | |
| Sepia | `#F3E7CF` | `#3F2F1E` | |
| Dusk | `#26302C` | `#D3DBD5` | |
| Night | `#000000` | `#A9B2AD` | |
| Red ink | `#FBFBF8` | `#161518` | `#C4200F` |
| Indigo | `#FBF6E8` | `#1D2F6F` | `#3159BE` |
| Yellowback | `#FFE9A8` | `#1A1F4F` | `#2436B8` |
| Wisteria | `#EFE8FC` | `#2A1550` | `#6D3DB5` |
| Blossom | `#FFE8EE` | `#4A1028` | `#A81C55` |
| Midnight | `#15183A` | `#E4E6F7` | `#FFD166` |
| Pine | `#103C37` | `#DCEBE4` | `#FFC187` |
| Madder | `#3B1019` | `#F6DFDC` | `#FF9A92` |

The second ink prints headings and links, and replaces the accent in the controls over the page. Pages without one print links in red. Text everywhere has a contrast of at least 7:1; links, small text and highlighted words have at least 4.5:1. The tests check this.

No gradients, glows, blur or tinted cards. Shadows appear only on menus and messages that float.

## Type

- **Literata Display**, semibold: screen titles and book titles that stand alone.
- **Atkinson Hyperlegible Next**: everything else in the interface. Its zero has a stroke; that is intended.
- **Literata, Vollkorn, Atkinson, OpenDyslexic**: for reading.

Text follows the system's size setting everywhere, and every screen must work at 200 %.

## Space and shape

Steps of 4, 8, 12, 16, 24 and 40; 20 at the edges of the screen. Corners are 8 for controls, 12 for menus and 14 for sheets. Covers keep their own proportions and stand on a hairline shelf; they are never cropped to match. A book without a cover shows its first page, never an invented picture. Touch targets are at least 48 by 48.

Lists are rows divided by hairlines, not cards.

## Icons

Rubrium draws its own (`lib/ui/icons.dart`): a 24-unit grid, one stroke weight, square joins. Icons without a label need a tooltip, which is also read out by screen readers. Where `excludeSemantics` replaces what a control says, `Semantics` needs the control's `onTap` too, or Switch Access and Voice Access cannot press it; `test/ui_test.dart` checks every screen for that, for names and for a size of 48.

## Motion

160 ms for small changes, 240 ms for sheets and pages, ease-out. Motion shows where something came from. With the system's "remove animations" setting on, pages change at once.

## Words

Sentence case. Buttons say what they do ("Convert 10 books"). Errors say what happened and what can be done, and never blame the reader. The same action has the same name everywhere.

## Screens

Below 720 units wide the sections are in a bar at the bottom, above that in a rail at the side. Reading columns stop growing at a comfortable line length. Check changes on a 320-unit phone at 200 % text, a common phone, a phone on its side, and a tablet, in light and dark.
