# Changelog

Campfire Tales ships as two editions from one source tree: Forever (WoW: Forever) and Retail. Up to 0.2.7 they were built separately; Retail versions carried a `-retail.N` suffix.

## 0.2.34 (beta)

Upstream released 0.2.14 to 0.2.34 as paired Forever and Retail builds, last shipped in the Broken Compass Composer Recovery collection. This port brings them into the one package.

- **Guided help.** In-game lessons from the journal header (Help / tutorials), `/cft tutorial` or Shift-click on the minimap button. Search, replay, skip, move the guide to either side and set the text to 100, 125 or 150%. The first login after an update offers the guide once.
- **Book-style journal.** Leather cover, page textures, right-edge bookmarks, inline stars and Favorites first. Windows resize from the corner and stack properly when they overlap.
- **Folklore workshop (`/bcfolklore`).** Anthologies with ordered chapters and BCA1 export/import, retellings that keep their lineage, and saving a reviewed public Quill recap as a new Private tale.
- **Connected Compass (`/bc`).** A shared hub for the installed Broken Compass addons: local title search, review shortcuts, notices and private relationships from Quiet Horizon. Shift-right-click any Broken Compass minimap button. Nothing sends or accepts on its own.
- **Roleplay Card.** Optional bridge to Quiet Horizon's public card and Character Exchange (`/qh exchange`): link card rumors, bundle up to three extra eligible entries. Private, Confidential and Personal entries never go across.
- **Listening bell.** A bell above the storyteller's nameplate while you listen, or a local Listening label. `/cft beacon off` hides it; it never sends anything.
- **Profile companions.** MyRolePlay and MSP names and status supplement TRP3 attribution, read from that addon's cache only.
- **Network.** Forever routes by full character name, with legacy aliases; Retail keeps realm handling.
- Player docs now ship in the addon folder: `README.txt`, `START-HERE.txt`, `REFERENCE.txt`, `ROLEPLAY-CARD.txt` and `COLLECTION-START.txt`. Where Forever and Retail differ, both versions are in the one file.
- New files `ProfileReader.lua`, `ListeningBeacon.lua`, `CardBridge.lua`, `WorkspaceTools.lua`, `TutorialData.lua`, `Tutorial.lua`, `ConnectedCompass.lua`, `PhaseUI.lua` and `Folklore.lua`, loaded by both TOCs, and 17 new textures in `Media/`. Both starter libraries are unchanged: 589 entries on Forever, 1,163 on Retail.
- Upstream QA notes are in `docs/qa/`.

## 0.2.13 (beta)

Upstream released 0.2.9 to 0.2.13 as paired Forever and Retail builds. This port brings all of them into the one package.

- **Quest hooks (with The Wayward Quill 0.11.1 or later).** Mark a saved Public, Retelling or Anonymous entry as a Quest hook, filter the journal to hooks, and click Create quest to start a quest draft in Quill. Related quests lists the designs made from an entry. Quill can send a public recap of a finished quest back as a new Private draft for you to review and save.
- **Quiet Horizon (0.5.1 or later).** Click Horizon or type `/cft horizon` on a permitted entry to open its linked illustrations. Only the title, kind and credit go across; story text and private notes stay in Campfire Tales, and the permission is checked again every time.
- Personal, Confidential, Private and unaccepted entries can't be adapted, even when marked as hooks. Anonymous sources keep Anonymous credit.
- Hook marks and the link history live in saved variables only. They are not in text backups or shared packages.
- Text editor (0.2.9, 0.2.10): drag to select forwards or backwards in the Words, Private Notes and backup fields, with copy, cut, paste, auto-scroll, Shift-click and double-click. Read-only text stays read-only.
- `/cft status` reports the last editor mouse action and the selected byte count, never the text itself.
- New files `QuestBridge.lua` and `HorizonBridge.lua`, loaded by both TOCs. Both starter libraries are unchanged: 589 entries on Forever, 1,163 on Retail.
- Upstream QA notes are in `docs/qa/`.

## 0.2.8 (beta)

Upstream released this as 0.2.8-forever.1 and 0.2.8-retail.1, a paired feature-parity release. The two are now one package.

