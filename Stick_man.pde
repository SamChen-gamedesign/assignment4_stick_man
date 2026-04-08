// ========== 主程序入口 - 精简版 + 火柴人动画 ==========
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
  
  // ========== 在这里用代码构建你的地图 ==========
  buildMyMap();
}

void draw() {
  background(50);
  
  // 摄像机跟随玩家
  camera.follow(player.x, player.y, width, height);
  camera.apply();
  
  // 绘制网格（可选，方便定位）
  drawGrid();
  
  // 绘制所有物体
  for (Wall wall : walls) wall.display();
  for (Platform platform : platforms) platform.display();
  
  // 更新并绘制火柴人
  player.update(walls, platforms);
  player.display();
  
  camera.reset();
  
  // 显示信息
  drawHUD();
}

// ========== 在这里自定义你的地图 ==========
void buildMyMap() {
  // 地面
  walls.add(new Wall(0, world.height - 50, world.width, 50));
  
  // 示例：几个墙壁
  walls.add(new Wall(300, 600, 50, 200));
  walls.add(new Wall(600, 550, 50, 250));
  
  // 示例：几个平台
  platforms.add(new Platform(400, 500, 150, 20));
  platforms.add(new Platform(800, 450, 100, 20));
  
  // 你可以在这里添加更多墙壁和平台
  // walls.add(new Wall(x, y, width, height));
  // platforms.add(new Platform(x, y, width, height));
  walls.add(new Wall(300, 1800, 50, 200));
}

// ========== 输入处理 ==========
void keyPressed() {
  if (key == 'a' || key == 'A') player.left = true;
  if (key == 'd' || key == 'D') player.right = true;
  if (key == ' ' || key == 'w' || key == 'W') player.jump = true;
  
  // 调试按键
  if (key == 'c' || key == 'C') showCollision = !showCollision;
  
  // 重置玩家位置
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

void mousePressed() {
  // 尝试开火
  player.tryShoot();
}
