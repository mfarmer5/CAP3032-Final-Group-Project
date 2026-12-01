class FinalPlatform extends Platform {
  boolean landed = false;
  int landTime = 0;
  int countdownMs = 5000;   // time on the platform before the game ends

  // The eel image is split into two layers:
  //   eelBody = everything except the tadpoles (this gets kicked away)
  //   tadpoleList = each brown tadpole as its own separate image
  PImage eelBody;
  Animation eelAnimation;
  float eelSwimDist=0;//to allow the eel to move on the final platform
  float eelSwimSpeed=0.04;
  float eelSwimCount=5;
  ArrayList<tadpole> tadpoleList = new ArrayList<tadpole>();
  int srcW = 1, srcH = 1;   // size of the original eel image

  // Where/how big the eel image is drawn (relative to the platform)
  float eelDrawW = 200;
  float eelDrawH = 200;
  float eelDrawYOffset = -12;

  float tadpoleDrawW = 150;
  float tadpoleDrawH = 100;
  float tadpoleScale = 1.0;
  float tadpoleYOffset = -30;   // lower num = higher on the screen

  // Kick animation (offsets are relative to the platform so the eel still scrolls with the world)
  boolean eelDefeated = false;
  float eelOffX = 0;
  float eelOffY = 0;
  float eelVX = 0;
  float eelVY = 0;
  float eelAngle = 0;
  float eelSpin = 0;
  float eelGravity = 0.6;

  // tadpole hopping
  float hopTimer = 0;        // counts frames since the eel was kicked
  float hopRampFrames = 30;  // tadpoles ease into hopping over this many frames

  FinalPlatform(float _x, float _y, float _w, float _h) {
    super(_x, _y, _w, _h, color(#659B5E));
    splitEel(loadImage("eel.png"));
    eelAnimation=eelSwim;
  }

  // Brown pixel check: red > green > blue (the eel is blue/purple/white/pink)
  boolean istadpolePixel(color c) {
    return alpha(c) > 0 && red(c) > green(c) && green(c) > blue(c);
  }

  // Separates the eel body from the tadpoles, and splits the tadpoles into individual images
  void splitEel(PImage src) {
    if (src == null) return;
    src.loadPixels();
    srcW = src.width;
    srcH = src.height;

    // 1) Eel body = every non-tadpole pixel
    eelBody = createImage(srcW, srcH, ARGB);
    eelBody.loadPixels();
    for (int i = 0; i < src.pixels.length; i++) {
      if (alpha(src.pixels[i]) > 0 && !istadpolePixel(src.pixels[i])) {
        eelBody.pixels[i] = src.pixels[i];
      }
    }
    eelBody.updatePixels();

    // 2) Find each tadpole: group touching brown pixels together (flood fill)
    boolean[] visited = new boolean[src.pixels.length];
    for (int start = 0; start < src.pixels.length; start++) {
      if (visited[start] || !istadpolePixel(src.pixels[start])) continue;

      ArrayList<Integer> group = new ArrayList<Integer>();
      ArrayList<Integer> stack = new ArrayList<Integer>();
      stack.add(start);
      visited[start] = true;
      int minX = srcW, minY = srcH, maxX = 0, maxY = 0;

      while (stack.size() > 0) {
        int idx = stack.remove(stack.size() - 1);
        group.add(idx);
        int px = idx % srcW;
        int py = idx / srcW;
        minX = min(minX, px);
        maxX = max(maxX, px);
        minY = min(minY, py);
        maxY = max(maxY, py);

        // Check all 8 neighbors
        for (int dy = -1; dy <= 1; dy++) {
          for (int dx = -1; dx <= 1; dx++) {
            int nx = px + dx;
            int ny = py + dy;
            if (nx < 0 || ny < 0 || nx >= srcW || ny >= srcH) continue;
            int nIdx = ny * srcW + nx;
            if (!visited[nIdx] && istadpolePixel(src.pixels[nIdx])) {
              visited[nIdx] = true;
              stack.add(nIdx);
            }
          }
        }
      }

      // 3) Copy this tadpole's pixels into its own small image
      int bw = maxX - minX + 1;
      int bh = maxY - minY + 1;
      PImage tadpoleImg = createImage(bw, bh, ARGB);
      tadpoleImg.loadPixels();
      for (int idx : group) {
        int px = idx % srcW - minX;
        int py = idx / srcW - minY;
        tadpoleImg.pixels[py * bw + px] = src.pixels[idx];
      }
      tadpoleImg.updatePixels();

      tadpoleList.add(new tadpole(tadpoleImg, minX + bw / 2.0, minY + bh / 2.0));
    }
  }

  @Override
    void update() {
    if (!eelDefeated) {
      eelAnimation.update();
      eelSwimDist+=eelSwimSpeed;
      return;
    }
    // Eel flies away and falls toward the bottom of the screen
    eelVY += eelGravity;
    eelOffX += eelVX;
    eelOffY += eelVY;
    eelAngle += eelSpin;

    // tadpoles start hopping
    hopTimer++;
  }

  @Override
    void display(color bgColor, PShape padImage) {
    // Draw the final lily pad
    super.display(bgColor, padImage);

    // Draw the eel above the lily pad
    pushStyle();
    imageMode(CENTER);

    float tScaleX = tadpoleDrawW  / srcW;
    float tScaleY = tadpoleDrawH  / srcH;
    float imgCenterX = x;
    float imgCenterY = y + eelDrawYOffset;
    float tadpoleCenterY = y + tadpoleYOffset;

    // tadpoles: stay on the platform, and hop up and down once the eel is gone
    float ramp = eelDefeated ? constrain(hopTimer / hopRampFrames, 0, 1) : 0;
    for (tadpole e : tadpoleList) {
      float ex = imgCenterX - tadpoleDrawW  / 2 + e.cx * tScaleX;
      float ey = tadpoleCenterY - tadpoleDrawH  / 2 + e.cy * tScaleY;

      // abs(sin) makes a bouncing motion: up, down, touch the ground, up again
      float hop = abs(sin(hopTimer * e.hopSpeed + e.phase)) * e.hopHeight * ramp;

      image(e.img, ex, ey - hop,
        e.img.width * tScaleX * tadpoleScale,
        e.img.height * tScaleY * tadpoleScale);
    }
    if (!eelDefeated) {
      float swimY=sin(eelSwimDist)*eelSwimCount;
      eelAnimation.display(imgCenterX, imgCenterY+swimY, eelDrawW, eelDrawH);
    }
    if (y+eelOffY<height+200) {
      pushMatrix();
      translate(imgCenterX+eelOffX, imgCenterY+eelOffY);
      rotate(eelAngle);
      if (!eelDefeated) {
        float swimY=sin(eelSwimDist)*eelSwimCount;
        eelAnimation.display(0, swimY, eelDrawW, eelDrawH);
      } else {
        eelAnimation.display(0, 0, eelDrawW, eelDrawH);
      }
      popMatrix();
    }

    // Eel body (kicked away once the frog lands). Skip drawing once it is far off screen.
    //if (eelBody != null && y + eelOffY < height + 200) {
    //  pushMatrix();
    //  translate(imgCenterX + eelOffX, imgCenterY + eelOffY);
    //  rotate(eelAngle);
    //  image(eelBody, 0, 0, eelDrawW, eelDrawH);
    //  popMatrix();
    //}

    popStyle();
  }

  @Override
    void onLand(Frog frog) {
    if (!landed) {
      landed = true;
      landTime = millis();
      kickEel(frog);
    }
    // Frog can no longer jump
    frog.canJump = false;
    frog.aiming = false;
    frog.canAirJump = false;
  }

  // Launch the eel up and away from the frog, spinning as it goes
  void kickEel(Frog frog) {
    eelDefeated = true;
    float dir = (frog.x < x) ? 1 : -1;   // fly away from the side the frog landed on
    eelVX = dir * 5;
    eelVY = -9;                           // small pop upward before falling
    eelSpin = dir * 0.15;
  }

  float secondsLeft() {
    if (!landed) return countdownMs / 1000.0;
    return max(0, (countdownMs - (millis() - landTime)) / 1000.0);
  }

  boolean timeUp() {
    return landed && millis() - landTime >= countdownMs;
  }
}

// One individual tadpole cut out of the eel image
class tadpole {
  PImage img;          // just this tadpole's pixels, cropped to its bounding box
  float cx, cy;        // center of the tadpole inside the original eel image (source pixels)
  float phase;         // offsets each tadpole's hop so they don't all move together
  float hopHeight;     // how high this tadpole hops (screen pixels)
  float hopSpeed;      // how fast this tadpole hops

  tadpole(PImage img, float cx, float cy) {
    this.img = img;
    this.cx = cx;
    this.cy = cy;
    phase = random(TWO_PI);
    hopHeight = random(6, 11);
    hopSpeed = random(0.12, 0.18);
  }
}
