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
