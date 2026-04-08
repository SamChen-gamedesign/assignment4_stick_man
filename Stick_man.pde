// ========== 精简版 - 核心碰撞系统 + 主角 + 摄像机 ==========
GameWorld world;
Camera camera;
Player player;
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
  
  // 创建玩家 (起始位置)
  player = new Player(100, 500);
  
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
  
  // 更新并绘制玩家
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
}

// ========== 辅助函数 ==========
void drawGrid() {
  stroke(100, 100, 100, 50);
  for (float x = 0; x < world.width; x += 100) {
    line(x, 0, x, world.height);
  }
  for (float y = 0; y < world.height; y += 100) {
    line(0, y, world.width, y);
  }
}

void drawHUD() {
  camera.reset();
  fill(255);
  textSize(14);
  text("WASD 移动 | 空格跳跃", 10, 20);
  text("玩家位置: (" + int(player.x) + ", " + int(player.y) + ")", 10, 40);
  text("按 C 切换碰撞箱显示", 10, 60);
  
  if (showCollision) {
    text("碰撞箱: 显示", 10, 80);
  } else {
    text("碰撞箱: 隐藏", 10, 80);
  }
}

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

// ========== 游戏世界类 ==========
class GameWorld {
  float width, height;
  
  GameWorld(float w, float h) {
    width = w;
    height = h;
  }
}

// ========== 摄像机类 ==========
class Camera {
  float x, y;
  
  void follow(float targetX, float targetY, int screenW, int screenH) {
    x = targetX - screenW/2;
    y = targetY - screenH/2;
    x = constrain(x, 0, world.width - screenW);
    y = constrain(y, 0, world.height - screenH);
  }
  
  void apply() {
    translate(-x, -y);
  }
  
  void reset() {
    translate(x, y);
  }
}

// ========== 墙壁类（带碰撞箱） ==========
class Wall {
  float x, y, w, h;
  color col;
  
  Wall(float x_, float y_, float w_, float h_) {
    x = x_;
    y = y_;
    w = w_;
    h = h_;
    col = color(100, 70, 50);
  }
  
  void display() {
    fill(col);
    rect(x, y, w, h);
    
    if (showCollision) {
      noFill();
      stroke(255, 255, 0);
      rect(x, y, w, h);
    }
  }
  
  boolean collidesWith(Rect other) {
    return (x < other.x + other.w && 
            x + w > other.x &&
            y < other.y + other.h && 
            y + h > other.y);
  }
}

// ========== 平台类（可从上穿过） ==========
class Platform {
  float x, y, w, h;
  color col;
  
  Platform(float x_, float y_, float w_, float h_) {
    x = x_;
    y = y_;
    w = w_;
    h = h_;
    col = color(80, 120, 80);
  }
  
  void display() {
    fill(col);
    rect(x, y, w, h);
    
    if (showCollision) {
      noFill();
      stroke(0, 255, 0);
      rect(x, y, w, h);
    }
  }
  
  boolean collidesWithPlayer(Rect player, float oldY) {
    // 只有玩家从上往下落时才碰撞
    if (player.y + player.h <= y + 5 && oldY + player.h > y) {
      return (player.x + player.w > x && player.x < x + w);
    }
    return false;
  }
}

// ========== 玩家类 ==========
class Player {
  float x, y;
  float vx = 0, vy = 0;
  float w = 30, h = 30;
  float speed = 5;
  float jumpPower = -10;
  float gravity = 0.6;
  boolean onGround = false;
  
  // 移动标志
  boolean left = false, right = false, jump = false;
  
  Player(float startX, float startY) {
    x = startX;
    y = startY;
  }
  
  void update(ArrayList<Wall> walls, ArrayList<Platform> platforms) {
    // 水平移动
    vx = 0;
    if (left) vx = -speed;
    if (right) vx = speed;
    
    // 跳跃
    if (jump && onGround) {
      vy = jumpPower;
      onGround = false;
      jump = false;
    }
    
    // 重力
    vy += gravity;
    
    // 临时移动
    float newX = x + vx;
    float newY = y + vy;
    
    // ===== 水平碰撞检测 =====
    Rect newRect = new Rect(newX, y, w, h);
    for (Wall wall : walls) {
      if (wall.collidesWith(newRect)) {
        if (vx > 0) newX = wall.x - w;
        if (vx < 0) newX = wall.x + wall.w;
        break;
      }
    }
    x = newX;
    
    // ===== 垂直碰撞检测 =====
    newRect = new Rect(x, newY, w, h);
    onGround = false;
    
    // 墙壁碰撞
    for (Wall wall : walls) {
      if (wall.collidesWith(newRect)) {
        if (vy > 0) {
          newY = wall.y - h;
          onGround = true;
          vy = 0;
        }
        if (vy < 0) {
          newY = wall.y + wall.h;
          vy = 0;
        }
        break;
      }
    }
    
    // 平台碰撞
    float oldY = y;
    y = newY;
    for (Platform platform : platforms) {
      Rect playerRect = new Rect(x, y, w, h);
      if (platform.collidesWithPlayer(playerRect, oldY)) {
        y = platform.y - h;
        onGround = true;
        vy = 0;
        break;
      }
    }
    
    // 世界边界限制
    x = constrain(x, 0, world.width - w);
    y = constrain(y, 0, world.height - h);
  }
  
  void display() {
    pushMatrix();
    translate(x, y);
    
    // 玩家外观
    fill(0, 200, 255);
    rect(0, 0, w, h);
    
    // 显示碰撞箱
    if (showCollision) {
      noFill();
      stroke(255, 0, 0);
      rect(0, 0, w, h);
    }
    
    popMatrix();
  }
  
  Rect getRect() {
    return new Rect(x, y, w, h);
  }
}

// ========== 碰撞箱类 ==========
class Rect {
  float x, y, w, h;
  
  Rect(float x_, float y_, float w_, float h_) {
    x = x_;
    y = y_;
    w = w_;
    h = h_;
  }
}
