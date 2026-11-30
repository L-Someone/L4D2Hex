# Left 4 Dead 2 · Hextech MOD Installation Guide (English)

This MOD has two parts. Pick the guide that matches you:
- **A. Server installation**: you want to host a server for others (host / server owner)
- **B. PC installation (players)**: you only want to join someone else's Hextech server and see the colored cards in the center of your screen

> Gameplay in one sentence: earn points from kills (Common 1 / Special 15 / Witch 60 / Tank 100), draw once every 120 points, Silver 60% / Gold 30% / Prismatic 10%, pick 1 of 3, 2 rerolls per game.

---

## A. Server Installation Guide (Windows)

### A1. Fresh server (one-click install, recommended)
1. Open the repository homepage https://github.com/L-Someone/L4D2Hex , click **Code → Download ZIP**, and extract it to any folder, e.g. `D:\l4d2-hextech`
2. Double-click **`install.bat`**. It will automatically:
   - Download SteamCMD and install the L4D2 dedicated server (about 8GB) into the `server\` folder
   - Install MetaMod + SourceMod
   - Compile and install the Hextech plugin, and copy the config files and card materials
3. Double-click **`start_server.bat`** to start the server (default: Co-op mode, map c1m1_hotel, port 27015)
4. Join it yourself: launch the game → press `~` to open the console → type `connect 127.0.0.1:27015`
5. For friends to join: give them your IP, and they type `connect <your IP>:27015` in the console the same way
   - LAN: use your local IP (e.g. 192.168.1.x)
   - Internet: forward port 27015 (UDP/TCP) to your PC in your router settings, and allow it through the Windows Firewall

### A2. Install into an existing server / game copy
Open PowerShell as administrator and run:
```powershell
.\install.ps1 -GameDir "your\left4dead2\folder path"
```
Example Steam game folder: `C:\Program Files (x86)\Steam\steamapps\common\Left 4 Dead 2\left4dead2`

### A3. Verify the installation
Type `sm plugins list` in the server console. If you can see `l4d2_hextech`, it worked. After joining the game, typing `!hexhelp` should show the help text.

### A4. Common settings (cfg/sourcemod/l4d2_hextech.cfg)
- `sm_hextech_points_per_draft 120` points needed per draw
- `sm_hextech_gold_chance 0.30` / `sm_hextech_prismatic_chance 0.10` Gold / Prismatic chances
- `sm_hextech_cardui 1` center card UI toggle (0 = left-side menu only)
After editing, run `sm plugins reload l4d2_hextech` to apply.

---

## B. PC Installation Guide (players, joining only, no hosting)

Players have two ways to see the colored cards in the center of the screen. Either one works:

### B1. Automatic download (zero setup, recommended)
You don't need to install anything. Just join a Hextech server: the server automatically downloads the card assets to your PC when you connect, and you will see the center cards when you draw after joining.

### B2. Manual install of the player asset pack (VPK)
Good for players with slow automatic downloads, or who want to install it in advance:
1. Download the player asset pack `l4d2_hextech_client.vpk` from the repository's **Releases** page
   (If it is not in Releases yet, you can also find this file inside the full installation zip)
2. Put `l4d2_hextech_client.vpk` into the game's **addons folder**:
   ```
   Steam\steamapps\common\Left 4 Dead 2\left4dead2\addons\
   ```
   In Steam, right-click the game → Manage → Browse local files to quickly open the game folder, then go into `left4dead2\addons`
3. Launch the game and join any Hextech server. The asset pack only contains card images and does not affect joining other servers.

### B3. Player commands (type in the chat box after joining)
```
!hex       Open the draw (when you have a draw available)
!myskill   View the augments you have obtained
!hexhelp   Help
```
When drawing: three colored cards (Silver/Gold/Prismatic) appear in the center of the screen. Look at the left-side menu and press **1 / 2 / 3** to pick the matching card, or click "Reroll" in the menu to get a new set (2 per game).

---

## FAQ
| Problem | Solution |
|---|---|
| The console won't open | Game settings → Keyboard/Mouse → enable "Allow the developer console", then press `~` |
| No center cards, only the left-side menu | The card assets have not finished downloading: use B2 to install the VPK manually, or ask the server owner to confirm the server runs v1.1 with `sm_hextech_cardui 1` |
| Typing !hex does nothing | Make sure you are on a server with this MOD installed, and that you have spawned as a survivor |
| Friends can't connect to the server | Check the firewall rules and port 27015 forwarding on the router; if you have no public IP, use a virtual LAN tool to network together |
| Server console says Unknown command "sm" | MetaMod is not installed correctly; run install.bat again |

For more on the skills, see `docs/AUGMENTS.md` in the repository (all 30 augments).
