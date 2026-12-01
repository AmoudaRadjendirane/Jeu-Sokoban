/////////////////////////////////////////////////////
// Sokoban
// DM "UED 131 - Programmation impérative" 2024-2025
// NOM         : Radjendirane
// Prénom      : Amouda
// N° étudiant : 20241692
//
//
/////////////////////////////////////////////////////


// Les variables globales
// ======================

int step;
int dim_x;
int dim_y;
int shift_x;
int shift_y;
int bandeau;
int width = 500;
int height = 500;
int currentLevel = 1;

// Désactivé car PortAudio n'est pas supporté sur cette architecture
// import processing.sound.*; 
// SoundFile backgroundMusic; 

int[][] level = {
  {2, 2, 2, 2, 2, 2},
  {2, 1, 1, 6, 1, 2},
  {2, 3, 2, 2, 2, 2},
  {2, 1, 2, 0, 0, 0},
  {2, 4, 2, 0, 0, 0},
  {2, 2, 2, 0, 0, 0},
};

// Copie de la grille de base pour mémoriser l'emplacement des cibles (4)
int[][] baseLevel;

// Position initiale du perso
int avatarX = 3;
int avatarY = 1;

// Variable pour afficher le message "BRAVO"
boolean solved = false;

//=================================================================
//
// Initialisation de la fenêtre graphique
//
//=================================================================

void settings() {
  size(width, height);
}

//=================================================================
//
// Initialisation du programme
//
//=================================================================
void setup() {
  step = 50;
  bandeau = 50;
  dim_x = 6;
  dim_y = 6;
  shift_x = (width - dim_x * step) / 2;
  shift_y = (height + bandeau - dim_y * step) / 2;
  
  loadLevel(currentLevel);
  
  // backgroundMusic = new SoundFile(this, "sokoban.mp3"); 
  // backgroundMusic.loop(); 
}

// Sauvegarde l'état du sol et des cibles pour ne pas les effacer au passage
void initBaseLevel() {
  baseLevel = new int[dim_y][dim_x];
  for (int i = 0; i < dim_y; i++) {
    for (int j = 0; j < dim_x; j++) {
      if (level[i][j] == 4 || level[i][j] == 5 || level[i][j] == 7) {
        baseLevel[i][j] = 4; // Mémorise la cible
        if (level[i][j] == 5) {
          level[i][j] = 3; // Caisse déjà sur cible -> devient une caisse
        }
        if (level[i][j] == 7) {
          level[i][j] = 6; // Avatar déjà sur cible -> devient l'avatar
          avatarX = j;
          avatarY = i;
        }
      } else if (level[i][j] == 2 || level[i][j] == 0) {
        baseLevel[i][j] = level[i][j];
      } else {
        baseLevel[i][j] = 1;
      }
    }
  }
}

//=================================================================
//
// Boucle de rendu
//
//=================================================================
void draw() {
  background(120);
  drawMap();
  drawBandeau();
  if (isLevelComplete() || solved) {
    solved = true; // S'assurer que l'état solved reste vrai
    textSize(40);
    fill(0);
    text("BRAVO!", width / 2.5, height / 1.05);
    text("Appuyer ESPACE", width / 4, height / 1.2);
    noLoop();
  }
}

//=================================================================
// Charge un niveau en mémoire
// - lev = le numéro du niveau à charger
//=================================================================
void loadLevel(int lev) {
  String[] lines = loadStrings("level" + lev + ".skb");
  if (lines == null) {
    if (lev == 1) {
      dim_x = 6;
      dim_y = 6;
      shift_x = (width - dim_x * step) / 2;
      shift_y = (height + bandeau - dim_y * step) / 2;
      level = new int[][] {
        {2, 2, 2, 2, 2, 2},
        {2, 1, 1, 6, 1, 2},
        {2, 3, 2, 2, 2, 2},
        {2, 1, 2, 0, 0, 0},
        {2, 4, 2, 0, 0, 0},
        {2, 2, 2, 0, 0, 0}
      };
      avatarX = 3;
      avatarY = 1;
      initBaseLevel();
    }
    return;
  }
  dim_x = parseInt(trim(lines[0]));
  dim_y = parseInt(trim(lines[1]));
  shift_x = (width - dim_x * step) / 2;
  shift_y = (height + bandeau - dim_y * step) / 2;
  level = new int[dim_y][dim_x];
  for (int i = 0; i < dim_y; i++) {
    for (int j = 0; j < dim_x; j++) {
      level[i][j] = lines[i + 2].charAt(j) - '0';
      if (level[i][j] == 6 || level[i][j] == 7) { // Si c'est la case de l'avatar
        avatarX = j;
        avatarY = i;
      }
    }
  }
  initBaseLevel();
}

