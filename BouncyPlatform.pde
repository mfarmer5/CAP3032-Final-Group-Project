class BouncyPlatform extends Platform {
  float bounceSpeed;

  BouncyPlatform(float _x, float _y, float _w, float _h) {
    this(_x, _y, _w, _h, 18);
  }

  BouncyPlatform(float _x, float _y, float _w, float _h,
                 float _bounceSpeed) {

    super(_x, _y, _w, _h, color(155, 105, 195));

    bounceSpeed = _bounceSpeed;
  }

  @Override
  void onLand(Frog frog) {
    frog.bounce(bounceSpeed);
  }
}
