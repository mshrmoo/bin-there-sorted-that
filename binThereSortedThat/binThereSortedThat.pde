/*

 TODO
 
 - points system
 - game modes (diferent end game screens?)
 
 
 */


import processing.serial.*;
import processing.video.*;
import processing.sound.*;
import java.io.File; // this is to help load images



// -------- PORT -------- //

Serial myPort;


// -------- LEDS -------- //

int ledValidity = 0;
int lastLedValidity = -1;


// -------- TRASH & BINS -------- //

int currentTrash = 0;
int queuedTrash = 0;
int lastInteractionTime = 0;
int feedbackDuration = 700; // 1 second
boolean waitingNextTrash = false;
String activeTrashType = "";


// -------- JOYSTICKS -------- //

int lastJoystickTime = 0;
int joystickFeedbackDuration = 500;
String joysticksPositions = "";


// -------- GAME -------- //

String gameState = "loading";
String gameMode;
boolean isCalibrating = false;
int lives = 5;
int trashTimeLimit = 11000; // 11 seconds per piece of trash
int trashStartTime = 0;    // tracks when the current trash appeared


// -------- UI -------- //

PImage background;
PImage backgroundLost;
PImage loadingText;
PImage loadingInfoText;
PImage mascot;
PImage title;
PImage newGameButton;
PImage newGameButtonPressed;
PImage menuText;
PImage continueButton;
PImage continueButtonPressed;
PImage chooseModeText;
PImage gameModeNormalButton;
PImage gameModeNormalButtonPressed;
PImage normalModeText;
PImage gameModeTimedButton;
PImage gameModeTimedButtonPressed;
PImage timedModeText;
PImage startButton;
PImage startButtonPressed;
PImage restartButton;
PImage restartButtonPressed;
PImage backToMenuButton;
PImage backToMenuButtonPressed;
PImage endGameText;
PImage lostText;
PImage livesIcon;
PImage smallContinueButton;
PImage smallContinueButtonPressed;
PImage howToPlayButton;
PImage howToPlayButtonPressed;
PImage secondText;
PImage instructionsTitle;
PImage instructionsText1;
PImage instructionsText2;
PImage returnButton;
PImage returnButtonPressed;
PImage instructions1image;

Movie menuAnimation;
Movie loseAnimation;
Movie winAnimation;
Movie instructions2animation;

String lastPressedPhysicalButton = "";
int physicalButtonTime = 0;
int visualPressDuration = 700;


// -------- SOUND -------- //

SoundFile click;
SoundFile correctChoice;
SoundFile wrongChoice;
SoundFile winMusic;
SoundFile loseMusic;
SoundFile ticking;
SoundFile start;
boolean soundStart;


















