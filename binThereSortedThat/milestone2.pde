/*

 TODO
 
 - try replacing leds for rgb led?
 - remove numbers from displayed trash names
 - restart
 
 
 */

/*
import processing.serial.*;
import java.io.File; // this is to help load images

// -------- PORT -------- //
Serial myPort;
String val=null;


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
boolean gameStarted = false;
int lives = 4;


void setup() {
  size(700, 500);
  background(255);

  String portName = Serial.list()[0];
  myPort = new Serial(this, portName, 9600);
  myPort.clear();

  imageMode(CENTER);
  textAlign(CENTER, CENTER);
  fill(0);
  textSize(20);
  text("GAME LOADING", width/2, height/2);


  createTrashArray();

  println("\n> SIMPLE TRASH <");
  for (int i = 0; i < simpleTrashArray.size(); i++) {
    simpleTrashArray.get(i).displayInfo();
  }

  println("\n> COMPLEX TRASH <");
  for (int i = 0; i < complexTrashArray.size(); i++) {
    complexTrashArray.get(i).displayInfo();
  }
  println('\n');


   ////////////////////////
   // PICK INITIAL TRASH //
   ////////////////////////

  int initialRandomTrashType = int(random(5));
  if ((initialRandomTrashType <= 3) && simpleTrashArray.size() > 0) {
    println("Picking new trash item from simpleTrashArray...");

    // build a list of valid indices (no number at the end)
    ArrayList<Integer> validIndices = new ArrayList<Integer>();

    for (int i = 0; i < simpleTrashArray.size(); i++) {
      String name = simpleTrashArray.get(i).name;
      char lastChar = name.charAt(name.length() - 1);

      if (!Character.isDigit(lastChar)) {
        validIndices.add(i);
      }
    }

    // only pick if we have valid ones
    if (validIndices.size() > 0) {
      int randomIndex = int(random(validIndices.size()));
      currentTrash = validIndices.get(randomIndex);

      activeTrashType = "simple";
      println("Initial trash item is " + simpleTrashArray.get(currentTrash).name + " (simple)");
    } else {
      println("ERROR: No valid simple trash without numbers");
    }
  } else if ((initialRandomTrashType > 3) && complexTrashArray.size() > 0) {
    println("Picking new trash item from complexTrashArray...");

    // show the next one
    currentTrash = int(random(complexTrashArray.size()));
    activeTrashType = "complex";
    println("Initial trash item is " + complexTrashArray.get(currentTrash).name + " (complex)");
  }
}



*/
/*
void draw() {

  if (lives == 0) {
    return;
  }

  // when something arrives in the terminal (something was interacted with)
  if (myPort.available() > 0) {

    // geteverything before a paragraph
    String inBuffer = myPort.readStringUntil('\n');

    // check if that its not empty
    if (inBuffer != null) {
      inBuffer = trim(inBuffer);
      if (inBuffer.length() == 0) return;

      // ignore inital calibrations
      if (
        inBuffer.equals("Mapping LDRs...")
        || inBuffer.equals("Mapping complete.")
        || inBuffer.equals("Joysticks calibration starting...")
        || inBuffer.equals("Calibration complete.")
        ) {
        println("Please wait...\n");
        lastInteractionTime = millis();
        lastJoystickTime = millis();
        return;
      } else if (inBuffer.equals("NONE")) {
        ledValidity = 0;
      } else {
        println("\n> Arrived: " + inBuffer);
      }

      if (inBuffer.equals("Yellow")
        || inBuffer.equals("Blue")
        || inBuffer.equals("Green")
        || inBuffer.equals("Black")
        || inBuffer.equals("Red")
        ) gameStarted = true;

      // gaem needs to start
      if (!gameStarted) {
        background(255);

        fill(0);
        textSize(20);
        text("OPEN ANY BIN TO START", width/2, height/2);

        return;
      }


      // here check for the joysticks stuff
      boolean isJoystick = inBuffer.contains("|");
      //println("activeTrashType:"  + activeTrashType);
      //println("isJoystick: " +  isJoystick);

      if (activeTrashType.equals("complex") && isJoystick) {

        if (inBuffer.equals("LEFT|RIGHT") &&
          millis() - lastJoystickTime > joystickFeedbackDuration) {

          separateComplexTrash();
          lastJoystickTime = millis();
        } /*else {
         println("****************************************");
         println("inBuffer: " + inBuffer);
         println("Time passed: " + (millis() - lastJoystickTime));
         println("JoystickFeedBackDuration: " + joystickFeedbackDuration);
         println("****************************************\n");
         }*/ /*
      } else if (isJoystick && !inBuffer.equals("NO") && !inBuffer.equals("NONE")) {
        ledValidity = 2;
        waitingNextTrash = false; // don't advance on wrong
        lives--;
        println("| Result: Wrong");

        if (lives == 0) {
          fill(0);
          textSize(20);
          text("GAME OVER", width/2, height/2);
          return;
        }
      } else if (!isJoystick && !inBuffer.equals("NONE")) {

        if (inBuffer.equals(simpleTrashArray.get(currentTrash).binColor)) {
          ledValidity = 1;
          waitingNextTrash = true;
          println("| Result: Correct");
        } else if (inBuffer.equals("ERROR")) {
          ledValidity = 0;
          waitingNextTrash = false;
        } else {
          ledValidity = 2;
          waitingNextTrash = false; // don't advance on wrong
          lives--;
          println("| Result: Wrong");

          if (lives == 0) {
            background(0);
            fill(255);
            textSize(20);
            text("GAME OVER", width/2, height/2);
            return;
          }
        }

        println("> Expected: " + simpleTrashArray.get(currentTrash).binColor);
        println();

        lastInteractionTime = millis();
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

          //remove current one
          if (activeTrashType.equals("simple")) {
            println("Removed " + simpleTrashArray.get(currentTrash).name + " from simpleTrashArray");
            SimpleTrash t = simpleTrashArray.remove(currentTrash);
            usedTrashArray.add(t);
          } else if (activeTrashType.equals("complex")) {
            println("Removed " + complexTrashArray.get(currentTrash).name + " from complexTrashArray");
            ComplexTrash t = complexTrashArray.remove(currentTrash);
            usedTrashArray.add(t);
          }

          // otherwise just pick randomly from either array
          int randomTrashType = int(random(5));
          if ((randomTrashType <= 3) && simpleTrashArray.size() > 0) {
            println("Picking new trash item from simpleTrashArray...");

            // build a list of valid indices (no number at the end)
            /*
            
            Notice it will choke if by chance
            the only items left have numbers :/
            
            */ /*
            ArrayList<Integer> validIndices = new ArrayList<Integer>();

            for (int i = 0; i < simpleTrashArray.size(); i++) {
              String name = simpleTrashArray.get(i).name;
              char lastChar = name.charAt(name.length() - 1);

              if (!Character.isDigit(lastChar)) {
                validIndices.add(i);
              }
            }

            // only pick if we have valid ones
            if (validIndices.size() > 0) {
              int randomIndex = int(random(validIndices.size()));
              currentTrash = validIndices.get(randomIndex);

              activeTrashType = "simple";
              println("Changed trash item to " + simpleTrashArray.get(currentTrash).name + " (simple)");
            } else {
              println("ERROR: No valid simple trash without numbers");
            }
          } else if ((randomTrashType > 3) && complexTrashArray.size() > 0) {
            println("Picking new trash item from complexTrashArray...");

            // show the next one
            currentTrash = int(random(complexTrashArray.size()));
            activeTrashType = "complex";
            println("Changed trash item to " + complexTrashArray.get(currentTrash).name + " (complex)");
          }
        }

        println("Amount of trash items left in simpleTrashArray: " + simpleTrashArray.size());
        println("Amount of trash items left in complexTrashArray: " + complexTrashArray.size());
        println("Amount of trash items in usedTrashArray: " + usedTrashArray.size());
      } else {
        background(255);

        fill(0);
        textSize(20);
        text("ALL TRASH SORTED :D", width/2, height/2);
      }

      waitingNextTrash = false;

      // force led to turn off
      ledValidity = 0;
      lastLedValidity = -1;
      myPort.write("NONE\n");

      background(255);
    } /*else {
     println("++++++++++++++++++++++++++++++++++++++++");
     println("Time passed: " + (millis() - lastInteractionTime));
     println("FeedBackDuration: " + feedbackDuration);
     println("WaitingNextTrash: " + waitingNextTrash);
     println("++++++++++++++++++++++++++++++++++++++++\n");
     }*/ /*

    // led light changed
    if (ledValidity != lastLedValidity) {

      if (ledValidity == 0) myPort.write("NONE\n");
      else if (ledValidity == 1) myPort.write("GREEN\n");
      else myPort.write("RED\n");

      lastLedValidity = ledValidity;
    }

    if (simpleTrashArray.isEmpty() && complexTrashArray.isEmpty()) {
      background(255);

      fill(0);
      textSize(20);
      text("NO MORE TRASH TO SORT", width/2, height/2);
    } else {
      background(255);
      drawTrashArray(activeTrashType);
    }
    
    text("LIVES: " + lives, 50, 50);
  }
}
*/
