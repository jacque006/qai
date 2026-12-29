# Session log

Newest entry first. Read the top entry before you start.

## 2026-12-29: repo brought up to date, nothing new tried in the game

### Where things stand

- Phase 0 (discovery) is done. The findings are in `docs/discovery.md`.
- Of Phase 1, only the mod skeleton exists (`usermod/QAI`). It changes no AI behavior.
- Nothing is confirmed in the game. In November the mod was copied into LOUD's `usermods`
  folder, but the game wrote no log, and the mod may never have been turned on in the Mod
  Manager.
- The player can't test at the moment.

### Next steps, in this order

1. Player: follow `usermod/QAI/README.md` until the log shows `QAI: hook loaded`. Everything
   else depends on this.
2. Settle the two questions below.
3. Write the style settings, the two styles, and the governor, starting from the settings table
   in `docs/discovery.md`.
4. Then the command-line tool, the capture step, and the test plan.

### Questions for the player

- **How is a style chosen?** `CLAUDE.md` describes one file that selects the style for the whole
  game. A name in the lobby's AI list would select it per slot, and something has to tell the
  QAI slot from the stock one anyway. See "Telling a QAI player from a stock one" in
  `docs/discovery.md`.
- **May the capture step read `$HOME/LOUD.log`?** The log is now outside the folders that
  `CLAUDE.md` lets scripts read. Either allow that one file, or have the player pipe it in.

### Known problems

- **No log in November.** The launch options had `/log "..\LOUD\bin\LOUD.log"`. The game takes
  that path from the folder it was started in, and says nothing when it can't write there. In a
  test with Wine and a stand-in program, a full path worked from both folders that Steam might
  use. The mod's README now has one. Not tried with the real game yet.
- **The game hangs on the score screen** after a click on Continue, with and without QAI. It is
  not a QAI bug, and the player wants it kept separate. Save the replay before clicking.

### Decisions

- Observation files stay on the player's machine and are shared in the chat. Git ignores them.
  The three from early November stay in the git history on purpose.
- LOUD's code may be used if its authorship is credited publicly (a LOUD maintainer, on Discord,
  2026-11-02). The bundled mods are not covered. This repo still contains no LOUD code.
- QAI is a mod folder, so it changes no LOUD file. `docs/modified-files.md` and the backup step
  of the installer aren't needed unless that changes.
- `main` only accepts pull requests. There is no CI.

### Not done yet

- `TESTERS.md`. It is needed before anyone but the player runs the scripts.
