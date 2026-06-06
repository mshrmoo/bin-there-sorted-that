fakeBin[] fakeBins;
int fakeBinW = 100;
int fakeBinH = 200;

Object[][] colors = {
  {"Blue", color(0, 0, 255)},
  {"Yellow", color(255, 255, 0)},
  {"Green", color(0, 255, 0)},
  {"Grey", color(100)},
  {"Red", color(255, 0, 0)}
};

class fakeBin {
  String name;
  color col;
  String colorName;

  fakeBin(String name, String colorName, color col) {
    this.name = name;
    this.colorName = colorName;
    this.col = col;
  }

  void displayInfo() {
    println(name + " - " + name);
  }
}

void createFakeBins() {
  fakeBins = new fakeBin[colors.length];

  for (int i = 0; i < colors.length; i++) {
    fakeBins[i] = new fakeBin(
      (String) colors[i][0] + " bin",
      (String) colors[i][0],
      (color) colors[i][1]
      );
  }
}

void drawFakeBins () {
  for (int i = 0; i < fakeBins.length; i++) {
    fill(fakeBins[i].col);

    float spacing = 20;
    float totalWidth = fakeBins.length * fakeBinW + (fakeBins.length - 1) * spacing;
    float startX = (width - totalWidth) / 2;
    float x = startX + i * (fakeBinW + spacing);
    rect(x + fakeBinW/2, (height/10)*7.5, fakeBinW, fakeBinH);
  }
}
