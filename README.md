# Campfire Tales

Every fire has a story. Every road carries a rumour.

Campfire Tales is a roleplaying journal and player-to-player rumour network for World of Warcraft. Write down the tales your character knows, tell them aloud a passage at a time, record a storyteller's words as they speak, and pass stories along to friends who choose to accept them. It needs no other add-ons; Total RP 3 support is optional.

## Features

- **Journal.** Tales and rumours per character, with tags, places, sources, reliability labels, favourites, search and private notes.
- **Tell aloud.** Narrate a saved story into Say, Emote, Party, Raid, Guild or Yell one passage at a time, with a confirmation before the first passage on each channel.
- **Listen and capture.** Record one storyteller's chat into a draft you review before saving. Nothing is recorded unless you start listening.
- **Pass along.** Offer saved entries to your party, raid, guild or named players through add-on messages. Recipients choose Accept, Decline, Review or Later, and the sharer gets a private receipt when an entry is accepted.
- **Sharing permissions.** Public, Personal, Confidential, Anonymous, Retelling and Private, carried with each entry and respected by every sharing, narration and backup action.
- **Living folklore.** Retell a permitted story as your own linked version and follow its lineage.
- **World Library.** An optional catalogue of original tales and rumours by city, zone, dungeon, raid, race, faction and class. Nothing is added to your journal until you choose Learn entry.
- **Collected books.** Pages of in-game books you read are saved to a searchable, read-only bookshelf.
- **Backups.** Copy-and-paste text backups that leave out private and confidential material.
- **Total RP 3.** Optional: shows RP names and IC/OOC status, can warn before contacting an OOC player and can hold new invitations while you are OOC.
- **Minimap button.** Left-click for the journal, right-click for the World Library, drag to move.
- **Quest hooks.** With The Wayward Quill installed, turn a permitted tale into a quest draft and bring a public recap of the quest back as a new tale.
- **Quiet Horizon.** With Quiet Horizon installed, open the illustrations linked to a permitted tale.
- **Guided help.** Optional in-game lessons (`/cft tutorial`, or Shift-click the minimap button) with search, replay and adjustable text size.
- **Folklore workshop.** `/bcfolklore` groups saved tales into anthologies, keeps retellings linked to their source and turns a reviewed public Quill recap into a new private tale.
- **Connected Compass.** `/bc` opens a shared hub for the Broken Compass addons you have installed: title search, review shortcuts and notices. Shift-right-click any Broken Compass minimap button to open it.
- **Listening bell.** While you listen, a bell shows over the storyteller's nameplate where the client allows it. `/cft beacon off` hides it.
- **Profile companions.** Optional MyRolePlay and MSP names fill in alongside Total RP 3. Nothing is requested or broadcast.

## Editions

