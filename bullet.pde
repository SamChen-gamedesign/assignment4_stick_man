// ========== Bullet part ==========
class Bullet {
  float x, y;
  float vx, vy;
  float size = 5;
  boolean active = true;
  float maxDistance = 1000;
  float startX, startY;
  
  Bullet(float startX, float startY, float angle, float speed) {
    this.x = startX;
    this.y = startY;
    this.startX = startX;
    this.startY = startY;
    this.vx = cos(angle) * speed;
    this.vy = sin(angle) * speed;
  }
  
  // Update the bullet
  void update() {
    if (!active) return;
    
    x += vx;
    y += vy;
    
    float distance = dist(x, y, startX, startY);
    if (distance > maxDistance) {
      active = false;
    }
  }
  
  // Draw the bullet
  void display() {
    if (!active) return;
    
    fill(255, 255, 0);
    noStroke();
    ellipse(x, y, size, size);
    
    fill(255, 255, 0, 100);
    ellipse(x, y, size * 2, size * 2);
  }
  // Wall collision check
  boolean checkWallCollision(ArrayList<Wall> walls) {
    Rect bulletRect = new Rect(x - size/2, y - size/2, size, size);
    for (Wall wall : walls) {
      if (wall.collidesWith(bulletRect)) {
        active = false;
        return true;
      }
    }
    return false;
  }
  // Platform collision check
  boolean checkPlatformCollision(ArrayList<Platform> platforms) {
    Rect bulletRect = new Rect(x - size/2, y - size/2, size, size);
    for (Platform platform : platforms) {
      if (platform.collidesWithBullet(bulletRect)) {
        active = false;
        return true;
      }
    }
    return false;
  }
  
  Rect getRect() {
    return new Rect(x - size/2, y - size/2, size, size);
  }
}
