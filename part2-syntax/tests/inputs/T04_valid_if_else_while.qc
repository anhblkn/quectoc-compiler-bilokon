let a = 0;
while (a < 10) {
  if (a % 2 == 0) {
    print("even");
  } else {
    while (a != 5) { a = a + 1; }
    if (a >= 5) { print(a); }
  }
  a = a + 1;
}
