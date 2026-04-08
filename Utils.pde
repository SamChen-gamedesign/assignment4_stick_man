// ========== 辅助函数 ==========

// 绘制网格
void drawGrid() {
  stroke(100, 100, 100, 50);
  for (float x = 0; x < world.width; x += 100) {
    line(x, 0, x, world.height);
  }
  for (float y = 0; y < world.height; y += 100) {
    line(0, y, world.width, y);
  }
}

// 绘制HUD
void drawHUD() {
  camera.reset();
  fill(255);
  textSize(14);
  text("WASD 移动 | 空格跳跃", 10, 20);
  text("按 C 切换碰撞箱显示", 10, 40);
  text("火柴人位置: (" + int(player.x) + ", " + int(player.y) + ")", 10, 60);
  text("状态: " + (player.onGround ? "地面" : "空中"), 10, 80);
  
  if (showCollision) {
    text("碰撞箱: 显示", 10, 100);
  } else {
    text("碰撞箱: 隐藏", 10, 100);
  }
}
