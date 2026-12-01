//ENEMY CLASS 
class Enemies {
  
  //The enemy's position on the screen.
  float x, y;
  
  //The enemy's width and height
  float w, h;
  
  //Determines how fast the enemy moves
  float speed;
  
  //The minimum and maximum positioms that the enemy is allowed to travel betwen
  float minPosition;
  float maxPosition;
  
  //Determines which direction the enemy is moving
  //true = moving forward
  //false = moving backward
  boolean movingForward;
  
  //Determines the direction of movement
  //true = horizontal (left and right)
  //false = vertical (up and down)
  boolean horizontal;

  //Stores the bird sprite for this enemy
  PImage img;
  Animation flightAnimation;
  
  //The constructor creates a new enemy and assigns values to all of its variables.
  Enemies(float x, float y, float w, float h, float speed, float minPosition, float maxPosition, boolean horizontal, PImage img) {
    
    //Store the starting position
    this.x = x;
    this.y = y;
    
    //Store the enemy's dimensions
    this.w = w;
    this.h = h;
    
    //Store the enemy's movement speed
    this.speed = speed;
    
    //Store the movement boundaries
    this.minPosition = minPosition;
    this.maxPosition = maxPosition;
    
    //Decide whether  the enemy moves horizontally or vertically
    this.horizontal = horizontal;
    
    //Store the bird image
    this.img = img;

    //Make the enemy start by moving forward
    movingForward = true;
    flightAnimation=crowFlight;
  }

  //It updates the enemy's position every frame.
  void update() {
    //Check whether the enemy moves horizontally
    if (horizontal) {
      //Move right if moving forward.
      //Move left if moving backward.
      if (movingForward == true) {
        x += speed;
      } else {
        x -= speed;
      }
      
      //Check if the enemy has reached either boundary
      if (x >= maxPosition || x <= minPosition) {
        //Reverse the movement direction
        movingForward = !movingForward;
      }
    } else {
      //If the enemy is not horizontal, it moves vertically instead. 
      //Move down if moving forward. Move up if moving backward.
      if (movingForward == true) {
        y += speed;  // Move down
      } else {
        y -= speed;  // Move up
      }
      
      //Check if the enemy has reached either boundary
      if (y >= maxPosition || y <= minPosition) {
        //Reverse the movement direction
        movingForward = !movingForward;
      }
    }
    flightAnimation.update();
  }


  //This draws the enemy on the screen. 
  void display() {
    //if (img != null) {
    //  imageMode(CENTER);
    //  image(img, x, y, w, h);
    
    pushMatrix();
    translate(x,y);
    if(horizontal && !movingForward){
      scale(-1,1);
    }
    flightAnimation.display(0,0,w,h);
    popMatrix();
  }
  // Enemies scroll with the world
  void scroll(float dy) {
    y += dy;
    if (!horizontal) {
      minPosition += dy;
      maxPosition += dy;
    }
  }
  
    // Checks whether the frog collides with an enemy
  boolean collidesWith(Frog frog) {
  
    //collision area for the bird
    float enemyHitboxW = w * 0.75;
    float enemyHitboxH = h * 0.75;
    
    //collision area for the frog
    float frogHitboxW = frog.w * 0.75;
    float frogHitboxH = frog.h * 0.75;
    
    return abs(frog.x - x) < (enemyHitboxW + frogHitboxW) / 2 && abs(frog.y - y) < (enemyHitboxH + frogHitboxH) / 2;
  }
}
