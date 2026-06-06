ArrayList<Trash> usedTrashArray;
ArrayList<SimpleTrash> simpleTrashArray;
ArrayList<Integer> validIndices;
ArrayList<ComplexTrash> complexTrashArray;
int maxImageDimension = 400;
int maxImageDimensionInactive = 200;


// ----- NORMAL -----//

class Trash {
  PImage img;
  String name;
}

class SimpleTrash extends Trash {
  String binColor;

  SimpleTrash(PImage img, String name, String binColor) {
    this.img = img;
    this.name = name;
    this.binColor = binColor;
  }

  void printInfo() {
    println(name + " - " + binColor + " bin");
  }
}


// ----- COMPLEX -----//

class ComplexTrash extends Trash {

  ComplexTrash(PImage img, String name) {
    this.img = img;
    this.name = name;
  }

  void printInfo() {
    println(name + " - Needs separation!");
  }
}



void createTrashArray() {
  usedTrashArray = new ArrayList<Trash>();
  simpleTrashArray = new ArrayList<SimpleTrash>();
  complexTrashArray = new ArrayList<ComplexTrash>();

  File folder = new File(dataPath("trash"));
  File[] files = folder.listFiles();

  for (File f : files) {
    String fileName = f.getName();

    if (fileName.endsWith(".png") || fileName.endsWith(".jpg") || fileName.endsWith(".jpeg")) {

      //remove extension
      String baseName = fileName.substring(0, fileName.lastIndexOf('.'));

      // split at =
      String[] parts = split(baseName, '=');

      String trashName = parts[0];
      String binColor = parts[1];

      //replace _ with a space
      trashName = trashName.replace("_", " ");

      PImage img = loadImage("trash/" + fileName);

      if (img == null) {
        println("WARNING: Failed to load image asset: " + fileName);
        continue; // skip so theres no weird stuff going on
      }

      if (binColor.equals("NO")) {
        complexTrashArray.add(new ComplexTrash(img, trashName));
      } else {
        simpleTrashArray.add(new SimpleTrash(img, trashName, binColor));
      }
    }
  }
}

void drawTrashArray(String active) {
  PImage image;

  // if there is separated complex trash
  if (active.equals("double")) {
    PImage image2;
    float w, h, w2, h2;

    // get their images
    image = simpleTrashArray.get(currentTrash).img;
    image2 = simpleTrashArray.get(queuedTrash).img;

    // this is just to make them kinda the same size
    if (image.width > image.height) {
      w = maxImageDimension;
      h = image.height * (w / image.width);
    } else {
      h = maxImageDimension;
      w = image.width * (h / image.height);
    }

    if (image2.width > image2.height) {
      w2 = maxImageDimensionInactive;
      h2 = image2.height * (w2 / image2.width);
    } else {
      h2 = maxImageDimensionInactive;
      w2 = image2.width * (h2 / image2.height);
    }

    // draw both
    image(image, (width/4)+50, height/2, w, h);
    image(image2, ((width/4)*3)-50, height/2, w2, h2);
  } else {

    float w, h;

    // fallback
    if (active.equals("simple") && currentTrash >= simpleTrashArray.size()) {
      println("!! Index out of range !!");
      return;
    }
    
    if (active.equals("complex") && currentTrash >= complexTrashArray.size()) {
      println("!! Index out of range !!");
      return;
    }

    // if its just one trash item (of whatever type) get its image
    if (active.equals("simple")) image = simpleTrashArray.get(currentTrash).img;
    else image = complexTrashArray.get(currentTrash).img;

    if (image.width > image.height) {
      w = maxImageDimension;
      h = image.height * (w / image.width);
    } else {
      h = maxImageDimension;
      w = image.width * (h / image.height);
    }

    // draw it
    image(image, width/2, height/2, w, h);
  }
}

void separateComplexTrash () {
  println("Separating complex trash...");

  String complexTrashName = complexTrashArray.get(currentTrash).name;
  // get the last character (the number)
  char target = complexTrashName.charAt(complexTrashName.length() - 1);
  ArrayList<Integer> found = new ArrayList<Integer>();

  // search for the corresponding numbers
  for (int i = 0; i < simpleTrashArray.size(); i++) {
    String simpleName = simpleTrashArray.get(i).name;

    if (simpleName.length() > 0) {
      char lastChar = simpleName.charAt(simpleName.length() - 1);

      if (Character.isDigit(lastChar) && lastChar == target) {
        found.add(i);
        println("..Found matching piece: " + simpleName);
      }
    }
  }

  // remove current one
  println("..Removed complex parent " + complexTrashArray.get(currentTrash).name);
  ComplexTrash c = complexTrashArray.remove(currentTrash);
  usedTrashArray.add(c);

  if (found.size() >= 2) {
    // always pick the smaller index first
    int a = found.get(0);
    int b = found.get(1);

    if (a < b) {
      currentTrash = a;
      queuedTrash = b;
    } else {
      currentTrash = b;
      queuedTrash = a;
    }

    activeTrashType = "double";
    println(">>> Complex trash separated!");
  } else {
    println("ERROR: Could not find 2 matching simple trash items for complex parent " + complexTrashName);
  }
}

void checkAvailableTrash() {
  println("\n> SIMPLE TRASH <");
  for (int i = 0; i < simpleTrashArray.size(); i++) {
    simpleTrashArray.get(i).printInfo();
  }

  println("\n> COMPLEX TRASH <");
  for (int i = 0; i < complexTrashArray.size(); i++) {
    complexTrashArray.get(i).printInfo();
  }
  println('\n');
}
