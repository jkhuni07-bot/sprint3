int score = 0;
int gameDuration = 30000;
int gameStartTime;
int maxMoles = 8;

float[] moleX = new float[maxMoles];
float[] moleY = new float[maxMoles];
int[] moleType = new int[maxMoles];
boolean[] moleActive = new boolean[maxMoles];
int[] moleBirthTime = new int[maxMoles];

int moleSize = 60;

// 점수 배열은 아직 안씀 (유지)
int[] moleScores = {1, 3, -1, -3};

// 색상 그대로 유지
color[] moleColors = {
  color(139, 99, 66),
  color(80, 180, 80),
  color(255, 170, 0),
  color(220, 60, 60)
};

int lastSpawnTime = 0;
int spawnInterval = 1000;
int moleLifetime = 3000;

// 망치
boolean hammering = false;
int hammerStartTime = 0;
int hammerDuration = 180;

float[] holeX = new float[maxMoles];
float[] holeY = new float[maxMoles];

void setup() {
  size(800, 600);
  textAlign(CENTER, CENTER);
  textSize(24);

  initHoles();

  for (int i = 0; i < maxMoles; i++) {
    moleActive[i] = false;
  }

  gameStartTime = millis();
}

void draw() {
  background(135, 206, 235);

  drawGround();

  int timeLeft = max(0, (gameDuration - (millis() - gameStartTime)) / 1000);

  if (millis() - gameStartTime >= gameDuration) {
    return;
  }

  if (millis() - lastSpawnTime >= spawnInterval) {
    addMole();
    lastSpawnTime = millis();
  }

  for (int i = 0; i < maxMoles; i++) {
    if (moleActive[i]) {
      if (millis() - moleBirthTime[i] >= moleLifetime) {
        moleActive[i] = false;
      }
    }
  }

  drawHoles();

  for (int i = 0; i < maxMoles; i++) {
    if (moleActive[i]) drawMole(i);
  }

  fill(0);
  textSize(28);
  text("Score: " + score, 100, 40);
  text("Time: " + timeLeft, 700, 40);

  drawHammer(mouseX, mouseY);
}

// ===== 아래 전부 원본 그대로 =====

void initHoles() {
  int index = 0;
  for (int r = 0; r < 2; r++) {
    for (int c = 0; c < 4; c++) {
      holeX[index] = 140 + c * 170;
      holeY[index] = 310 + r * 130;
      moleX[index] = holeX[index];
      moleY[index] = holeY[index];
      index++;
    }
  }
}

void drawGround() {
  noStroke();
  fill(80, 150, 90);
  rect(0, height / 2 - 40, width, height / 2 + 40);
}

void drawHoles() {
  for (int i = 0; i < maxMoles; i++) {
    fill(70, 40, 20);
    noStroke();
    ellipse(holeX[i], holeY[i] + 25, 90, 35);
  }
}

void addMole() {
  int[] emptyIndices = new int[maxMoles];
  int count = 0;

  for (int i = 0; i < maxMoles; i++) {
    if (!moleActive[i]) {
      emptyIndices[count++] = i;
    }
  }

  if (count > 0) {
    int pick = emptyIndices[int(random(count))];
    moleType[pick] = int(random(4));
    moleBirthTime[pick] = millis();
    moleActive[pick] = true;
  }
}

void drawMole(int i) {
  float x = moleX[i];
  float y = moleY[i];
  color bodyColor = moleColors[moleType[i]];

  noStroke();
  fill(bodyColor);
  ellipse(x, y, moleSize, moleSize * 0.9);

  fill(bodyColor);
  ellipse(x, y - 10, moleSize * 0.85, moleSize * 0.7);

  fill(bodyColor);
  ellipse(x - 20, y + 10, 16, 16);
  ellipse(x + 20, y + 10, 16, 16);

  fill(255, 170, 180);
  ellipse(x, y, 16, 12);

  fill(0);
  ellipse(x - 10, y - 10, 5, 5);
  ellipse(x + 10, y - 10, 5, 5);

  fill(255);
  rectMode(CENTER);
  rect(x - 4, y + 10, 6, 10);
  rect(x + 4, y + 10, 6, 10);
  rectMode(CORNER);
}

// 👉 Sprint 1 코드 전체 그대로 + 아래 추가

void drawHammer(float x, float y) {
  pushMatrix();
  translate(x, y);

  float angle = radians(20);

  if (hammering) {
    int elapsed = millis() - hammerStartTime;
    if (elapsed < hammerDuration) {
      float progress = map(elapsed, 0, hammerDuration, 0, 1);
      angle = radians(20 + sin(progress * PI) * 80);
    } else {
      hammering = false;
    }
  }

  rotate(angle);

  stroke(120, 70, 20);
  strokeWeight(10);
  line(0, 0, 0, 85);

  noStroke();
  fill(120);
  rectMode(CENTER);
  rect(0, -20, 50, 24, 6);
  fill(80);
  rect(12, -20, 16, 30, 4);
  rectMode(CORNER);

  popMatrix();
}

void mousePressed() {
  hammering = true;
  hammerStartTime = millis();

  for (int i = 0; i < maxMoles; i++) {
    if (moleActive[i]) {
      float d = dist(mouseX, mouseY, moleX[i], moleY[i]);

      if (d < moleSize / 2) {
        score += moleScores[moleType[i]];
        moleActive[i] = false;
        return;
      }
    }
  }
}
