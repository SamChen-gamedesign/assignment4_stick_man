// ========== 火柴人主角类 ==========
class Stickman {
  // Start place
  float x, y;
  
  // Basic data
  float vx = 0, vy = 0;
  float gravity = 0.6;
  float jumpPower = -15;
  boolean onGround = false;
  
  // Moving data
  float speed = 4;
  boolean left = false, right = false, jump = false;
  int facing = 1;
  
  // Live system
  int health = 5;
  int invincibleFrames = 0;
  int invincibleDuration = 30;
  
  // It's size
  float bodyHeight = 40;
  float bodyWidth = 8;
  float headSize = 16;
  
  // Leg size
  float upperLegLength = 14;
  float lowerLegLength = 14;
  
  // Arm size
  float armLength = 22;
  
  // Gunsize
  float gunLength = 15;
  float gunWidth = 5;
  float gunBarrelLength = 6;
  
  // Fire system
  float lastShootTime = 0;
  float shootDelay = 0.33;
  float muzzleFlashTime = 0;
  float muzzleFlashDuration = 0.2;
  
  // Bullet system
  ArrayList<Bullet> bullets;
  float bulletSpeed = 15;
  
  // Animation
  float walkCycle = 0;
  float walkSpeed = 0.15;
  
  // Mouse location
  float mouseWorldX = 0;
  float mouseWorldY = 0;
  
  // Leg angle
  float legIdleAngle = 90;
  float legWalkSwing = 35;
  float kneeBendIdle = 10;
  float kneeBendWalk = 20;
  
  // Jumping data
  float jumpLegLeftAngle = 120;
  float jumpLegRightAngle = 60;
  float jumpKneeAngle = 50;
  
  Stickman(float startX, float startY) {
    x = startX;
    y = startY;
    bullets = new ArrayList<Bullet>();
  }
  
