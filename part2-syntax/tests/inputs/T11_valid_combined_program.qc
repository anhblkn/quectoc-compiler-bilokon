// QuectoC combined regression program
let limit = 0x10;
int i = 0;
int total;
total = 0;
while (i < limit) {
    if (i % 2 == 0) {
        total = total + i * 2;
        print("even: // not a comment");
    } else {
        print("odd \ /* nor this */");
    }
    i = i + 1;
}
for (i = 0; i <= 0XfF; i = i + 1) { /* loop */
    if (i >= -1) { total = total - (i + 1) / 2; }
}
print(total);
print("done\n");
