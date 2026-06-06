class Bin {

  int pin;
  String color;

  int ambient;                // baseline light from startup
  int photo;                  // confirmed reading
  int current;                // iteration reading
  int last;                   // last iteration reading
  int diff;                   // between confirmed and ambient
  int maxActiveDiff;          // max light amount while open

  int threshold = 0;          // how much light needs to be sensed
  int tolerance = 15;         // how much change in the amount of light counts as movement
  long debounceDelay = 500;   // debounce of the bins doors
  long lastDebounceTime;
  int doorState;              // bin open or bin closed

  int readLight() {

    /* we doing:
    0 -> less light
    1023 -> more light
    */

    int raw = analogRead(pin);
    if (color == "amarelo") return constrain(map(raw, 0, 1023, 1023, 0), 0, 1023); // cause she funky
    else return map(raw, 0, 1023, 1023, 0);
  }

public:

  Bin(int p, String c) {
    pin = p;
    pinMode(pin, INPUT);

    color = c;
  }

  void startup() {
    ambient = readLight();

    if (color == "amarelo") {
      threshold = 5;
      tolerance = 5;
    } else {
      threshold = map(ambient, 0, 1023, 50, 200);
      tolerance = 18;
    }

    photo = ambient;
    last = ambient;

    lastDebounceTime = 0;
    doorState = LOW;
  }

  void checkInteraction() {
    current = readLight();

    // ----- CLOSED BIN ----- //

    if (doorState == 0) {
      // if difference is enough to count as movement
      if (abs(current - last) > tolerance) {
        lastDebounceTime = millis();
      }

      if (color == "vermelho") debounceDelay = 500; // she funky too
      else debounceDelay = 100;

      // if enough time passed to count as opening
      if ((millis() - lastDebounceTime) > debounceDelay) {
        photo = current;
      }

      diff = max(0, photo - ambient);

      // to make sure the door is open >enough<
      if (diff > threshold) {
        doorState = 1;
        photo = current;
      }
    }

    // ----- OPEN BIN ----- //

    else if (doorState == 1) {
      // save highest light
      if (current > photo) {
        photo = current;
      }

      diff = max(0, current - ambient);
      int peakDiff = max(0, photo - ambient);

      if (color == "amarelo") {
        if (diff <= 1) doorState = 2;
      } else if (color == "azul") {
        if (diff < (peakDiff * 4 / 5)) doorState = 2; // so its faster
      } else {
        if (diff < (peakDiff / 2)) doorState = 2;
      }
    }

    // ----- CLOSING BIN ----- //

    else if (doorState == 2) {
      diff = max(0, current - ambient);

      // force it to stay closed until the light drops back below baseline
      if (diff <= threshold) {
        doorState = 0;
        photo = current;
      }
    }

    last = current;
  }

  int getDoorState() { return doorState; }
  int getDiff() { return diff; }
  String getColor() { return color; }
  int getRaw() { return current; }
  int getPhoto() { return photo; }
  int getAmbient() { return ambient; }
  int getThreshold() { return threshold;}
};


// ------- LEDs ------- //
const int pinLedRed = 2;
const int pinLedGreen = 3;
const int pinLedBlue = 24;

const int pinLedRed1 = 4;
const int pinLedGreen1 = 5;
const int pinLedBlue1 = 26;

const int pinLedRed2 = 6;
const int pinLedGreen2 = 7;
const int pinLedBlue2 = 28;

const int pinLedRed3 = 8;
const int pinLedGreen3 = 9;
const int pinLedBlue3 = 30;

const int pinLedRed4 = 10;
const int pinLedGreen4 = 11;
const int pinLedBlue4 = 32;

const int pinLedRed5 = 12;
const int pinLedGreen5 = 13;
const int pinLedBlue5 = 34;

String receivedLED = "";  // what processing sends arduino

struct Color {
  byte r;
  byte g;
  byte b;
};

Color palette[] = {
  { 255, 0, 255 },    // pink
  { 170, 210, 255 },  // light blue
  { 255, 255, 255 },  // white
  { 80, 220, 0 },     // green
  { 0, 100, 0 }       // dark green
};

const int PALETTE_SIZE = sizeof(palette) / sizeof(palette[0]);
int currentFlowerState = LOW;
long lastPartyTime = 0;

// ------- LDRs ------- //

