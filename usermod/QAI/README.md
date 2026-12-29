# QAI mod (skeleton)

This mod changes no AI behavior yet. Its only job is to show that LOUD loads a QAI hook.

## Install (Ubuntu, Steam with Proton)

1. Copy the mod into LOUD's `usermods` folder. From the root of this repo:

   ```bash
   cp -r usermod/QAI "$HOME/.steam/steam/steamapps/common/Supreme Commander Forged Alliance/LOUD/usermods/"
   ```

   To update the mod, run the same command again. The launcher's **Documents mods enabled**
   setting is about a different folder and doesn't matter here.

2. Turn the mod on. In the skirmish lobby, click **Game Options**, then **Mod Manager**. Find
   **QAI (vertical slice)** in the **Usermods** group, click it so that it turns green, and
   click **Ok**. The game remembers this.

3. Make the game write a log, which it only does when the launch options ask for one. In Steam,
   open the game's **Properties** and set **Launch Options** to the line below. If you already
   have something in front of `%command%`, keep it.

   ```
   %command% /log "$HOME/LOUD.log" /init "..\LOUD\bin\LoudDataPath.lua"
   ```

   Use a full path for the log. A path like `..\LOUD\bin\LOUD.log` depends on the folder that
   Steam starts the game in, and the game says nothing when it can't write there.

## Check that it works

Start a skirmish with at least one **AI: LOUD**, let it run for half a minute, and quit the
game. Then run:

```bash
grep -i qai ~/LOUD.log
```

| You see | It means |
|---|---|
| `QAI: hook loaded; base AddGlobalBaseTemplate found, …` | The mod works. |
| `QAI: hook loaded; base AddGlobalBaseTemplate NOT found …` | The hook runs, but LOUD's function isn't there. Report this line. |
| Other lines only | LOUD found the folder, but the hook didn't run. Check that the mod is on, and that an **AI: LOUD** was in the game. |
| Nothing | LOUD didn't find the folder. Check step 1. |
| `No such file or directory` | The game wrote no log. Check step 3. |

Share only the lines that `grep` prints. The full log can contain player names and chat.

Without a log, a saved replay can tell whether the mod was on, because it lists the active
mods. This prints the replays that were played with QAI:

```bash
grep -r -a -l qai-style-governor-v0 "$HOME/.local/share/Steam/steamapps/compatdata/9420/pfx/drive_c/users/steamuser/Documents/My Games/Gas Powered Games/Supreme Commander Forged Alliance/replays"
```

## Uninstall

Delete the folder `LOUD/usermods/QAI`. The mod changes no other file.

## Attribution

This mod is built on the LOUD AI, by the LOUD Project and its contributors
(https://github.com/LOUD-Project/Git-LOUD). The LOUD team has confirmed that LOUD AI
code may be used when its authorship is credited publicly. This mod does not include
or redistribute LOUD files. It hooks into them at runtime.

The bundled LOUD mods (for example Total Mayhem, BlackOps, and 4th Dimension) are not
covered by LOUD's permission. This mod does not use their files.