- One source tree for both editions. `CampfireTales_Mainline.toc` loads on Retail and `CampfireTales_Camelot.toc` on WoW: Forever; each TOC names its edition in `## X-Edition`.
- Matching journal, story transport, listener invitations, acceptance receipts, permissions, backup, book collector and optional TRP3 support in both editions.
- Unit identity, zone, group membership, TRP3 and chat results are guarded: restricted or unavailable values are never read as public data.
- Story sharing needs a successful messaging result on Retail. Forever keeps support for the older chat and addon-message API conventions.
- Messaging lockdown is respected where the client reports it. Retail refuses if the restriction check is missing or unknown; Forever accepts a missing check but refuses a locked or unknown one.
- The journal header shows the edition and the build from the release tag.
- Forever-only library packs, and Forever's wording where a shared pack differs, live in `Forever*.lua` files that only the Forever TOC loads. Both starter libraries are unchanged: 589 entries on Forever, 1,163 on Retail.
- Interface targets and per-character saved-variable names are unchanged.
- Releases are packaged and uploaded to CurseForge by GitHub Actions. The full user guide moved to `docs/guide.md`.

## 0.2.7 (minimap hotfix)

Released as 0.2.7 on Forever and 0.2.7-retail.1 on Retail, with the same changes.

- Rebuilt the minimap launcher using a bundled original campfire and broken-compass texture, explicit click and drag handling, and a frame level above the map. Updated the journal and AddOns list icon.
- Added saved per-character icon position and visibility, left/right click shortcuts, and /cft minimap show, hide and reset.
- All existing stories, book collection, permissions and data retained.
- Verified minimap geometry, late initialisation, reload, clicks, drag, resize, slash recovery and journal/library integration in UI mocks.
- Live icon visibility remains to be verified on the native client.

## 0.2.6

### Forever

- Retired Fireside Circles: removed roster, circle-only audience, right-click invitation, standalone prompts, membership transport, and retries. Older FC messages are ignored.
- Added automatic local game book discovery and page collection.
- Added a searchable read-only bookshelf with progress indicators, complete/incomplete filters, location, creator and opt-out.
- All 589 original library entries, normal storytelling, consent, permissions, journal backups and optional TRP3 remain unchanged.
- Added book collection and circle-retirement regression tests.

### Retail (0.2.6-retail.1)

- Brought Retail into feature parity with Forever v0.2.6: removed Fireside Circles, circle-only audience shortcuts, menus, prompts, membership transport and retries. Old FC packets are ignored.
- Added automatic local collection of game book pages, a read-only bookshelf, search, completion status, discovery zone and opt-out.
- Preserved Retail-specific restricted-value and messaging guards, all 1,163 original entries, 390 category-subject listings, stable IDs, TRP3, normal telling, listener consent, offers and backups.
- Added book collection, retirement and Retail API regression tests.

## 0.2.5 (Forever; retired Fireside invitation hotfix)

- Dedicated Fireside Circle prompt, independent of other pending offers and displayed above the journal without stealing keyboard focus.
- Later and direct Accept invite / Decline invite in the circle panel.
- Delivery receipt and bounded private invitation retries; the roster still updates only after explicit consent and completed connection.
- Existing journals, library, permissions, backup and TRP3 retained.
- Added regressions for blocked prompts, closed journal, deferred acceptance, withdrawal/expiry, and dropped invitation/receipt.

## 0.2.4

### Forever (Fireside Circles, retired in 0.2.6)

- Added optional Fireside Circles with no host or storyteller queue.
- Added direct portrait/unit-menu, target, manual name and visible-player invitations, consent prompts, shared membership and leave controls.
- Added Circle only to normal Tell aloud and Pass along recipient fields.
- Added private, bounded peer handshakes, expiry and reconnect handling.
- Optional TRP3 name display, warning and OOC suppression preserved.
- Added the three-player tutorial, live test steps and creator Ko-fi link.
- All 589 World Library templates, story IDs, saved journal data, existing story/listen/request/receipt protocols and backup formats unchanged.

### Retail (0.2.4-retail.1)

- First separate Retail build targeting Midnight 12.1.7.
- 1,163 original catalogue entries and 390 category-subject listings.
- All 26 playable races, all 13 classes, current Midnight dungeon and raid subjects, plus extensive legacy folklore.
- Removed Forever-exclusive subject packs and framed changed locations as historical. Unchanged shared templates retain stable IDs.
- Guarded Retail chat, addon messaging, protected unit/zone data and optional TRP3 calls. Fail closed on unavailable restriction predicate.
- Retained Fireside Circles, story and rumour offers, accept/decline, receipts, capture, permissions, story lineage, editor and local backups.
- Preserved backup permission rules and all original feature tutorials.
- Live Retail client verification still required.

## 0.2.3

