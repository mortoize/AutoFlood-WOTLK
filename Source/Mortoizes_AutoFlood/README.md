<div align="center">

# Mortoize's AutoFlood

[![CI](https://github.com/mortoize/AutoFlood-WOTLK/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/mortoize/AutoFlood-WOTLK/actions/workflows/ci.yml) [![Release](https://img.shields.io/github/v/release/mortoize/AutoFlood-WOTLK?label=release&style=flat)](https://github.com/mortoize/AutoFlood-WOTLK/releases) [![Original WoW 3.3.5a](https://img.shields.io/badge/WoW-3.3.5a-d7b56d?style=flat)](#install-and-update) [![Ten languages](https://img.shields.io/badge/languages-10-76b8e7?style=flat)](#documentation-and-languages)

[![GitHub issues](https://img.shields.io/github/issues/mortoize/AutoFlood-WOTLK?style=flat)](https://github.com/mortoize/AutoFlood-WOTLK/issues) [![Buy Me a Coffee](https://img.shields.io/badge/Buy_Me_a_Coffee-support-ffdd00?style=flat&logo=buymeacoffee&logoColor=000)](https://buymeacoffee.com/mortoize)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/branding/logo-dark.png">
  <source media="(prefers-color-scheme: light)" srcset="docs/branding/logo-light.png">
  <img src="docs/branding/logo-light.png" alt="Mortoize&#x27;s AutoFlood logo" width="720">
</picture>

**Schedule reusable chat messages with clear timing, channel choices and explicit start/stop controls.**

[Download](https://github.com/mortoize/AutoFlood-WOTLK/releases/download/v0.2.1/AutoFlood-WOTLK-0.2.1.zip) · [Documentation](docs/README.md) · [Report an issue](https://github.com/mortoize/AutoFlood-WOTLK/issues) · [Support development](https://buymeacoffee.com/mortoize)

[Features](#features) · [Quick start](#quick-start) · [Install](#install-and-update) · [Languages](#documentation-and-languages) · [Help](#help-and-support)

</div>

## Features

- Save reusable message templates and supported links.
- Choose the intended channel and posting interval.
- Keep drafts distinct from the running message.
- Use a compact control strip with documented pause rules.
- Start and stop posting explicitly through the addon controls.

## Quick start

1. Open `/maf` and prepare a message or saved template.
2. Review the channel, message preview and interval.
3. Press Start deliberately; use Pause or Stop when the message should stop.

## Install and update

**Original World of Warcraft 3.3.5a · build 12340 · Interface 30300 · Lua 5.1.**

<!-- installer-download:start -->
**Download the installable ZIP:** [AutoFlood-WOTLK-0.2.1.zip](https://github.com/mortoize/AutoFlood-WOTLK/releases/download/v0.2.1/AutoFlood-WOTLK-0.2.1.zip)

Current version: **0.2.1** — stable release. [Release notes and SHA256 checksums](https://github.com/mortoize/AutoFlood-WOTLK/releases/tag/v0.2.1). Use this installer; GitHub's automatic **Source code (zip)** archive is the development checkout.
<!-- installer-download:end -->

Close WoW completely, extract every addon folder from the ZIP directly into `Interface/AddOns`, enable the addon and its dependencies, then restart the entire client. Keep your own WTF/SavedVariables when updating.

Required dependencies: **ElvUI**. Install their matching original-WotLK versions separately.

<details>
<summary>Included addon folders</summary>

- `Mortoizes_AutoFlood`
- `Mortoizes_AutoFlood_Documentation`

</details>

## Documentation and languages

[English](docs/enUS/README.md) · [Magyar](docs/huHU/README.md) · [Deutsch](docs/deDE/README.md) · [Français](docs/frFR/README.md) · [Español (España)](docs/esES/README.md) · [Español (Latinoamérica)](docs/esMX/README.md) · [Русский](docs/ruRU/README.md) · [한국어](docs/koKR/README.md) · [简体中文](docs/zhCN/README.md) · [繁體中文](docs/zhTW/README.md)

Read the [complete manual index](docs/README.md) for settings, examples and troubleshooting. Fresh installations follow the original client language; enGB uses enUS. A manual selection is saved. Hungarian keeps English WoW names and terminology. Additional language catalogs include machine translation; native-speaker review is welcome. CJK/Hangul content requires suitable in-game font coverage.

Open `/ec` → this addon → **Help** for the menu-based guide, language selector and search. The guide stays inside the native ElvUI configuration tree.

## Integrations

Required: ElvUI. Supported MRC template entry points remain optional. Posting depends on the selected channel and the server's normal chat restrictions.

## Help and support

[Report a reproducible issue](https://github.com/mortoize/AutoFlood-WOTLK/issues) with the addon version, steps and a focused Lua error. See [SUPPORT.md](SUPPORT.md) and [CONTRIBUTING.md](CONTRIBUTING.md) for reporting and translation contributions.

If the addons help you, [Buy Me a Coffee](https://buymeacoffee.com/mortoize) supports their development. Donations are optional.

<details>
<summary>For developers: source layout and validation</summary>

Runtime sources are in `Source/`; portable test/build helpers are in `Development/`. See [TESTING.md](TESTING.md), [CHANGELOG.md](CHANGELOG.md) and [the visual identity assets](docs/branding/README.md).

CI checks original Lua 5.1, the explicit TOC/XML/asset manifest and selected behavioral regressions. Its badge shows workflow status; native rendering, combat/taint and server/raid acceptance are separate checks.

</details>

## Credits and licenses

Original Mortoize code, publication tooling and new artwork use MIT. Inherited code, data, fonts, media and bundled libraries retain their own terms. See [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

<details>
<summary>Historical source documentation (earlier releases)</summary>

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

</details>
