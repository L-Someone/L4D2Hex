# Left 4 Dead 2 · Guide d'installation du MOD Hextech (Français)

Ce MOD comporte deux parties. Choisissez le guide selon votre situation :
- **A. Installation serveur** : vous voulez héberger une partie pour que d'autres puissent jouer (hôte / administrateur du serveur)
- **B. Installation sur PC (joueur)** : vous voulez simplement rejoindre le serveur Hextech de quelqu'un d'autre et voir les cartes colorées au centre de l'écran

> Le principe en une phrase : tuez des infectés pour gagner des points (infecté commun 1 / infecté spécial 15 / Witch 60 / Tank 100), piochez une carte tous les 120 points, Argent 60 % / Or 30 % / Prismatique 10 %, choisissez 1 carte parmi 3, avec 2 relances par partie.

---

## A. Guide d'installation du serveur (Windows)

### A1. Nouveau serveur (installation en un clic, recommandé)
1. Ouvrez la page d'accueil du dépôt https://github.com/L-Someone/L4D2Hex , cliquez sur **Code → Download ZIP**, puis extrayez l'archive dans le dossier de votre choix, par exemple `D:\l4d2-hextech`
2. Double-cliquez sur **`install.bat`**, qui effectuera automatiquement les opérations suivantes :
   - Télécharger SteamCMD et installer le serveur dédié L4D2 (environ 8 Go) dans le dossier `server\`
   - Installer MetaMod + SourceMod
   - Compiler le plugin Hextech, l'installer, et copier les fichiers de configuration ainsi que les ressources des cartes
3. Double-cliquez sur **`start_server.bat`** pour démarrer le serveur (par défaut : mode Coopération, carte c1m1_hotel, port 27015)
4. Rejoindre vous-même le serveur : lancez le jeu → appuyez sur `~` pour ouvrir la console → saisissez `connect 127.0.0.1:27015`
5. Pour que vos amis rejoignent : donnez-leur votre adresse IP, ils saisiront également dans la console `connect <votre IP>:27015`
   - Réseau local : utilisez votre IP locale (par exemple 192.168.1.x)
   - Internet : vous devez rediriger le port 27015 (UDP/TCP) vers votre PC dans les réglages de votre routeur, et l'autoriser dans le pare-feu Windows

### A2. Installation sur un serveur / un jeu existant
Ouvrez PowerShell en tant qu'administrateur et exécutez :
```powershell
.\install.ps1 -GameDir "chemin\vers\votre\dossier\left4dead2"
```
Exemple de dossier du jeu Steam : `C:\Program Files (x86)\Steam\steamapps\common\Left 4 Dead 2\left4dead2`

### A3. Vérifier l'installation
Dans la console du serveur, saisissez `sm plugins list` : si `l4d2_hextech` apparaît, l'installation a réussi. Une fois en jeu, saisissez `!hexhelp` pour afficher l'aide.

### A4. Réglages courants (cfg/sourcemod/l4d2_hextech.cfg)
- `sm_hextech_points_per_draft 120` Nombre de points nécessaires pour une pioche
- `sm_hextech_gold_chance 0.30` / `sm_hextech_prismatic_chance 0.10` Probabilité Or / Prismatique
- `sm_hextech_cardui 1` Activer/désactiver l'interface des cartes au centre de l'écran (0 = menu à gauche uniquement)
Après modification, exécutez `sm plugins reload l4d2_hextech` pour appliquer les changements.

---

## B. Guide d'installation sur PC (joueur, sans héberger de serveur)

Les joueurs disposent de deux moyens pour voir les cartes colorées au centre de l'écran, au choix :

### B1. Téléchargement automatique (aucune action requise, recommandé)
Rien à installer. Rejoignez simplement un serveur Hextech : le serveur téléchargera automatiquement les ressources des cartes sur votre PC lorsque vous vous connecterez, et vous verrez les cartes au centre de l'écran lors de vos pioches.

### B2. Installation manuelle du pack de ressources joueur (VPK)
Convient aux joueurs pour qui le téléchargement automatique est lent, ou qui veulent tout préparer à l'avance :
1. Sur la page **Releases** du dépôt, téléchargez le pack de ressources joueur `l4d2_hextech_client.vpk`
   (si la page Releases ne le propose pas encore, vous trouverez aussi ce fichier dans l'archive zip d'installation complète)
2. Placez `l4d2_hextech_client.vpk` dans le **dossier addons** du jeu :
   ```
   Steam\steamapps\common\Left 4 Dead 2\left4dead2\addons\
   ```
   Dans Steam, faites un clic droit sur le jeu → Gérer → Parcourir les fichiers locaux pour ouvrir rapidement le dossier du jeu, puis entrez dans `left4dead2\addons`
3. Lancez le jeu et rejoignez n'importe quel serveur Hextech pour jouer. Le pack de ressources ne contient que les images des cartes et n'affecte pas votre accès aux autres serveurs.

### B3. Commandes du joueur (à saisir dans le chat une fois connecté au serveur)
```
!hex       Ouvrir la pioche (lorsque vous avez une pioche disponible)
!myskill   Voir les Hextech que j'ai obtenus
!hexhelp   Aide
```
Lors d'une pioche : trois cartes colorées apparaissent au centre de l'écran (Argent/Or/Prismatique). Regardez le menu à gauche et appuyez sur **1 / 2 / 3** pour choisir la carte correspondante, ou cliquez sur « Relancer » dans le menu pour obtenir un nouveau tirage (2 fois par partie).

---

## Questions fréquentes
| Problème | Solution |
|---|---|
| La console ne s'ouvre pas | Options du jeu → Clavier/Souris → activez « Autoriser la console de développement », puis appuyez sur `~` |
| Je ne vois pas les cartes au centre, seulement le menu à gauche | Les ressources des cartes ne sont pas encore téléchargées : passez au B2 et installez le VPK manuellement ; ou demandez à l'administrateur de confirmer que le serveur utilise la v1.1 avec `sm_hextech_cardui 1` |
| Aucune réaction quand je saisis !hex | Vérifiez que vous êtes bien sur un serveur équipé de ce MOD, et que vous êtes déjà apparu en tant que survivant |
| Mes amis ne peuvent pas se connecter au serveur | Vérifiez l'autorisation du pare-feu et la redirection du port 27015 sur le routeur ; si vous n'avez pas d'IP publique, vous pouvez créer un réseau local virtuel avec un outil dédié |
| La console du serveur affiche Unknown command "sm" | MetaMod n'est pas correctement installé, relancez install.bat |

Pour en savoir plus sur les compétences, consultez `docs/AUGMENTS.md` dans le dépôt (guide des 30 compétences).