//=================================================================
// Dessine le niveau
//=================================================================
void drawMap() {
  for (int i = 0; i < dim_y; i++) {
    for (int j = 0; j < dim_x; j++) {
      int x = shift_x + j * step;
      int y = shift_y + i * step;
      drawFloor(i, j, x, y);
      if (baseLevel[i][j] == 4) {
        drawTarget(i, j, x, y);
      }
      switch (level[i][j]) {
        case 2:
          drawWall(i, j, x, y);
          break;
        case 3:
          drawBox(i, j, x, y);
          break;
        case 6:
          drawAvatarFace(i, j, x, y);
          break;
        case 0:
          drawFond(i, j, x, y);
          break;
      }
    }
  }
}

//=================================================================
// Dessine une caisse en bois
// A, B = les coordonnées de la caisse (dans le tableau de la map)
//=================================================================
void drawBox(int A, int B, int x, int y) {
  pushMatrix();
  translate(x, y);
  fill(204, 153, 102);
  rect(0, 0, 49, 49, 5);
  fill(92, 51, 20);
  stroke(52, 31, 20);
  strokeWeight(3);
  rect(10, 10, 30, 30, 5);
  noFill();
  strokeWeight(3);
  line(40, 10, 10, 40);
  line(10, 10, 40, 40);
  strokeWeight(1);
  stroke(0);
  popMatrix();
}

//=================================================================
// Dessine un mur
// A, B = les coordonnées du mur (dans le tableau de la map)
//=================================================================
void drawWall(int A, int B, int x, int y) {
  pushMatrix();
  translate(x, y);
  fill(50, 50, 20);
  rect(0, 0, 50, 50);
  fill(150, 150, 200);
  rect(3, 3, 44, 44, 15);
  strokeWeight(0.5);
  line(40, 10, 10, 40);
  line(10, 10, 40, 40);
  strokeWeight(1);
  popMatrix();
}

//=================================================================
// Dessine une dalle du sol
// A, B = les coordonnées du sol (dans le tableau de la map)
//=================================================================
void drawFloor(int A, int B, int x, int y) {
  pushMatrix();
  translate(x, y);
  noStroke();
  fill(200, 200, 200);
  rect(0, 0, 50, 50);
  fill(125, 125, 190);
  ellipse(25, 25, 45, 20);
  noFill();
  fill(120, 120, 180);
  ellipse(25, 25, 20, 45);
  stroke(0);
  popMatrix();
}

//=================================================================
// Dessine l'avatar
// A, B = les coordonnées de l'avatar (dans le tableau de la map)
//=================================================================
void drawAvatarFace(int A, int B, int x, int y) {
  pushMatrix();
  translate(x, y);
  fill(122, 81, 70);
  ellipse(16, 14, 10, 10);
  ellipse(34, 14, 10, 10);
  rect(15, 30, 20, 9, 5);
  rect(19, 33, 12, 10, 3);
  strokeWeight(1.5);
  fill(202, 151, 20);
  ellipse(21, 45, 7, 5);
  ellipse(30, 45, 7, 5);
  strokeWeight(1);
  fill(122, 81, 70);
  ellipse(25, 22, 22, 22);
  fill(192, 151, 120);
  ellipse(29.5, 20, 6, 7);
  ellipse(21.5, 20, 6, 7);
  fill(202, 151, 20);
  rect(23, 22, 5, 5, 3);
  popMatrix();
}