void setup() {
  fullScreen();
  //size(1400, 1050);
  //size(1200, 700);
  background(255);


  String portName = Serial.list()[0];
  myPort = new Serial(this, portName, 9600);
  myPort.clear();
  myPort.bufferUntil('\n');


  ////////////////////////////
  ////                    ////
  ////   USER INTERFACE   ////
  ////                    ////
  ////////////////////////////

  imageMode(CENTER);
  textAlign(CENTER, CENTER);
  fill(0);
  textSize(20);

  background = loadImage("ui/background.png");
  backgroundLost = loadImage("ui/backgroundLost.png");
  loadingText = loadImage("ui/loadingText.png");
  loadingInfoText = loadImage("ui/loadingInfoText.png");
  mascot = loadImage("ui/mascot.png");
  title = loadImage("ui/title.png");
  menuText = loadImage("ui/menuText.png");
  newGameButton = loadImage("ui/newGameButton.png");
  newGameButtonPressed = loadImage("ui/newGameButtonPressed.png");
  continueButton =  loadImage("ui/continueButton.png");
  continueButtonPressed =  loadImage("ui/continueButtonPressed.png");
  chooseModeText = loadImage("ui/chooseModeText.png");
  gameModeNormalButton = loadImage("ui/gameModeNormalButton.png");
  gameModeNormalButtonPressed = loadImage("ui/gameModeNormalButtonPressed.png");
  normalModeText = loadImage("ui/normalModeText.png");
  gameModeTimedButton = loadImage("ui/gameModeTimedButton.png");
  gameModeTimedButtonPressed = loadImage("ui/gameModeTimedButtonPressed.png");
  timedModeText = loadImage("ui/timedModeText.png");
  startButton = loadImage("ui/startButton.png");
  startButtonPressed = loadImage("ui/startButtonPressed.png");
  restartButton = loadImage("ui/restartButton.png");
  restartButtonPressed = loadImage("ui/restartButtonPressed.png");
  backToMenuButton = loadImage("ui/backToMenuButton.png");
  backToMenuButtonPressed = loadImage("ui/backToMenuButtonPressed.png");
  endGameText = loadImage("ui/endGameText.png");
  lostText = loadImage("ui/lostText.png");
  livesIcon = loadImage("ui/livesIcon.png");
  smallContinueButton = loadImage("ui/smallContinueButton.png");
  smallContinueButtonPressed = loadImage("ui/smallContinueButtonPressed.png");
  howToPlayButton = loadImage("ui/howToPlayButton.png");
  howToPlayButtonPressed = loadImage("ui/howToPlayButtonPressed.png");
  secondText = loadImage("ui/secondText.png");
  instructionsTitle = loadImage("ui/instructionsTitle.png");
  instructionsText1 = loadImage("ui/instructionsText1.png");
  instructionsText2 = loadImage("ui/instructionsText2.png");
  returnButton = loadImage("ui/returnButton.png");
  returnButtonPressed = loadImage("ui/returnButtonPressed.png");
  instructions1image = loadImage("ui/instructions1image.png");

  menuAnimation = new Movie(this, "ui/menuAnimation.mp4");
  loseAnimation = new Movie(this, "ui/loseAnimation.mp4");
  winAnimation = new Movie(this, "ui/winAnimation.mp4");
  instructions2animation = new Movie(this, "ui/instructions2animation.mp4");

  click = new SoundFile(this, "sound/click.mp3");
  correctChoice = new SoundFile(this, "sound/correctChoice.mp3");
  wrongChoice = new SoundFile(this, "sound/wrongChoice.mp3");
  winMusic = new SoundFile(this, "sound/winMusic.mp3");
  loseMusic = new SoundFile(this, "sound/loseMusic.mp3");
  ticking = new SoundFile(this, "sound/ticking.mp3");
  start =  new SoundFile(this, "sound/start.mp3");

  image(background, width/2, height/2, width, height);
  image(loadingText, width/2, height/2, 200, 25);

  ////////////////////////////
  /////                  /////
  /////   CREATE TRASH   /////
  /////                  /////
  ////////////////////////////

  createTrashArray();
  checkAvailableTrash();

  // meaning none that are part of complex trash
  validIndices = new ArrayList<Integer>();
  updateValidIndices();

  pickRandomTrash();

  myPort.write("START\n");
}











