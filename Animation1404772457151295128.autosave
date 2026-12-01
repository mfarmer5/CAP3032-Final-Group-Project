class Animation{
  //made seperate svg files to load in as frames
  PShape[] frames;
  int currentFrame=0;
  int frameNum=0;
  int frameDelay;
  boolean looping=false;
  boolean finished=false;
  
  Animation(String folder, String prefix, int totalFrames,int delay,boolean loop){
    frames= new PShape[totalFrames];
    frameDelay=delay;
    looping=loop;
    
    for (int i=0;i<totalFrames;i++){
      String filename=folder+"/"+prefix+(i+1)+".svg";
      frames[i]=loadShape(filename);
      //if (frames[i]==null){
      //  println("Couldn't load:" +filename);
      //}
      
    }
  }  

void update(){
  if (finished){
    return;
  }
  frameNum++;
  if (frameNum>=frameDelay){
    frameNum=0;
    currentFrame++;
    
    if (currentFrame>=frames.length){
      if(looping){
        currentFrame=0;
      }else{
        currentFrame=frames.length-1;
        finished=true;
      }
    }
  }
  
}

void display(float x, float y, float w, float h){
  if (frames[currentFrame]==null){
    return;
  }
  pushStyle();
  shapeMode(CENTER);
  shape(frames[currentFrame],x,y,w,h);
  popStyle();
  
}
void reset(){
  currentFrame=0;
  frameNum=0;
  finished=false;
  
}
}
