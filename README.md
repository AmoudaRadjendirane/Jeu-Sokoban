# Sokoban — Jeu de réflexion en Processing

Développement d'une version complète et interactive du célèbre jeu Sokoban, réalisée dans le cadre d'un projet universitaire de programmation impérative (Licence Informatique).

L'objectif du jeu est de déplacer un personnage dans un entrepôt représenté sous forme de grille afin de pousser l'ensemble des caisses sur des emplacements cibles, tout en évitant de les bloquer contre les murs ou dans les coins.

<img width="371" height="394" alt="image" src="https://github.com/user-attachments/assets/4f5a00ab-6184-4c25-a909-982e8bf74804" />

---

## Fonctionnalités principales

- **Chargement dynamique de niveaux multiples :** Lecture et décodage automatique de fichiers externes au format `.skb` (26 niveaux inclus dans le dossier `data`).
- **Moteur de jeu et gestion des collisions :**
  - Déplacement case par case avec contrôle des limites de la grille.
  - Gestion de la poussée des caisses (une seule caisse à la fois, blocage si un mur ou une autre caisse se trouve derrière).
  - Sauvegarde de l'état initial du terrain (`baseLevel`) pour préserver l'affichage et l'état des cibles lors du passage du joueur ou d'une caisse.
- **Détection automatique de victoire :** Vérification en temps réel que toutes les cibles sont recouvertes par une caisse, avec affichage d'un écran de félicitations et passage au niveau suivant.
- **Interface graphique personnalisée (2D) :**
  - Rendu graphique entièrement codé avec les primitives de dessin Processing (personnage, caisses en bois, murs, dalles de sol et cibles).
  - Bandeau supérieur affichant le numéro du niveau en cours et intégrant un **bouton de réinitialisation rapide** pour recommencer un niveau bloqué.

---

## Commandes

| Action | Touche / Contrôle |
| :--- | :--- |
| **Déplacer le personnage** | Flèches directionnelles (`Haut`, `Bas`, `Gauche`, `Droite`) |
| **Passer au niveau suivant** *(une fois gagné)* | Barre d'espace (`Espace`) |
| **Recommencer le niveau en cours** | Clic gauche sur le **bouton rouge** en haut à droite |

---

## Architecture technique et structure du projet

Le plateau de jeu est modélisé par un **tableau bidimensionnel d'entiers (`int[][]`)** où chaque valeur correspond à un élément précis du décor ou du gameplay :
- `0` : Vide (extérieur de la carte)
- `1` : Sol praticable
- `2` : Mur
- `3` : Caisse
- `4` : Emplacement cible
- `5` : Caisse déjà positionnée sur une cible
- `6` : Joueur (avatar)
- `7` : Joueur positionné sur une cible

### Organisation des fichiers
```text
Jeu-Sokoban/
├── Sokoban.pde          # Code source principal (boucle de rendu, logique de jeu, événements)
├── README.md            # Documentation du projet
└── data/                # Ressources du jeu
    ├── level1.skb       # Fichiers de configuration des 26 niveaux
    ├── ...
    ├── level26.skb
    └── reload.png       # Ressources graphiques
