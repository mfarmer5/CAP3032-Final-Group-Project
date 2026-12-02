import processing.sound.*;

PImage frog1, frog2, frog3, blueBird, darkPurpleBird, lightPurpleBird, pinkBird, redBird;
SoundFile menuMusic, win, lose, jump, gameplayMusic, forestSounds, rumble, landing, button;
PShape bgImage;
PShape mmBG;
// Buttons
Button normal;
Button endless;
Button returnMenu;

// Platforms (for debugging)
Platform p1;
BouncyPlatform p2;
TemporaryPlatform p3;

// Platform manager
PlatformManager platforms;

//Enemies
ArrayList<Enemies> enemies;

// Levels
Levels levelNormal, levelEndless;

// Frog
Frog frog;

//animations declaration
Animation frogIdle;
Animation frogJump;
Animation crowFlight;
Animation eelSwim;
PShape startBG;
PShape loopBG;


// Custom Font
PFont pixelFont;

// Vars
int gameState; // 0 = menu, 1 = normal, 2 = endless, 3 = game over, 4 = win

int rumbleStopTime = 0;
int highScore = 0; // best endless score
float nextEnemySpawn = 500;

void setup() {
  size(500, 800);
  noSmooth();
  frameRate(60);

  // Load custom font
  pixelFont = createFont("zx_spectrum-7.ttf", 64);
  textFont(pixelFont);

  //Loads images and music
  frog2 = loadImage("frog2.png");
  redBird = loadImage("bird enemies (red).png");
  //blueBird = loadImage("bird enemies (blue).png");
  darkPurpleBird = loadImage("bird enemies (dark purple).png");
  //pinkBird = loadImage("bird enemies (pink).png");
  
  frogIdle=new Animation ("frog_idle","FI",8,9,true);
  frogJump=new Animation ("frog_Jump","FJ",15,4,false);
  crowFlight=new Animation("crow_flight","CF",9,5,true);
  eelSwim=new Animation("eel_swim","ES",16,5,true);
  
  normalPad=loadShape("lily_pad/pad.svg");
  bouncyPad=loadShape("lily_pad/bounce_lily.svg");
  temporaryPad=loadShape("lily_pad/moss.svg");
  startBG =loadShape("bg.svg");
  loopBG =loadShape("bg_loop.svg");
  mmBG=loadShape("main_menu_bg.svg");

  menuMusic = new SoundFile(this, "menuMusic.mp3"); //Main menu music for when the game first opens
  win = new SoundFile(this, "win.mp3"); //music for when the user wins
  lose = new SoundFile(this, "lose.mp3"); //when the user falls this sound appears
  jump = new SoundFile(this, "jump.mp3"); //jump sound for the bouncy lily pads
  rumble = new SoundFile(this, "ripple.mp3"); //For temporary platform
  landing = new SoundFile(this, "landing.mp3");//For normal lily pads
  gameplayMusic = new SoundFile(this, "gameplayMusic.mp3"); //background music for when the the user is playing in either endless or story mode
  forestSounds = new SoundFile(this, "forestSounds.mp3"); //if possible play these two sounds at the same time
  button = new SoundFile(this, "button.mp3");//for buttons on the main menu

  // Initialize buttons (def. w,h is 200,50. def. textSize is 20)
  normal = new Button(width/2, height/2 + 100, 300, 50, "Normal Mode", 30, color(#659B5E));
  endless = new Button(width/2, height/2 + 170, 280, 50, "Endless Mode", 28, color(#659B5E));
  returnMenu = new Button(width/2, height/2 + 100, 300, 50, "Return to Menu", 30, color(#659B5E));

  // Platform setup
  platforms = new PlatformManager();

  // Initialize enemies list
  enemies = new ArrayList<Enemies>();

  state(0);
  
}

void state(int newState) {
  menuMusic.stop();
  gameplayMusic.stop();
  forestSounds.stop();
  win.stop();
  lose.stop();

  gameState = newState;

  if (newState == 0) {
    menuMusic.loop();
  } else if (newState == 1 || newState == 2) {
    gameplayMusic.loop();
    forestSounds.loop();
  } else if (newState == 3) {
    lose.play();
  } else if (newState == 4) {
    win.play();
  }
}


void draw() {
  
  if (rumbleStopTime > 0 && millis() > rumbleStopTime) {
    rumble.stop();
    rumbleStopTime = 0;
  }

  switch(gameState) {
  case 0:
    background(#B8DDE5);
    pushStyle();
    shapeMode(CORNER);
    shape(mmBG,0,0,500,800);
    popStyle();
    // Game title
    fill(#FFFFFF);
    textAlign(CENTER, CENTER);
    textSize(40);
    text("Leap of Faith", width/2, 200);
    frogIdle.update();
    frogIdle.display(width/2,350,155,155);
    // buttons
    normal.update();
    normal.display();

    endless.update();
    endless.display();

    break;

  case 1:
  case 2:
    playGame();
    break;
  case 3:
    background(#B8DDE5);
    // Title
    fill(#659B5E);
    textAlign(CENTER, CENTER);
    textSize(55);
    text("Game Over", width/2, 180);
    // Subtitle
    fill(0);
    textSize(22);
    text("Ribbit! Try again!", width/2, 250);
    // Score
    textSize(25);
    text("Score: " + int(platforms.scrolled / 10),
      width/2, 340);
    // Return button
    returnMenu.display();
    break;
  case 4:
    background(#B8DDE5);
    // Title
    fill(#659B5E);
    textAlign(CENTER, CENTER);
    textSize(55);
    text("You Win!", width/2, 180);
    // Subtitle
    fill(0);
    textSize(22);
    text("You saved the tadpoles!", width/2, 250);
    // Score
    textSize(25);
    text("Score: " + int(platforms.scrolled / 10),
      width/2, 340);
    // Return button
    returnMenu.display();
    break;
  }
}

void mousePressed() {
  switch(gameState) {
  case 0:
    if (normal.mouseOver()) {
      button.play();
      startGame(false);
    } else if (endless.mouseOver()) {
      button.play();
      startGame(true);
    }
    break;
  case 1:
  case 2:
    frog.startAim();
    break;
  case 3:
  case 4:
    state(0);
    break;
  }
}


void mouseReleased() {
  if (gameState == 1 || gameState == 2) {
    frog.releaseAim();
  }
}

void startGame(boolean endlessMode) {
  platforms.endless = endlessMode;
  platforms.reset();

  // Reset enemy spawning
  nextEnemySpawn = 500;

  Platform start = platforms.platforms.get(0);
  frog = new Frog(start.x, 0, frog2);
  frog.y = start.top() - frog.h/4;
  frog.onGround = true;
  frog.standingOn = start;

  enemies = new ArrayList<Enemies>();

  state(endlessMode ? 2: 1);
}


void playGame() {
  background(#B8DDE5);
  drawBG(platforms.scrolled);
  platforms.update();
  frog.update();
  platforms.checkLanding(frog);
  platforms.scroll(frog, enemies);

  // Spawn random enemies as the frog climbs
  if (platforms.scrolled >= nextEnemySpawn) {
    spawnRandomEnemy();
    nextEnemySpawn += 500;
  }

  platforms.display();
  frog.displayAim();
  frog.display();

  for (Enemies e : enemies) {
    e.update();
    e.display();
    // Check if the frog touches an enemy
    if (!frog.invulnerable() && e.collidesWith(frog)) {
      if (!frog.tryRescue(platforms.platforms)) {
        if (gameState == 2) {
          highScore = max(highScore, int(platforms.scrolled / 10));
        }
        state(3);
        return;
      }
    }
  }

  // Score
  int score = int(platforms.scrolled / 10);
  fill(0);
  textAlign(LEFT, TOP);
  textSize(24);
  text("Score: " + score, 15, 15);
  if (gameState == 2) {
    text("Best: " + max(highScore, score), 15, 45);
  }

  // Final platform countdown (only exists in normal mode)
  if (platforms.finalPlatform != null && platforms.finalPlatform.landed) {
    fill(0);
    textAlign(CENTER, TOP);
    textSize(30);
    text("Game ends in " + ceil(platforms.finalPlatform.secondsLeft()), width/2, 60);
  }

  if (platforms.finalPlatform != null && platforms.finalPlatform.timeUp()) {
    state(4);
    return;
  }

  // Fell off the bottom of the screen
  if (!frog.rescuing && frog.y - frog.h/2 > height) {
    // First fall: bounce the frog to the nearest platform. Second fall: game over.
    if (!frog.tryRescue(platforms.platforms)) {
      if (gameState == 2) highScore = max(highScore, score);
      state(3);
    }
  }
}
void drawBG(float scrollCount){
  shapeMode(CORNER);
  float startH=800;
  float loopH=800;
  shape(startBG,0,scrollCount,width,startH);
  for (int i=1; i<=20;i++){
    float bgY=scrollCount-startH-((i-1)*loopH);
    shape(loopBG,0,bgY,width,loopH);
  }
}


// Creates enemies with randomized positions and movement
void spawnRandomEnemy() {
  //Random horizontal movement
  float x = random(60, width - 60);
  //Random movement speed
  float speed = random(1.5, 3.5);

  //all enemies move horizontallly
  boolean horizontal = true;

  // Randomly choose one of your two bird images
  PImage[] birdImages = {
    darkPurpleBird,
    redBird,
  };

  //Randomly select a bird
  PImage enemyImage =
    birdImages[int(random(birdImages.length))];

  //Bird dimensions
  float enemyW = 60;
  float enemyH = 60;

  //Spawn above the screen
  float y = -200;

  //Horizontal movement boundaries
  float minPos = 50;
  float maxPos = width - 50;

  enemies.add(new Enemies(
    x, y,
    enemyW, enemyH,
    speed,
    minPos, maxPos,
    horizontal,
    enemyImage
    ));
}
