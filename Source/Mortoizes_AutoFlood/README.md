# Mortoize's AutoFlood 0.1.0-beta4

Periodic chat announcements for **original WoW 3.3.5a, build 12340, Interface 30300, Lua 5.1**, using the WotLK ElvUI fork (local reference: 6.09).

## Install and open

Extract the release ZIP into `Interface/AddOns`. The resulting folder is `Interface/AddOns/Mortoizes_AutoFlood`, with its TOC directly inside. Enable ElvUI and this addon, then fully restart the client after installation or updating from beta1/beta2: the TOC loads Templates and ControlPanel modules. Existing WTF/SavedVariables must be retained.

Use **`/maf`** to open the workspace. Write one message, choose one target, set the interval, then press **Start / Indítás**. Stop cancels future sends immediately. Login and `/reload` always start stopped. Closing the workspace keeps an explicitly started run active; the minimap tooltip reports it.

## Behavior

- One active announcement, one target. Minimum 10 whole seconds; default 60.
- Optional immediate first request, enabled by default. `Send now` requests one message and resets the running interval.
- Exact named-channel identity is resolved again before every send. Renumbering follows the same name. Missing channels/group membership wait without falling back to Say; returning targets wait a full interval.
- Edits persist as a character-local draft. The active message stays frozen until **Apply / Alkalmazás**, which schedules a fresh full interval. Changing the target stops the run.
- Apply is also available while stopped: it validates the draft and acknowledges it without starting chat. Disabled actions are visibly dimmed. Header controls and inputs have explicit layers above the drag header and decorative sections.
- Built-in channel names may include a zone in the API response (for example `General - Dalaran`). These are resolved by the exact joined base name and current ID. Guild roster refreshes do not dismiss the channel selector.
- All characters on the same WoW account share up to 64 named text templates. Save preserves exact UTF-8 text and links; Load copies only text into the draft. A running snapshot changes only after Apply. Delete removes only the saved template.
- Manual Pause freezes the remaining interval; Resume continues it. Restart uses the active snapshot, or the draft when stopped.
- Optional automatic pauses in instances, outside configured city zones, and in combat. Defaults are off. Automatic return waits a full interval and never releases a manual pause. A countryside inn is not a city.
- One line, up to 255 complete UTF-8 bytes including hyperlink markup. No truncation or automatic splitting. Shift-click item/spell/craft/achievement links while the message field has focus. Enter releases focus without sending.
- Missed periods never accumulate. The timer and manual action share one dispatch gate. Recent recognized chat errors delay further attempts.
- A request count is not a delivery count. A matching own chat echo may be shown separately. Missing echoes do not trigger immediate retries.

## ElvUI and artwork

**ElvUI > Mortoize's AutoFlood** contains General, Appearance and a searchable eight-chapter HU/EN guide. Language and search are available on every help reader page. `/maf help` selects the help parent, including its readable starting chapter. Configuration opening waits until combat ends.

The workspace uses profile fonts and native ElvUI skins, named gold sections, blue input focus and the native blinking caret. Default size is 620 x 648 UI units; minimum 520 x 648. Drag its header outside combat or use the **Mortoize's AutoFlood** ElvUI mover. Resize at the bottom-right corner; dimensions are character-local. Appearance can center it or restore its default size.

The independent control strip is a single thin bar with Pause/Resume, Stop and Restart icons, without a separate header or button rows. Default 360 x 24 UI units; configurable width 180-1000 and height 18-48 in Appearance. Drag its progress area outside combat or use the **AutoFlood control strip** ElvUI mover. Right click it to open Appearance. `/maf panel` toggles it. It remains gray while stopped, with unavailable actions dimmed. A running interval fills blue with a remaining-seconds label; pause/wait is gray. The workspace also displays progress while running.

Original geometric artwork: a gold broadcast horn, blue pulses and the shared Mortoize circle. Nine SVG masters and alpha TGA runtime textures are maintained together; the install ZIP contains only runtime files.

Launcher: left click toggles the workspace; right click opens a short menu; Alt-left opens settings. Drag release does not trigger a click. A LibDataBroker object is exposed through ElvUI's existing library. A loaded LibDBIcon is reused; otherwise the addon provides a native minimap button. No external launcher addon is required.

## Commands

| Command | Action |
|---|---|
| `/maf` | Toggle workspace |
| `/maf on`, `/maf off` | Start / stop |
| `/maf send` | One request using active settings, or draft when stopped |
| `/maf apply` | Apply valid draft; stopped runs remain stopped |
| `/maf pause`, `/maf resume` | Freeze / continue the active interval |
| `/maf restart` | Restart active snapshot, or draft when stopped |
| `/maf panel` | Show / hide the thin control strip |
| `/maf message <text>` | Edit draft text |
| `/maf channel <type/number/exact name>` | Select target and stop old run |
| `/maf rate <seconds>` | Edit draft interval |
| `/maf info` | Print local status and draft |
| `/maf help`, `/maf config` | ElvUI help / general settings |

Types: `say/s`, `guild/g`, `party/p/gr`, `raid/ra`, `battleground/bg`. The old AutoFlood `/flood` commands are left to their original owner.

## Storage and dependencies

Required: **ElvUI**. ElvUI_OptionsUI remains load-on-demand. MessageQueue, DBM, GRM, MRC and other Mortoize addons are not required. No addon communication protocol, inspect, score lookup, automatic channel joining or multi-message rotation is used.

`MortoizesAutoFloodDB` stores account preferences and the shared named text templates. `MortoizesAutoFloodCharDB` stores the character's draft, selected template, pause rules, minimap settings and dimensions. Each character imports its old templates once at first login after updating; equal name/text pairs merge, differing texts with the same name receive numbered names. The original character library remains as a rollback copy. Imported data may exceed 64 entries; new names then require deleting entries, while overwrite and load remain available. No other WoW account is synchronized. Position belongs to the addon's ElvUI mover. Active state, receipts and request counts are memory-only. Newer saved-data schemas are preserved and cannot start sending.

Concept inspired by [LenweSaralonde's AutoFlood](https://www.curseforge.com/wow/addons/autoflood); this runtime and artwork were written independently for Mortoize.

## Validation boundary

Offline Lua 5.1 scenarios, actual local ElvUI skin/font and AceConfig-ElvUI reader functions, original AceGUI input reuse, legacy LibDBIcon 20, archive integrity and source/runtime parity are checked. UI PNGs are offline geometry previews, not game screenshots. The real client renderer/caret, link interactions with installed addons, protected/combat behavior and realm chat/throttling still require a game smoke test. No live chat or installation is performed by the test/build scripts.
