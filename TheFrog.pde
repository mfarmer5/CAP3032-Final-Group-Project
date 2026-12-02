class Frog {

  // Position and dimensions
  float x, y;
  float w = 65;
  float h = 65;
  int jumpTimer=0;
  float pauseVelocityX, pauseVelocityY;

  // Movement
  float previousY;
  float velocityX = 0;
  float velocityY = 0;
  float gravity = 0.5;

  // Movement settings
  float maxDrag = 150;
  float minDrag = 15;
  float powerScale = 0.15;

  // Status
  boolean onGround = false;
  boolean aiming = false;
  boolean canAirJump = false; // for bouncy platform
  boolean canJump = true;
  boolean facingR=true;//for animation purposes
  float dragStartX, dragStartY;
  Platform standingOn = null;

  // Second-chance (rescue) system
  boolean saveUsed = false;     // the frog can only be saved once
  boolean rescuing = false;     // true while being bounced toward a platform
  int invulnFrames = 0;         // brief immunity so the frog isn't re-hit instantly

  // Image
  PImage frogImage;
  
  Animation idleAnimation;
  Animation jumpAnimation;
  Animation currentAnimation;

  Frog(float startX, float startY, PImage img) {
    x = startX;
    y = startY;
    frogImage = img;
    
    idleAnimation=frogIdle;
    jumpAnimation=frogJump;
    currentAnimation=idleAnimation;
  }

  // Apply gravity and update position
  void update() {
    previousY = y;
    if (jumpTimer>0){
      jumpTimer--;
      if (jumpTimer==0){
        velocityX=pauseVelocityX;
        velocityY=pauseVelocityY;
        onGround=false;
      }
      currentAnimation.update();
      return;
    }
    if (!rescuing && invulnFrames > 0) invulnFrames--;

    // Platform vanished under the frog? Start falling.
    if (standingOn != null && !standingOn.active) {
      standingOn = null;
      onGround = false;
    }

    if (onGround) {
      velocityX = 0;
      velocityY = 0;
    }else{

    velocityY += gravity;
    x += velocityX;
    y += velocityY;

    if (x < w/2) {
      x = w/2;
      velocityX *= -1;
    } else if (x > width - w/2) {
      x = width - w/2;
      velocityX *= -1;
    }
  }
  if (onGround){
    if (currentAnimation !=idleAnimation){
      currentAnimation=idleAnimation;
      currentAnimation.reset();
    }
  }else{
    if (currentAnimation!=jumpAnimation){
      currentAnimation=jumpAnimation;
      currentAnimation.reset();
    }
  }
  currentAnimation.update();
}

  // Display frog
  void display() {
    pushStyle();
    pushMatrix();
    imageMode(CENTER);
    if (saveUsed) tint(255, 130); //draw the frog lighter if save is used
    //image(frogImage, x, y, w, h);
    translate(x,y);
    if(!facingR){
      scale(-1,1);
    }
    currentAnimation.display(0,0,w,h);
    popMatrix();
    popStyle();
  }

  // True while the frog can't be hurt (during a rescue and shortly after it)
  boolean invulnerable() {
    return rescuing || invulnFrames > 0;
  }

  // Tries to use the one-time save. Bounces the frog toward the nearest platform.
  // Returns false if the save was already used or no platform is available.
  boolean tryRescue(ArrayList<Platform> pads) {
    if (saveUsed) return false;

    // Find the nearest active platform that is on screen
    // (temporary pads are only used if nothing else is available)
    Platform best = null;
    float bestDist = 0;
    boolean bestIsTemp = true;
    for (Platform p : pads) {
      if (!p.active || p.y < 0 || p.y > height) continue;
      boolean isTemp = p instanceof TemporaryPlatform;
      float d = dist(x, y, p.x, p.top());
      if (best == null || (bestIsTemp && !isTemp) || (isTemp == bestIsTemp && d < bestDist)) {
        best = p;
        bestDist = d;
        bestIsTemp = isTemp;
      }
    }
    if (best == null) return false;

    // Work out a launch velocity that arcs onto the platform, coming down onto it.
    // The arc peaks 80px above the higher of the frog and the target.
    float targetX = best.x;
    float targetY = best.top() - h/2;           // frog center when its feet touch the pad
    float apexY = min(y, targetY) - 80;
    float rise = y - apexY;
    float fall = targetY - apexY;
    float tUp = sqrt(2 * rise / gravity);
    float tDown = sqrt(2 * fall / gravity);

    velocityY = -sqrt(2 * gravity * rise);
    velocityX = (targetX - x) / (tUp + tDown);

    facingR = velocityX >= 0;
    
    saveUsed = true;
    rescuing = true;
    onGround = false;
    aiming = false;
    canAirJump = false;
    standingOn = null;
    startJumpAnimation();
    return true;
  }


  // Call from mousePressed()
  void startAim() {
    if (canJump && !rescuing && (onGround || canAirJump)) {
      aiming = true;
      dragStartX = mouseX;
      dragStartY = mouseY;
    }
  }

  // Call from mouseReleased()
  void releaseAim() {
    if (!aiming) return;
    aiming = false;

    float[] v = getLaunchVelocity();
    float dragAmount = dist(0, 0, v[0], v[1]) / powerScale;

    // Only jump if dragged far enough and the launch is upward
    if (dragAmount >= minDrag && v[1] < 0) {
      pauseVelocityX= v[0];
      pauseVelocityY = v[1];
      jumpTimer=14;
      velocityX=0;
      velocityY=0;
      if (pauseVelocityX>0){
        facingR=true;
        
      }else if(pauseVelocityX<0){
        facingR=false;
      }
      onGround = false;
      canAirJump = false;
      standingOn = null;
      startJumpAnimation();
    }
  }

  // Launch velocity is the OPPOSITE of the drag direction, capped by maxDrag
  float[] getLaunchVelocity() {
    float dx = dragStartX - mouseX;
    float dy = dragStartY - mouseY;

    float d = dist(0, 0, dx, dy);
    if (d > maxDrag) {
      dx = dx / d * maxDrag;
      dy = dy / d * maxDrag;
    }
    return new float[] { dx * powerScale, dy * powerScale };
  }

  // Call this when the frog touches a platform
  void land(float newY) {
    y = newY;
    velocityX = 0;
    velocityY = 0;
    onGround = true;
    canAirJump = false;
    if (rescuing) {
      rescuing = false;
      invulnFrames = 60;   // 1 second of immunity after being saved
    }
  }

  // Draws the drag line and a dotted trajectory preview (call before display())
  void displayAim() {
    if (!aiming) return;

    float[] v = getLaunchVelocity();

    pushStyle();

    // Drag line
    stroke(255, 100);
    strokeWeight(2);
    line(dragStartX, dragStartY, mouseX, mouseY);

    // Trajectory preview
    noStroke();
    fill(255, 200);
    float px = x;
    float py = y;
    float vx = v[0];
    float vy = v[1];
    for (int i = 0; i < 25; i++) {
      vy += gravity;
      px += vx;
      py += vy;
      if (px < w/2 || px > width - w/2) vx *= -1;
      if (i % 2 == 0) ellipse(px, py, 6, 6);
    }

    popStyle();
  }

  // Automatic launch straight up (used by bouncy platforms)
  void bounce(float power) {
    velocityY = -power;
    onGround = false;
    canAirJump = true;
    startJumpAnimation();
  }
  
  void startJumpAnimation() {
  currentAnimation = jumpAnimation;
  currentAnimation.reset();
}
}
