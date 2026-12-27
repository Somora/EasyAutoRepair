# EasyAutoRepair

**EasyAutoRepair** is a lightweight World of Warcraft addon that automatically repairs your equipment when visiting a vendor. It uses guild funds first when available, falls back to your own money when needed, and remembers your preference between sessions.

Addon version: `1.17`

Retail interface target: `120107` (WoW `12.1.7`).

---

## 🔧 Features

- ✅ Automatically repairs gear when opening a merchant window
- 🏦 Uses guild bank funds first (if allowed)
- 💰 Falls back to personal funds if guild funds do not fully cover repairs
- 💬 Reports repair success only after a durability update confirms it
- ⏳ Waits for the guild repair result before falling back to personal funds
- 🔁 Toggle or control the addon via `/ear` slash commands
- ⚖️ Choose whether EasyAutoRepair, ElvUI, or Zygor should handle repairs
- 🪟 Shows a provider selection popup when multiple repair addons are detected
- 💾 Remembers your setting across sessions
- 📦 Versioned for Retail, Forever, Mists, TBC, and Vanilla clients

---

## 💬 Slash Commands

| Command | Description |
|---------|-------------|
| `/ear` | Toggle automatic repairs on or off |
| `/ear on` | Enable automatic repairs |
| `/ear off` | Disable automatic repairs |
| `/ear toggle` | Toggle automatic repairs on or off |
| `/ear status` | Show whether auto repair is enabled |
| `/ear provider easyautorepair` | Let EasyAutoRepair handle repairs and disable ElvUI auto repair when available |
| `/ear provider elvui` | Let ElvUI handle repairs and keep EasyAutoRepair repair logic inactive |
| `/ear provider zygor` | Let Zygor handle repairs, enable Zygor auto repair, and keep EasyAutoRepair repair logic inactive |

---

## 📦 Installation

1. Download and unzip the addon.
2. Copy the `EasyAutoRepair` folder into:  
   `World of Warcraft/_retail_/Interface/AddOns/`
3. Restart the game or type `/reload`.
4. Enable the addon in the character select AddOns menu.

Repair messages wait for a confirmed result. If no result is confirmed within
five seconds, the addon reports that the outcome is unknown and stops without
trying another payment source. Check your gear; close and reopen the vendor to
start a new attempt. Closing the vendor or changing providers stops pending
follow-up actions, but cannot cancel a request already sent to the server.

### WoW: Forever

The Forever client uses `EasyAutoRepair_Camelot.toc` with interface `16001`
(client version `1.60.1`). All Lua modules and saved settings use the same layout
as the other supported clients. Guild funds are used only when the client offers
guild bank repairs; otherwise the addon uses personal funds.

For Forever live, copy the `EasyAutoRepair` folder into
`World of Warcraft/_forever_/Interface/AddOns/`, then restart the client.
Keep the addon folder named `EasyAutoRepair`.

The compatibility changes have not yet been tested in the Forever client.
To verify them, enable Lua errors with `/console scriptErrors 1`, check
`/ear status`, and visit a repair vendor with damaged gear. Check personal
repairs, insufficient funds, guild repairs when available, and the provider
popup with compatible ElvUI/Zygor versions. Use `/reload` and log out/in to
verify that your settings persist. If the addon is marked out of date, check
the installed version with `/dump select(4, GetBuildInfo())`.

---

## 🧑‍💻 Contributing

Pull requests and suggestions are welcome! Open an issue or PR to contribute.

---

## 📄 License

This addon is released under the GPL-3.0 License.

### Durability thresholds, caps and statistics

- `/ear threshold 25` repairs only when at least one equipped repairable item is
  at or below 25% durability. The default 100 retains the original repair-all
  behavior (including repairable items in bags). Lower thresholds look only at
  equipped items; unknown durability prevents automatic repairs.
- `/ear cap 0.5` permits at most 0.5 personal gold per vendor visit; `/ear cap 0`
  allows guild funds only. `/ear cap off` restores the default unlimited cap.
  If the outstanding full repair costs more, personal fallback is skipped.
- `/ear stats` shows session totals for confirmed guild and personal repairs.
  The durability event, reduced repair quote, and matching personal-money
  change are required before attributing cost. Gold paid by guild is confirmed
  through durability and the unchanged personal balance.

### Coordinated vendor visits (optional)

When current versions of the Easy vendor addons are installed together, use
`/evendor on` with the merchant closed to coordinate their automatic actions:
EasySell, then EasyAutoRepair, then EasyRestock. `/evendor off` restores each
addon's independent behavior. The command updates the settings of loaded
participants only; repeat after installing a previously absent addon or on
another character if needed. Coordination is off by default, does not enable
any individual addon's automatic mode, and requires no additional library.
It skips missing or disabled participants, stops on unconfirmed transactions,
uncertain external providers, combat or merchant close, and prints one summary
of confirmed proceeds and costs (including guild repair separately).
An older installed Easy vendor addon or an unknown/active ElvUI or Zygor vendor
provider prevents coordinated automatic actions; choose the appropriate
internal providers or disable coordination. Other unrelated addon/player
activity can still make attribution uncertain. Review any stopped transaction
in-game rather than retrying blindly. Lua mocks are not live UI/taint tests.
