# Session log

Newest entry first. Read the top entry before you start.

## 2026-12-29: repo brought up to date, nothing new tried in the game

### Where things stand

- Phase 0 (discovery) is done. The findings are in `docs/discovery.md`.
- Of Phase 1, only the mod skeleton exists (`usermod/QAI`). It adds the styles `zerg rush` and
  `turtle` to the lobby's list of AIs and logs which player has which style. The styles change no
  AI behavior yet.
- Nothing is confirmed in the game. The mod's two Lua files were only tested with stand-ins for
  LOUD's function and the lobby. In November the first version was copied into LOUD's `usermods`
  folder, but the game wrote no log, and the mod may never have been turned on in the Mod Manager.
- The player can't test at the moment.

### Next steps, in this order

1. Player: follow `usermod/QAI/README.md` until the log shows one army with the style `zerg rush`
   and one that is stock LOUD. Everything else depends on this.
2. Write the style settings, the two styles, and the governor, starting from the settings table
   in `docs/discovery.md`.
3. Then the command-line tool, the capture step, and the test plan.

### Known problems

- **No log in November.** The launch options had `/log "..\LOUD\bin\LOUD.log"`. The game takes
  that path from the folder it was started in, and says nothing when it can't write there. In a
  test with Wine and a stand-in program, a full path worked from both folders that Steam might
  use. The mod's README now has one. Not tried with the real game yet.
- **The game hangs on the score screen** after a click on Continue, with and without QAI. It is
  not a QAI bug, and the player wants it kept separate. Save the replay before clicking.

### Decisions

- A style is picked per slot in the lobby, by the name of the AI (the player, 2026-12-29, for now).
- The capture step may read `$HOME/LOUD.log` (the player, 2026-12-29). The log can contain player
  names and chat, so the rules for what may be taken from it are unchanged.
- Observation files stay on the player's machine and are shared in the chat. Git ignores them.
  The three from early November stay in the git history on purpose.
- LOUD's code may be used if its authorship is credited publicly (a LOUD maintainer, on Discord,
  2026-11-02). The bundled mods are not covered. This repo still contains no LOUD code.
- QAI is a mod folder, so it changes no LOUD file. `docs/modified-files.md` and the backup step
  of the installer aren't needed unless that changes.
- `main` only accepts pull requests. There is no CI.

### Not done yet

- `TESTERS.md`. It is needed before anyone but the player runs the scripts.
