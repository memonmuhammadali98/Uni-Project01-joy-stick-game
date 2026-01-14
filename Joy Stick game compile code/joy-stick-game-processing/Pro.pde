import processing.serial.*;

Serial myPort;

float playerX, playerY;
float playerSize = 40;
boolean isGameOver = false;

ArrayList<Enemy> enemies;
ArrayList<Bullet> bullets;
ArrayList<PlayerBullet> playerBullets;

int spawnTimer = 0;

void setup() {
  size(600, 600);
  myPort = new Serial(this, Serial.list()[0], 9600);
  myPort.bufferUntil('\n');
  initializeGame();
}

void draw() {

  // GAME OVER SCREEN
  if (isGameOver) {
    background(0);
    fill(255, 0, 0);
    textAlign(CENTER);
    textSize(50);
    text("GAME OVER", width/2, height/2);
    textSize(18);
    text("Press joystick button", width/2, height/2 + 40);
    return;
  }

  // BACKGROUND GRID (fighting look)
  background(0);
  stroke(30);
  for (int i = 0; i < width; i += 40) line(i, 0, i, height);
  for (int j = 0; j < height; j += 40) line(0, j, width, j);
  noStroke();

  // PLAYER (Fighter Ship Shape)
  fill(0, 255, 0);
  triangle(playerX, playerY,
           playerX - 20, playerY + 40,
           playerX + 20, playerY + 40);

  fill(0, 200, 0);
  rect(playerX - 5, playerY + 40, 10, 15);

  // ENEMIES
  for (int i = enemies.size()-1; i >= 0; i--) {
    Enemy e = enemies.get(i);
    e.update();
    e.show();
    if (e.isOffScreen()) enemies.remove(i);
  }

  // ENEMY BULLETS
  for (int i = bullets.size()-1; i >= 0; i--) {
    Bullet b = bullets.get(i);
    b.update();
    b.show();

    if (b.isOffScreen()) bullets.remove(i);
    else if (b.hitsPlayer(playerX, playerY, playerSize)) {
      isGameOver = true;
      break;
    }
  }

  // PLAYER BULLETS
  for (int i = playerBullets.size()-1; i >= 0; i--) {
    PlayerBullet pb = playerBullets.get(i);
    pb.update();
    pb.show();

    for (int j = enemies.size()-1; j >= 0; j--) {
      if (pb.hitsEnemy(enemies.get(j))) {
        enemies.remove(j);
        playerBullets.remove(i);
        break;
      }
    }

    if (pb.isOffScreen()) playerBullets.remove(i);
  }

  // SPAWN ENEMIES
  spawnTimer++;
  if (spawnTimer > 60) {
    enemies.add(new Enemy());
    spawnTimer = 0;
  }
}

// SERIAL INPUT FROM ARDUINO
void serialEvent(Serial myPort) {
  String data = myPort.readStringUntil('\n');
  if (data != null) {
    data = trim(data);
    String[] v = split(data, ',');

    if (v.length == 3) {
      float x = map(float(v[0]), 0, 1023, 0, width);
      float y = map(float(v[1]), 0, 1023, height-100, height);
      int btn = int(v[2]);

      if (isGameOver && btn == 0) {
        initializeGame();
        return;
      }

      if (!isGameOver) {
        playerX = constrain(x, 20, width-20);
        playerY = constrain(y, height-100, height-20);

        if (btn == 0) {
          playerBullets.add(new PlayerBullet(playerX, playerY));
        }
      }
    }
  }
}

// RESET GAME
void initializeGame() {
  playerX = width/2;
  playerY = height - 60;

  enemies = new ArrayList<Enemy>();
  bullets = new ArrayList<Bullet>();
  playerBullets = new ArrayList<PlayerBullet>();

  spawnTimer = 0;
  isGameOver = false;
}

// ENEMY CLASS
class Enemy {
  float x, y, size = 40;
  float speed = 1;

  Enemy() {
    x = random(20, width-20);
    y = -40;
  }

  void update() {
    y += speed;
    if (frameCount % 90 == 0) {
      bullets.add(new Bullet(x, y + size/2));
    }
  }

  void show() {
    fill(255, 0, 0);
    rectMode(CENTER);
    rect(x, y, size, size);
    fill(255, 100, 0);
    rect(x, y + 10, 10, 20);
  }

  boolean isOffScreen() {
    return y > height;
  }
}

// ENEMY BULLET
class Bullet {
  float x, y;

  Bullet(float x, float y) {
    this.x = x;
    this.y = y;
  }

  void update() {
    y += 5;
  }

  void show() {
    fill(255, 255, 0);
    ellipse(x, y, 10, 10);
  }

  boolean isOffScreen() {
    return y > height;
  }

  boolean hitsPlayer(float px, float py, float ps) {
    return dist(x, y, px, py) < ps/2;
  }
}

// PLAYER BULLET
class PlayerBullet {
  float x, y;

  PlayerBullet(float x, float y) {
    this.x = x;
    this.y = y;
  }

  void update() {
    y -= 7;
  }

  void show() {
    fill(0, 150, 255);
    rect(x-2, y-10, 4, 10);
  }

  boolean isOffScreen() {
    return y < 0;
  }

  boolean hitsEnemy(Enemy e) {
    return dist(x, y, e.x, e.y) < e.size/2;
  }
}
