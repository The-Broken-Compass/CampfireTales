CAMPFIRE TALES | v0.2.5
Every fire has a story. Every road carries a rumor.

A standalone roleplaying journal and player-to-player rumor network.
Target: World of Warcraft: Forever 1.60.1 (Interface 16001).
No external libraries or required TRP3 dependency. TRP3 integration is optional.

THANK YOU / ALPHA TESTERS
Daniel, Joanna, Rani, and Cait: thank you for taking the time to test Campfire
Tales, report bugs, and improve the storytelling experience for everyone.
Your feedback is helping shape the journal from its earliest builds.

SUPPORT CAMPFIRE TALES
If you enjoy the addon and would like to support ongoing development,
you can find the creator on Ko-fi:
https://ko-fi.com/bc2026
Support is optional. All features and bundled stories work without a donation.

INSTALL
1. Completely close WoW Forever.
2. Extract this ZIP into:
   World of Warcraft\_forever_\Interface\AddOns\
   You should see CampfireTales\CampfireTales.toc.
3. Launch the game, enable Campfire Tales on the character screen.
   Updating from earlier versions: overwrite files in the existing CampfireTales
   addon folder. Do not remove the WTF folder or SavedVariables.
   The old Gathering.lua file, if present, is no longer loaded. Overwriting
   is sufficient; no saved data needs to be deleted.
4. Type /campfire or /cft, or click the small campfire minimap icon.
   Click World Library (or type /cft library) for the 589-entry collection.
   Click Fireside Circles (or type /cft circle) to invite your friends.

QUICKSTART TUTORIAL: AN EVENING BY THE FIRE
These quickstart examples are fictional practice entries. The separate World
Library section later describes the expanded bundled collection.
William is the storyteller; Rani and Cait are the listeners. Use your actual
character names in game (not necessarily the names shown in this tutorial).
You can work through the examples alone up to the multiplayer steps.

1. Open /cft. Select Tales and click + New entry.
2. Create "The Lantern Beneath Darkshire" using the example under CREATE
   A TALE OR RUMOR. Set sharing permission to Public and save.
3. Click Tell aloud. Select PARTY (if all three are grouped) or SAY for
   nearby RP. Invite the listeners, wait for their responses, and confirm
   the channel before telling. See TELL A STORY and INVITE LISTENERS.
4. Rani accepts the invitation, listens, and saves the captured draft.
   Cait may just listen to the public chat without recording it.
5. Create the separate rumor in the example under PASS A TALE OR RUMOR
   ALONG, then offer it to the two friends. Rani accepts; Cait chooses
   Later. The sender sees Rani accept now and Cait only if she accepts
   later. This is a different action from inviting someone to listen.
6. Try your own retelling, favorite a tale, search for a title, and make
   a local backup. See the examples in the corresponding sections below.
7. Optional: open Fireside Circles and invite a friend. Once they join,
   Circle only in Tell aloud or Pass along fills the audience for you.
   See the Fireside Circles tutorial below.

No meeting setup or host is needed. The journal belongs to your character.
Telling means speaking the passages into normal game chat; listening means
recording the opted-in storyteller's chat into a draft; passing along means
offering a saved journal entry directly for another player to accept.

OPTIONAL TOTAL RP 3 INTEGRATION
Target another player, then open Target / RP in the journal header or use
/cft target. The panel shows their TRP3 first and last name, actual game
name and known IC/OOC status. When TRP3 is absent, disabled or has not
received a profile, the actual name still works and status is Unknown.
Campfire Tales never changes TRP3 profiles or RP status. No extra profile
creation, mandatory setup, account linking, profile copying or separate
per-profile journals. The existing per-WoW-character journal is retained.

Target actions (all work without TRP3, except Open TRP3 profile):
- Offer to tell selected: select and save a narratable entry, target the
  intended player, open Target / RP, then choose this action. Their actual
  name is prefilled in Tell aloud. Choose the channel and Invite listeners;
  narration still requires its own channel confirmation.
- Pass selected entry: opens the normal offer window with the target
  prefilled. Tales and rumors use existing sharing permission checks.
  Click Send offers to actually send; recipients may accept or decline.
- Listen to target: preselects the storyteller's actual name. Ask for
  consent, choose a chat channel and click Start listening. This can work
  even if the storyteller does not have either addon.
- Ask for a tale: sends a consent-based request to a Campfire Tales player.
  They can Choose tale or Decline. Acceptance does not reveal their
  library, start recording or send any story. Their next Tell aloud or
  Pass along action prefills the requester's name once (within five
  minutes); they can change or remove that recipient. The requester sees
  an acknowledgement if the other player accepts or declines.
- Open TRP3 profile: available for a known profile when the supported
  TRP3 directory/navigation API is present.

Example: targeted roleplay
Rani targets William and opens Target / RP. If William uses TRP3, Rani may
see his RP name as well as his actual character name and IC status.
- Ask for a tale: William chooses Choose tale. He picks his lantern tale
  and clicks Tell aloud. Rani should already be in the recipient field.
  William still selects the channel, invites, and confirms when ready.
  Or he can click Pass along and send the saved entry instead.
- Offer to tell selected: with the entry selected, William targets Cait;
  the action pre-fills her name. Invite her when she is ready to listen.
- Pass selected entry: use it when Cait wants a journal copy, not live chat.
- Listen to target: if William tells an unscripted story in SAY, Rani can
  prefill him as the capture target, obtain consent, and start recording.
- Open TRP3 profile: read the profile, when available, before interacting.
To test IC/OOC, Cait switches to OOC in TRP3; a named invitation should
warn when known. Cancel the warning to send nothing. With suppression
enabled on Cait's side, new invitations and requests are ignored while
she is OOC. Turn off Use TRP3 when available to test standalone operation.

