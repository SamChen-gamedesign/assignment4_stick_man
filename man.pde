// ========== 火柴人主角类 ==========
class Stickman {
  // 位置
  float x, y;
  
  // 物理属性
  float vx = 0, vy = 0;
  float gravity = 0.6;
  float jumpPower = -10;
  boolean onGround = false;
  
  // 移动属性
  float speed = 4;
  boolean left = false, right = false, jump = false;
  int facing = 1;  // 1=右, -1=左
  
  // 火柴人尺寸
  float bodyHeight = 40;
  float bodyWidth = 8;
  float headSize = 16;
  float armLength = 20;
  float legLength = 22;
  
  // 动画相关
  float walkCycle = 0;
  float walkSpeed = 0.15;
  boolean wasMoving = false;
  
  // ===== 可调整的角度参数 =====
  // 手臂角度（度数）
  float armIdleAngle = -45;      // 站立时手臂角度（-45° 斜向下）
  float armWalkSwing = 35;       // 走路时手臂摆动幅度（±35°）
  float armJumpAngle = -70;      // 跳跃时手臂角度
  float armJumpSwing = 40;       // 跳跃时手臂摆动幅度
  
  // 腿角度（度数）
  float legIdleAngle = 90;       // 站立时腿角度（25° 分开）
  float legWalkSwing = 30;       // 走路时腿摆动幅度（±30°）
  float legJumpAngle = 15;       // 跳跃时腿角度
  
  Stickman(float startX, float startY) {
    x = startX;
    y = startY;
  }
  
  void update(ArrayList<Wall> walls, ArrayList<Platform> platforms) {
    // 更新 facing
    if (right) facing = 1;
    if (left) facing = -1;
    
    boolean isMoving = (left || right);
    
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
    
    // 移动和碰撞检测
    float newX = x + vx;
    float newY = y + vy;
    
    Rect newRect = new Rect(newX, y, bodyWidth, bodyHeight);
    for (Wall wall : walls) {
      if (wall.collidesWith(newRect)) {
        if (vx > 0) newX = wall.x - bodyWidth;
        if (vx < 0) newX = wall.x + wall.w;
        break;
      }
    }
    x = newX;
    
    newRect = new Rect(x, newY, bodyWidth, bodyHeight);
    onGround = false;
    for (Wall wall : walls) {
      if (wall.collidesWith(newRect)) {
        if (vy > 0) {
          newY = wall.y - bodyHeight;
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
      Rect playerRect = new Rect(x, y, bodyWidth, bodyHeight);
      if (platform.collidesWithPlayer(playerRect, oldY)) {
        y = platform.y - bodyHeight;
        onGround = true;
        vy = 0;
        break;
      }
    }
    
    x = constrain(x, 0, world.width - bodyWidth);
    y = constrain(y, 0, world.height - bodyHeight);
    
    // 动画更新
    if (isMoving && onGround) {
      walkCycle += walkSpeed;
      if (walkCycle > TWO_PI) walkCycle -= TWO_PI;
    } else if (!isMoving && onGround) {
      walkCycle = 0;
    } else if (!onGround) {
      walkCycle += 0.08;
      if (walkCycle > TWO_PI) walkCycle -= TWO_PI;
    }
    
    wasMoving = isMoving;
  }
  
  void display() {
    pushMatrix();
    translate(x + bodyWidth/2, y + bodyHeight/2);
    
    // 根据 facing 翻转
    scale(facing, 1);
    
    float swing = sin(walkCycle);
    
    float leftArmAngle, rightArmAngle, leftLegAngle, rightLegAngle;
    
    if (onGround && (left || right)) {
      // 走路状态
      leftArmAngle = radians(armIdleAngle + armWalkSwing * swing);
      rightArmAngle = radians(armIdleAngle - armWalkSwing * swing);
      leftLegAngle = radians(legIdleAngle + legWalkSwing * swing);
      rightLegAngle = radians(legIdleAngle - legWalkSwing * swing);
    } else if (!onGround) {
      // 跳跃/下落状态
      leftArmAngle = radians(armJumpAngle + armJumpSwing * swing);
      rightArmAngle = radians(armJumpAngle - armJumpSwing * swing);
      leftLegAngle = radians(legJumpAngle);
      rightLegAngle = radians(legJumpAngle);
    } else {
      // 站立状态
      leftArmAngle = radians(armIdleAngle);
      rightArmAngle = radians(armIdleAngle);
      leftLegAngle = radians(legIdleAngle);
      rightLegAngle = radians(legIdleAngle);
    }
    
    stroke(255);
    strokeWeight(3);
    fill(255);
    
    // 1. 头部（实心圆）
    float headY = -bodyHeight/2 - headSize/2;
    ellipse(0, headY, headSize, headSize);
    
    // 2. 身体
    line(0, -bodyHeight/2, 0, bodyHeight/2);
    
    // 3. 左臂
    line(0, -bodyHeight/3, 
         cos(leftArmAngle) * armLength, 
         -bodyHeight/3 + sin(leftArmAngle) * armLength);
    
    // 4. 右臂
    line(0, -bodyHeight/3, 
         cos(rightArmAngle) * armLength, 
         -bodyHeight/3 + sin(rightArmAngle) * armLength);
    
    // 5. 左腿
    line(0, bodyHeight/3, 
         cos(leftLegAngle) * legLength, 
         bodyHeight/3 + sin(leftLegAngle) * legLength);
    
    // 6. 右腿
    line(0, bodyHeight/3, 
         cos(rightLegAngle) * legLength, 
         bodyHeight/3 + sin(rightLegAngle) * legLength);
    
    popMatrix();
    
    // 碰撞箱
    if (showCollision) {
      noFill();
      stroke(255, 0, 0, 100);
      rect(x, y, bodyWidth, bodyHeight);
    }
  }
  
  Rect getRect() {
    return new Rect(x, y, bodyWidth, bodyHeight);
  }
}