Campfire Tales is built for two clients from the same code and ships as one download on [CurseForge](https://www.curseforge.com/projects/1856950). Install it into either client and it loads the right edition.

| Edition | Client | Interface | World Library |
| --- | --- | --- | --- |
| Retail | World of Warcraft (Midnight) | 120107 | 1,163 entries |
| Forever | World of Warcraft: Forever | 16001 | 589 entries |

The editions share the journal, storytelling, sharing, backup and book features. They differ in their World Library, which follows each client's world: Retail covers Azeroth up to Midnight, and Forever covers its own roster, including Zephras Isle, the Skyborne and Forever's dungeons, raids and factions. Players exchange stories with others on the same client.

## Installing

The easiest way is a CurseForge-compatible add-on manager, which picks the right edition for each client.

To install by hand:

1. Close the game completely.
2. Download the release for your client and extract the `CampfireTales` folder into the matching folder:
   - Retail: `World of Warcraft\_retail_\Interface\AddOns\`
   - Forever: `World of Warcraft\_forever_\Interface\AddOns\`
3. Check that you have `Interface\AddOns\CampfireTales\CampfireTales_Mainline.toc` (Retail) or `CampfireTales_Camelot.toc` (Forever).
4. Start the game and enable Campfire Tales on the character select screen.

When updating, replace the files in the existing `CampfireTales` folder. Keep your `WTF` folder: your journal lives in the character's `CampfireTales.lua` saved variables file. Old `Gathering.lua` and `Circles.lua` files from earlier versions are no longer loaded and can be deleted.

Install each edition in its own client folder. The two installations are separate; use the permission-aware text backup to move shareable stories between them.

## Getting started

- `/cft` or `/campfire` opens the journal. The minimap button does the same.
- `/cft library` opens the World Library and `/cft books` your collected books.
- `/cft backup` opens Backup / Restore.
- `/cft target` opens the Target / RP panel for your current target.
- `/cft minimap show`, `hide` and `reset` control the minimap button.
- `/cft horizon` opens the selected entry in Quiet Horizon.
- `/cft tutorial` starts or resumes the guided lessons; `/cft tutorial replay` starts over.
- `/bcfolklore` opens the folklore workshop and `/bc` the Connected Compass hub.

The addon folder also has `START-HERE.txt` (the lessons in text), `REFERENCE.txt` (full walkthroughs), `ROLEPLAY-CARD.txt` and `COLLECTION-START.txt`.

The [user guide](docs/guide.md) walks through every feature with examples, including a three-player quick start. Changes are listed in the [changelog](CHANGELOG.md).

## Limits

500 journal entries, 60 pending offers and 12,000 bytes of text per entry. Long transfers are throttled and can take a minute or more. When the game restricts chat, Campfire Tales pauses messaging and listening rather than trying to get around it.

## Thanks

Daniel, Joanna, Rani and Cait: thank you for testing Campfire Tales, reporting bugs and shaping the journal from its earliest builds.

## Support

If you enjoy the add-on and want to support its development, the creator is on Ko-fi: https://ko-fi.com/bc2026. Support is optional; every feature and bundled story works without it.

## Development

Both editions build from this repository. The TOC files decide what each client loads:

- `CampfireTales_Mainline.toc` (Retail) loads the shared files and the `Retail*.lua` library packs.
- `CampfireTales_Camelot.toc` (Forever) loads the shared files and the `Forever*.lua` library packs. Forever reads this file in preference to `_Mainline.toc`.
- `## X-Edition` in each TOC sets `CT.edition`. `CT.version` is `@project-version@`, which the packager replaces with the release tag, so an unpackaged checkout shows that placeholder in the journal header.

| Files | Purpose |
| --- | --- |
| `Core.lua` | Data model, storage, capture, narration and API guards |
| `Roleplay.lua` | Optional Total RP 3 bridge and targeted requests |
| `Permissions.lua` | Sharing permission rules |
| `QuestBridge.lua`, `HorizonBridge.lua` | Optional links to The Wayward Quill and Quiet Horizon |
| `Library*.lua` | World Library content shared by both editions |
| `Retail*.lua`, `Forever*.lua` | Edition-only library content |
| `Library.lua` | Library index, search, filters and Learn |
| `Network.lua` | Add-on message protocol, offers and receipts |
| `Books.lua` | Collected books |
| `Backup.lua`, `Editor.lua`, `Journal.lua`, `Minimap.lua` | Backups, text editor, journal window and minimap button |

Checks, run from the repository root with Python 3:

```sh
py scripts/verify_editions.py --forever-zip PATH --retail-zip PATH
py scripts/check_package.py
```

`verify_editions.py` runs each TOC's library files and confirms the catalogue matches an upstream release zip of that edition. `check_package.py` lists what each edition's package would contain.

Pushing a `v*` tag runs `.github/workflows/release.yml`, which packages both editions into one zip with the BigWigs packager, uploads it to CurseForge tagged for Retail and Forever, and makes a GitHub release. `-beta.N` tags go up as beta files.
