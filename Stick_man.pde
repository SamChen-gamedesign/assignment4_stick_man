// ========== 主程序入口 ==========
GameWorld world;
Camera camera;
Stickman player;
ArrayList<Wall> walls;
ArrayList<Platform> platforms;

// 调试开关
boolean showCollision = true;

void setup() {
  size(800, 600);
  
  // 初始化世界 (4000x2000)
  world = new GameWorld(4000, 2000);
  camera = new Camera();
  
  walls = new ArrayList<Wall>();
  platforms = new ArrayList<Platform>();
  
  // 创建火柴人玩家 (起始位置)
  player = new Stickman(100, 500);
  
  // 构建地图
  buildMyMap();
}

void draw() {
  background(50);
  
  // 摄像机跟随玩家
  camera.follow(player.x, player.y, width, height);
  camera.apply();
  
  // 绘制网格
  drawGrid();
  
  // 绘制所有物体
  for (Wall wall : walls) wall.display();
  for (Platform platform : platforms) platform.display();
  
  // 更新并绘制火柴人
  player.update(walls, platforms);
  
  // 更新子弹
  player.updateBullets(walls, platforms);
  
  // 绘制火柴人
  player.display();
  
  // 绘制子弹
  player.drawBullets();
  
  camera.reset();
  
  // 显示信息
  drawHUD();
}

// 构建地图
void buildMyMap() {
  // 地面
  walls.add(new Wall(0, world.height - 50, world.width, 50));
  
  // 示例墙壁
  walls.add(new Wall(300, 600, 50, 200));
  walls.add(new Wall(600, 550, 50, 250));
  walls.add(new Wall(1000, 650, 50, 350));
  
  // 示例平台
  platforms.add(new Platform(400, 500, 150, 20));
  platforms.add(new Platform(800, 450, 100, 20));
  platforms.add(new Platform(1200, 400, 200, 20));
}

// 鼠标点击开火
void mousePressed() {
  player.tryShoot();
}

// 键盘控制
void keyPressed() {
  if (key == 'a' || key == 'A') player.left = true;
  if (key == 'd' || key == 'D') player.right = true;
  if (key == ' ' || key == 'w' || key == 'W') player.jump = true;
  
  if (key == 'c' || key == 'C') showCollision = !showCollision;
  
  if (key == 'r' || key == 'R') {
    player.x = 100;
    player.y = 500;
    player.vy = 0;
  }
}

void keyReleased() {
  if (key == 'a' || key == 'A') player.left = false;
  if (key == 'd' || key == 'D') player.right = false;
}
