// ========== Main system ==========
GameWorld world;
Camera camera;
Stickman player;
ArrayList<Wall> walls;
ArrayList<Platform> platforms;
ArrayList<Enemy> enemies;

// Testing button
boolean showCollision = true;

// Level passing system
boolean gameComplete = false;
boolean showRestartButton = false;
float buttonX, buttonY, buttonW, buttonH;

// Set the World
void setup() {
  size(800, 600);
  
  world = new GameWorld(4000, 2000);
  camera = new Camera();
  
  walls = new ArrayList<Wall>();
  platforms = new ArrayList<Platform>();
  enemies = new ArrayList<Enemy>();
  
  player = new Stickman(100, 500);
  
  buildMyMap();
  
  // Set the inital button place
  buttonW = 120;
  buttonH = 40;
  buttonX = width/2 - buttonW/2;
  buttonY = height/2 + 50;
}

void draw() {
  background(50);
  
  // Display the pass level page
  if (gameComplete) {
    drawGameCompleteScreen();
    return;
  }
  
  camera.follow(player.x, player.y, width, height);
  camera.apply();
  
  drawGrid();
  
  for (Wall wall : walls) wall.display();
  for (Platform platform : platforms) platform.display();
  
  // Update enemy
  for (Enemy enemy : enemies) {
    enemy.update(walls, platforms);
  }
  
  // Update player
  player.update(walls, platforms);
  
  // Enemy and player collision detection
  for (Enemy enemy : enemies) {
    if (enemy.isAlive && player.checkCollisionWithEnemy(enemy)) {
      player.takeDamage(1);
    }
  }
  
  // Bullet hit detection
  for (int i = player.bullets.size() - 1; i >= 0; i--) {
    Bullet b = player.bullets.get(i);
    for (Enemy enemy : enemies) {
      if (enemy.checkBulletCollision(b)) {
        player.bullets.remove(i);
        break;
      }
    }
  }
  
  // Update the bullet
  player.updateBullets(walls, platforms);
  
  // Remove the dead enemy
  for (int i = enemies.size() - 1; i >= 0; i--) {
    if (!enemies.get(i).isAlive) {
      enemies.remove(i);
    }
  }
  
  // Level passing check
  if (enemies.size() == 0 && !gameComplete) {
    gameComplete = true;
  }
  
  player.display();
  player.drawBullets();
  
  for (Enemy enemy : enemies) {
    enemy.display();
  }
  
  camera.reset();
  drawHUD();
}

// Draw the page of pass the level
void drawGameCompleteScreen() {

  resetMatrix();
  
  fill(0, 0, 0, 200);
  rect(0, 0, width, height);
  
  fill(255, 215, 0);
  textSize(48);
  textAlign(CENTER, CENTER);
  text("STAGE CLEAR!", width/2, height/2 - 50);
  
  fill(255);
  textSize(24);
  text("All enemies defeated!", width/2, height/2);
  
  fill(100, 200, 100);
  stroke(255);
  strokeWeight(2);
  rect(buttonX, buttonY, buttonW, buttonH);
  
  fill(255);
  textSize(20);
  text("RESTART", width/2, buttonY + buttonH/2);
  
  textAlign(LEFT, BASELINE);
}

// Reset the level
void restartLevel() {

  walls.clear();
  platforms.clear();
  enemies.clear();
  player.bullets.clear();
  
  player.x = 100;
  player.y = 500;
  player.health = 5;
  player.vy = 0;
  player.invincibleFrames = 0;
  
  buildMyMap();
  
  gameComplete = false;
}

// Mouse input 
void mousePressed() {
  if (gameComplete) {
    if (mouseX > buttonX && mouseX < buttonX + buttonW &&
        mouseY > buttonY && mouseY < buttonY + buttonH) {
      restartLevel();
    }
    return;
  }
  
  player.tryShoot();
}

// Map build part
void buildMyMap() {
  //Add the wall
  walls.add(new Wall(0, world.height - 50, world.width, 50));
  walls.add(new Wall(300, 600, 50, 200));
  walls.add(new Wall(600, 550, 50, 250));
  walls.add(new Wall(1000, 650, 50, 350));
  walls.add(new Wall(1000, 1800, 50, 350));
  walls.add(new Wall(1200, 1700, 350, 50));
  walls.add(new Wall(1500, 1700, 50, 350));
  walls.add(new Wall(2000, 1700, 50, 350));
  walls.add(new Wall(500, 1900, 50, 150));
  
  //Add the platform
  platforms.add(new Platform(400, 500, 150, 20));
  platforms.add(new Platform(800, 450, 100, 20));
  platforms.add(new Platform(1200, 400, 200, 20));
  
  // Add the enemies
  enemies.add(new Enemy(500, 550));
  enemies.add(new Enemy(700, 500));
  enemies.add(new Enemy(1100, 600));
  enemies.add(new Enemy(450, 480));
  enemies.add(new Enemy(850, 430));
}

// Key detection
void keyPressed() {
  // Press R to restart if pass the level
  if (gameComplete && (key == 'r' || key == 'R')) {
    restartLevel();
    return;
  }
  
  // Move
  if (key == 'a' || key == 'A') player.left = true;
  if (key == 'd' || key == 'D') player.right = true;
  if (key == ' ' || key == 'w' || key == 'W') player.jump = true;
  
  if (key == 'c' || key == 'C') showCollision = !showCollision;
  
  if (key == 'r' || key == 'R') {
    player.x = 100;
    player.y = 500;
    player.health = 5;
    player.vy = 0;
  }
}

// Key released detect
void keyReleased() {
  if (key == 'a' || key == 'A') player.left = false;
  if (key == 'd' || key == 'D') player.right = false;
}