const int pinPhotoYellow = A0;
const int pinPhotoGreen = A1;
const int pinPhotoBlue = A2;
const int pinPhotoBlack = A3;
const int pinPhotoRed = A4;

Bin bins[] = {
  Bin(pinPhotoYellow, "amarelo"),
  Bin(pinPhotoGreen, "verde"),
  Bin(pinPhotoBlue, "azul"),
  Bin(pinPhotoBlack, "preto"),
  Bin(pinPhotoRed, "vermelho")
};

int openDoors = 0;
String selectedBin = "";          // confirmed bin
String lastSentJoystickPos = "";  // last confirmed bin


// ------- Joysticks ------- //

#define JoyL_X A5
#define JoyL_Y A6
#define JoyR_X A8
#define JoyR_Y A9

long lastTime = 0;
String lastSent = "";

int minX_L = 1023, maxX_L = 0;
int minY_L = 1023, maxY_L = 0;
int minX_R = 1023, maxX_R = 0;
int minY_R = 1023, maxY_R = 0;

int centerX_L, centerY_L, centerX_R, centerY_R;
int deadzone = 80;


void setup() {
  Serial.begin(9600);
  pinMode(pinLedRed, OUTPUT);
  pinMode(pinLedRed1, OUTPUT);
  pinMode(pinLedRed2, OUTPUT);
  pinMode(pinLedRed3, OUTPUT);
  pinMode(pinLedRed4, OUTPUT);
  pinMode(pinLedRed5, OUTPUT);

  pinMode(pinLedGreen, OUTPUT);
  pinMode(pinLedGreen1, OUTPUT);
  pinMode(pinLedGreen2, OUTPUT);
  pinMode(pinLedGreen3, OUTPUT);
  pinMode(pinLedGreen4, OUTPUT);
  pinMode(pinLedGreen5, OUTPUT);

  pinMode(pinLedBlue, OUTPUT);
  pinMode(pinLedBlue1, OUTPUT);
  pinMode(pinLedBlue2, OUTPUT);
  pinMode(pinLedBlue3, OUTPUT);
  pinMode(pinLedBlue4, OUTPUT);
  pinMode(pinLedBlue5, OUTPUT);


  // wait here forever until processing says it is ready
  while (true) {
    if (Serial.available() > 0) {
      String msg = Serial.readStringUntil('\n');
      if (msg == "START") {
        break;
      }
    }
  }

  Serial.println();
  Serial.println();

  // start the ldrs and joysticks
  Serial.println("Mapping LDRs...");
  for (Bin &bin : bins) {
    bin.startup();
  }
  Serial.println("Mapping complete.\n");

  lastTime = millis();
  Serial.println("Joysticks calibration starting...");
  while ((millis() - lastTime) < 5000) {
    int L1 = analogRead(JoyL_X);
    int R1 = analogRead(JoyL_Y);
    if (L1 > maxX_L) maxX_L = L1;
    if (L1 < minX_L) minX_L = L1;
    if (R1 > maxY_L) maxY_L = R1;
    if (R1 < minY_L) minY_L = R1;

    int L2 = analogRead(JoyR_X);
    int R2 = analogRead(JoyR_Y);
    if (L2 > maxX_R) maxX_R = L2;
    if (L2 < minX_R) minX_R = L2;
    if (R2 > maxY_R) maxY_R = R2;
    if (R2 < minY_R) minY_R = R2;
  }

  Serial.println("Calibration complete.\n");

  centerX_L = (minX_L + maxX_L) / 2;
  centerY_L = (minY_L + maxY_L) / 2;

  centerX_R = (minX_R + maxX_R) / 2;
  centerY_R = (minY_R + maxY_R) / 2;

  currentFlowerState = 4;
  setAnalogColor();
}