  void update(ArrayList<Wall> walls, ArrayList<Platform> platforms) {
    // Update invincibility frames
    if (invincibleFrames > 0) {
      invincibleFrames--;
    }
    
    if (right) facing = 1;
    if (left) facing = -1;
    
    boolean isMoving = (left || right);
    
    vx = 0;
    if (left) vx = -speed;
    if (right) vx = speed;
    
    if (jump && onGround) {
      vy = jumpPower;
      onGround = false;
      jump = false;
    }
    
    vy += gravity;
    
    float newX = x + vx;
    float newY = y + vy;
    
    Rect newRect = new Rect(newX, y, bodyWidth, bodyHeight + 22);
    for (Wall wall : walls) {
      if (wall.collidesWith(newRect)) {
        if (vx > 0) newX = wall.x - bodyWidth;
        if (vx < 0) newX = wall.x + wall.w;
        break;
      }
    }
    x = newX;
    
    newRect = new Rect(x, newY, bodyWidth, bodyHeight + 22);
    onGround = false;
    for (Wall wall : walls) {
      if (wall.collidesWith(newRect)) {
        if (vy > 0) {
          newY = wall.y - (bodyHeight + 22);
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
    //Platform inteaction
    float oldY = y;
    y = newY;
    for (Platform platform : platforms) {
      Rect playerRect = new Rect(x, y, bodyWidth, bodyHeight + 22);
      if (platform.collidesWithPlayer(playerRect, oldY)) {
        y = platform.y - (bodyHeight + 22);
        onGround = true;
        vy = 0;
        break;
      }
    }
    
    x = constrain(x, 0, world.width - bodyWidth);
    y = constrain(y, 0, world.height - (bodyHeight + 22));
    
    mouseWorldX = mouseX + camera.x;
    mouseWorldY = mouseY + camera.y;
    
    if (muzzleFlashTime > 0) {
      muzzleFlashTime -= 1 / 60.0;
    }
    
    if (onGround && isMoving) {
      walkCycle += walkSpeed;
      if (walkCycle > TWO_PI) walkCycle -= TWO_PI;
    } else if (onGround && !isMoving) {
      walkCycle = 0;
    }
  }
  // Damage check
  void takeDamage(int damage) {
    if (invincibleFrames > 0) return;
    health -= damage;
    invincibleFrames = invincibleDuration;
    
    if (health <= 0) {
      health = 0;
      die();
    }
  }
  // Die
  void die() {
    x = 100;
    y = 500;
    health = 5;
    vy = 0;
  }
  // Enemy collision check
  boolean checkCollisionWithEnemy(Enemy enemy) {
    Rect playerRect = getRect();
    Rect enemyRect = enemy.getRect();
    
    return (playerRect.x < enemyRect.x + enemyRect.w &&
            playerRect.x + playerRect.w > enemyRect.x &&
            playerRect.y < enemyRect.y + enemyRect.h &&
            playerRect.y + playerRect.h > enemyRect.y);
  }
  // Shoot part
  boolean tryShoot() {
    float currentTime = millis() / 1000.0;
    if (currentTime - lastShootTime >= shootDelay) {
      lastShootTime = currentTime;
      muzzleFlashTime = muzzleFlashDuration;
      createBullet();
      return true;
    }
    return false;
  }
  // Draw the bullet
  void createBullet() {
    float mouseRelativeX = mouseWorldX - (x + bodyWidth/2);
    float mouseRelativeY = mouseWorldY - (y + bodyHeight/2);
    float armAngle = atan2(mouseRelativeY, mouseRelativeX);
    
    float handX = (x + bodyWidth/2) + cos(armAngle) * armLength;
    float handY = (y + bodyHeight/2) + sin(armAngle) * armLength - 10;
    
    bullets.add(new Bullet(handX, handY, armAngle, bulletSpeed));
  }
  
  void updateBullets(ArrayList<Wall> walls, ArrayList<Platform> platforms) {
    for (int i = bullets.size() - 1; i >= 0; i--) {
      Bullet b = bullets.get(i);
      b.update();
      
      if (b.checkWallCollision(walls)) {
        bullets.remove(i);
        continue;
      }
      
      if (b.checkPlatformCollision(platforms)) {
        bullets.remove(i);
        continue;
      }
      
      if (!b.active) {
        bullets.remove(i);
      }
    }
  }
  
  void drawBullets() {
    for (Bullet b : bullets) {
      b.display();
    }
  }
  
  Rect getFootCollisionRect() {
    return new Rect(x, y, bodyWidth, bodyHeight + 22);
  }
  
  void display() {
    pushMatrix();
    translate(x + bodyWidth/2, y + bodyHeight/2);
    
    // ===== Display health bar =====
    float headY = -bodyHeight/2 - headSize/2;
    float barWidth = 30;
    float barHeight = 5;
    float barX = -barWidth/2;
    float barY = headY - headSize/2 - 8;
   
    fill(0, 0, 0, 150);
    noStroke();
    rect(barX, barY, barWidth, barHeight);
    
    fill(255, 0, 0);
    float healthPercent = health / 5.0;
    rect(barX, barY, barWidth * healthPercent, barHeight);
    
    stroke(255);
    noFill();
    rect(barX, barY, barWidth, barHeight);
    
    fill(255);
    textSize(10);
    textAlign(CENTER, CENTER);
    text(health + "/5", 0, barY + barHeight/2);
    textAlign(LEFT, BASELINE);
    
    // ===== Animation part =====
    float swing = sin(walkCycle);
    boolean isWalking = onGround && (left || right);
    boolean isJumping = !onGround;
    
    float shoulderX = 0;
    float shoulderY = -bodyHeight/3;
    
    float mouseRelativeX = mouseWorldX - (x + bodyWidth/2);
    float mouseRelativeY = mouseWorldY - (y + bodyHeight/2);
    float armAngle = atan2(mouseRelativeY, mouseRelativeX);
    
    float leftLegAngle, rightLegAngle;
    float leftKneeAngle, rightKneeAngle;
    
    if (isJumping) {
      leftLegAngle = radians(jumpLegLeftAngle);
      rightLegAngle = radians(jumpLegRightAngle);
      leftKneeAngle = radians(jumpKneeAngle);
      rightKneeAngle = radians(jumpKneeAngle);
    } else if (isWalking) {
      leftLegAngle = radians(legIdleAngle + legWalkSwing * swing);
      rightLegAngle = radians(legIdleAngle - legWalkSwing * swing);
      leftKneeAngle = radians(kneeBendWalk * abs(swing));
      rightKneeAngle = radians(kneeBendWalk * abs(swing));
    } else {
      leftLegAngle = radians(legIdleAngle);
      rightLegAngle = radians(legIdleAngle);
      leftKneeAngle = radians(kneeBendIdle);
      rightKneeAngle = radians(kneeBendIdle);
    }
    
    scale(facing, 1);
    
    // Hurt animation
    if (invincibleFrames > 0 && (frameCount % 5 < 2)) {
      stroke(255, 100, 100);
      fill(255, 100, 100);
    } else {
      stroke(255);
      fill(255);
    }
    
    // Head
    float headYPos = -bodyHeight/2 - headSize/2;
    ellipse(0, headYPos, headSize, headSize);
    
    // Body
    line(0, -bodyHeight/2, 0, bodyHeight/2);
    
    // Leg
    float leftHipX = 0;
    float leftHipY = bodyHeight/3;
    float leftKneeX = cos(leftLegAngle) * upperLegLength;
    float leftKneeY = bodyHeight/3 + sin(leftLegAngle) * upperLegLength;
    line(leftHipX, leftHipY, leftKneeX, leftKneeY);
    
    float leftAnkleX = leftKneeX + cos(leftLegAngle + leftKneeAngle) * lowerLegLength;
    float leftAnkleY = leftKneeY + sin(leftLegAngle + leftKneeAngle) * lowerLegLength;
    line(leftKneeX, leftKneeY, leftAnkleX, leftAnkleY);
    
    // 右腿
    float rightHipX = 0;
    float rightHipY = bodyHeight/3;
    float rightKneeX = cos(rightLegAngle) * upperLegLength;
    float rightKneeY = bodyHeight/3 + sin(rightLegAngle) * upperLegLength;
    line(rightHipX, rightHipY, rightKneeX, rightKneeY);
    
    float rightAnkleX = rightKneeX + cos(rightLegAngle + rightKneeAngle) * lowerLegLength;
    float rightAnkleY = rightKneeY + sin(rightLegAngle + rightKneeAngle) * lowerLegLength;
    line(rightKneeX, rightKneeY, rightAnkleX, rightAnkleY);
    
    popMatrix();
    
    // ===== Arm =====
    pushMatrix();
    translate(x + bodyWidth/2, y + bodyHeight/2);
    
    if (invincibleFrames > 0 && (frameCount % 5 < 2)) {
      stroke(255, 100, 100);
    } else {
      stroke(255);
    }
    strokeWeight(3);
    
    float handX = cos(armAngle) * armLength;
    float handY = shoulderY + sin(armAngle) * armLength;
    
    line(shoulderX, shoulderY, handX, handY);
    line(shoulderX, shoulderY, handX, handY);
    
    pushMatrix();
    translate(handX, handY);
    
    float gunAngle = armAngle;
    rotate(gunAngle);
    
    fill(60, 60, 70);
    noStroke();
    rect(0, -gunWidth/2, gunLength, gunWidth);
    
    fill(40, 40, 50);
    rect(gunLength - gunBarrelLength, -gunWidth/3, gunBarrelLength + 2, gunWidth * 0.7);
    
    fill(80, 80, 90);
    arc(gunLength - 8, gunWidth/2, 6, 6, 0, PI);
    
    fill(200, 0, 0);
    rect(gunLength, -2, 3, 4);
    
    if (muzzleFlashTime > 0) {
      fill(255, 200, 0, 200);
      noStroke();
      ellipse(gunLength + 3, 0, 8, 8);
      
      fill(255, 255, 200, 200);
      ellipse(gunLength + 4, 0, 5, 5);
      
      fill(255, 100, 0, 150);
      ellipse(gunLength + 2, 0, 10, 10);
      
      for (int i = 0; i < 5; i++) {
        float offsetX = random(-3, 5);
        float offsetY = random(-3, 3);
        fill(255, 200, 0, 150);
        ellipse(gunLength + 3 + offsetX, offsetY, 2, 2);
      }
    }
    
    popMatrix();
    popMatrix();
    
    // ===== 碰撞箱绘制 =====
    pushMatrix();
    translate(x + bodyWidth/2, y + bodyHeight/2);
    scale(facing, 1);
    
    if (showCollision) {
      Rect footRect = getFootCollisionRect();
      fill(255, 0, 0, 50);
      stroke(255, 0, 0);
      rect(footRect.x, footRect.y, footRect.w, footRect.h);
      
      noFill();
      stroke(255, 0, 0, 100);
      rect(x, y, bodyWidth, bodyHeight + 22);
    }
    
    popMatrix();
  }
  
  Rect getRect() {
    return new Rect(x, y, bodyWidth, bodyHeight + 22);
  }
}
