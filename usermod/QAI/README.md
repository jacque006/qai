# QAI mod (skeleton)

This mod adds the QAI styles to the lobby's list of AIs. They change no AI behavior yet: every
style still plays like stock LOUD. For now, the mod only writes to the game log which player has
which style.

## Install (Ubuntu, Steam with Proton)

1. Copy the mod into LOUD's `usermods` folder. From the root of this repo:

   ```bash
   cp -r usermod/QAI "$HOME/.steam/steam/steamapps/common/Supreme Commander Forged Alliance/LOUD/usermods/"
   ```

   To update the mod, run the same command again. The launcher's **Documents mods enabled**
   setting is about a different folder and doesn't matter here.

2. Turn the mod on. In the skirmish lobby, click **Game Options**, then **Mod Manager**. Find
   **QAI (vertical slice)** in the **Usermods** group, click it so that it turns green, and
   click **Ok**. The game remembers this. The list of AIs for an open slot now has
   **AI: LOUD QAI zerg rush** and **AI: LOUD QAI turtle**.

3. Make the game write a log, which it only does when the launch options ask for one. In Steam,
   open the game's **Properties** and set **Launch Options** to the line below. If you already
   have something in front of `%command%`, keep it.

   ```
   %command% /log "$HOME/LOUD.log" /init "..\LOUD\bin\LoudDataPath.lua"
   ```

   Use a full path for the log. A path like `..\LOUD\bin\LOUD.log` depends on the folder that
   Steam starts the game in, and the game says nothing when it can't write there.

## Check that it works

Start a skirmish with one **AI: LOUD QAI zerg rush** and one **AI: LOUD**, let it run for half a
minute, and quit the game. Then run this from the root of the repo:

```bash
grep -i qai ~/LOUD.log | tools/sanitize.sh
```

If everything works, these three lines are in the output. The army numbers can differ.

```
QAI: hook loaded; base AddGlobalBaseTemplate found, passing through unchanged
QAI: army 2 plays style 'zerg rush' (styles change nothing yet)
QAI: army 3 is stock LOUD
```

| If you see | It means |
|---|---|
| Both armies are stock LOUD | The hook runs, but the style didn't reach it. Share the output. |
| `AddGlobalBaseTemplate NOT found` | The hook runs, but LOUD's function isn't there. Share the output. |
| No line with `QAI: hook loaded` | The hook didn't run. Check that the mod is on (step 2). |
| Nothing at all | LOUD didn't find the mod's folder. Check step 1. |
| `No such file or directory` | The game wrote no log. Check step 3. |

Share only this output, not the whole log. The log can contain player names and chat.

## Uninstall

Delete the folder `LOUD/usermods/QAI`. The mod changes no other file.

## Attribution

This mod is built on the LOUD AI, by the LOUD Project and its contributors
(https://github.com/LOUD-Project/Git-LOUD). The LOUD team has confirmed that LOUD AI
code may be used when its authorship is credited publicly. This mod does not include
or redistribute LOUD files. It hooks into them at runtime.

The bundled LOUD mods (for example Total Mayhem, BlackOps, and 4th Dimension) are not
covered by LOUD's permission. This mod does not use their files.