void draw() {

  /////////////////////////////
  ////                     ////
  ////     GAME STATES     ////
  ////                     ////
  /////////////////////////////

  /////////////////
  //// LOADING ////
  /////////////////

  if (gameState.equals("loading")) {
    image(background, width/2, height/2, width, height);

    image(loadingText, width/2, (height/2)+60, 200, 20);
    image(loadingInfoText, width/2, height-100, 800, 120);
    loadingAnimation();

    return;
  }


  /////////////////
  ////  MENU   ////
  /////////////////

  if (gameState.equals("menu")) {
    image(background, width/2, height/2, width, height);

    menuAnimation.loop();
    image(menuAnimation, width/2, height/2 + 50, 500, 500);
    image(title, width/2, 150, 350, 30);


    // make text pulsate
    float speed = 0.003;
    float pulseFactor = (sin(millis() * speed) + 1.0) / 2.0;
    float alphaValue = 50 + (pulseFactor * (255 - 50));

    tint(255, alphaValue);
    image(menuText, width/2, height -100, 800, 120);
    noTint(); // so it doesnt affect other images

    if (lastPressedPhysicalButton.equals("menu")) {
      gameState = "second";
      lastPressedPhysicalButton = ""; // clear tracker
    }

    return;
  }


  /////////////////
  ////  SECOND ////
  /////////////////

  if (gameState.equals("second")) {
    image(background, width/2, height/2, width, height);
    image(secondText, width/2, (height/2)-50, 800, 280);

    if (lastPressedPhysicalButton.equals("howToPlay") && (millis() - physicalButtonTime < visualPressDuration)) {
      image(howToPlayButtonPressed, ((width/5)*2)-150, height - 100, 300, 80);
    } else {
      image(howToPlayButton, ((width/5)*2)-150, height - 100, 300, 80);

      if (lastPressedPhysicalButton.equals("howToPlay")) {
        gameState = "instructions1";
        lastPressedPhysicalButton = ""; // clear tracker
        println("State changed to instructions.");
      }
    }

    if (lastPressedPhysicalButton.equals("second") && (millis() - physicalButtonTime < visualPressDuration)) {
      image(smallContinueButtonPressed, ((width/5)*4)-150, height - 100, 300, 80);
    } else {
      image(smallContinueButton, ((width/5)*4)-150, height - 100, 300, 80);

      if (lastPressedPhysicalButton.equals("second")) {
        gameState = "third";
        lastPressedPhysicalButton = ""; // clear tracker
        println("Game started! State changed to playing.");
      }
    }

    return;
  }


  ///////////////////////
  //// INSTRUCTIONS1 ////
  ///////////////////////

  if (gameState.equals("instructions1")) {
    image(background, width/2, height/2, width, height);
    image(instructionsTitle, width/2, 100, 200, 30);
    image(instructionsText1, width/2, 250, 700, 150);
    image(instructions1image, (width/2) - 100, 425, 700, 200);

    if (lastPressedPhysicalButton.equals("return0") && (millis() - physicalButtonTime < visualPressDuration)) {
      image(returnButtonPressed, ((width/5)*2)-150, height - 100, 300, 80);
    } else {
      image(returnButton, ((width/5)*2)-150, height - 100, 300, 80);

      if (lastPressedPhysicalButton.equals("return0")) {
        gameState = "second";
        lastPressedPhysicalButton = ""; // clear tracker
      }
    }

    if (lastPressedPhysicalButton.equals("instructions2") && (millis() - physicalButtonTime < visualPressDuration)) {
      image(smallContinueButtonPressed, ((width/5)*4)-150, height - 100, 300, 80);
    } else {
      image(smallContinueButton, ((width/5)*4)-150, height - 100, 300, 80);

      if (lastPressedPhysicalButton.equals("instructions2")) {
        gameState = "instructions2";
        lastPressedPhysicalButton = ""; // clear tracker
      }
    }

    return;
  }


  ///////////////////////
  //// INSTRUCTIONS2 ////
  ///////////////////////

  if (gameState.equals("instructions2")) {
    image(background, width/2, height/2, width, height);
    image(instructionsTitle, width/2, 100, 200, 30);
    image(instructionsText2, width/2, 250, 700, 120);

    instructions2animation.loop();
    image(instructions2animation, width/2, 425, 500, 200);

    if (lastPressedPhysicalButton.equals("return1") && (millis() - physicalButtonTime < visualPressDuration)) {
      image(returnButtonPressed, ((width/5)*2)-150, height - 100, 300, 80);
    } else {
      image(returnButton, ((width/5)*2)-150, height - 100, 300, 80);

      if (lastPressedPhysicalButton.equals("return1")) {
        gameState = "instructions1";
        lastPressedPhysicalButton = ""; // clear tracker
      }
    }

    if (lastPressedPhysicalButton.equals("second") && (millis() - physicalButtonTime < visualPressDuration)) {
      image(smallContinueButtonPressed, ((width/5)*4)-150, height - 100, 300, 80);
    } else {
      image(smallContinueButton, ((width/5)*4)-150, height - 100, 300, 80);

      if (lastPressedPhysicalButton.equals("second")) {
        gameState = "second";
        lastPressedPhysicalButton = ""; // clear tracker
      }
    }

    return;
  }


  /////////////////
  ////  THIRD  ////
  /////////////////

  if (gameState.equals("third")) {
    image(background, width/2, height/2, width, height);

    // make text pulsate
    float speed = 0.003;
    float pulseFactor = (sin(millis() * speed) + 1.0) / 2.0;
    float alphaValue = 50 + (pulseFactor * (255 - 50));

    tint(255, alphaValue);
    image(chooseModeText, width/2, 150, 800, 120);
    noTint();


    if (lastPressedPhysicalButton.equals("normal") && (millis() - physicalButtonTime < visualPressDuration)) {
      image(gameModeNormalButtonPressed, ((width/5)*2)-150, height - 250, 300, 80);
    } else {
      image(gameModeNormalButton, ((width/5)*2)-150, height - 250, 300, 80);

      if (lastPressedPhysicalButton.equals("normal")) {
        gameState = "playing";
        gameMode = "normal";
        lastPressedPhysicalButton = ""; // clear tracker
      }
    }

    if (lastPressedPhysicalButton.equals("timed") && (millis() - physicalButtonTime < visualPressDuration)) {
      image(gameModeTimedButtonPressed, ((width/5)*4)-150, height - 250, 300, 80);
    } else {
      image(gameModeTimedButton, ((width/5)*4)-150, height - 250, 300, 80);

      if (lastPressedPhysicalButton.equals("timed")) {
        gameState = "playing";
        gameMode = "timed";
        lastPressedPhysicalButton = ""; // clear tracker
      }
    }

    image(normalModeText, ((width/5)*2)-150, height - 100, 400, 120);
    image(timedModeText, ((width/5)*4)-150, height - 100, 400, 120);

    return;
  }


  /////////////////
  //// PLAYING ////
  /////////////////

  if (gameState.equals("playing")) {
    image(background, width/2, height/2, width, height);

    if (gameMode.equals("normal")) {
      for (int i = 0; i < lives; i++) {
        image(livesIcon, 60 + (60*i), 80, 80, 80);
      }
    } else if (gameMode.equals("timed")) {
      
      playSound(ticking);

      // freeze while waiting feedback
      int timePassed;
      if (waitingNextTrash) {
        timePassed = lastInteractionTime - trashStartTime;
      } else {
        timePassed = millis() - trashStartTime;
      }

      // prevent negative time
      int timeLeft = max(0, trashTimeLimit - timePassed);

      // draw the background
      fill(220);
      noStroke();
      circle(100, 100, 80);

      // map color to time left
      float colorPercentage = map(timeLeft, trashTimeLimit, 0, 0.0, 1.0);
      color greenStart = color(151, 206, 129);
      color redEnd = color(255, 60, 60);
      
      color timerColor = lerpColor(greenStart, redEnd, colorPercentage);
      fill(timerColor);

      // draw the slice
      if (timeLeft > 0) {
        float startAngle = -HALF_PI; // top center
        // trasnlate to an angle
        float endAngle = map(timeLeft, 0, trashTimeLimit, -HALF_PI, TWO_PI - HALF_PI);
        arc(100, 100, 80, 80, startAngle, endAngle, PIE);
      }

      // time out
      if (timeLeft <= 0 && !waitingNextTrash) {
        gameState = "lost"; // lose if you take too long
        soundStart = true;
        ledValidity = 3;
        myPort.write("LOST\n"); // force it cause of the return on serial
        lastLedValidity = 3;

        println("<< GAME OVER >>");
      }
    }

    // if enough time passed to show next trash and it is allowed
    if (millis() - lastInteractionTime > feedbackDuration && waitingNextTrash) {
      println("Changing trash item...\nCurrent trash type is " + activeTrashType);

      // if theres still anything to show
      if (!simpleTrashArray.isEmpty() || !complexTrashArray.isEmpty()) {

        // if theres separated complex trash
        if (activeTrashType.equals("double")) {
          println("Swapping separated complex trash items...");

          println("Removed " + simpleTrashArray.get(currentTrash).name);
          SimpleTrash t = simpleTrashArray.remove(currentTrash);
          usedTrashArray.add(t);

          // recalculate indices
          updateValidIndices();

          // fix index shift
          if (queuedTrash > currentTrash) {
            queuedTrash--;
          }

          // show second piece
          currentTrash = queuedTrash;
          queuedTrash = 0;
          activeTrashType = "simple";

          println("Changed trash item to " + simpleTrashArray.get(currentTrash).name + " (from double)");
        } else {

          //remove current one...
          if (activeTrashType.equals("simple")) {
            println("Removed " + simpleTrashArray.get(currentTrash).name + " from simpleTrashArray");
            SimpleTrash t = simpleTrashArray.remove(currentTrash);
            usedTrashArray.add(t);

            // recalculate indices
            updateValidIndices();
          } else if (activeTrashType.equals("complex")) {
            println("Removed " + complexTrashArray.get(currentTrash).name + " from complexTrashArray");
            ComplexTrash t = complexTrashArray.remove(currentTrash);
            usedTrashArray.add(t);
          }

          // ...and pick randomly from either array
          pickRandomTrash();

          println("Amount of trash items left in simpleTrashArray: " + simpleTrashArray.size());
          println("Amount of trash items left in complexTrashArray: " + complexTrashArray.size());
          println("Amount of trash items in usedTrashArray: " + usedTrashArray.size());
        }

        waitingNextTrash = false;

        // mantain color
        if (ledValidity != 0) {
          myPort.write("NONE\n");
          ledValidity = 0;
        }
        lastLedValidity = -1; //??
      }
    }

    // if theres nothing left
    if (simpleTrashArray.isEmpty() && complexTrashArray.isEmpty()) {
      gameState = "finished";
      ledValidity = 5;
      myPort.write("FINISHED\n"); // force it cause of the return on serial
      lastLedValidity = 5;
      soundStart = true;
      println("<< VICTORY >>");
    } else {
      // just to make sure there isnt weird array stuff happening
      synchronized(this) {
        drawTrashArray(activeTrashType);
      }
    }
  }


  /////////////////
  ////   LOST  ////
  /////////////////

  if (gameState.equals("lost")) {
    image(backgroundLost, width/2, height/2, width, height);
    
    playSound(loseMusic);

    loseAnimation.loop();
    image(loseAnimation, width - 350, (height/2) +10, 600, 600);

    image(endGameText, width/2, 150, 350, 50);
    image(lostText, width/2, (height/2) - 50, 800, 120);

    if (lastPressedPhysicalButton.equals("restart") && (millis() - physicalButtonTime < visualPressDuration)) {
      image(restartButtonPressed, ((width/5)*2)-130, height-100, 270, 70);
    } else {
      image(restartButton, ((width/5)*2)-130, height-100, 270, 70);

      if (lastPressedPhysicalButton.equals("restart")) {

        lives = 5;
        trashStartTime = millis();
        createTrashArray();
        checkAvailableTrash();
        validIndices = new ArrayList<Integer>();
        updateValidIndices();
        pickRandomTrash();
        ledValidity = 4;
        myPort.write("RESET\n"); // force it cause of the return on serial
        lastLedValidity = 4;

        gameState = "playing";
        lastPressedPhysicalButton = ""; // clear tracker

        println("Game restarted! State changed to playing.");
      }
    }

    if (lastPressedPhysicalButton.equals("back") && (millis() - physicalButtonTime < visualPressDuration)) {
      image(backToMenuButtonPressed, ((width/5)*4)-130, height-100, 270, 70);
    } else {
      image(backToMenuButton, ((width/5)*4)-130, height-100, 270, 70);

      if (lastPressedPhysicalButton.equals("back")) {
        ledValidity = 4;
        myPort.write("RESET\n"); // force it cause of the return on serial
        lastLedValidity = 4;

        gameState = "menu";
        lastPressedPhysicalButton = ""; // clear tracker
        println("State changed to menu.");
      }
    }
    return;
  }


  //////////////////
  //// FINISHED ////
  //////////////////

  if (gameState.equals("finished")) {
    image(background, width/2, height/2, width, height);
    fill(151, 206, 129);
    textSize(50);
    
    playSound(winMusic);

    winAnimation.loop();
    image(winAnimation, width/2, (height/2) + 50, 500, 500);

    text("All trash sorted!!!", width/2, height/4);

    if (lastPressedPhysicalButton.equals("restart") && (millis() - physicalButtonTime < visualPressDuration)) {
      image(restartButtonPressed, ((width/5)*2)-130, height-100, 270, 70);
    } else {
      image(restartButton, ((width/5)*2)-130, height-100, 270, 70);

      if (lastPressedPhysicalButton.equals("restart")) {

        lives = 5;
        trashStartTime = millis();
        createTrashArray();
        checkAvailableTrash();
        validIndices = new ArrayList<Integer>();
        updateValidIndices();
        pickRandomTrash();

        ledValidity = 4;
        myPort.write("RESET\n"); // force it cause of the return on serial
        lastLedValidity = 4;

        gameState = "playing";
        lastPressedPhysicalButton = "";
      }
    }

    if (lastPressedPhysicalButton.equals("back") && (millis() - physicalButtonTime < visualPressDuration)) {
      image(backToMenuButtonPressed, ((width/5)*4)-130, height-100, 270, 70);
    } else {
      image(backToMenuButton, ((width/5)*4)-130, height-100, 270, 70);

      if (lastPressedPhysicalButton.equals("back")) {
        ledValidity = 4;
        myPort.write("RESET\n"); // force it cause of the return on serial
        lastLedValidity = 4;

        gameState = "menu";
        lastPressedPhysicalButton = "";
      }
    }
    return;
  }
}




















