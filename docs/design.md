# Design

Folium looks to the bound book: cloth, ink, paper and one red ribbon. The books bring the colour, so the interface stays quiet.

## Colour

| Role | Light | Dark | Use |
| --- | --- | --- | --- |
| Ground | `#F4F6F3` | `#101412` | Behind everything |
| Surface | `#FFFFFF` | `#1A201D` | Sheets, fields, menus |
| Ink | `#18201C` | `#E3E9E5` | Text and icons |
| Muted | `#56625C` | `#98A59E` | Secondary text |
| Hairline | `#D5DCD6` | `#2B332F` | Shelves, dividers, outlines |
| Accent | `#1B5843` | `#8AC9AE` | Actions and the current choice |
| Ribbon | `#B4372A` | `#E2705F` | Your place in a book, and bookmarks. Nothing else. |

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

The second ink prints headings and links, and replaces the accent in the controls over the page. Text on every page has a contrast of at least 7:1; links, small text and highlighted words have at least 4.5:1. The tests check this.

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

Folium draws its own (`lib/ui/icons.dart`): a 24-unit grid, one stroke weight, square joins. Icons without a label need a tooltip, which is also read out by screen readers.

## Motion

160 ms for small changes, 240 ms for sheets and pages, ease-out. Motion shows where something came from. With the system's "remove animations" setting on, pages change at once.

## Words

Sentence case. Buttons say what they do ("Convert 10 books"). Errors say what happened and what can be done, and never blame the reader. The same action has the same name everywhere.

## Screens

Below 720 units wide the sections are in a bar at the bottom, above that in a rail at the side. Reading columns stop growing at a comfortable line length. Check changes on a 320-unit phone at 200 % text, a common phone, a phone on its side, and a tablet, in light and dark.
