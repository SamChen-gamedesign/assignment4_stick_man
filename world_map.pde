// ========== World ==========
class GameWorld {
  float width, height;
  
  GameWorld(float w, float h) {
    width = w;
    height = h;
  }
}

// ========== Camera ==========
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

// ========== Collision box ==========
class Rect {
  float x, y, w, h;
  
  Rect(float x_, float y_, float w_, float h_) {
    x = x_;
    y = y_;
    w = w_;
    h = h_;
  }
}
