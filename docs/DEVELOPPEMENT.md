# Développer et tester Noth OS

## Ce qui est en place (version 0.4)

![Rendu du bureau v0.4](images/rendu-bureau-v0.4.png)


| Partie | Fichiers | Ce que ça fait |
|---|---|---|
| Polices | `theme/fonts/` | Doto, Space Grotesk, Space Mono (licence OFL, incluses dans le dépôt) |
| Couleurs | `theme/colors/NothOS.colors` | Jeu de couleurs KDE : noir, blanc, gris, accent `#E3242B` |
| Fond d'écran | `theme/wallpaper/NothOS/` | Grille de points avec lueurs rouge et blanche (bureau et verrouillage) |
| Fenêtres | dans `install.sh` | Boutons à gauche (fermer, réduire, agrandir), effet génie (Magic Lamp) |
| Terminal | `theme/konsole/`, `theme/fastfetch/`, `theme/shell/prompt.sh` | Profil Konsole Space Mono, invite avec chevron rouge, fastfetch avec le logo à points |
| Widget | `shell/widgets/org.nothos.dotclock/` | Horloge en matrice de points 5×7 (plasmoïde Plasma 6) |
| Dock | `shell/widgets/org.nothos.dock/` | Dock centré et flottant : applis épinglées et ouvertes, grossissement, point sous les applis ouvertes, rebond au lancement, clic droit pour épingler, corbeille |
| Barre du haut | `shell/widgets/org.nothos.appname/`, `org.nothos.menuclock/`, `shell/layout/noth-layout.js` | Logo à points (menu des applications), nom de l'application active, menus de l'application, icônes système, date et heure à points |
| Outils | `tools/gen_wallpaper.py` | Régénère le fond d'écran |

### Widgets du bureau : données réelles ou à venir

| Widget | Réel dès maintenant | À venir |
|---|---|---|
| Horloge à points | heure et date | — |
| Météo | température, ciel, min/max (Open-Meteo, Paris par défaut) | choix de la ville dans un menu |
| Batterie | pourcentage et charge (« SECTEUR » sur un PC sans batterie ou une VM) | — |
| Musique | titre, artiste, pochette, lecture/pause/suivant du lecteur actif (MPRIS) | — |
| Téléphone | nom, connexion et batterie via KDE Connect ; cloche → KDE Connect | point d'accès et mode sonnerie appliqués au téléphone (étape 4) |
| Réglages rapides | Wi-Fi, Bluetooth, thème sombre, luminosité (portable) | « Concentré » expérimental |
| Agenda | date du jour | vrais rendez-vous |
| Écouteurs | appareil et connexion Bluetooth | batterie G/D et mode anti-bruit via `nothing-ear` (étape 4) |

Pour le téléphone : installe **KDE Connect** sur ton Nothing Phone (Play Store) et appaire-le avec le PC (même réseau Wi-Fi).

### Comment le bureau reproduit la maquette (v0.4)

- **Deux colonnes** (`org.nothos.column`, côté gauche et côté droit) contiennent les cartes avec l'espacement exact de la maquette (300 px de large, 14 px d'écart). Sur un écran plus petit que 1440 × 900, elles se réduisent proportionnellement. Pour un rendu au pixel près, règle l'écran (ou la VM) en **1440 × 900**.
- **Style Plasma « Noth OS »** : les panneaux sont transparents ; le dock dessine son verre arrondi et la barre du haut un bandeau fumé avec un liseré.
- **Barre du haut** : logo à points (menu système), application active, menus (sur le bureau : Fichier, Édition, Affichage, Aller, Fenêtre, Aide), Wi-Fi / recherche / batterie, heure à points.
- **Tiroir caché** : la zone de notification de Plasma (notifications, volume, presse-papiers, Bluetooth…) est rangée sur le bord droit de l’écran, invisible ; elle glisse quand la souris pousse contre le bord droit. Elle reste indispensable : c’est elle qui affiche les notifications (téléphone compris) et gère les touches de volume. Les notifications apparaissent en haut à droite.
- **Polices et code** : `install.sh` relance le bureau à la fin, sinon Plasma garde les anciennes polices et l'ancien code des widgets en mémoire.
- Les cartes existent aussi en widgets séparés (clic droit sur le bureau → Ajouter des widgets → « Noth OS ») pour composer un bureau différent.