void loop() {

  selectedBin = "";
  openDoors = 0;

  // check how many doors are considered open
  for (Bin &bin : bins) {
    bin.checkInteraction();
    if (bin.getDoorState() == HIGH) openDoors++;
  }

  // if its only one get its name/color
  if (openDoors == 1) {
    for (Bin &bin : bins) {
      if (bin.getDoorState() == HIGH) {
        selectedBin = bin.getColor();
      }
    }
  }

  if (openDoors > 1) selectedBin = "ERROR";
  if (openDoors < 1) selectedBin = "NONE";

  if (Serial.available() > 0) {
    receivedLED = Serial.readStringUntil('\n');
    receivedLED.trim();

    if (receivedLED.length() > 0) {
      if (receivedLED.equalsIgnoreCase("RED")) {
        // move up in the array
        currentFlowerState++;
        setAnalogColor();
      } else if (receivedLED.equalsIgnoreCase("GREEN")) {
        // move down in the array
        currentFlowerState--;
        setAnalogColor();
      } else if (receivedLED.equalsIgnoreCase("RESET")) {
        resetAnalogColor();
      }
    }
  }

  if (receivedLED.equalsIgnoreCase("LOST")) {
    setAnalogColorLost();
  } else if (receivedLED.equalsIgnoreCase("FINISHED")) {
    setAnalogColorFinished();
  }

  // this is to make sure arduino isnt flooding the serial monitor
  if (selectedBin != lastSent) {
    Serial.println(selectedBin);
    lastSent = selectedBin;
  }

  // >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> COMMENT BEFORE PLAYING ON PROCESSING
  /*
  for (int i = 2; i < 3; i++) {
    Serial.print("Bin ");
    Serial.print(i);

    Serial.print(" | Selected: ");
    Serial.print(selectedBin);

    Serial.print(" | Ambient: ");
    Serial.print(bins[i].getAmbient());

    Serial.print(" | Current: ");
    Serial.print(bins[i].getRaw());

    Serial.print(" | Photo: ");
    Serial.print(bins[i].getPhoto());

    Serial.print(" | Threshold: ");
    Serial.print(bins[i].getThreshold());

    Serial.print(" | Diff: ");
    Serial.println(bins[i].getDiff());
  }
*/

  /*
  Serial.print("amarelo ");
  Serial.print(bins[0].getDiff());
  Serial.print(" | ");
  Serial.print("verde ");
  Serial.print(bins[1].getDiff());
  Serial.print(" | ");
  Serial.print("azul ");
  Serial.print(bins[2].getDiff());
  Serial.print(" | ");
  Serial.print("preto ");
  Serial.print(bins[3].getDiff());
  Serial.print(" | ");
  Serial.print("vermelho ");
  Serial.println(bins[4].getDiff());
*/

  if (millis() - lastTime > 500) {
    lastTime = millis();

    int jLx = analogRead(JoyL_X);
    int jLy = analogRead(JoyL_Y);

    int jRx = analogRead(JoyR_X);
    int jRy = analogRead(JoyR_Y);



    // ---- LEFT joystick ---- //

    String leftDir = "CENTER";

    if (jLx < centerX_L - deadzone) {
      leftDir = "UP";
    } else if (jLx > centerX_L + deadzone) {
      leftDir = "DOWN";
    } else if (jLy < centerY_L - deadzone) {
      leftDir = "LEFT";
    } else if (jLy > centerY_L + deadzone) {
      leftDir = "RIGHT";
    } else {
      leftDir = "CENTER";
    }

    // ---- RIGHT joystick ---- //

    String rightDir = "CENTER";

    if (jRx < centerX_R - deadzone) {
      rightDir = "UP";
    } else if (jRx > centerX_R + deadzone) {
      rightDir = "DOWN";
    } else if (jRy < centerY_R - deadzone) {
      rightDir = "LEFT";
    } else if (jRy > centerY_R + deadzone) {
      rightDir = "RIGHT";
    } else {
      rightDir = "CENTER";
    }

    // ---- SEND ONLY IF CHANGED ---- //
    
    String output = leftDir + "|" + rightDir;

    if (output != lastSentJoystickPos) {
      Serial.println(output);
      lastSentJoystickPos = output;
    }
  }
}