- Expanded City Library into World Library: 589 original pieces across 189 category-subject listings, including ten longer horror tales.
- Preserved all 42 original v0.2.2 entries and IDs; added 547 new ones.
- Added category tabs, paginated subject selection and story-style filters.
- Indexed city reputation subjects under Factions without duplicate IDs.
- Added updated library tutorials, roster scope and setting references.
- No changes to saved journals, permissions, backups or network format.

## 0.2.2

- Added the optional City Library, with searchable location and entry-type filters, read-only previews, explicit Learn and journal navigation.
- Added 42 original folklore and rumour entries across six capitals plus Zephras Isle (three tales and three rumours for each location).
- Added stable starter IDs, duplicate checks for saved and pending entries, and support for existing retell, sharing and backup systems.
- No auto-seeding, automatic chat messages or change to transfer formats.
- Added library tutorials and documented the deferred Fireside Circles design.

## 0.2.1

- Added private acceptance receipts for passed tales and rumours, including named and group audiences and acceptance from a deferred inbox offer.
- Added a non-modal notice showing the accepted entry and recipient names; chat retains a message for each accepted recipient.
- Receipt tracking is bounded, deduplicated, and not included in backups.
- Added example-driven tutorials for the journal, storytelling, capture, sharing, permissions, retellings, TRP3, backup and restore.
- Documented the planned city rumour and story library.
- Existing v2 story and backup formats and saved entries remain compatible.

## 0.2.0

- Retired the formal gathering interface, host controls, queues, related target action, session collection view and gathering messages.
- All saved tales, rumours, notes, permissions, favourites and backup formats are preserved. Normal listener invitations and story requests remain intact.
- Added Cait to the tester credits. Consolidated current test instructions.

## 0.1.8 to 0.1.9 (retired)

- These builds experimented with formal gathering synchronisation and a streamlined gathering dashboard. The feature is no longer in v0.2.0.

## 0.1.7

- Moved the narration channel selector to a labelled row immediately above Invite listeners and Tell next passage. Capture and sharing layouts retain their original controls.
- Existing channel confirmation, invitation behaviour, TRP3 integration, story data, permissions and network formats are unchanged.

## 0.1.6

- Optional, read-only TRP3 bridge with lightweight name attribution and known IC/OOC status, plus settings to disable it, warn or suppress.
- Target / RP panel and /cft target shortcut for player interactions.
- Targeted tell/listen/share actions use the existing consent and permission-aware flows; added opt-in tale requests and replies.
- No changes to existing journals, backup permissions or story protocol.

## 0.1.5

- Active tabs now use a highlight rather than a disabled state.
- Six sharing permission classifications with inherited recipient limits.
- Private/Confidential entries and all private notes excluded from backups.
- New permission-aware network and backup formats; legacy inbound data and restore remain supported.
- Retell makes a linked version; Lineage lists collected versions.
- Generic city story library and Rumor Mill deliberately deferred.

## 0.1.4

- Invite listeners is disabled until at least one valid audience is selected, and after the first narrated passage.
- Added explicit channel confirmation before sending the first passage or whenever the narration channel is changed. Cancel sends nothing.
- Fixed focus-induced scroll jumps in story and notes fields.
- Added native click handling and proportional, scroll-aware fallback insertion positioning, including Unicode byte boundaries.
- Added Top and End navigation controls to both editing fields.
- Existing networking and backup formats unchanged.

## 0.1.3

- Journal and selected-entry local text backup/export, with pagination.
- Validated, non-destructive restore, duplicate checks and conflict copies.
- Added alpha tester acknowledgements: Daniel, Joanna, and Rani.
- Existing network format unchanged; v0.1.2 multiplayer features preserved.

## 0.1.2

- Address multiple selected groups and named recipients in one send action.
- Added recipient prompts with Accept, Decline, Review and Later.
- Duplicate suppression covers overlapping audiences and recent declines.
- Storytellers can invite listeners and receive their ready acknowledgements.
- Opt-in listening sets the target and chat channel automatically.
- End-of-story marker stops capture and prepares a private reviewable draft.
- The previous story transport format and saved journal data remain compatible.

## 0.1.1

- Story body and private notes accept direct native mouse cursor positioning.
- Visible gold caret follows the native cursor and blinks every 0.5 seconds.
- Added text padding, scroll-aware hit boundaries and caret synchronisation.
- Focus is cleared on hide, changing entries, and read-only inbox selection.
- Captured tales automatically receive an editable storyteller-based title.
- No changes to the saved-variable schema or transfer protocol.
