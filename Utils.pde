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
  text("WASD 移动 | 空格跳跃 | 鼠标点击射击", 10, 20);
  text("按 C 切换碰撞箱显示 | 按 R 重置位置", 10, 40);
  text("火柴人位置: (" + int(player.x) + ", " + int(player.y) + ")", 10, 60);
  text("状态: " + (player.onGround ? "地面" : "空中"), 10, 80);
  text("子弹数量: " + player.bullets.size(), 10, 100);
  text("剩余敌人: " + enemies.size(), 10, 120);  // 显示剩余敌人数
  
  // 显示血量
  text("血量: ", 10, 140);
  for (int i = 0; i < player.health; i++) {
    fill(255, 0, 0);
    rect(60 + i * 15, 130, 10, 10);
  }
  fill(255);
  text("(" + player.health + "/5)", 60 + 5 * 15, 140);
  
  if (player.invincibleFrames > 0) {
    fill(255, 255, 0);
    text("无敌状态!", 10, 160);
  }
  
  if (showCollision) {
    text("碰撞箱: 显示", 10, 180);
  } else {
    text("碰撞箱: 隐藏", 10, 180);
  }
  
  // 通关提示（当只剩少量敌人时）
  if (enemies.size() > 0 && enemies.size() <= 3) {
    fill(255, 200, 0);
    text("还剩 " + enemies.size() + " 个敌人!", 10, 200);
  }
}
