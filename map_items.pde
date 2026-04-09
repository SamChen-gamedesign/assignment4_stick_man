// ========== Wall ==========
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

// ========== Platform part ==========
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
    if (player.y + player.h <= y + 5 && oldY + player.h > y) {
      return (player.x + player.w > x && player.x < x + w);
    }
    return false;
  }
  
  boolean collidesWithEnemy(Rect enemy, float oldY) {
    if (enemy.y + enemy.h <= y + 5 && oldY + enemy.h > y) {
      return (enemy.x + enemy.w > x && enemy.x < x + w);
    }
    return false;
  }
  
  boolean collidesWithBullet(Rect bullet) {
    return (x < bullet.x + bullet.w && 
            x + w > bullet.x &&
            y < bullet.y + bullet.h && 
            y + h > bullet.y);
  }
}
