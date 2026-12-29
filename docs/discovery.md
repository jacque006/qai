# Discovery notes (Phase 0)

Where this comes from:

- The round 3 harvester output from the player's machine (LOUD 8.23), which is kept local.
- LOUD's public source, https://github.com/LOUD-Project/Git-LOUD, read on 2026-12-29 (LOUD
  8.26, commit 9be3d8e). Its `gamedata/lua` folder holds the files of the `lua.scd` archive,
  so the paths below start at `lua/`.

No LOUD source is reproduced here. Everything below comes from reading. None of it has been
run yet, in the game or outside it.

## How LOUD loads mods

- At startup, LOUD makes every folder in `LOUD/usermods` available as `/mods/<name>`
  (`LOUD/bin/LoudDataPath.lua` and `CommonDataPath.lua`).
- Only mods that are on in the Mod Manager are active in a game. When the game loads a script,
  it adds the file with the same path from each active mod's `hook` folder and runs them as
  one file. So QAI can stay a plain mod folder, and no LOUD file has to change.

## How LOUD's AI gets its jobs

LOUD calls each job for the AI a builder: form an attack group, build a factory, start a base.

- The global table `Builders` holds the settings of each builder under its name. The global
  table `BuilderGroups` only lists builder names (`lua/system/GlobalBuilderTemplate.lua` and
  `GlobalBuilderGroup.lua`).
- Both are filled at the end of `lua/simInit.lua`, before any AI exists.
- `AddGlobalBaseTemplate` (`lua/AI/aiaddbuildertable.lua`) gives one AI the builders for one
  base. It runs a few ticks into the game for the main base, and again for each new base. This
  is the function that QAI hooks.
- During the game, LOUD looks up settings in `Builders` again, by name (`lua/sim/Builder.lua`,
  `BuilderManager.lua`, `PlatoonFormManager.lua`, and others).

## Decision: a QAI player gets its own copies (option 1)

The player chose this in November, so that a stock LOUD AI in the same game stays stock. The
goal stands, but the method written down then would have no effect. It copied `BuilderGroups`,
which holds only names, so both AIs would still look up the same settings.

What has to be copied is each builder that a style changes:

1. Add a changed copy to `Builders` under a new name, such as `QAI <style>: <old name>`.
2. Copy the groups that list it, with the new name in place of the old one.
3. In the hook on `AddGlobalBaseTemplate`, let a call for a QAI player read the copied groups.
   Pass every other call through unchanged.

For step 3, the hook can set `BuilderGroups` for the length of that call. The hook and the
function are in the same module, so this changes only the module's own variable, not the
shared table.

Don't rename `CarrierScouts`, `CarrierFighters`, or `CarrierTorpedoBombers`. LOUD compares
builder names with these three (`lua/AI/aibehaviors.lua`).

## Decision: the lobby has one AI per style

Chosen by the player on 2026-12-29, for now. Every LOUD AI has the key `loud`, and LOUD checks
for it (`lua/AI/aiutilities.lua` and `lua/sim/ScenarioUtilities.lua`). A QAI player must keep that
key, so the key can't tell a QAI player from a stock one. The name can:

- The lobby adds the AIs that an active mod lists in `lua/AI/CustomAIs_v2/*.lua` (`GetAIList` in
  `lua/EnhancedLobby.lua`). QAI's list is `usermod/QAI/lua/AI/CustomAIs_v2/qai.lua`.
- The lobby makes the name part of the player's nickname, such as
  `Somebody (AI: LOUD QAI zerg rush)`. The hook reads the style from there.
- The name must contain `AI: LOUD`. Otherwise LOUD doesn't start its AI (`lua/aibrain.lua`).
- The lobby cuts names at 24 characters. `AI: LOUD QAI turtle siege` has 25, so that style is
  just called `turtle` in the lobby.

The player picks a style per slot, with no file to edit, and two styles can play each other.

## Settings a style could change

These are in the builders in `lua/AI/AIBuilders/`. LOUD calls an attack group a platoon.

| Setting | What it does |
|---|---|
| `Priority` | The builder with the highest number goes first. |
| `BuilderConditions` | What must be true before the builder runs, such as how many units are waiting at the base (`PoolGreaterAtLocation`). |
| `InstanceCount` | How many groups from this builder can exist at once, per base. |
| `GuardTimer` | How many seconds a group stays at its target before it picks the next one. |
| `UntMax`, `StrMax` | With more enemy units or structures than this near the target, the group picks another one. |
| `ThreatMaxRatio` | How much enemy strength a group accepts, compared with its own. |
| `MergeLimit` | A group with fewer units than this can merge with groups nearby. |

Starting points for the two styles:

- **Earlier attacks (`zerg_rush`).** A group waits for a minimum size, which is set in up to
  three places that have to come down together: the builder's conditions, its
  `PriorityFunction`, and its platoon template (`lua/AI/PlatoonTemplates/`). For example,
  `Land Attack - Unit Forced` needs 55 direct-fire and 12 artillery units, both in its
  `PriorityFunction` and in its template `LandAttackHugeNW`. A `PriorityFunction` is code, so
  the copy needs its own function.
- **Fewer bases (`turtle_siege`).** The builders that start new bases are in
  `Loud_AI_Engineer_Expansion_Builders.lua`. The copied groups can leave them out or give them
  stricter conditions.

Four candidates from November turned out to be something else:

- `AggressiveMove` is already on for nearly every land attack group, so it can't make
  `zerg_rush` more aggressive.
- The `InstanceCount` of 12 belongs to the builder that groups artillery structures.
- `ExpansionLayout` and `ExpansionLayout_II` list building positions. They are not a schedule.
- `minimum_baserange` is a fixed number inside six functions that all AIs share
  (`lua/AI/altaiutilities.lua`).

The weights in `aipersonality.lua` are no use either: LOUD's AI doesn't read them.
