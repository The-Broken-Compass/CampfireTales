# Campfire Tales user guide

This guide covers both editions. Where Forever and Retail differ, the difference is called out. Buttons and labels are written as they appear in game.

## Minimap icon

The original campfire-and-compass icon is bundled with this release, so it does not depend on a game texture name or another addon.

- Left-click to toggle your journal.
- Right-click to open the World Library.
- Left-drag around the edge of the minimap; position persists.
- /cft minimap show  displays the icon (also /cft minimap).
- /cft minimap hide  hides the icon until you choose Show.
- /cft minimap reset  restores visibility and the default lower-left position. If a minimap management addon collects icons, also check its addon-button menu. Standard /cft commands always work.

The launcher waits for the minimap to load and follows its size. It does not send chat, change your target or modify your journal.

## Quick start: an evening by the fire

These quickstart examples are fictional practice entries. The separate World Library section later describes the expanded bundled collection. William is the storyteller; Rani and Cait are the listeners. Use your actual character names in game (not necessarily the names shown in this tutorial). You can work through the examples alone up to the multiplayer steps.

1. Open /cft. Select Tales and click + New entry.
2. Create "The Lantern Beneath Darkshire" using the example under [Create a tale or rumour](#create-a-tale-or-rumour). Set sharing permission to Public and save.
3. Click Tell aloud. Select PARTY (if all three are grouped) or SAY for nearby RP. Invite the listeners, wait for their responses, and confirm the channel before telling. See [Tell a story](#tell-a-story) and [Invite listeners](#invite-listeners).
4. Rani accepts the invitation, listens, and saves the captured draft. Cait may just listen to the public chat without recording it.
5. Create the separate rumour in the example under [Pass a tale or rumour along](#pass-a-tale-or-rumour-along), then offer it to the two friends. Rani accepts; Cait chooses Later. The sender sees Rani accept now and Cait only if she accepts later. This is a different action from inviting someone to listen.
6. Try your own retelling, favourite a tale, search for a title, and make a local backup. See the examples in the corresponding sections below.
7. Optional: open a readable book or scroll in the game and turn through its pages. Open /cft books to see the collected copy. See [Collected books](#collected-books).

No meeting setup or host is needed. The journal belongs to your character. Telling means speaking the passages into normal game chat; listening means recording the opted-in storyteller's chat into a draft; passing along means offering a saved journal entry directly for another player to accept.

## Optional Total RP 3 integration

Target another player, then open Target / RP in the journal header or use /cft target. The panel shows their TRP3 first and last name, actual game name and known IC/OOC status. When TRP3 is absent, disabled or has not received a profile, the actual name still works and status is Unknown. Campfire Tales never changes TRP3 profiles or RP status. No extra profile creation, mandatory setup, account linking, profile copying or separate per-profile journals. The existing per-WoW-character journal is retained.

**Target actions** (all work without TRP3, except Open TRP3 profile):

- Offer to tell selected: select and save a narratable entry, target the intended player, open Target / RP, then choose this action. Their actual name is prefilled in Tell aloud. Choose the channel and Invite listeners; narration still requires its own channel confirmation.
- Pass selected entry: opens the normal offer window with the target prefilled. Tales and rumours use existing sharing permission checks. Click Send offers to actually send; recipients may accept or decline.
- Listen to target: preselects the storyteller's actual name. Ask for consent, choose a chat channel and click Start listening. This can work even if the storyteller does not have either addon.
- Ask for a tale: sends a consent-based request to a Campfire Tales player. They can Choose tale or Decline. Acceptance does not reveal their library, start recording or send any story. Their next Tell aloud or Pass along action prefills the requester's name once (within five minutes); they can change or remove that recipient. The requester sees an acknowledgement if the other player accepts or declines.
- Open TRP3 profile: available for a known profile when the supported TRP3 directory/navigation API is present.

**Example: targeted roleplay**

Rani targets William and opens Target / RP. If William uses TRP3, Rani may see his RP name as well as his actual character name and IC status.

- Ask for a tale: William chooses Choose tale. He picks his lantern tale and clicks Tell aloud. Rani should already be in the recipient field. William still selects the channel, invites, and confirms when ready. Or he can click Pass along and send the saved entry instead.
- Offer to tell selected: with the entry selected, William targets Cait; the action pre-fills her name. Invite her when she is ready to listen.
- Pass selected entry: use it when Cait wants a journal copy, not live chat.
- Listen to target: if William tells an unscripted story in SAY, Rani can prefill him as the capture target, obtain consent, and start recording.
- Open TRP3 profile: read the profile, when available, before interacting.

To test IC/OOC, Cait switches to OOC in TRP3; a named invitation should warn when known. Cancel the warning to send nothing. With suppression enabled on Cait's side, new invitations and requests are ignored while she is OOC. Turn off Use TRP3 when available to test standalone operation.

**Settings in Target / RP**

Use TRP3 when available: enabled by default; uncheck to turn the bridge off entirely. All target actions except opening a TRP3 profile remain.

Warn about IC/OOC status: enabled by default. A known OOC status (your own or a named recipient's) produces a confirmation before a request, named offer, listener invite or manual listening. Your known OOC status is also shown in the existing narration-channel confirmation.

Suppress new RP invitations while OOC: optional, off by default. When your known TRP3 status is OOC, ignore new listener invitations and tale requests and listener invitations, without interrupting an active session. Ordinary saved-entry offers still reach the inbox. Receive offers remains the separate global incoming-offer/invitation switch. No invitations are silently blocked when TRP3 is absent, inactive or status is unknown.

Names are deliberately lightweight. Newly composed entries, retellings and captured tales can use the TRP3 name as ordinary author/source text. Captured names are a snapshot at listening start; routing, deduplication and chat filters always use actual game names. Existing entries are not rewritten. Anonymous attribution is still removed as before. No TRP3 profile IDs, descriptions, status or private notes are transmitted or stored in the Campfire Tales backup format. TRP3 status is advisory; it cannot grant sharing rights or authenticate a character.

Compatibility: this release retains the v0.1.5 story, listening protocols and backup format. "Ask for a tale" requests require both players to run v0.1.6 or later; older clients ignore them. The bridge uses optional guarded API calls; unknown or incompatible TRP3 profile data falls back to game names. TRP3 API/profile behaviour and actual UI fit still need live testing on each client.

## Keeping the campfire natural

The formal Gatherings feature was retired in v0.2.0. Fireside Circles were retired in v0.2.6 (v0.2.6-retail.1 on Retail). No extra session setup, roster, circle shortcut, right-click circle menu, or membership invitation is required. The ordinary Tell aloud, Invite listeners, Pass along, Ask for a tale, Target / RP and chat capture features remain. Previously saved stories, private notes and other journal data are retained. Old circle and gathering packets are ignored.

## Collected books

The World Library now has two shelves. Tales & rumours contains the original, optional RP entries (589 on Forever, 1,163 on Retail). Collected Books is a personal archive of native game books, notes, scrolls and other objects/items that open the game's readable text window. It automatically records each page when the game displays it. No catalogue of Blizzard-authored book text is bundled or downloaded. You discover books by playing the game.

Open Collected Books from the journal header, the World Library's Collected books button, or /cft books. The shelf shows:

- A searchable list of books, including title, creator (when exposed by the game), first-discovery zone and pages collected.
- All, Complete and Incomplete filters.
- A read-only reader with Previous page and Next page, separate from the original game reading window. Native markup is rendered as plain text; embedded illustrations are represented by a placeholder.
- Automatically collect pages checkbox. Disable it to stop future collection; existing books stay saved.

### Tutorial: collecting and completing a book

1. Open /cft books. Make sure Automatically collect pages is checked.
2. Close the journal and find a readable book on a table, bookshelf, or in your inventory. Open it normally. The first visible page is collected automatically, with a short notification in your chat log.
3. Turn to the next page using the game's own reading window. Read every page, including the final one. The addon never turns pages for you or modifies the original book window.
4. Close the book. Open /cft books. Select its title to reread the pages. If you reached the end and every page was collected, it is marked Complete. Otherwise it remains Incomplete. Unknown final page counts are shown as ? until the game's reader reports the final page.
5. Read a multi-page book only partway, close it, /reload, and open it again. Read the remaining pages. Progress is saved across sessions. Rereading the same title and text does not add a duplicate.
6. Search for a phrase from the book, its title, creator or the location where first discovered. Switch to Complete or Incomplete to filter.
7. Turn off Automatically collect pages, open another readable book, then check that it was not added. Re-enable collection when ready.

### Scope and privacy

- This collects readable game objects/items which use the standard ITEM_TEXT_READY event. It cannot retrieve books you have not opened, enumerate all server books, or retroactively recover old reads. Quest dialogue, chat, mail and other separate UI systems are not recorded. Restricted (secret) values and refused APIs are skipped rather than bypassed. If a book uses a custom reader or inaccessible API values, it may not be collected. Report such examples to the creator.
- Start at page one each time to identify the book reliably. If you reload while halfway through a book, reopen it from the first page.
- Book pages are stored locally per character; they do not use the 500-entry journal limit, do not become shareable Tales or Rumors, and are not transmitted. The ordinary permission-filtered journal backup does not include book texts. To back up the collected books, close the game and copy the character's CampfireTales.lua SavedVariables file under the WTF folder to private storage. Do not distribute game book text as part of addon releases or public backup strings.
- The original title and page text are retained in SavedVariables. Distinct titles or different observed text can create separate books, even when two readable objects have the same display name.

## The journal

Tales: folktales, ghost stories, songs, histories and personal adventures.

Rumors: hearsay, leads and accounts of recent events.

Inbox: incoming offers from players running Campfire Tales.

Stars: favourite entries. Mark the Star checkbox and save to add an entry. The active journal tab is highlighted rather than greyed out.

World Library: separate optional catalogue of ready-to-tell (589 on Forever, 1,163 on Retail) tales and RP rumour seeds. Nothing is added until you choose Learn entry.

Collected Books: automatically discovered readable game books and notes in a local, searchable, read-only personal bookshelf. Search works across titles, text, authors, places, tags, sources and reliability.

## Create a tale or rumour

Click New entry. Give it a title and text, then fill in any optional details. Choose Tale or Rumor using the type button. Save when finished. Use the Share permission selector to define how a tale may circulate. Private notes are never included in transfers or new backup exports. Hover over the permission selector for an explanation. Save any changed permission before sharing or narrating a saved entry. Reliability/genre is an IC label, not an authentication or truth check. Click directly within The Words or Private Notes to move the insertion cursor. Top and End buttons jump to either end of the text. Mouse-wheel scrolling remains available. A scroll-aware click fallback is used if the native editor doesn't place the cursor; it measures wrapped text and keeps Unicode byte boundaries intact.

**Example: creating, editing, finding and favouriting a tale**

In Tales, choose + New entry, then use these sample values:

- Title: The Lantern Beneath Darkshire
- Type: Tale
- Told by / Author: your character's name (or optional TRP3 name)
- Place / Region: Darkshire
- Heard from: leave blank for a story you invented
- Tags: duskwood, lantern, folklore
- Reliability / Genre: Fiction
- Share: Public

The Words:

> An old traveller once left a lantern beneath a crooked oak. Each foggy night, its flame guided the lost back to the road. But anyone who took the lantern found only an empty wick.

Private Notes: Pause after the second line to let others react.

Click Save. Click between "crooked" and "oak" to insert "ancient " or delete an unwanted letter using Backspace/Delete. The gold caret marks the insertion point and blinks every 0.5 seconds while focused. Top and End jump to the beginning and end; scroll to work on longer passages. Click Star and Save, then open Stars to find it again. Search "lantern" or "duskwood" in Tales to filter the list; clear the search to see all tales. Reliability / Genre cycles through Unverified, Eyewitness, Corroborated, Disputed and Fiction; these are roleplay labels you choose, not proof. Use New entry for a separate tale. Delete asks for confirmation; only delete a disposable practice entry when testing. Received story words are read-only unless you create a permitted Retell version.

## Knowledge and sharing permissions

Public: share and retell freely, retaining story lineage.

Personal: share unchanged with attribution; retellings are unavailable. Narration adds an attribution passage.

Confidential: an original owner may send to named characters only; no group broadcasts, narration, retelling or backup. Recipients may read and privately annotate, but cannot redistribute.

Anonymous: share and retell with author/source fields, relay history and identifying IDs suppressed in transmitted and exported copies. The actual player sending the offer remains visible. Story text, titles, tags or prior knowledge may still reveal identities.

Retelling: share and create linked, credited adapted versions.

Private: remains in the local journal. No sharing, public narration, retelling, listening invitations or backup export.

Received entries retain their inherited permission. Public content is read-only; local private notes and the Star checkbox remain editable. Retell creates a separate, editable version only when allowed. Received permissions and inherited retelling permissions cannot be relaxed in the addon. Existing pre-v0.1.5 entries migrate as Public or Private from the old checkbox. Changes to permission do not recall already-shared copies. These are roleplay conventions enforced in the addon, not DRM; a player could manually repeat words, inspect or alter local data outside it.

**Example: choose a permission to match your character's knowledge**

- Public: William's invented lantern tale may circulate and change.
- Personal: a character's travel account can be passed along unchanged; tell it with the supplied attribution rather than claiming authorship.
- Confidential: a witness trusts Rani alone with a secret. William sends it to Rani by actual character name, not Party, Raid or Guild. Rani may keep local notes but cannot pass it on, narrate or export it.
- Anonymous: a contact wants their author/source details withheld. Use Anonymous and remove identifying clues from the story text yourself before sending it. The person directly offering it is still visible.
- Retelling: Rani can adapt the lantern legend while retaining its credit.
- Private: write a character's personal memory that stays local. Even the original owner cannot send, narrate or export it with this setting.

Save the permission on each sample and observe which actions are enabled. Never change a story's permission against the original teller's wishes.

## Living folklore

Select a Public, Retelling or Anonymous tale and click Retell. A new draft copies the original words with you as the new teller. Change its title, adapt the tale and save; the original remains untouched. The new entry retains the root lineage and parent entry ID. Lineage prints the versions you have personally collected, and Trail shows known relay information. Retellings retain inherited permissions. They can be passed to other players, who can create further versions where permitted. There is no global list or automatic download of stories you have not encountered.

**Example: a tale changes as it travels**

Rani accepts the Public or Retelling lantern tale, selects it and clicks Retell. Rename the new draft "The Lantern of the Old Oak"; perhaps the flame is blue in her version. Save it. The original tale remains in the journal. Lineage shows the versions her character has collected; Trail shows the reported relay path where available. Pass the new version to Cait if allowed. Cait does not automatically receive every existing version. Try a Personal or Confidential entry too: Retell is unavailable.

## Hear a story

1. Ask the storyteller before recording their words.
2. Click Listen / Capture and enter the storyteller's actual game character name (Name-Realm where needed); choose SAY, EMOTE, PARTY, etc.
3. Click Start listening. Only the specified player's chosen chat is captured. You may hide the journal while listening. Reopen the journal to stop.
4. Click Stop & review. The draft receives a suggested title, such as "A Tale Told by Ollie" (numbered if the title already exists). You can rename, edit, and save the draft. Manual capture defaults to Private; change its permission only after the storyteller grants it. This does not require the storyteller to have the addon. Nothing is recorded when you are not actively listening. There is no passive chat archive, whisper capture or automatic background recording.

## Tell a story

Open a saved entry or write a draft. Click Tell aloud. Choose the narration channel in the dedicated row directly above Invite listeners and Tell next passage. Then click Tell next passage for each segment. You can pause between passages for other characters to react. Previous revisits a segment. Chat limits and some protected channels require genuine player input. Messages may be subject to game restrictions; verify they appear in chat. The addon never automatically plays a story or sends public chat on a timer.

**Example: narrate at a campfire**

William selects the saved lantern tale and opens Tell aloud. In the narration channel row directly above Invite listeners / Tell next passage, choose SAY if friends are nearby, or PARTY if grouped. Choose Invite listeners only if friends want journal capture; it is optional. Click Tell next passage, read the channel confirmation, then confirm. Wait for reactions and click again for the next passage. Use Previous to revisit a segment. Switching the channel requires a fresh confirmation. If you accidentally choose GUILD, cancel the confirmation before anything is sent. You can narrate without inviting anyone; listeners can simply roleplay.

## Pass a tale or rumour along

1. Save the entry, then click Pass along.
2. Check Party, Raid and/or Guild. You may also type up to 12 character names (comma separated) for individual addon whispers.
3. Click Send offers once. Transfers are automatically queued by destination and use addon messages, not visible public chat. If Raid and Party are both checked, Raid already includes the party subgroup.
4. On v0.1.5 or newer, each online recipient running Campfire Tales sees a small non-modal prompt: Accept, Decline, Review, or Later. Accept adds the entry. Decline dismisses it. Review opens the offer in the inbox. Later keeps it in the inbox for another time.
5. Accepted entries join their journal and can be relayed only if permitted. Trail prints the reported relay history. Exact duplicates and overlapping recipients are suppressed, including repeat offers shortly after declining.
6. /cft cancel cancels unsent packets. Watch chat for sent/failed destinations. A successful local send does not guarantee delivery or acceptance. Acceptance receipts are described below. All participants should use v0.1.5 or newer (prefer the latest build). The new permission-bearing wire format is intentionally not sent to older clients because they cannot enforce the permission rules. v0.1.5 can read older incoming v1 offers as Public entries; old versions cannot read new outgoing v2 offers.

**Example: pass a rumour to several people**

William makes a new entry in Rumors titled "A Missing Lantern", setting place to Darkshire, tags to duskwood, rumour, and reliability to Unverified.

Example words: "A traveller claims an old lantern disappeared from the roadside last night. Nobody seems to know where it went." Choose Public, add a private note if desired, and save. Click Pass along. Check Party if Rani and Cait are grouped with you. Alternatively, enter their actual character names separated by commas, or choose a valid Raid or Guild audience. Click Send offers. This sends the saved version in the background, not the rumour text to a public chat channel.

## Acceptance receipts

When a recipient successfully accepts a tale or rumour into their journal, the person who offered it receives a private acknowledgement. A small non-blocking prompt appears, with a message in the sharer's chat log:

```text
Rumor accepted
A Missing Lantern
Accepted by: Rani
```

If several recipients accept the same offer close together, the notice groups their names (up to three per notice). It disappears after 10 seconds or can be closed with Dismiss; chat records each accepted name. It does not interrupt the editor or require the sharer to click anything.

**Try the following with William, Rani and Cait**

- Rani clicks Accept: William receives the acceptance receipt; the rumour appears in Rani's Rumors tab. Cait selects Later: no receipt yet.
- Cait opens Inbox and selects the offer, then clicks Accept: William receives her receipt now. Review alone does not send a receipt.
- For another new practice entry, Cait clicks Decline: no acceptance message. A player who receives overlapping Party and Guild offers should only be prompted once and send one receipt for that offer.
- If Rani later passes the rumour to Cait, Rani is the sharer who receives the new acceptance receipt, not the original author.

Acceptance confirms only that an entry was saved, not that its words were read, verified, or heard aloud. Listener readiness and tale-request acknowledgements remain separate.

Both sender and recipient should run v0.2.1 or later for receipts. Older clients that understand v2 can still exchange saved stories, but do not support this acknowledgement and pre-update offers have no receipt token. The receipt uses a private addon whisper to the immediate sharer, not public chat. No notes or story text are sent in the acknowledgement. There is no guaranteed offline delivery, and blocked/failed whispers may mean no receipt. The sender retains the latest 100 tracked offers for up to seven days, across reloads, for deferred acceptance. Receipt tracking and pending inbox offers are not part of a journal backup.

## Invite listeners

Both players need v0.1.5 or newer.

1. Open a tale or rumour and click Tell aloud.
2. Pick the narration chat channel (SAY, EMOTE, PARTY, RAID, GUILD, YELL).
3. Check the group(s) to invite or enter names. Invite listeners is grey until at least one valid audience is selected. Click it before the first passage. A valid named recipient also enables the button.
4. Listeners receive a prompt with your name, tale title and chat channel. Listen starts capture immediately for the named storyteller only. Decline does not record any chat. Accepted listeners send a ready notification back to the storyteller in addon chat.
5. Give players time to accept. Click Tell next passage, then confirm the narration channel in the prompt. Cancel sends nothing. Subsequent passages use that channel without another prompt; changing channels requires a new confirmation. SAY, EMOTE and YELL still depend on normal chat range.
6. When the final passage is sent (or the narration dialogue is closed), the addon sends an end marker. Listeners who opted in stop automatically and receive a private capture draft to Review, Discard or Later. Later keeps the draft available under Listen / Capture.
7. Listener can also stop manually via the Stop / Review button any time. If an end signal is missed (logout, disconnection, restrictions), the session closes after 10 minutes with no captured dialogue. An unaccepted invitation expires after 10 minutes. Private and Confidential entries cannot send invites. Invited capture inherits the storyteller's permission; private notes are never shared.

Invite transport uses PARTY, RAID, GUILD or WHISPER. It does not discover nearby players or broadcast through /say. Manual capture still works with players who do not have the addon. Receiving offers can be turned off.

**Example: two friends listening, one accepting**

With everyone grouped, William opens Tell aloud on the Public lantern tale and sets narration to PARTY. The Invite listeners button is grey until he checks Party (or supplies a valid named recipient). Click it. Rani chooses Listen and William sees her ready message. Cait chooses Decline. William confirms PARTY and sends the passages one by one. After the final passage, Rani sees the captured draft; she reviews and saves it. Cait has no capture but can still read normal chat. If Rani chooses Later at the draft prompt instead, she can retrieve it from Listen / Capture. Private and Confidential entries cannot invite listeners.

**Example: capture an unscripted tale without an addon invitation**

With William's consent, Cait opens Listen / Capture, enters William's actual character name, selects SAY and starts listening. William tells a few lines in /say while Cait is within range. Cait can close the journal and continue listening. She reopens it, stops, and reviews the suggested title (for example, "A Tale Told by William", or his known RP name). She can fill in details, choose a permitted sharing classification and save. Other speakers and her own dialogue are not captured by that filter.

**Example: opt out of incoming offers**

Cait unchecks Receive offers at the bottom of the journal to avoid new incoming story offers, invitations and requests. Re-enable it before repeating the sharing test. This does not delete her saved entries.

Privacy: Receiving offers can be turned off at the bottom of the journal. There is no automatic relay, global synchronisation, public rumour board, cross-faction bypass, or offline delivery. Only explicit sharing spreads stories. A completed local send does not prove the recipient received it. Entries and inboxes are saved per character on the local WoW installation.

## Back up your journal

1. Save any current edits first. Click Backup / Restore in the journal header, or type /cft backup.
2. Choose Export journal for all shareable tales and rumours, or select a saved entry and choose Export selected.
3. Click Select all, press Ctrl+C, and paste the complete page into a text file outside the game (for example, Campfire-Tales-Backup.txt).
4. If there are multiple pages, click > and repeat for each one. Keep the page headers and END markers intact. Each page can be restored separately.

## Restore

1. Open Backup / Restore and click Restore backup.
2. Paste one complete CFTBACKUP2 page (or a legacy CFTBACKUP1 page) into the text box. Click Restore page.
3. Repeat for remaining pages. The addon validates the entire page before adding entries, skips exact duplicates, and preserves modified versions as separately identified copies rather than overwriting existing work. A checksum helps detect damaged or incomplete text.
4. Each page reports restored, already-present and conflict-copy counts.

**Example: save and restore a safe copy**

William saves the Public lantern tale, a Confidential secret and a Private memory, with a private note on the lantern tale. Click Backup / Restore and Export journal. The export summary should include the permitted tale (and other permitted entries) but exclude the secret and memory. Copy each complete page into a local text file. Try Export selected with the lantern tale to back up just that entry; restricted entries cannot export. On a spare character, open /cft backup, choose Restore backup and paste one complete page. The lantern tale and its allowed metadata return, but the private note does not. Restore the same page again: exact duplicates are skipped. Changed versions are kept as separate copies. Do not delete the original journal just to test the backup.

## Backup permissions

Any entry the character does not have permission to share must not be kept in a Campfire Tales backup. Private and Confidential entries are excluded entirely, even for their creators. All private notes are excluded. Anonymous entries are exported with their source-identifying fields redacted. The export summary counts included and excluded stories. Public, Personal, Retelling and Anonymous entries preserve permitted metadata, favourite flags, permissions and lineage. Backup is local text, not encrypted; it excludes pending offers, drafts and settings. Keep permitted copies secure.

Older CFTBACKUP1 exports made before v0.1.5 may contain restricted entries or notes. They can be restored locally to avoid losing saved material, but cannot be re-exported in violation of these rules. Review those older files and remove restricted information from backups you retain. Do not share raw SavedVariables files as backups; they contain local-only data.

## World Library

Every corner of the world has its own stories. The World Library is an optional catalogue of original tales and rumours. Each edition ships the catalogue that fits its world:

- **Forever:** 589 unique entries, 389 tales and 200 rumours. All 42 original v0.2.2 pieces keep their exact text, metadata and stable IDs.
- **Retail:** 1,163 unique entries, 773 tales and 390 rumours. It keeps the shared Azeroth folklore, adds Retail subject packs and leaves out Forever-only subjects. A few older rumours carry historical framing and their own Retail IDs so they do not clash with the original text.

### Coverage on Forever

```text
Category      Subjects    Minimum content per subject
Cities           14       Spooky tale, humorous tale, rumour hook
Zones            49       Spooky tale, humorous tale, rumour hook
Dungeons         34       Spooky tale, humorous tale, rumour hook
Raids             3       Spooky tale, humorous tale, rumour hook
Races             9       Spooky tale, humorous tale, rumour hook
Factions         71       Spooky tale, humorous tale, rumour hook
Classes           9       Spooky tale, humorous tale, rumour hook
```

There are 189 category-subject listings, representing 179 distinct subjects. Ten city-based reputation subjects are also indexed under Factions without creating duplicate stories. The collection follows the World of Warcraft: Forever roster as of 6 December 2026:

- Cities: all six original capitals plus neutral ports, faction towns and other roleplay hubs, including the new Powderfuse Port.
- Zones: 45 geographical areas, including Forever's new regions and Zephras Isle, plus four battleground regions.
- Dungeons: all nine new Forever dungeons, alongside its returning dungeons, separate Scarlet Monastery and Dire Maul wings, and Upper Blackrock Spire. Wings are counted separately for storytelling.
- Raids: Barrow Deeps, Hyjal Summit and Onyxia's Lair, announced by Blizzard for 9 December 2026. Their tales are fiction and speculation, not eyewitness accounts of encounters or raid guides.
- Races and classes: all nine playable races (including Skyborne) and all nine playable classes available in Forever.
- Factions: Alliance, Horde, city reputations, known reputation groups and prominent lore organisations. Historical or speculative entries are framed as such. This is not a list of every hidden or internal NPC faction, all future content or later Retail expansion factions.

### Coverage on Retail

```text
Category      Subjects    Minimum content per subject
Cities           31       Spooky tale, humorous tale, rumour hook
Zones           127       Spooky tale, humorous tale, rumour hook
Dungeons         50       Spooky tale, humorous tale, rumour hook
Raids            29       Spooky tale, humorous tale, rumour hook
Races            26       Spooky tale, humorous tale, rumour hook
Factions        114       Spooky tale, humorous tale, rumour hook
Classes          13       Spooky tale, humorous tale, rumour hook
```

390 category-subject listings represent 372 distinct subject names. City reputations may also appear under Factions; shared subject names across categories do not duplicate story IDs.

- Cities: faction capitals and roleplay hubs, including Silvermoon, Bel'ameth, Gilneas, Dornogal, Undermine and older historical cities.
- Zones: the original continents, Outland, Northrend, Pandaria, Draenor, Broken Isles, Kul Tiras, Zandalar, Shadowlands, Dragon Isles, Khaz Algar, K'aresh and Midnight, including the Coiled Isle.
- Dungeons: 50 subjects, including the eight original Midnight dungeons, Altar of Fangs and all seven returning Season One and Two dungeons, plus selected legacy dungeons and historical wings.
- Raids: 29 subjects including The Voidspire, The Dreamrift, March on Quel'Danas, The Venomous Abyss and Unbinding of Kith'ix; older iconic raids include Karazhan, Icecrown Citadel, Ulduar and many others.
- Races and classes: all 26 distinct playable races, including allied races, Earthen, Dracthyr and Haranir, and all 13 playable classes.
- Factions: major player factions, city reputations, current renown groups and a broad collection of historical and lore organisations.
- This is a broad first Retail collection, not an exhaustive index of every legacy instance, zone, seasonal activity or NPC faction.

Historical context: Darnassus, Theramore, Undercity, Teldrassil, the old Barrens, Gilneas ruins and several old dungeon wings are kept as past accounts rather than claims about their present-day state.

## Story styles

Spooky: ghost stories, strange encounters, eerie mysteries and horror.

Humor: absurd mishaps, clever tricks, jokes and affectionate folklore.

Folklore: the parables, local legends and other traditional tales from the original starter library.

Rumor hook: unverified conversations, mysteries and leads that invite roleplay without prescribing a quest or a correct ending.

Every subject includes at least one Spooky tale, one Humor tale and one Rumor hook. Some have additional material. Longer horror tales are featured in Duskwood, Deadwind Pass, Tirisfal, Silverpine, Felwood, Eastern Plaguelands, Shadowfang Keep and Scholomance, plus Zephras Isle and Drowned City on Forever (ten in all) and Windrunner Spire, Harandar and Voidstorm on Retail (eleven in all). Search "long tale" to find them (with no other filters). These entries may be more unsettling than the ordinary local folklore.

The library is original, player-facing RP material, not official lore, quest text, live server news, a real NPC commission or instructions to perform an in-game quest. Tales are labelled Fiction and rumours Unverified. Entries do not imply the described people, items or events actually exist in the game. Invent answers with willing roleplay partners. Players of both factions can browse the catalogue OOC; choose stories your character could plausibly know IC. Respect your audience's preferences for horror.

### Tutorial: find an eerie story to tell tonight

1. Open /cft library or click World Library in the journal header. Close an active Tell, Pass along or Listen window first.
2. Choose Zones. Select Duskwood from the subject list, using the subject page arrows if needed; alternatively leave All subjects selected and search for "The Last Lantern of Raven Hill".
3. Choose Tales and cycle the style filter to Spooky. Select the story and read its preview. The entry list has its own page arrows.
4. Click Learn entry to add just that story to your character's journal. Click Open journal entry to read your saved copy.
5. Open Tell aloud and select and confirm the chat channel as usual. Star the story or add private notes and save if desired.
6. Select Retell for your own editable adaptation, preserving the original. Pass along can offer the learned original to another player. You receive the acceptance receipt if they accept.

### Tutorial: find a dungeon rumour or a funny class tale

1. Open World Library. Reset the search and choose All (entry type) and All styles if you had earlier filters active. Filters combine.
2. Select Dungeons, then search for "Scarlet Monastery: Graveyard" with All subjects selected, or choose the subject from its pages. Set the entry-type filter to Rumors and style to Rumor hook. Preview "A Broken Mourning Bead." Learn it if appropriate IC.
3. Ask a willing RP priest or historian what the damaged beads mean. Develop the answer together, rather than searching for an actual item or NPC. Record the outcome in private notes or create a retelling.
4. Reset the filters. Select Classes, Rogue, Tales and Humor. Find "The Most Honest Pickpocket" for a lighter campfire anecdote.
5. Try Factions > Scarlet Crusade and discover "A Discussion of Faith and Conviction." When browsing Cities and Factions, Stormwind appears in both categories but each entry has exactly one identity.
6. On Forever, browse Raids for hearsay and campfire speculation. On Retail, browse Raids > Unbinding of Kith'ix for Midnight folklore, or Raids > Karazhan for a historical story; try Harandar in Zones, Haranir in Races and Evoker in Classes. The catalogue does not report live raid progress or quest objectives.

**Library rules**

- Viewing and searching do not save entries, start capture, or send messages. Only Learn entry explicitly adds the selected original.
- Learned entries are Public and can be told, shared, retold, favourited, and included in the existing permission-aware backups. Private notes are still never exported or transferred. Unlearned library templates are part of the addon files, not entries in journal backups.
- Originals are read-only like received entries, with the existing "Campfire Tales starter library" source. Use Retell for an editable adaptation. Each original has a stable catalogue ID and lineage root.
- If an identical original is already saved, Open journal entry replaces Learn entry. If someone has offered it and it is in the Inbox, use Review inbox offer and explicitly accept or decline as usual. Learning cannot bypass a pending offer or generate a false acceptance receipt.
- Delete a learned copy from your journal if you no longer want it; you can choose to learn it again later. The bundled catalogue is unchanged.
- Your existing journal entries, permissions, notes, favourites and receipt history are unchanged across the update. No catalogue is auto-seeded at login. Learned stories travel through the normal v2 transfer protocol; players on the same edition see the same catalogue.
- You can browse every template regardless of journal capacity. The existing 500 saved-entry limit still applies to your journal. Learn the entries you want, rather than collecting the entire catalogue.

### Setting references

These were used for rosters and world context. All prose is original, unofficial fiction.

Forever, official Blizzard announcements:

- https://worldofwarcraft.blizzard.com/en-us/news/24301455/explore-the-new-dungeons-of-world-of-warcraft-forever
- https://worldofwarcraft.blizzard.com/en-us/news/24320506/world-of-warcraft-forever-raids-go-live-9-december
- https://worldofwarcraft.blizzard.com/en-us/news/24303862/world-of-warcraft-forever-whats-next
- https://worldofwarcraft.blizzard.com/en-us/news/24302071/
- https://worldofwarcraft.blizzard.com/en-us/news/23090134/wow-classic-primer-for-new-players

Forever, community roster cross-checks (not official lore):

- https://senseos.gg/guides/wow-forever/dungeons-and-raids/
- https://thewowdb.com/wow-forever/zones/
- https://www.zockify.com/forever/reputation/

Retail, official Blizzard pages:

- https://worldofwarcraft.blizzard.com/en-us/game/races/
- https://worldofwarcraft.blizzard.com/en-us/game/classes
- https://worldofwarcraft.blizzard.com/en-us/news/24244646
- https://worldofwarcraft.blizzard.com/en-us/news/24294369/
- https://worldofwarcraft.blizzard.com/en-us/news/24307306/midnight-s-12-1-5-content-update-is-now-live
- https://worldofwarcraft.blizzard.com/en-gb/news/24315749

## The Wayward Quill and Quiet Horizon

Both are optional. Campfire Tales works alone, and so do they.

### Turn a rumour into a quest

You need The Wayward Quill 0.11.1 or later in the same client.

1. In `/cft`, write a rumour called "The Missing Compass": "A traveller heard a compass chime near the crossroads at dusk." Set it to Public and save.
2. Click **Quest hook** to mark it as an idea for later. **Quest hooks** above the list shows only marked entries; click it again to show everything.
3. With the rumour selected, click **Create quest**. Quill opens with the source and three suggested objectives. Edit them and save the draft.
4. Back in Campfire Tales, **Related quests** lists every design made from the rumour, including ones since deleted.
5. When your group reaches an ending in Quill, **Write public recap** lets you retell it in character. In Campfire Tales, open **From Quill**, pick the recap, check it and save it. It starts as Private, so choose a permission before you share it.

Only Public, Retelling and Anonymous entries can be adapted, and Quill checks again when you confirm. Changing an entry's permission later stops new adaptations but doesn't remove quests already made. Hook marks and link history stay in your saved variables and are never put in backups.

### Open a tale's illustrations

With Quiet Horizon 0.5.1 or later installed, select a permitted entry and click **Horizon** or type `/cft horizon`. Horizon shows the illustrations linked to it. It gets the title, kind and credit only, never the story text or notes, and checks the permission each time. Save any drafts before you switch.

## Future releases

- Further regional collections as Forever evolves, more historic and regional Retail collections, longer stories and more player-created folklore.
- Improve the collected-books experience after live testing, especially special reader types, page layout, and discovery metadata.

## Limits

500 saved entries, 60 pending offers, 12,000 text bytes per entry.

Collected books: 5,000 books, up to 512 pages per book and 65,536 bytes per game page, independent of the journal. Oversized or inaccessible pages are skipped instead of being silently truncated. Very long transfers may take around a minute or longer due to throttling. Chat restrictions, trial accounts, faction and other server limitations may prevent certain operations. Transfers can expire and be retried. Changes to public entry content receive a new ID; private edits do not.

### Chat restrictions

When the client restricts messaging, Campfire Tales blocks new messaging and listening, ignores restricted chat or add-on data and hides target or candidate identities it cannot read. If the client does not say whether messaging is restricted, the add-on assumes it is. Transfers already queued wait while their timeout allows; invitations and captures can expire. If part of a story was not captured, ask the storyteller to repeat it somewhere chat is allowed. The journal, local stories and backups stay available. The add-on never tries to get around client restrictions. Try roleplay messaging in an ordinary social area first.
