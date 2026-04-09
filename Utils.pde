// ========== Display function ==========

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
  
  if (player.invincibleFrames > 0) {
    fill(255, 255, 0);
    text("无敌状态!", 10, 160);
  }
}
