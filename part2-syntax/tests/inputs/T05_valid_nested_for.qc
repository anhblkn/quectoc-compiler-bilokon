int i;
int j;
for (i = 0; i < 3; i = i + 1) {
  for (j = i * 2; j + 1 <= 10 - i; j = j + 2) {
    if (j == i) { print(j); }
  }
}