void setAnalogColor() {

  if (currentFlowerState < 0) currentFlowerState = 0;
  if (currentFlowerState >= PALETTE_SIZE) currentFlowerState = PALETTE_SIZE - 1;

  // safety check
  if (currentFlowerState >= 0 && currentFlowerState < PALETTE_SIZE) {

    analogWrite(pinLedRed, palette[currentFlowerState].r);
    analogWrite(pinLedRed1, palette[currentFlowerState].r);
    analogWrite(pinLedRed2, palette[currentFlowerState].r);
    analogWrite(pinLedRed3, palette[currentFlowerState].r);
    analogWrite(pinLedRed4, palette[currentFlowerState].r);
    analogWrite(pinLedRed5, palette[currentFlowerState].r);

    analogWrite(pinLedGreen, palette[currentFlowerState].g);
    analogWrite(pinLedGreen1, palette[currentFlowerState].g);
    analogWrite(pinLedGreen2, palette[currentFlowerState].g);
    analogWrite(pinLedGreen3, palette[currentFlowerState].g);
    analogWrite(pinLedGreen4, palette[currentFlowerState].g);
    analogWrite(pinLedGreen5, palette[currentFlowerState].g);

    analogWrite(pinLedBlue, palette[currentFlowerState].b);
    analogWrite(pinLedBlue1, palette[currentFlowerState].b);
    analogWrite(pinLedBlue2, palette[currentFlowerState].b);
    analogWrite(pinLedBlue3, palette[currentFlowerState].b);
    analogWrite(pinLedBlue4, palette[currentFlowerState].b);
    analogWrite(pinLedBlue5, palette[currentFlowerState].b);
  }
}

void setAnalogColorLost() {
  analogWrite(pinLedRed, 255);
  analogWrite(pinLedRed1, 255);
  analogWrite(pinLedRed2, 255);
  analogWrite(pinLedRed3, 255);
  analogWrite(pinLedRed4, 255);
  analogWrite(pinLedRed5, 255);

  analogWrite(pinLedGreen, 0);
  analogWrite(pinLedGreen1, 0);
  analogWrite(pinLedGreen2, 0);
  analogWrite(pinLedGreen3, 0);
  analogWrite(pinLedGreen4, 0);
  analogWrite(pinLedGreen5, 0);

  analogWrite(pinLedBlue, 0);
  analogWrite(pinLedBlue1, 0);
  analogWrite(pinLedBlue2, 0);
  analogWrite(pinLedBlue3, 0);
  analogWrite(pinLedBlue4, 0);
  analogWrite(pinLedBlue5, 0);
}

void resetAnalogColor() {
  currentFlowerState = PALETTE_SIZE - 1;

  analogWrite(pinLedRed, palette[currentFlowerState].r);
  analogWrite(pinLedRed1, palette[currentFlowerState].r);
  analogWrite(pinLedRed2, palette[currentFlowerState].r);
  analogWrite(pinLedRed3, palette[currentFlowerState].r);
  analogWrite(pinLedRed4, palette[currentFlowerState].r);
  analogWrite(pinLedRed5, palette[currentFlowerState].r);

  analogWrite(pinLedGreen, palette[currentFlowerState].g);
  analogWrite(pinLedGreen1, palette[currentFlowerState].g);
  analogWrite(pinLedGreen2, palette[currentFlowerState].g);
  analogWrite(pinLedGreen3, palette[currentFlowerState].g);
  analogWrite(pinLedGreen4, palette[currentFlowerState].g);
  analogWrite(pinLedGreen5, palette[currentFlowerState].g);

  analogWrite(pinLedBlue, palette[currentFlowerState].b);
  analogWrite(pinLedBlue1, palette[currentFlowerState].b);
  analogWrite(pinLedBlue2, palette[currentFlowerState].b);
  analogWrite(pinLedBlue3, palette[currentFlowerState].b);
  analogWrite(pinLedBlue4, palette[currentFlowerState].b);
  analogWrite(pinLedBlue5, palette[currentFlowerState].b);
}

void setAnalogColorFinished() {
  // check if 1 sec passed
  if (millis() - lastPartyTime >= 1000) {
    lastPartyTime = millis(); // Reset the timer

    int redPins[]   = {pinLedRed, pinLedRed1, pinLedRed2, pinLedRed3, pinLedRed4, pinLedRed5};
    int greenPins[] = {pinLedGreen, pinLedGreen1, pinLedGreen2, pinLedGreen3, pinLedGreen4, pinLedGreen5};
    int bluePins[]  = {pinLedBlue, pinLedBlue1, pinLedBlue2, pinLedBlue3, pinLedBlue4, pinLedBlue5};

    for (int i = 0; i < 6; i++) {
      // pick a random index
      int randomIndex = random(0, PALETTE_SIZE); 
      
      // apply the random color to the current LED group
      analogWrite(redPins[i],   palette[randomIndex].r);
      analogWrite(greenPins[i], palette[randomIndex].g);
      analogWrite(bluePins[i],  palette[randomIndex].b);
    }
  }
}