//PImage normalPad;
//PImage bouncyPad;
//PImage temporaryPad;

PShape normalPad;
PShape bouncyPad;
PShape temporaryPad;

PImage padCache;
PShape cachedFrom;
class Platform {
  float x, y, w, h;
  color padColor;
  float prescaler = random(2, 2.5);
  float opacity = 255;
  boolean active = true;

  Platform(float _x, float _y, float _w, float _h, color _c) {
    x = _x;
    y = _y;
    w = _w;
    h = _h;
    padColor = _c;
  }

  // Top surface of the platform
  float top() {
    return y - h/2;
  }

  // Check whether the frog lands on the platform
  boolean landedOn(float frogX, float previousY, float currentY,
    float frogW, float frogH) {
    if (!active) return false;

    // Frog's bottom edge before and after movement
    float previousBottom = previousY + frogH/2;
    float currentBottom = currentY + frogH/2;

    // Check if frog crosses the platform from above
    boolean crossedTop = previousBottom <= top() &&
      currentBottom >= top();

    // Tweak landing range for accurate collision
    float frogHitbox = frogW * 0.7;
    float padHitbox = w * 0.9;

    // Check horizontal overlap
    boolean overlapsX = frogX + frogHitbox/2 > x - padHitbox/2 &&
      frogX - frogHitbox/2 < x + padHitbox/2;

    return crossedTop && overlapsX;
  }

  void display(color bgColor, PShape padImage) {
    if (!active || padImage == null) return;

    if (padCache == null || cachedFrom != padImage) {
      int size = int(w * 2);
      PGraphics pg = createGraphics(size, size);
      pg.beginDraw();
      pg.clear();
      pg.shape(padImage, 0, 0, size, size);
      pg.endDraw();
      padCache = pg.get();
      cachedFrom = padImage;
    }


    pushStyle();

    imageMode(CENTER);
    tint(255, opacity);
    image(padCache, x, y, w, w);
    // Lily pad image sizing
    //float displayW = w * 0.98;
    //float displayH = h * 1.0;
    popStyle();
  }

  void update() { // other classes will override
  }

  void onLand(Frog frog) { // other classes will override
  }
}
