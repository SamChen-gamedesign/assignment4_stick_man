// ========== 火柴人主角类（带开火间隔和火光动画） ==========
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
  
  // 腿部关节尺寸
  float upperLegLength = 14;
  float lowerLegLength = 14;
  
  // 手臂尺寸（一条直线）
  float armLength = 22;
  
  // 手枪尺寸
  float gunLength = 15;        // 枪身长度
  float gunWidth = 5;          // 枪身宽度
  float gunBarrelLength = 6;   // 枪管长度
  
  // 开火系统
  float lastShootTime = 0;     // 上次开火时间
  float shootDelay = 0.33;     // 开火间隔（秒）
  float muzzleFlashTime = 0;   // 枪口闪光剩余时间
  float muzzleFlashDuration = 0.2;  // 闪光持续时间（秒）
  
  // 动画相关
  float walkCycle = 0;
  float walkSpeed = 0.15;
  
  // 鼠标位置（世界坐标）
  float mouseWorldX = 0;
  float mouseWorldY = 0;
  
  // 腿部角度
  float legIdleAngle = 90;
  float legWalkSwing = 35;
  float kneeBendIdle = 10;
  float kneeBendWalk = 20;
  
  // 跳跃参数
  float jumpLegLeftAngle = 120;
  float jumpLegRightAngle = 60;
  float jumpKneeAngle = 50;
  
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
    
    // 移动和碰撞检测（使用向下延展22的碰撞箱）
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
    
    // 更新鼠标世界坐标
    mouseWorldX = mouseX + camera.x;
    mouseWorldY = mouseY + camera.y;
    
    // 更新枪口闪光计时
    if (muzzleFlashTime > 0) {
      muzzleFlashTime -= 1 / 60.0;  // 假设60fps
    }
    
    // 走路动画更新
    if (onGround && isMoving) {
      walkCycle += walkSpeed;
      if (walkCycle > TWO_PI) walkCycle -= TWO_PI;
    } else if (onGround && !isMoving) {
      walkCycle = 0;
    }
  }
  
  // 尝试开火（由主程序调用）
  boolean tryShoot() {
    float currentTime = millis() / 1000.0;  // 转换为秒
    if (currentTime - lastShootTime >= shootDelay) {
      lastShootTime = currentTime;
      muzzleFlashTime = muzzleFlashDuration;
      return true;  // 开火成功
    }
    return false;  // 还在冷却中
  }
  
  // 获取脚底碰撞箱（向下延展22）
  Rect getFootCollisionRect() {
    return new Rect(x, y, bodyWidth, bodyHeight + 22);
  }
  
  void display() {
    pushMatrix();
    // 移动到身体中心
    translate(x + bodyWidth/2, y + bodyHeight/2);
    
    float swing = sin(walkCycle);
    boolean isWalking = onGround && (left || right);
    boolean isJumping = !onGround;
    
    // ===== 手臂角度（指向鼠标）=====
    float shoulderX = 0;
    float shoulderY = -bodyHeight/3;
    
    // 鼠标相对于碰撞箱中心的位置
    float mouseRelativeX = mouseWorldX - (x + bodyWidth/2);
    float mouseRelativeY = mouseWorldY - (y + bodyHeight/2);
    
    // 计算手臂指向鼠标的角度
    float armAngle = atan2(mouseRelativeY, mouseRelativeX);
    
    // ===== 腿部角度计算 =====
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
    
    // 应用 facing 翻转（只对身体和腿部）
    scale(facing, 1);
    
    stroke(255);
    strokeWeight(3);
    fill(255);
    
    // 1. 头部
    float headY = -bodyHeight/2 - headSize/2;
    ellipse(0, headY, headSize, headSize);
    
    // 2. 身体
    line(0, -bodyHeight/2, 0, bodyHeight/2);
    
    // 3. 左腿
    float leftHipX = 0;
    float leftHipY = bodyHeight/3;
    float leftKneeX = cos(leftLegAngle) * upperLegLength;
    float leftKneeY = bodyHeight/3 + sin(leftLegAngle) * upperLegLength;
    line(leftHipX, leftHipY, leftKneeX, leftKneeY);
    
    float leftAnkleX = leftKneeX + cos(leftLegAngle + leftKneeAngle) * lowerLegLength;
    float leftAnkleY = leftKneeY + sin(leftLegAngle + leftKneeAngle) * lowerLegLength;
    line(leftKneeX, leftKneeY, leftAnkleX, leftAnkleY);
    
    // 4. 右腿
    float rightHipX = 0;
    float rightHipY = bodyHeight/3;
    float rightKneeX = cos(rightLegAngle) * upperLegLength;
    float rightKneeY = bodyHeight/3 + sin(rightLegAngle) * upperLegLength;
    line(rightHipX, rightHipY, rightKneeX, rightKneeY);
    
    float rightAnkleX = rightKneeX + cos(rightLegAngle + rightKneeAngle) * lowerLegLength;
    float rightAnkleY = rightKneeY + sin(rightLegAngle + rightKneeAngle) * lowerLegLength;
    line(rightKneeX, rightKneeY, rightAnkleX, rightAnkleY);
    
    // ===== 手部单独绘制（不受 facing 影响）=====
    popMatrix();
    pushMatrix();
    translate(x + bodyWidth/2, y + bodyHeight/2);
    
    stroke(255);
    strokeWeight(3);
    
    // 计算手的位置（手臂末端）
    float handX = cos(armAngle) * armLength;
    float handY = shoulderY + sin(armAngle) * armLength;
    
    // 左臂
    line(shoulderX, shoulderY, handX, handY);
    
    // 右臂
    line(shoulderX, shoulderY, handX, handY);
    
    // ===== 手枪（在双手位置，指向鼠标）=====
    pushMatrix();
    translate(handX, handY);
    
    // 手枪指向鼠标方向（与手臂角度一致）
    float gunAngle = armAngle;
    rotate(gunAngle);
    
    // 枪身（深灰色）
    fill(60, 60, 70);
    noStroke();
    rect(0, -gunWidth/2, gunLength, gunWidth);
    
    // 枪管
    fill(40, 40, 50);
    rect(gunLength - gunBarrelLength, -gunWidth/3, gunBarrelLength + 2, gunWidth * 0.7);
    
    // 扳机护圈
    fill(80, 80, 90);
    arc(gunLength - 8, gunWidth/2, 6, 6, 0, PI);
    
    // 准星
    fill(200, 0, 0);
    rect(gunLength, -2, 3, 4);
    
    // ===== 枪口火花（只在开火后短暂显示）=====
    if (muzzleFlashTime > 0) {
      // 主火花（亮黄色）
      fill(255, 200, 0, 200);
      noStroke();
      ellipse(gunLength + 3, 0, 8, 8);
      
      // 内层火花（白色）
      fill(255, 255, 200, 200);
      ellipse(gunLength + 4, 0, 5, 5);
      
      // 外层火花（橙色）
      fill(255, 100, 0, 150);
      ellipse(gunLength + 2, 0, 10, 10);
      
      // 随机小火花（散落效果）
      for (int i = 0; i < 5; i++) {
        float offsetX = random(-3, 5);
        float offsetY = random(-3, 3);
        fill(255, 200, 0, 150);
        ellipse(gunLength + 3 + offsetX, offsetY, 2, 2);
      }
    }
    
    popMatrix();
    
    popMatrix();
    
    // 重新应用变换用于碰撞箱绘制
    pushMatrix();
    translate(x + bodyWidth/2, y + bodyHeight/2);
    scale(facing, 1);
    
    // ===== 绘制碰撞箱（向下延展22）=====
    if (showCollision) {
      // 脚底碰撞箱（向下延展22）
      Rect footRect = getFootCollisionRect();
      fill(255, 0, 0, 50);
      stroke(255, 0, 0);
      rect(footRect.x, footRect.y, footRect.w, footRect.h);
      
      // 身体碰撞箱（向下延展22）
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
