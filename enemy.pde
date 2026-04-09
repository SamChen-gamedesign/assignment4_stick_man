// ========== Enemy part ==========
class Enemy {
  float x, y;
  float w = 8;
  float h = 40;
  
  float vx = 0, vy = 0;
  float speed = 2;
  int facing = 1;
  
  int health = 1;
  boolean isAlive = true;
  
  float collisionOffset = 22;
  
  // Animation basic data
  float walkCycle = 0;
  float walkSpeed = 0.15;
  
  float bodyHeight = 40;
  float bodyWidth = 8;
  float headSize = 16;
  
  float armLength = 18;
  float legLength = 18;
  float upperLegLength = 12;
  float lowerLegLength = 12;
  
  float legIdleAngle = 90;
  float legWalkSwing = 35;
  float kneeBendWalk = 20;
  
  boolean moveRight = true;
  
  //Enemy moving
  Enemy(float startX, float startY) {
    x = startX;
    y = startY;
    if (moveRight) facing = 1;
    else facing = -1;
  }
  
  void update(ArrayList<Wall> walls, ArrayList<Platform> platforms) {
    if (!isAlive) return;
    
    vx = moveRight ? speed : -speed;
    
    vy += 0.6;
    if (vy > 10) vy = 10;
    
    float newX = x + vx;
    float newY = y + vy;
    
    Rect newRect = new Rect(newX, y, w, h + collisionOffset);
    
    for (Wall wall : walls) {
      if (wall.collidesWith(newRect)) {
        if (vx > 0) {
          newX = wall.x - w;
          moveRight = false;
          facing = -1;
        }
        if (vx < 0) {
          newX = wall.x + wall.w;
          moveRight = true;
          facing = 1;
        }
        break;
      }
    }
    x = newX;
    
    newRect = new Rect(x, newY, w, h + collisionOffset);
    boolean onGround = false;
    
    for (Wall wall : walls) {
      if (wall.collidesWith(newRect)) {
        if (vy > 0) {
          newY = wall.y - (h + collisionOffset);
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
    
    float oldY = y;
    y = newY;
    for (Platform platform : platforms) {
      Rect enemyRect = new Rect(x, y, w, h + collisionOffset);
      if (platform.collidesWithEnemy(enemyRect, oldY)) {
        y = platform.y - (h + collisionOffset);
        onGround = true;
        vy = 0;
        break;
      }
    }
    
    x = constrain(x, 0, world.width - w);
    y = constrain(y, 0, world.height - (h + collisionOffset));
    
    if (!onGround && vy == 0) {
      moveRight = !moveRight;
      facing = moveRight ? 1 : -1;
    }
    
    if (onGround) {
      walkCycle += walkSpeed;
      if (walkCycle > TWO_PI) walkCycle -= TWO_PI;
    }
  }
  
  void takeDamage(int damage) {
    if (!isAlive) return;
    health -= damage;
    if (health <= 0) {
      isAlive = false;
    }
  }
  // Bullet check
  boolean checkBulletCollision(Bullet bullet) {
    if (!isAlive) return false;
    
    Rect enemyRect = new Rect(x, y, w, h + collisionOffset);
    Rect bulletRect = bullet.getRect();
    
    if (enemyRect.x < bulletRect.x + bulletRect.w &&
        enemyRect.x + enemyRect.w > bulletRect.x &&
        enemyRect.y < bulletRect.y + bulletRect.h &&
        enemyRect.y + enemyRect.h > bulletRect.y) {
      takeDamage(1);
      return true;
    }
    return false;
  }
  // Draw the wall
  void display() {
    if (!isAlive) return;
    
    pushMatrix();
    translate(x + w/2, y + h/2);
    
    scale(facing, 1);
    
    float swing = sin(walkCycle);
    
    float armSwing = swing * 0.8;
    float leftArmAngle = radians(-45) + armSwing;
    float rightArmAngle = radians(-45) - armSwing;
    
    float leftLegAngle = radians(legIdleAngle + legWalkSwing * swing);
    float rightLegAngle = radians(legIdleAngle - legWalkSwing * swing);
    float leftKneeAngle = radians(kneeBendWalk * abs(swing));
    float rightKneeAngle = radians(kneeBendWalk * abs(swing));
    
    stroke(0);
    strokeWeight(3);
    fill(0);
    
    float headY = -bodyHeight/2 - headSize/2;
    ellipse(0, headY, headSize, headSize);
    
    line(0, -bodyHeight/2, 0, bodyHeight/2);
    
    float leftHandX = cos(leftArmAngle) * armLength;
    float leftHandY = -bodyHeight/3 + sin(leftArmAngle) * armLength;
    line(0, -bodyHeight/3, leftHandX, leftHandY);
    
    float rightHandX = cos(rightArmAngle) * armLength;
    float rightHandY = -bodyHeight/3 + sin(rightArmAngle) * armLength;
    line(0, -bodyHeight/3, rightHandX, rightHandY);
    
    float leftKneeX = cos(leftLegAngle) * upperLegLength;
    float leftKneeY = bodyHeight/3 + sin(leftLegAngle) * upperLegLength;
    line(0, bodyHeight/3, leftKneeX, leftKneeY);
    
    float leftFootX = leftKneeX + cos(leftLegAngle + leftKneeAngle) * lowerLegLength;
    float leftFootY = leftKneeY + sin(leftLegAngle + leftKneeAngle) * lowerLegLength;
    line(leftKneeX, leftKneeY, leftFootX, leftFootY);
    
    float rightKneeX = cos(rightLegAngle) * upperLegLength;
    float rightKneeY = bodyHeight/3 + sin(rightLegAngle) * upperLegLength;
    line(0, bodyHeight/3, rightKneeX, rightKneeY);
    
    float rightFootX = rightKneeX + cos(rightLegAngle + rightKneeAngle) * lowerLegLength;
    float rightFootY = rightKneeY + sin(rightLegAngle + rightKneeAngle) * lowerLegLength;
    line(rightKneeX, rightKneeY, rightFootX, rightFootY);
    
    popMatrix();
    
    if (showCollision) {
      noFill();
      stroke(0, 0, 255, 100);
      rect(x, y, w, h + collisionOffset);
    }
  }
  
  Rect getRect() {
    return new Rect(x, y, w, h + collisionOffset);
  }
  
  boolean isAlive() {
    return isAlive;
  }
}