////////////////////////////////
////                        ////
////   PICK INITIAL TRASH   ////
////                        ////
////////////////////////////////

void pickRandomTrash() {
  if (complexTrashArray.size() > 0 && validIndices.size() > 0) {
    int randomTrashType = int(random(5));
    if (randomTrashType <= 3) {
      int randomIndex = int(random(validIndices.size()));
      currentTrash = validIndices.get(randomIndex);

      activeTrashType = "simple";
      println("Changed trash item to " + simpleTrashArray.get(currentTrash).name + " (simple)");
    } else {
      currentTrash = int(random(complexTrashArray.size()));
      activeTrashType = "complex";
      println("Changed trash item to " + complexTrashArray.get(currentTrash).name + " (complex)");
    }
  } else if (complexTrashArray.size() > 0 && validIndices.size() == 0) {
    currentTrash = int(random(complexTrashArray.size()));
    activeTrashType = "complex";
    println("Changed trash item to " + complexTrashArray.get(currentTrash).name + " (complex)");
  } else if (complexTrashArray.size() == 0 && validIndices.size() > 0) {
    int randomIndex = int(random(validIndices.size()));
    currentTrash = validIndices.get(randomIndex);

    activeTrashType = "simple";
    println("Changed trash item to " + simpleTrashArray.get(currentTrash).name + " (simple)");
  }
}


