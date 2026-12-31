/* Same word-store pattern with a different extent and a nonzero near miss. */
typedef unsigned U;
U blanks(U *words) {
    for (U j=0; j<256; ++j) words[j]=0;
    return words[255];
}
U ones(U *words) {
    for (U j=0; j<256; ++j) words[j]=1;
    return words[255];
}
