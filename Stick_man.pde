// ========== 主程序入口 ==========
GameWorld world;
Camera camera;
Stickman player;
ArrayList<Wall> walls;
ArrayList<Platform> platforms;
ArrayList<Enemy> enemies;

// 调试开关
boolean showCollision = true;

// 通关系统
boolean gameComplete = false;
boolean showRestartButton = false;
float buttonX, buttonY, buttonW, buttonH;

void setup() {
  size(800, 600);
  
  world = new GameWorld(4000, 2000);
  camera = new Camera();
  
  walls = new ArrayList<Wall>();
  platforms = new ArrayList<Platform>();
  enemies = new ArrayList<Enemy>();
  
  player = new Stickman(100, 500);
  
  buildMyMap();
  
  // 初始化按钮位置
  buttonW = 120;
  buttonH = 40;
  buttonX = width/2 - buttonW/2;
  buttonY = height/2 + 50;
}

void draw() {
  background(50);
  
  // 如果游戏通关，显示通关界面（不进行摄像机变换）
  if (gameComplete) {
    drawGameCompleteScreen();
    return;
  }
  
  camera.follow(player.x, player.y, width, height);
  camera.apply();
  
  drawGrid();
  
  for (Wall wall : walls) wall.display();
  for (Platform platform : platforms) platform.display();
  
  // 更新敌人
  for (Enemy enemy : enemies) {
    enemy.update(walls, platforms);
  }
  
  // 更新玩家
  player.update(walls, platforms);
  
  // 敌人与主角碰撞检测
  for (Enemy enemy : enemies) {
    if (enemy.isAlive && player.checkCollisionWithEnemy(enemy)) {
      player.takeDamage(1);
    }
  }
  
  // 子弹与敌人碰撞检测
  for (int i = player.bullets.size() - 1; i >= 0; i--) {
    Bullet b = player.bullets.get(i);
    for (Enemy enemy : enemies) {
      if (enemy.checkBulletCollision(b)) {
        player.bullets.remove(i);
        break;
      }
    }
  }
  
  // 更新子弹
  player.updateBullets(walls, platforms);
  
  // 移除死亡的敌人
  for (int i = enemies.size() - 1; i >= 0; i--) {
    if (!enemies.get(i).isAlive) {
      enemies.remove(i);
    }
  }
  
  // 检查是否通关（所有敌人被消灭）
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

// 绘制通关界面（始终在屏幕正中央）
void drawGameCompleteScreen() {
  // 确保重置所有变换，让界面绘制在屏幕坐标系中
  resetMatrix();
  
  // 半透明背景覆盖整个屏幕
  fill(0, 0, 0, 200);
  rect(0, 0, width, height);
  
  // 通关文字
  fill(255, 215, 0);
  textSize(48);
  textAlign(CENTER, CENTER);
  text("STAGE CLEAR!", width/2, height/2 - 50);
  
  fill(255);
  textSize(24);
  text("All enemies defeated!", width/2, height/2);
  
  // 绘制按钮
  fill(100, 200, 100);
  stroke(255);
  strokeWeight(2);
  rect(buttonX, buttonY, buttonW, buttonH);
  
  fill(255);
  textSize(20);
  text("RESTART", width/2, buttonY + buttonH/2);
  
  textAlign(LEFT, BASELINE);
}

// 重置关卡
void restartLevel() {
  // 清空所有列表
  walls.clear();
  platforms.clear();
  enemies.clear();
  player.bullets.clear();
  
  // 重置玩家
  player.x = 100;
  player.y = 500;
  player.health = 5;
  player.vy = 0;
  player.invincibleFrames = 0;
  
  // 重新构建地图
  buildMyMap();
  
  // 重置通关状态
  gameComplete = false;
}

void mousePressed() {
  // 如果游戏通关，检查是否点击了重启按钮
  if (gameComplete) {
    if (mouseX > buttonX && mouseX < buttonX + buttonW &&
        mouseY > buttonY && mouseY < buttonY + buttonH) {
      restartLevel();
    }
    return;
  }
  
  // 正常游戏时开火
  player.tryShoot();
}

void buildMyMap() {
  walls.add(new Wall(0, world.height - 50, world.width, 50));
  
  walls.add(new Wall(300, 600, 50, 200));
  walls.add(new Wall(600, 550, 50, 250));
  walls.add(new Wall(1000, 650, 50, 350));
  
  platforms.add(new Platform(400, 500, 150, 20));
  platforms.add(new Platform(800, 450, 100, 20));
  platforms.add(new Platform(1200, 400, 200, 20));
  
  // 添加敌人
  enemies.add(new Enemy(500, 550));
  enemies.add(new Enemy(700, 500));
  enemies.add(new Enemy(1100, 600));
  enemies.add(new Enemy(450, 480));
  enemies.add(new Enemy(850, 430));
}

void keyPressed() {
  // 通关时按R也可以重启
  if (gameComplete && (key == 'r' || key == 'R')) {
    restartLevel();
    return;
  }
  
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

void keyReleased() {
  if (key == 'a' || key == 'A') player.left = false;
  if (key == 'd' || key == 'D') player.right = false;
}