void drawAvatarProfil(int A, int B, int x, int y) {
  pushMatrix();
  translate(x, y);
  fill(122, 81, 70);
  ellipse(26.5, 12, 10, 10);
  fill(122, 81, 70);
  ellipse(25, 22, 22, 22);
  fill(192, 151, 120);
  ellipse(29.5, 20, 6, 7);
  fill(202, 151, 20);
  rect(32, 22, 5, 5, 3);
  fill(122, 81, 70);
  ellipse(16, 14, 10, 10);
  rect(17, 32, 15, 12, 5);
  rect(20, 30, 7, 10.5, 5);
  strokeWeight(1.5);
  fill(202, 151, 20);
  ellipse(26, 46, 9, 5);
  strokeWeight(1);
  popMatrix();
}

//=================================================================
// Dessine les cibles
// A, B = les coordonnées de la cible (dans le tableau de la map)
//=================================================================
void drawTarget(int A, int B, int x, int y) {
  pushMatrix();
  translate(x, y);
  fill(255, 0, 0, 100);
  ellipse(25, 25, 20, 20);
  popMatrix();
}

//=================================================================
// Dessine case ayant même couleur que le fond
//=================================================================
void drawFond(int A, int B, int x, int y) {
  pushMatrix();
  translate(x, y);
  stroke(120);
  fill(120);
  rect(0, 0, 50, 50);
  popMatrix();
}

//=================================================================
// Dessine le bandeau, avec l'affichage du level et bouton restart
//=================================================================
void drawBandeau() {
  fill(130, 130, 180);
  rect(0, 0, 450, 50);
  fill(0);
  textSize(32);
  text(" Level " + currentLevel, 175, 35);

  // bouton restart
  fill(220, 70, 70);
  rect(450, 0, 49, 50);
  strokeWeight(4);
  stroke(255);
  ellipse(475, 25, 20, 20);
  fill(255);
  triangle(460, 29, 463, 15, 473, 23);
  strokeWeight(1);
}

//=================================================================
// Commande du personnage avec les flèches
//=================================================================
void keyReleased() {
  int newX = avatarX;
  int newY = avatarY;

  if (key == CODED) {
    if (keyCode == LEFT) newX--;
    else if (keyCode == RIGHT) newX++;
    else if (keyCode == UP) newY--;
    else if (keyCode == DOWN) newY++;
    else return;
  } else {
    return;
  }

  // Vérifier les limites du tableau
  if (newY < 0 || newY >= dim_y || newX < 0 || newX >= dim_x) return;

  // Vérifier si la case suivante est vide ou une cible
  if (level[newY][newX] == 1 || level[newY][newX] == 4) {
    level[avatarY][avatarX] = baseLevel[avatarY][avatarX];
    avatarX = newX;
    avatarY = newY;
    level[avatarY][avatarX] = 6;
  }
  // Si la case suivante est une caisse
  else if (level[newY][newX] == 3) {
    int pushX = newX + (newX - avatarX);
    int pushY = newY + (newY - avatarY);

    if (pushY >= 0 && pushY < dim_y && pushX >= 0 && pushX < dim_x) {
      if (level[pushY][pushX] == 1 || level[pushY][pushX] == 4) {
        level[pushY][pushX] = 3;
        level[newY][newX] = 6;
        level[avatarY][avatarX] = baseLevel[avatarY][avatarX];

        avatarX = newX;
        avatarY = newY;
      }
    }
  }
}

//=================================================================
// Vérifie si le niveau est terminé
//=================================================================
boolean isLevelComplete() {
  for (int i = 0; i < dim_y; i++) {
    for (int j = 0; j < dim_x; j++) {
      if (baseLevel[i][j] == 4 && level[i][j] != 3) {
        return false; 
      }
    }
  }
  return true;
}

//=================================================================
// Recharge du niveau
//=================================================================
void resetLevel() {
  loadLevel(currentLevel);
  solved = false;
  loop();
}

void mousePressed() {
  if (mouseX > 450 && mouseX < 500 && mouseY > 0 && mouseY < 50) {
    resetLevel();
  }
}

void keyPressed() {
  if (key == ' ') {
    if (isLevelComplete()) {
      currentLevel++;
      solved = false;
      loadLevel(currentLevel);
      loop();
    }
  }
}