## Limites connues (v0.4)

- Le grossissement du dock reste dans la hauteur du dock : les icônes ne dépassent pas au-dessus, comme sur macOS. Un vrai dépassement demandera une fenêtre de dock dédiée (prévu plus tard).
- Les menus de la barre du haut s'affichent pour les applications KDE et Qt. Certaines applications (Firefox, applications GTK) gardent leurs menus dans leur fenêtre.
- `install.sh` remplace la barre des tâches de KDE. Pour garder la tienne : `bash install.sh --no-layout`. `bash uninstall.sh` remet la barre d'origine.

## Tester dans la machine virtuelle

Une fois Fedora KDE installé dans la VM, ouvre **Konsole** et tape :

```bash
sudo dnf install -y git
git clone https://github.com/samy5aaaaaa/noth-os.git
cd noth-os
bash install.sh
```

GitHub te demandera de te connecter, puisque le dépôt est privé. Utilise ton nom d'utilisateur et un **jeton d'accès** (GitHub → Settings → Developer settings → Personal access tokens) à la place du mot de passe, ou installe `gh` et lance `gh auth login`.

Ensuite :
- ouvre un **nouveau Konsole** pour voir l'invite et fastfetch ;
- l'horloge à points apparaît en haut à gauche du bureau ;
- si les polices des titres ou les boutons n'ont pas changé, **déconnecte-toi puis reconnecte-toi**.

> Astuce : prends un **instantané** de la VM avant `bash install.sh`. Si quelque chose se passe mal, tu reviens en arrière en un clic.

## Récupérer une nouvelle version

```bash
cd ~/noth-os
git pull
bash install.sh
```

Le script peut être relancé autant de fois que tu veux : il met à jour ce qui a changé.

## Tout annuler

```bash
cd ~/noth-os
bash uninstall.sh
```

Le script restaure les réglages sauvegardés lors de la première installation (`~/.local/share/noth-os/backup`).

## Modifier un widget

1. Modifie les fichiers dans `shell/widgets/<nom-du-widget>/`.
2. Relance `bash install.sh` : il met le widget à jour.
3. Si le changement n'apparaît pas, redémarre le bureau : `systemctl --user restart plasma-plasmashell`.

Pour voir les erreurs d'un widget : `journalctl --user -f | grep -i qml`.

## Fenêtres et terminal (v0.5)

- **Cadre des fenêtres** : thème Aurorae `theme/window-decoration/NothOS`, généré par `tools/gen_decoration.py` (modifier le script puis le relancer plutôt que les SVG à la main). Boutons ronds à gauche : fermer en rouge plein, réduire et agrandir en cercles creux ; au survol ils se remplissent et montrent leur symbole (×, −, +). Fenêtre inactive : trois cercles gris. Coins hauts arrondis, liseré blanc très léger, titre à droite en police Doto.
- **Konsole** : onglets en pilules (`theme/konsole/konsole-tabs.css`), toujours visibles, bouton « + », sans barre de menus ni barres d'outils ; halo rouge discret en bas à droite (`noth-terminal-glow.png`, fond d'image du schéma de couleurs).
- **fastfetch** : logo 3 × 3 points (centre rouge), libellés en français, ligne « Thème » et « Police », pastilles de couleur rondes.
- Limites : le titre affiché est le vrai titre de la fenêtre (KDE ne permet pas de le mettre en majuscules ni de le remplacer par « TERMINAL ») ; les onglets restent sur une ligne sous le titre (KDE ne peut pas les placer dans la barre de titre) ; Konsole n'a pas de barre d'état en bas.

## Animations des fenêtres (v0.5.1)

- **Réduire** : effet génie (magiclamp). Le dock publie la position de chaque icône (`requestPublishDelegateGeometry`), donc la fenêtre tombe dans son icône du dock et en ressort quand on la rouvre. Sans cette information, KWin l'envoyait vers le haut.
- **Ouvrir / fermer** : effet « Échelle » (scale) : la fenêtre grandit légèrement en apparaissant et rétrécit en s'effaçant (220 ms). Les effets « Fondu » et « Glisser » sont désactivés pour ne pas se cumuler.