// just wso we not repeating this part over and over
void updateValidIndices() {
  validIndices.clear(); // clear instead of making a new list to save memory
  for (int i = 0; i < simpleTrashArray.size(); i++) {
    String name = simpleTrashArray.get(i).name;
    if (!Character.isDigit(name.charAt(name.length() - 1))) {
      validIndices.add(i);
    }
  }
}

void loadingAnimation() {
  fill(151, 206, 129);
  noStroke();

  // lower numbers = slower
  float speed = 0.005;
  float baseTime = millis() * speed;

  float minSize = 15;
  float maxSize = 30;
  float sizeRange = (maxSize - minSize) / 2;
  float midSize = minSize + sizeRange;

  float size1 = midSize + sin(baseTime) * sizeRange;
  circle((width/2) - 50, height/2, size1);

  float size2 = midSize + sin(baseTime - 1.0) * sizeRange;
  circle(width/2, height/2, size2);

  float size3 = midSize + sin(baseTime - 2.0) * sizeRange;
  circle((width/2) + 50, height/2, size3);
}

void movieEvent(Movie m) {
  m.read();
}


/////////////////////////////
////                     ////
////       SHORTCUTS     ////
////                     ////
/////////////////////////////

void keyPressed() {
  if (key == 'j') checkAvailableTrash();
  if (key == 'm') gameState = "menu";
  if (key == 's') gameState = "second";
  if (key == '1') gameState = "instructions1";
  if (key == '2') gameState = "instructions2";
  if (key == 'h') gameState = "third";

  if (key == 'n') {
    gameState = "playing";
    gameMode = "normal";
  }

  if (key == 't') {
    gameState = "playing";
    gameMode = "timed";
  }

  if (key == 'f') {
    gameState = "finished";
    ledValidity = 5;
    myPort.write("FINISHED\n"); // force it cause of the return on serial
    lastLedValidity = 5;
    soundStart = true;
    playSound(winMusic);
  }
  if (key == 'l') gameState = "lost";
}

void playSound (SoundFile s) {
  if (soundStart) s.play();
  soundStart = false;
}