Settings in Target / RP:
Use TRP3 when available: enabled by default; uncheck to turn the bridge
off entirely. All target actions except opening a TRP3 profile remain.
Warn about IC/OOC status: enabled by default. A known OOC status (your own
or a named recipient's) produces a confirmation before a request, named
offer, listener invite, circle invite or manual listening. Your known OOC
status is also shown in the existing narration-channel confirmation.
Suppress new RP invitations while OOC: optional, off by default. When
your known TRP3 status is OOC, ignore new listener invitations and
tale requests and circle invitations, without interrupting an active session.
Ordinary saved-entry offers still reach the inbox. Receive offers remains
the separate global incoming-offer/invitation switch. No invitations
are silently blocked when TRP3 is absent, inactive or status is unknown.

Names are deliberately lightweight. Newly composed entries, retellings
and captured tales can use the TRP3 name as ordinary author/source text.
Captured names are a snapshot at listening start; routing, deduplication
and chat filters always use actual game names. Existing entries are not
rewritten. Anonymous attribution is still removed as before. No TRP3
profile IDs, descriptions, status or private notes are transmitted or
stored in the Campfire Tales backup format. TRP3 status is advisory;
it cannot grant sharing rights or authenticate a character.

Compatibility: this release retains the v0.1.5 story, listening
protocols and backup format. "Ask for a tale" requests
require both players to run v0.1.6 or later; older clients ignore them.
The bridge uses optional guarded API calls; unknown or incompatible
TRP3 profile data falls back to game names. TRP3 API/profile behavior
and actual UI fit still require live testing on Forever, not Retail.

KEEPING THE CAMPFIRE NATURAL
The formal Gatherings feature was retired in v0.2.0. Fireside Circles
is a new, optional redesign, not the return of that meeting system.
No host, assigned speaker, ready check, turn queue or waiting room.
Simply roleplay around a fire with friends. Anyone can offer a story,
invite a willing listener or pass along a rumor whenever they like.
All ordinary journal actions work even if nobody forms a circle.
Previously saved gathering stories and notes remain ordinary journal
entries; former gathering metadata and messages are not used.

FIRESIDE CIRCLES (introduced in v0.2.4)
A Fireside Circle is a temporary, voluntary list of fellow roleplayers
for convenient named-recipient invitations and sharing. It works
without a WoW party, raid, guild or TRP3, subject to the game's normal
addon whisper restrictions. Both participants need v0.2.4 or later
for circle invitations. For the invitation prompt hotfix, update both
participants to v0.2.5. Older clients can still exchange ordinary
compatible stories and use the separate listener invitation feature.

Three ways to invite someone:
1. Right-click another player's portrait or compatible unit menu, then
   choose Invite to Fireside Circle. This option is added through the
   client's supported menu extension API where available. If the menu
   does not offer it, target the person and use method 2.
2. Open Fireside Circles in the journal header (/cft circle), target
   the player and click Invite target. No setup or Start button needed.
3. In Fireside Circles, select a name in Nearby / Group, then click
   Invite. You can also type a character name (Name-Realm if needed)
   and click Invite. The first invitation starts your local circle.

Nearby / Group is a best-effort list, not a proximity radar. It shows
other players accessible through the current target, mouseover,
available nameplate units and current party/raid roster. Group players
can be far away. No hidden-player search, /who scan or automatic
network discovery occurs. Friendly nameplates and exposed unit data
affect the results. The list cannot know who has Campfire Tales
installed before you invite them. Players can be missing from it;
Invite target or the manual name field remains available.

Joining and leaving:
- The recipient receives a dedicated, non-blocking Fireside Circle
  invitation naming the inviter, even if a story prompt is unanswered
  or the journal is closed. Join accepts; Decline does not add them.
  Later dismisses the prompt without joining. Open /cft circle and use
  Accept invite or Decline invite in the By the Fire panel before it
  expires. The chat notification also directs you there.
- The inviter sees a delivery confirmation in chat and a delivered
  count next to pending invitations. Delivered is not joined. A missing
  delivery receipt triggers brief private retries using the same
  invitation; a duplicate never creates another prompt. If no receipt
  arrives, verify both versions, actual character name, Receive offers,
  optional TRP3 OOC suppression, and that the recipient has left any
  previous circle. Existing v0.2.4 recipients do not send delivery
  confirmations, but can still accept normally.
  No story is sent, no conversation is recorded, and no WoW party or
  raid membership is created or modified.
- Joining shares your actual game-character name with confirmed circle
  participants through addon whispers. Optional TRP3 display names
  are resolved locally; profiles and notes are not exchanged.
- Anyone in the circle may invite another player. The first inviter
  has no special role; they can leave without ending the others' circle.
- The small By the Fire list shows confirmed members. Unanswered
  invitations are counted separately. A successful invite send is
  not proof that the other player joined.
- Close hides the panel; the circle remains active. Leave circle
  exits locally and notifies reachable members. Cancel joining cancels
  an accepted invitation that has not finished connecting.
- One circle per character session. Leave your current circle before
  accepting another circle's invitation. An invitation normally expires
  in 90 seconds. Retry after a brief pause if it was declined or expired.
- Current implementation is meant for small RP groups, with up to
  12 participants including yourself per local roster. Invite one player
  at a time near capacity to avoid competing last-seat invitations.
  Membership is best-effort over whispers, not a server-side group.
- Periodic private presence messages repair missed introductions and
  detect disconnection. A nonresponding member is removed after about
  two minutes. A fresh invite is needed after a reload or disconnection.
  Circles are not saved in SavedVariables, journals or backups.
- Receive offers and optional TRP3 IC/OOC warnings/suppression apply
  to new circle invitations. Turning off incoming invitations does
  not itself leave an existing circle. Use Leave circle to do so.

Tutorial: William, Rani and Cait around a fire
1. All three install this release and log in. Meet at a fire in the
   same area. No WoW party is required. Check Receive offers is enabled.
2. William targets Rani, right-clicks her portrait and selects
   Invite to Fireside Circle. If the menu option is not present, open
   Fireside Circles and click Invite target instead.
3. Rani clicks Join in the dedicated invitation. If she missed it or
   chose Later, she opens /cft circle and clicks Accept invite. Open
   /cft circle on both clients. After their connection completes, each should see two participants. William
   should see Rani's join notice in chat. Nobody is listening yet.
4. Rani targets Cait or picks Cait in the Nearby / Group list, then
   invites her. Cait clicks Join. All three should eventually see
   the same three confirmed members. This demonstrates that any member
   can invite, without the original inviter doing anything.
5. Close the circle panel. William learns a Public story from World
   Library, opens the journal copy, and clicks Tell aloud.
6. Click Circle only. It replaces the named-recipient field with the
   current confirmed circle members (excluding yourself) and clears
   Party, Raid and Guild selections. Review and edit the names if
   needed. Click it again if membership changes before sending.
7. Choose SAY and click Invite listeners. Rani clicks Listen; Cait
   declines or simply reads the live chat. Confirm /say at the start
   and tell each passage. Only Rani's consented capture starts. She
   reviews and saves the draft when William finishes.
8. Cait opens a Public rumor, clicks Pass along, then Circle only.
   Review the names and click Send offers. William and Rani can
   independently accept, decline or defer. Cait sees each acceptance
   receipt. No library entries are passed simply by joining a circle.
9. William opens Fireside Circles and clicks Leave circle. Rani and
   Cait remain together, and either can immediately tell a tale,
   share a rumor or invite William again. No host transfer required.
10. Everyone closes the panel or leaves when finished. Normal journal
    entries, capture drafts, private notes, favorites and permissions
    are unaffected.

IMPORTANT: Circle only is a recipient shortcut, not a private chat
channel. In Tell aloud, it only chooses recipients for the separate
listener invitation. Narration still goes to the chosen SAY, EMOTE,
PARTY, RAID, GUILD or YELL chat channel and can be heard by others in
that channel/range. The usual first-passage channel confirmation stays
in place. Join does not consent to capture; each story still requires
a separate listening invitation or consensual manual capture.
In Pass along, named recipients receive individual offers. All existing
permission checks, source attribution, receipt, backup and private note
rules apply. Joining a circle grants no special sharing privileges.

THE JOURNAL
Tales: folktales, ghost stories, songs, histories and personal adventures.
Rumors: hearsay, leads and accounts of recent events.
Inbox: incoming offers from players running Campfire Tales.
Stars: favorite entries. Mark the Star checkbox and save to add an entry.
The active journal tab is highlighted rather than greyed out.
World Library: separate optional catalog of 589 ready-to-tell tales and
RP rumor seeds. Nothing is added until you choose Learn entry.
Fireside Circles: optional temporary peer list for quick invitation and
sharing audiences. No host or extra storytelling workflow.
Search works across titles, text, authors, places, tags, sources and reliability.

CREATE A TALE OR RUMOR
Click New entry. Give it a title and text, then fill in any optional details.
Choose Tale or Rumor using the type button. Save when finished.
Use the Share permission selector to define how a tale may circulate.
Private notes are never included in transfers or new backup exports.
Hover over the permission selector for an explanation. Save any changed
permission before sharing or narrating a saved entry.
Reliability/genre is an IC label, not an authentication or truth check.
Click directly within The Words or Private Notes to move the insertion
cursor. Top and End buttons jump to either end of the text. Mouse-wheel
scrolling remains available. A scroll-aware click fallback is used if the
native editor doesn't place the cursor; it measures wrapped text and
keeps Unicode byte boundaries intact.

Example: creating, editing, finding and favoriting a tale
In Tales, choose + New entry, then use these sample values:
  Title: The Lantern Beneath Darkshire
  Type: Tale
  Told by / Author: your character's name (or optional TRP3 name)
  Place / Region: Darkshire
  Heard from: leave blank for a story you invented
  Tags: duskwood, lantern, folklore
  Reliability / Genre: Fiction
  Share: Public
  The Words:
    An old traveler once left a lantern beneath a crooked oak.
    Each foggy night, its flame guided the lost back to the road.
    But anyone who took the lantern found only an empty wick.
  Private Notes: Pause after the second line to let others react.

Click Save. Click between "crooked" and "oak" to insert "ancient " or
delete an unwanted letter using Backspace/Delete. The gold caret marks
the insertion point and blinks every 0.5 seconds while focused. Top and
End jump to the beginning and end; scroll to work on longer passages.
Click Star and Save, then open Stars to find it again. Search "lantern" or
"duskwood" in Tales to filter the list; clear the search to see all tales.
Reliability / Genre cycles through Unverified, Eyewitness, Corroborated,
Disputed and Fiction; these are roleplay labels you choose, not proof.
Use New entry for a separate tale. Delete asks for confirmation; only
delete a disposable practice entry when testing. Received story words are
read-only unless you create a permitted Retell version.

KNOWLEDGE AND SHARING PERMISSIONS
Public: share and retell freely, retaining story lineage.
Personal: share unchanged with attribution; retellings are unavailable.
          Narration adds an attribution passage.
Confidential: an original owner may send to named characters only; no
              group broadcasts, narration, retelling or backup. Recipients
              may read and privately annotate, but cannot redistribute.
Anonymous: share and retell with author/source fields, relay history and
           identifying IDs suppressed in transmitted and exported copies.
           The actual player sending the offer remains visible. Story text,
           titles, tags or prior knowledge may still reveal identities.
Retelling: share and create linked, credited adapted versions.
Private: remains in the local journal. No sharing, public narration,
         retelling, listening invitations or backup export.

Received entries retain their inherited permission. Public content is
read-only; local private notes and the Star checkbox remain editable.
Retell creates a separate, editable version only when allowed. Received
permissions and inherited retelling permissions cannot be relaxed in the
addon. Existing pre-v0.1.5 entries migrate as Public or Private from the
old checkbox. Changes to permission do not recall already-shared copies.
These are roleplay conventions enforced in the addon, not DRM; a player
could manually repeat words, inspect or alter local data outside it.

Example: choose a permission to match your character's knowledge
- Public: William's invented lantern tale may circulate and change.
- Personal: a character's travel account can be passed along unchanged;
  tell it with the supplied attribution rather than claiming authorship.
- Confidential: a witness trusts Rani alone with a secret. William sends
  it to Rani by actual character name, not Party, Raid or Guild. Rani
  may keep local notes but cannot pass it on, narrate or export it.
- Anonymous: a contact wants their author/source details withheld. Use
  Anonymous and remove identifying clues from the story text yourself
  before sending it. The person directly offering it is still visible.
- Retelling: Rani can adapt the lantern legend while retaining its credit.
- Private: write a character's personal memory that stays local. Even
  the original owner cannot send, narrate or export it with this setting.
Save the permission on each sample and observe which actions are enabled.
Never change a story's permission against the original teller's wishes.

LIVING FOLKLORE
Select a Public, Retelling or Anonymous tale and click Retell. A new draft
copies the original words with you as the new teller. Change its title,
adapt the tale and save; the original remains untouched. The new entry
retains the root lineage and parent entry ID. Lineage prints the versions
you have personally collected, and Trail shows known relay information.
Retellings retain inherited permissions. They can be passed to other
players, who can create further versions where permitted. There is no
global list or automatic download of stories you have not encountered.

Example: a tale changes as it travels
Rani accepts the Public or Retelling lantern tale, selects it and clicks
Retell. Rename the new draft "The Lantern of the Old Oak"; perhaps the
flame is blue in her version. Save it. The original tale remains in the
journal. Lineage shows the versions her character has collected; Trail
shows the reported relay path where available. Pass the new version to
Cait if allowed. Cait does not automatically receive every existing
version. Try a Personal or Confidential entry too: Retell is unavailable.

HEAR A STORY
1. Ask the storyteller before recording their words.
2. Click Listen / Capture and enter the storyteller's actual game character
   name (Name-Realm where needed); choose SAY, EMOTE, PARTY, etc.
3. Click Start listening. Only the specified player's chosen chat is captured.
   You may hide the journal while listening. Reopen the journal to stop.
4. Click Stop & review. The draft receives a suggested title, such as
   "A Tale Told by Ollie" (numbered if the title already exists).
   You can rename, edit, and save the draft. Manual capture defaults to
   Private; change its permission only after the storyteller grants it.
   This does not require the storyteller to have the addon.
   Nothing is recorded when you are not actively listening. There is no
   passive chat archive, whisper capture or automatic background recording.

TELL A STORY
Open a saved entry or write a draft. Click Tell aloud. Choose the
narration channel in the dedicated row directly above Invite listeners
and Tell next passage. Then click Tell next passage for each segment. You can pause
between passages for other characters to react. Previous revisits a segment.
Chat limits and some protected channels require genuine player input.
Messages may be subject to game restrictions; verify they appear in chat.
The addon never automatically plays a story or sends public chat on a timer.

Example: narrate at a campfire
William selects the saved lantern tale and opens Tell aloud. In the
narration channel row directly above Invite listeners / Tell next passage,
choose SAY if friends are nearby, or PARTY if grouped. Choose Invite
listeners only if friends want journal capture; it is optional. Click
Tell next passage, read the channel confirmation, then confirm. Wait for
reactions and click again for the next passage. Use Previous to revisit
a segment. Switching the channel requires a fresh confirmation. If you
accidentally choose GUILD, cancel the confirmation before anything is sent.
You can narrate without inviting anyone; listeners can simply roleplay.

PASS A TALE OR RUMOR ALONG
1. Save the entry, then click Pass along.
2. Check Party, Raid and/or Guild. You may also type up to 12 character
   names (comma separated) for individual addon whispers.
3. Click Send offers once. Transfers are automatically queued by destination
   and use addon messages, not visible public chat. If Raid and Party are
   both checked, Raid already includes the party subgroup.
4. On v0.1.5 or newer, each online recipient running Campfire Tales sees a small
   non-modal prompt: Accept, Decline, Review, or Later.
   Accept adds the entry. Decline dismisses it. Review opens the offer
   in the inbox. Later keeps it in the inbox for another time.
5. Accepted entries join their journal and can be relayed only if permitted.
   Trail prints the reported relay history. Exact duplicates and overlapping
   recipients are suppressed, including repeat offers shortly after declining.
6. /cft cancel cancels unsent packets. Watch chat for sent/failed destinations.
   A successful local send does not guarantee delivery or acceptance.
   Acceptance receipts are described below.
   All participants should use v0.1.5 or newer (prefer the latest build). The new permission-bearing wire
   format is intentionally not sent to older clients because they cannot
   enforce the permission rules. v0.1.5 can read older incoming v1 offers
   as Public entries; old versions cannot read new outgoing v2 offers.

Example: pass a rumor to several people
William makes a new entry in Rumors titled "A Missing Lantern", setting
place to Darkshire, tags to duskwood, rumor, and reliability to Unverified.
Example words: "A traveler claims an old lantern disappeared from the
roadside last night. Nobody seems to know where it went."
Choose Public, add a private note if desired, and save. Click Pass along.
Check Party if Rani and Cait are grouped with you. Alternatively, enter
their actual character names separated by commas, or choose a valid Raid
or Guild audience. Click Send offers. This sends the saved version in
the background, not the rumor text to a public chat channel.

NEW IN v0.2.1: ACCEPTANCE RECEIPTS
When a recipient successfully accepts a tale or rumor into their journal,
the person who offered it receives a private acknowledgement. A small
non-blocking prompt appears, with a message in the sharer's chat log:
    Rumor accepted
    A Missing Lantern
    Accepted by: Rani
If several recipients accept the same offer close together, the notice
groups their names (up to three per notice). It disappears after 10 seconds
or can be closed with Dismiss; chat records each accepted name. It does not
interrupt the editor or require the sharer to click anything.

Try the following with William, Rani and Cait:
- Rani clicks Accept: William receives the acceptance receipt; the rumor
  appears in Rani's Rumors tab. Cait selects Later: no receipt yet.
- Cait opens Inbox and selects the offer, then clicks Accept: William
  receives her receipt now. Review alone does not send a receipt.
- For another new practice entry, Cait clicks Decline: no acceptance
  message. A player who receives overlapping Party and Guild offers
  should only be prompted once and send one receipt for that offer.
- If Rani later passes the rumor to Cait, Rani is the sharer who receives
  the new acceptance receipt, not the original author.
Acceptance confirms only that an entry was saved, not that its words
were read, verified, or heard aloud. Listener readiness and tale-request
acknowledgements remain separate.

Both sender and recipient should run v0.2.1 or later for receipts. Older clients
that understand v2 can still exchange saved stories, but do not support
this acknowledgement and pre-update offers have no receipt token.
The receipt uses a private addon whisper to the immediate sharer, not
public chat. No notes or story text are sent in the acknowledgement.
There is no guaranteed offline delivery, and blocked/failed whispers
may mean no receipt. The sender retains the latest 100 tracked offers for
up to seven days, across reloads, for deferred acceptance. Receipt tracking
and pending inbox offers are not part of a journal backup.

INVITE LISTENERS (BOTH PLAYERS USE v0.1.5 OR NEWER)
1. Open a tale or rumor and click Tell aloud.
2. Pick the narration chat channel (SAY, EMOTE, PARTY, RAID, GUILD, YELL).
3. Check the group(s) to invite or enter names. Invite listeners is grey
   until at least one valid audience is selected. Click it before the
   first passage. A valid named recipient also enables the button.
4. Listeners receive a prompt with your name, tale title and chat channel.
   Listen starts capture immediately for the named storyteller only. Decline
   does not record any chat. Accepted listeners send a ready notification
   back to the storyteller in addon chat.
5. Give players time to accept. Click Tell next passage, then confirm
   the narration channel in the prompt. Cancel sends nothing. Subsequent
   passages use that channel without another prompt; changing channels
   requires a new confirmation. SAY, EMOTE and YELL still depend on
   normal chat range.
6. When the final passage is sent (or the narration dialog is closed),
   the addon sends an end marker. Listeners who opted in stop automatically
   and receive a private capture draft to Review, Discard or Later.
   Later keeps the draft available under Listen / Capture.
7. Listener can also stop manually via the Stop / Review button any time.
   If an end signal is missed (logout, disconnection, restrictions),
   the session closes after 10 minutes with no captured dialogue.
   An unaccepted invitation expires after 10 minutes.
   Private and Confidential entries cannot send invites. Invited capture
   inherits the storyteller's permission; private notes are never shared.

Invite transport uses PARTY, RAID, GUILD or WHISPER. It does not discover
nearby players or broadcast through /say. Manual capture still works with
players who do not have the addon. Receiving offers can be turned off.

Example: two friends listening, one accepting
With everyone grouped, William opens Tell aloud on the Public lantern tale
and sets narration to PARTY. The Invite listeners button is grey until
he checks Party (or supplies a valid named recipient). Click it. Rani
chooses Listen and William sees her ready message. Cait chooses Decline.
William confirms PARTY and sends the passages one by one. After the final
passage, Rani sees the captured draft; she reviews and saves it. Cait
has no capture but can still read normal chat. If Rani chooses Later at
the draft prompt instead, she can retrieve it from Listen / Capture.
Private and Confidential entries cannot invite listeners.

Example: capture an unscripted tale without an addon invitation
With William's consent, Cait opens Listen / Capture, enters William's
actual character name, selects SAY and starts listening. William tells
a few lines in /say while Cait is within range. Cait can close the journal
and continue listening. She reopens it, stops, and reviews the suggested
title (for example, "A Tale Told by William", or his known RP name).
She can fill in details, choose a permitted sharing classification and
save. Other speakers and her own dialogue are not captured by that filter.

Example: opt out of incoming offers
Cait unchecks Receive offers at the bottom of the journal to avoid new
incoming story offers, invitations and requests. Re-enable it before
repeating the sharing test. This does not delete her saved entries.

Privacy: Receiving offers can be turned off at the bottom of the journal.
There is no automatic relay, global synchronization, public rumor board,
cross-faction bypass, or offline delivery. Only explicit sharing spreads
stories. A completed local send does not prove the recipient received it.
Entries and inboxes are saved per character on the local WoW installation.

BACK UP YOUR JOURNAL
1. Save any current edits first. Click Backup / Restore in the journal
   header, or type /cft backup.
2. Choose Export journal for all shareable tales and rumors, or select a saved
   entry and choose Export selected.
3. Click Select all, press Ctrl+C, and paste the complete page into a text
   file outside the game (for example, Campfire-Tales-Backup.txt).
4. If there are multiple pages, click > and repeat for each one. Keep the
   page headers and END markers intact. Each page can be restored separately.

RESTORE
1. Open Backup / Restore and click Restore backup.
2. Paste one complete CFTBACKUP2 page (or a legacy CFTBACKUP1 page) into the text box. Click Restore page.
3. Repeat for remaining pages. The addon validates the entire page before
   adding entries, skips exact duplicates, and preserves modified versions
   as separately identified copies rather than overwriting existing work.
   A checksum helps detect damaged or incomplete text.
4. Each page reports restored, already-present and conflict-copy counts.

Example: save and restore a safe copy
William saves the Public lantern tale, a Confidential secret and a Private
memory, with a private note on the lantern tale. Click Backup / Restore
and Export journal. The export summary should include the permitted tale
(and other permitted entries) but exclude the secret and memory. Copy
each complete page into a local text file. Try Export selected with the
lantern tale to back up just that entry; restricted entries cannot export.
On a spare character, open /cft backup, choose Restore backup and paste
one complete page. The lantern tale and its allowed metadata return, but
the private note does not. Restore the same page again: exact duplicates
are skipped. Changed versions are kept as separate copies. Do not delete
the original journal just to test the backup.

IMPORTANT BACKUP PERMISSIONS
Any entry the character does not have permission to share must not be
kept in a Campfire Tales backup. Private and Confidential entries are
excluded entirely, even for their creators. All private notes are excluded.
Anonymous entries are exported with their source-identifying fields
redacted. The export summary counts included and excluded stories.
Public, Personal, Retelling and Anonymous entries preserve permitted
metadata, favorite flags, permissions and lineage. Backup is local text,
not encrypted; it excludes pending offers, drafts and settings.
Keep permitted copies secure.

Older CFTBACKUP1 exports made before v0.1.5 may contain restricted entries
or notes. They can be restored locally to avoid losing saved material,
but cannot be re-exported in violation of these rules. Review those older
files and remove restricted information from backups you retain. Do not
share raw SavedVariables files as backups; they contain local-only data.

NEW IN v0.2.3: WORLD RUMOR & STORY LIBRARY
Every corner of the world has its own stories. The starter library now
contains 589 unique original entries: 389 tales and 200 rumors. All 42
original v0.2.2 pieces retain their exact text, metadata and stable IDs.
This update adds 537 short pieces plus 10 longer after-dark stories.

LIBRARY AUDIT / COVERAGE
Category      Subjects    Minimum content per subject
Cities           14       Spooky tale, humorous tale, rumor hook
Zones            49       Spooky tale, humorous tale, rumor hook
Dungeons         34       Spooky tale, humorous tale, rumor hook
Raids             3       Spooky tale, humorous tale, rumor hook
Races             9       Spooky tale, humorous tale, rumor hook
Factions         71       Spooky tale, humorous tale, rumor hook
Classes           9       Spooky tale, humorous tale, rumor hook

There are 189 category-subject listings, representing 179 distinct
subjects. Ten city-based reputation subjects are also indexed under
Factions without creating duplicate stories. The collection uses the
World of Warcraft: Forever roster as of December 6, 2026:
- Cities: all six original capitals plus neutral ports, faction towns
  and other roleplay hubs, including the new Powderfuse Port.
- Zones: 45 geographical areas, including Forever's new regions and
  Zephras Isle, plus four battleground regions.
- Dungeons: all nine new Forever dungeons, alongside its returning
  dungeons, separate Scarlet Monastery and Dire Maul wings, and Upper
  Blackrock Spire. Wings are counted separately for storytelling.
- Raids: Barrow Deeps, Hyjal Summit and Onyxia's Lair. Blizzard announced
  these three raids for December 9, 2026. Their tales are fiction and
  speculation, not eyewitness accounts of encounters or raid guides.
- Races and classes: all nine playable races (including Skyborne) and
  all nine playable classes available in Forever.
- Factions: Alliance, Horde, city reputations, known reputation groups
  and prominent lore organizations. Historical or speculative entries
  are framed as such. This is not a list of every hidden/internal NPC
  faction, all future content or later Retail expansion factions.

STORY STYLES
Spooky: ghost stories, strange encounters, eerie mysteries and horror.
Humor: absurd mishaps, clever tricks, jokes and affectionate folklore.
Folklore: the parables, local legends and other traditional tales from
the original starter library.
Rumor hook: unverified conversations, mysteries and leads that invite
roleplay without prescribing a quest or a correct ending.

Every subject includes at least one Spooky tale, one Humor tale and
one Rumor hook. Some have additional material. Ten longer horror tales
are featured in Duskwood, Deadwind Pass, Tirisfal, Silverpine, Felwood,
Eastern Plaguelands, Zephras Isle, Shadowfang Keep, Scholomance and
Drowned City. Search "long tale" to find them (with no other filters).
These entries may be more unsettling than the ordinary local folklore.

The library is original, player-facing RP material, not official lore,
quest text, live server news, a real NPC commission or instructions to
perform an in-game quest. Tales are labeled Fiction and rumors Unverified.
Entries do not imply the described people, items or events actually exist
in the game. Invent answers with willing roleplay partners. Players of
both factions can browse the catalog OOC; choose stories your character
could plausibly know IC. Respect your audience's preferences for horror.

Tutorial: find an eerie story to tell tonight
1. Open /cft library or click World Library in the journal header.
   Close an active Tell, Pass along or Listen window first.
2. Choose Zones. Select Duskwood from the subject list, using the
   subject page arrows if needed; alternatively leave All subjects
   selected and search for "The Last Lantern of Raven Hill".
3. Choose Tales and cycle the style filter to Spooky. Select the
   story and read its preview. The entry list has its own page arrows.
4. Click Learn entry to add just that story to your character's journal.
   Click Open journal entry to read your saved copy.
5. Open Tell aloud and select and confirm the chat channel as usual.
   Star the story or add private notes and save if desired.
6. Select Retell for your own editable adaptation, preserving the
   original. Pass along can offer the learned original to another
   player. You receive the acceptance receipt if they accept.

Tutorial: find a dungeon rumor or a funny class tale
1. Open World Library. Reset the search and choose All (entry type) and
   All styles if you had earlier filters active. Filters combine.
2. Select Dungeons, then search for "Scarlet Monastery: Graveyard"
   with All subjects selected, or choose the subject from its pages.
   Set the entry-type filter to Rumors and style to Rumor hook.
   Preview "A Broken Mourning Bead." Learn it if appropriate IC.
3. Ask a willing RP priest or historian what the damaged beads mean.
   Develop the answer together, rather than searching for an actual
   item or NPC. Record the outcome in private notes or create a retelling.
4. Reset the filters. Select Classes, Rogue, Tales and Humor.
   Find "The Most Honest Pickpocket" for a lighter campfire anecdote.
5. Try Factions > Scarlet Crusade and discover "A Discussion of Faith
   and Conviction." When browsing Cities and Factions, Stormwind
   appears in both categories but each entry has exactly one identity.
6. Browse Raids before their announced opening date for hearsay and
   campfire speculation. The catalog does not report live raid progress.

Library rules:
- Viewing and searching do not save entries, start capture, or send
  messages. Only Learn entry explicitly adds the selected original.
- Learned entries are Public and can be told, shared, retold, favorited,
  and included in the existing permission-aware backups. Private notes
  are still never exported or transferred. Unlearned library templates
  are part of the addon files, not entries in journal backups.
- Originals are read-only like received entries, with the existing
  "Campfire Tales starter library" source. Use Retell for an editable
  adaptation. Each original has a stable catalog ID and lineage root.
- If an identical original is already saved, Open journal entry replaces
  Learn entry. If someone has offered it and it is in the Inbox, use
  Review inbox offer and explicitly accept or decline as usual. Learning
  cannot bypass a pending offer or generate a false acceptance receipt.
- Delete a learned copy from your journal if you no longer want it; you
  can choose to learn it again later. The bundled catalog is unchanged.
- Your existing journal entries, permissions, notes, favorites and
  receipt history are unchanged across the update. No catalog is
  auto-seeded at login, and older compatible clients can receive learned
  stories through the normal v2 transfer protocol.
- You can browse all 589 templates regardless of journal capacity.
  The existing 500 saved-entry limit still applies to your journal.
  Learn the entries you want, rather than collecting the entire catalog.

Setting references (for roster and world context; all prose is original
unofficial fiction). Official Blizzard announcements:
https://worldofwarcraft.blizzard.com/en-us/news/24301455/explore-the-new-dungeons-of-world-of-warcraft-forever
https://worldofwarcraft.blizzard.com/en-us/news/24320506/world-of-warcraft-forever-raids-go-live-9-december
https://worldofwarcraft.blizzard.com/en-us/news/24303862/world-of-warcraft-forever-whats-next
https://worldofwarcraft.blizzard.com/en-us/news/24302071/
https://worldofwarcraft.blizzard.com/en-us/news/23090134/wow-classic-primer-for-new-players
Additional roster cross-checks (community references, not official lore):
https://senseos.gg/guides/wow-forever/dungeons-and-raids/
https://thewowdb.com/wow-forever/zones/
https://www.zockify.com/forever/reputation/

FUTURE RELEASES
- Further regional collections as Forever evolves, longer stories,
  future raid releases and more player-created folklore.
- Refine the new lightweight Fireside Circles experience based on
  live Forever feedback, particularly menu availability, nearby player
  discovery, invitation timing and roster usability.

LIMITS
500 saved entries, 60 pending offers, 12,000 text bytes per entry.
12 participants per local fireside circle roster, including yourself.
Very long transfers may take around a minute or longer due to throttling.
Chat restrictions, trial accounts, faction and other server limitations
may prevent certain operations. Transfers can expire and be retried.
Changes to public entry content receive a new ID; private edits do not.

CHANGELOG: v0.2.5 (Forever invitation hotfix)
- Dedicated Fireside Circle prompt, independent of other pending offers
  and displayed above the journal without stealing keyboard focus.
- Later and direct Accept invite / Decline invite in the circle panel.
- Delivery receipt and bounded private invitation retries; the roster
  still updates only after explicit consent and completed connection.
- Existing journals, library, permissions, backup and TRP3 retained.
- Added regressions for blocked prompts, closed journal, deferred
  acceptance, withdrawal/expiry, and dropped invitation/receipt.

CHANGELOG: v0.2.4
- Added optional Fireside Circles with no host or storyteller queue.
- Added direct portrait/unit-menu, target, manual name and visible-player
  invitations, consent prompts, shared membership and leave controls.
- Added Circle only to normal Tell aloud and Pass along recipient fields.
- Added private, bounded peer handshakes, expiry and reconnect handling.
- Optional TRP3 name display, warning and OOC suppression preserved.
- Added the three-player tutorial, live test steps and creator Ko-fi link.
- All 589 World Library templates, story IDs, saved journal data, existing
  story/listen/request/receipt protocols and backup formats unchanged.

CHANGELOG: v0.2.3
- Expanded City Library into World Library: 589 original pieces across
  189 category-subject listings, including ten longer horror tales.
- Preserved all 42 original v0.2.2 entries and IDs; added 547 new ones.
- Added category tabs, paginated subject selection and story-style filters.
- Indexed city reputation subjects under Factions without duplicate IDs.
- Added updated library tutorials, roster scope and setting references.
- No changes to saved journals, permissions, backups or network format.

CHANGELOG: v0.2.2
- Added the optional City Library, with searchable location and entry-type
  filters, read-only previews, explicit Learn and journal navigation.
- Added 42 original folklore and rumor entries across six capitals plus
  Zephras Isle (three tales and three rumors for each location).
- Added stable starter IDs, duplicate checks for saved and pending entries,
  and support for existing retell, sharing and backup systems.
- No auto-seeding, automatic chat messages or change to transfer formats.
- Added library tutorials and documented the deferred Fireside Circles
  design.

CHANGELOG: v0.2.1
- Added private acceptance receipts for passed tales and rumors, including
  named and group audiences and acceptance from a deferred inbox offer.
- Added a non-modal notice showing the accepted entry and recipient names;
  chat retains a message for each accepted recipient.
- Receipt tracking is bounded, deduplicated, and not included in backups.
- Added example-driven tutorials for the journal, storytelling, capture,
  sharing, permissions, retellings, TRP3, backup and restore.
- Documented the planned city rumor and story library.
- Existing v2 story and backup formats and saved entries remain compatible.

CHANGELOG: v0.2.0
- Retired the formal gathering interface, host controls, queues, related
  target action, session collection view and gathering messages.
- All saved tales, rumors, notes, permissions, favorites and backup
  formats are preserved. Normal listener invitations and story requests
  remain intact.
- Added Cait to the tester credits. Consolidated current test instructions.

CHANGELOG: v0.1.8-v0.1.9 (retired)
- These builds experimented with formal gathering synchronization and a
  streamlined gathering dashboard. The feature is no longer in v0.2.0.

CHANGELOG: v0.1.7
- Moved the narration channel selector to a labeled row immediately above
  Invite listeners and Tell next passage. Capture and sharing layouts
  retain their original controls.
- Existing channel confirmation, invitation behavior, TRP3 integration,
  story data, permissions and network formats are unchanged.

CHANGELOG: v0.1.6
- Optional, read-only TRP3 bridge with lightweight name attribution and
  known IC/OOC status, plus settings to disable it, warn or suppress.
- Target / RP panel and /cft target shortcut for player interactions.
- Targeted tell/listen/share actions use the existing consent and
  permission-aware flows; added opt-in tale requests and replies.
- No changes to existing journals, backup permissions or story protocol.

CHANGELOG: v0.1.5
- Active tabs now use a highlight rather than a disabled state.
- Six sharing permission classifications with inherited recipient limits.
- Private/Confidential entries and all private notes excluded from backups.
- New permission-aware network and backup formats; legacy inbound data and
  restore remain supported.
- Retell makes a linked version; Lineage lists collected versions.
- Generic city story library and Rumor Mill deliberately deferred.

CHANGELOG: v0.1.4
- Invite listeners is disabled until at least one valid audience is
  selected, and after the first narrated passage.
- Added explicit channel confirmation before sending the first passage
  or whenever the narration channel is changed. Cancel sends nothing.
- Fixed focus-induced scroll jumps in story and notes fields.
- Added native click handling and proportional, scroll-aware fallback
  insertion positioning, including Unicode byte boundaries.
- Added Top and End navigation controls to both editing fields.
- Existing networking and backup formats unchanged.

CHANGELOG: v0.1.3
- Journal and selected-entry local text backup/export, with pagination.
- Validated, non-destructive restore, duplicate checks and conflict copies.
- Added alpha tester acknowledgements: Daniel, Joanna, and Rani.
- Existing network format unchanged; v0.1.2 multiplayer features preserved.

CHANGELOG: v0.1.2
- Address multiple selected groups and named recipients in one send action.
- Added recipient prompts with Accept, Decline, Review and Later.
- Duplicate suppression covers overlapping audiences and recent declines.
- Storytellers can invite listeners and receive their ready acknowledgements.
- Opt-in listening sets the target and chat channel automatically.
- End-of-story marker stops capture and prepares a private reviewable draft.
- The previous story transport format and saved journal data remain compatible.

CHANGELOG: v0.1.1
- Story body and private notes accept direct native mouse cursor positioning.
- Visible gold caret follows the native cursor and blinks every 0.5 seconds.
- Added text padding, scroll-aware hit boundaries and caret synchronization.
- Focus is cleared on hide, changing entries, and read-only inbox selection.
- Captured tales automatically receive an editable storyteller-based title.
- No changes to the saved-variable schema or transfer protocol.

LIVE TEST PLAN / v0.2.5
Use William, Rani and Cait (or any three players). Install the same build.
Do not delete actual journal contents to test restoration.

1. Confirm the old Gatherings button, queues and targeted gathering actions
   are gone. Saved tales from the earlier gathering tests must still be
   in the normal journal, including private notes and favorites.
2. William saves a Public tale. Open Tell aloud, choose PARTY or SAY,
   check Party, then Invite listeners. Rani clicks Listen; Cait Declines.
   Confirm the channel and tell the passages. Rani reviews/saves the
   captured draft. Cait must have no capture. Swap storyteller and repeat.
3. Rani targets William, opens Target / RP, and clicks Ask for a tale.
   William chooses a tale and verifies the actual requester name is
   prefilled when Tell aloud or Pass along is opened. Test Decline too.
   Acceptance must not automatically send a story.
4. Cait switches TRP3 status to OOC. Verify the warning with invitations
   and requests. Cancel sends nothing. Enable OOC suppression and test
   again. Switch back to IC and verify normal reception. Repeat with
   TRP3 disabled to confirm independent operation.
5. Test party/guild/raid (where available) and named sharing. Rani accepts
   a rumor; William sees her name and its title in the receipt. Cait chooses
   Later or Review then accepts in Inbox; verify no receipt before Accept.
   For a fresh offer, choose Decline and check no receipt. Test two near-
   simultaneous acceptances, overlapping group routes, and accepting a
   deferred offer after both clients reload. The sharer's typing focus
   should remain intact and Dismiss should close the notice.
   Public/Retelling stories can circulate; received Confidential and
   Private entries cannot be shared, narrated or exported. Test Personal
   attribution, Anonymous redaction, retelling lineage, and favorite stars.
6. Click between letters and words in The Words and Private Notes, then
   type/delete. Test 0.5-second caret blink, scrolling and Top/End buttons.
7. Export a mixed journal containing Public, Private, Confidential entries
   and notes. Restore on a spare character; restricted entries and every
   private note must be excluded. Check duplicates and permission fields.
8. Open World Library on all three clients. Verify that browsing the
   589-entry catalog does not change existing journal counts. Check all
   seven subject categories, subject page arrows, scrolling, entry page
   arrows, search and the entry-type and style filters in combination.
   Check Scarlet Monastery wings, Skyborne, factions and classes.
   Search "long tale" with All subjects, All categories and All styles
   selected; ten results should appear. Try Spooky and Humor separately.
   Learn one Stormwind tale; confirm it is read-only, Public and present
   exactly once in Tales. Find it in both Cities and Factions; it must
   remain one journal entry. Retell it, add a Star and private notes,
   tell it in a confirmed channel and pass the learned original to a
   friend who has not learned it. The friend should see Review inbox
   offer rather than Learn entry while their offer is pending. Accept
   normally and check the sender's receipt. Export the learned tale and
   retelling, but no unlearned templates or private notes. Reload and
   verify learned status. Remove only a disposable learned copy and
   verify it may be learned again. Check that previously learned v0.2.2
   stories still display Open journal entry instead of Learn entry.
9. Test the new Fireside Circles tutorial with three ungrouped players.
   Verify direct right-click invite, actual recipient name, Decline and
   Join. Keep an unrelated story offer open on the recipient; the new
   separate Fireside prompt should still appear. Repeat with the journal
   closed. Choose Later, then /cft circle > Accept invite. Before the
   recipient joins, the sender should see delivery confirmation but no
   new roster member; after joining, both rosters should populate.
   Repeat with Decline invite; neither roster should add the recipient. If menu support is absent, report the exact unit menu and use
   Invite target. Try a normal player portrait and party portrait.
   Compare the Nearby / Group list with visible target/nameplates and
   group members; do not expect it to detect every nearby person.
   Check that opening or closing this panel, selecting candidates or
   merely joining never sends chat, offers, or starts capture. With
   three confirmed members, try an invitation from a non-initiator,
   Circle only in both Tell aloud and Pass along, and the first story
   channel confirmation. Check group boxes are cleared and actual names
   are prefilled. Test Decline, deferred story acceptance, permissions,
   optional TRP3 warnings and suppression, and Receive offers off.
   Original inviter leaves: remaining members continue ordinary RP
   and can invite again. Test /reload and disconnect expiry (allow
   roughly two minutes), withdraw an unanswered invite by leaving the
   circle, and re-invite. Older clients ignore circle invitations.

TESTING STATUS
All seven initial v0.1.0 live tests passed, as reported by the group.
All eleven v0.2.5 offline test suites passed, including the new multi-client
circle simulation and expanded UI mocks. Coverage includes consent, concurrent
invitations, founder departure, member sync/expiry, lost welcome and intro
recovery, target/menu/candidate discovery, circle audience shortcut, no focus
theft, privacy, upgrade, 589 library entries, storage, backup, editor,
permissions, story transport, listening, TRP3 and acceptance receipts.
Live Forever verification remains necessary, especially the client-specific
right-click menu extension, nameplate visibility, actual UI dimensions,
addon whisper delivery/limits and TRP3 behavior. Retail support is planned,
not claimed.
For any issue, provide the client version, test step, actual vs expected
behavior, and screenshot or full Lua error. Enable /console scriptErrors 1
and /reload if an error is not otherwise shown.

TECHNICAL
Core.lua: model, journal storage, capture and narration.
Roleplay.lua: optional TRP3 bridge, status and targeted request protocol.
Network.lua: bounded version-2 packet protocol, incoming offers and receipts.
Circles.lua: temporary consent-based FC addon-whisper membership protocol,
bounded synchronization, client-visible candidate list and optional menu
extensions. No dependency on the retired Gathering.lua or its packets.
Journal.lua: interface and player-driven interactions.
LibraryData.lua: original v0.2.2 catalog and extensible pack constructor.
LibraryCities/Zones/Dungeons/Raids/Races/Factions/Classes/NightTales.lua:
original world library content by category and longer horror tales.
Library.lua: indexed search, category/style filters, stable IDs, opt-in
learning and duplicate checks.
Forever interface target verified from developer repositories.
API reference: Blizzard-generated Forever ChatInfoDocumentation.lua:
https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/ChatInfoDocumentation.lua

Blizzard UI menu API reference (feature-detected; verify on Forever):
https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_Menu/11_0_0_MenuImplementationGuide.lua
