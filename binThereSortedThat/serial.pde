void serialEvent(Serial myPort) {
  // get everything before a paragraph
  String inBuffer = myPort.readStringUntil('\n');

  // check that we actually got smth
  if (inBuffer != null) {
    inBuffer = trim(inBuffer);
    if (inBuffer.length() == 0) return;

    // ignore initial calibrations
    if (
      inBuffer.equals("Mapping LDRs...")
      || inBuffer.equals("Mapping complete.")
      || inBuffer.equals("Joysticks calibration starting...")
      ) {
      println("> Arduino Status: " + inBuffer);
      isCalibrating = true;
      lastInteractionTime = millis();
      lastJoystickTime = millis();
      gameState = "loading";
    }

    // dont ignore last one to change screen state
    else if (inBuffer.equals("Calibration complete.")) {
      println("> Arduino Status: Calibration complete.");
      isCalibrating = false;

      ledValidity = 0;

      if (gameState.equals("loading") && !isCalibrating) {
        gameState = "menu";
        println("System ready! Transitioning to Menu...");
      }
    }

    // otherwise just get input
    else {
      println("\n> Arrived: " + inBuffer);
    }

    // so its not getting double input noise
    if (waitingNextTrash) return;
    if (!lastPressedPhysicalButton.equals("")) return;

    /////////////////
    ////  MENU   ////
    /////////////////

    if (gameState.equals("menu") &&
      (inBuffer.equals("amarelo")
      || inBuffer.equals("azul")
      || inBuffer.equals("verde")
      || inBuffer.equals("preto")
      || inBuffer.equals("vermelho")
      )) {

      if (!lastPressedPhysicalButton.equals("menu")) {
        lastPressedPhysicalButton = "menu";
        physicalButtonTime = millis();
        soundStart = true;
        playSound(start);
        println("Menu button pressed! Transitioning to Second...");
      }

      return;
    }

    /////////////////
    ////  SECOND ////
    /////////////////

    if (gameState.equals("second")) {

      if (inBuffer.equals("verde") && !lastPressedPhysicalButton.equals("howToPlay")) {
        lastPressedPhysicalButton = "howToPlay";
        physicalButtonTime = millis();
        click.play();
        println("How To Play button pressed! Transitioning to Instructions1...");

        return;
      }

      if (inBuffer.equals("preto") && !lastPressedPhysicalButton.equals("second")) {
        lastPressedPhysicalButton = "second";
        physicalButtonTime = millis();
        click.play();
        println("Continue button pressed! Switching to Third...");

        return;
      }
    }

    ///////////////////////
    //// INSTRUCTIONS1 ////
    ///////////////////////

    if (gameState.equals("instructions1")) {

      if (inBuffer.equals("verde") && !lastPressedPhysicalButton.equals("return0")) {
        lastPressedPhysicalButton = "return0";
        physicalButtonTime = millis();
        click.play();
        println("Return button pressed! Transitioning to Instructions2...");

        return;
      }

      if (inBuffer.equals("preto") && !lastPressedPhysicalButton.equals("instructions2")) {
        lastPressedPhysicalButton = "instructions2";
        physicalButtonTime = millis();
        click.play();
        println("Continue button pressed! Returning to Second...");

        return;
      }
    }

    ///////////////////////
    //// INSTRUCTIONS2 ////
    ///////////////////////

    if (gameState.equals("instructions2")) {

      if (inBuffer.equals("verde") && !lastPressedPhysicalButton.equals("return1")) {
        lastPressedPhysicalButton = "return1";
        physicalButtonTime = millis();
        click.play();
        println("Return button pressed! Returning to Instructions1...");

        return;
      }

      if (inBuffer.equals("preto") && !lastPressedPhysicalButton.equals("second")) {
        lastPressedPhysicalButton = "second";
        physicalButtonTime = millis();
        click.play();
        println("Continue button pressed! Returning to Second...");

        return;
      }
    }

    /////////////////
    ////  THIRD  ////
    /////////////////

    if (gameState.equals("third")) {

      if (inBuffer.equals("verde") && !lastPressedPhysicalButton.equals("normal")) {
        lastPressedPhysicalButton = "normal";
        physicalButtonTime = millis();
        click.play();
        println("Normal Game Mode button pressed! Transitioning to Playing...");

        return;
      }

      if (inBuffer.equals("preto") && !lastPressedPhysicalButton.equals("timed")) {
        lastPressedPhysicalButton = "timed";
        trashStartTime = millis(); // start timer
        physicalButtonTime = millis();
        click.play();
        soundStart = true;
        println("Timed Game Mode button pressed! Transitioning to Playing...");

        return;
      }
    }


    //////////////////////////
    ////                  ////
    ////   INTERACTIONS   ////
    ////                  ////
    //////////////////////////

    if (gameState.equals("playing")) {
      boolean isJoystick = inBuffer.contains("|");

      // is complex and input is joystick
      if (activeTrashType.equals("complex") && isJoystick) {
        if (inBuffer.equals("LEFT|RIGHT") && millis() - lastJoystickTime > joystickFeedbackDuration) {
          separateComplexTrash();
          lastJoystickTime = millis();
          trashStartTime = millis();
          correctChoice.play();
          println("| Result: Correct");
        }
      }

      // is complex but input is bin
      else if (activeTrashType.equals("complex") && !isJoystick) {
        ledValidity = 2;
        waitingNextTrash = false;
        if (gameMode.equals("normal")) lives--;
        if (gameMode.equals("timed")) {
          gameState = "lost";
          soundStart = true;
        }
        wrongChoice.play();
        println("| Result: Wrong");
      }

      // is simple/double and the input is joystick pos
      else if (!activeTrashType.equals("complex") && isJoystick && !inBuffer.equals("CENTER|CENTER")) {
        ledValidity = 2;
        waitingNextTrash = false;
        if (gameMode.equals("normal")) lives--;
        if (gameMode.equals("timed")) {
          gameState = "lost";
          soundStart = true;
        }
        wrongChoice.play();
        println("| Result: Wrong");
      }

      // is simple/double and input is bin
      else if (!activeTrashType.equals("complex") && !isJoystick && !inBuffer.equals("NONE")) {

        println("> Expected: " + simpleTrashArray.get(currentTrash).binColor);

        // if the colors match
        if (inBuffer.equals(simpleTrashArray.get(currentTrash).binColor)) {
          ledValidity = 1;
          waitingNextTrash = true;
          trashStartTime = millis(); // reset the timer
          correctChoice.play();
          println("| Result: Correct");
        } else {
          ledValidity = 2;
          waitingNextTrash = false;
          if (gameMode.equals("normal")) lives--;
          if (gameMode.equals("timed")) {
            gameState = "lost";
            soundStart = true;
          }
          
          wrongChoice.play();
          println("| Result: Wrong");
        }
        println();
        lastInteractionTime = millis();
      }

      if ((gameMode.equals("normal") && lives == 0) || (gameMode.equals("timed") && (millis() - trashStartTime >= trashTimeLimit))) {
        gameState = "lost";
        ledValidity = 3;
        myPort.write("LOST\n"); // force it cause of the return
        lastLedValidity = 3;
        soundStart = true;
        println("<< GAME OVER >>");
        return;
      }
    }

    ////////////////////////////
    ////  LOST OR FINISHED  ////
    ////////////////////////////


    if (gameState.equals("lost") || gameState.equals("finished")) {

      if (inBuffer.equals("verde")) {
        lastPressedPhysicalButton = "restart";
        physicalButtonTime = millis();
        
        click.play();
        soundStart = true;
        
        println("Restart button pressed! Restarting...");
      } else if (inBuffer.equals("preto")) {
        lastPressedPhysicalButton = "back";
        physicalButtonTime = millis();
        click.play();
        println("Return button pressed! Transitioning to Menu...");
      }

      return;
    }
  }

  /////////////////////////////
  ////                     ////
  ////      CHANGE LEDS    ////
  ////                     ////
  /////////////////////////////

  if (ledValidity != lastLedValidity) {
    if (ledValidity == 0) {
      myPort.write("NONE\n");
    } else if (ledValidity == 1) {
      myPort.write("GREEN\n");
    } else if (ledValidity == 2) {
      myPort.write("RED\n");
    } else if (ledValidity == 3) {
      myPort.write("LOST\n");
    } else if (ledValidity == 4) {
      myPort.write("RESET\n");
    } else if (ledValidity == 5) {
      myPort.write("FINISHED\n");
    }

    lastLedValidity = ledValidity;
  }
}
