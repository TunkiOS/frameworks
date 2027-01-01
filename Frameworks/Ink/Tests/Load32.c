// Opens the 32-bit Linux Ink as a loader would, by its path, and calls Ink
// Services, which has no recognizer: the user writes nowhere, no phrase is
// in progress, and the calls that read an Ink text object answer empty.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>

typedef unsigned char Boolean;
typedef struct { float x, y, width, height; } HIRect;

static int failures = 0;
static void *library;

static void check(int passed, const char *what) {
    if (passed) return;
    printf("FAIL %s\n", what);
    failures++;
}

static void *find(const char *name) {
    void *found = dlsym(library, name);
    if (found == NULL) {
        printf("FAIL %s: not found\n", name);
        failures++;
    }
    return found;
}

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    library = dlopen(argv[1], RTLD_NOW);
    if (library == NULL) {
        printf("FAIL dlopen: %s\n", dlerror());
        return 1;
    }
    uint32_t (*userWritingMode)(void) = find("InkUserWritingMode");
    void (*setWritingMode)(uint32_t) = find("InkSetApplicationWritingMode"), (*setRecognitionMode)(uint32_t) = find("InkSetApplicationRecognitionMode");
    void (*setTerminationMode)(uint32_t, uint32_t) = find("InkSetPhraseTerminationMode");
    Boolean (*phraseInProgress)(void) = find("InkIsPhraseInProgress");
    void (*setDrawingMode)(uint32_t) = find("InkSetDrawingMode");
    void (*addStroke)(unsigned long, void *) = find("InkAddStrokeToCurrentPhrase");
    void (*terminatePhrase)(uint32_t) = find("InkTerminateCurrentPhrase");
    unsigned long (*alternatesCount)(void *) = find("InkTextAlternatesCount");
    void *(*createString)(void *, unsigned long) = find("InkTextCreateCFString");
    unsigned long (*insertAlternates)(void *, void *, uint16_t) = find("InkTextInsertAlternatesInMenu");
    uint32_t (*keyModifiers)(void *) = find("InkTextKeyModifiers");
    void *(*copy)(void *) = find("InkTextCopy");
    HIRect (*bounds)(void *) = find("InkTextBounds");
    void (*draw)(void *, void *, const HIRect *, uint32_t) = find("InkTextDraw");
    long (*flatten)(void *, void *, long) = find("InkTextFlatten");
    void *(*fromData)(const void *, long) = find("InkTextCreateFromCFData");
    if (failures) return 1;

    // The user writes nowhere, whatever the program then asks for.
    check(userWritingMode() == 'nowh', "InkUserWritingMode");
    setWritingMode('anya');
    setRecognitionMode(3);
    setTerminationMode(1, 0xFFFFFFFF);
    setDrawingMode(2);
    check(userWritingMode() == 'nowh' && phraseInProgress() == 0, "the modes, which change nothing");

    // A stroke starts no phrase.
    float points[12] = { 0 };
    addStroke(2, points);
    check(phraseInProgress() == 0, "InkAddStrokeToCurrentPhrase");
    terminatePhrase(2);
    check(phraseInProgress() == 0, "InkTerminateCurrentPhrase");

    // There is no Ink text object: any address given as one reads as empty.
    int thing = 0;
    check(alternatesCount(&thing) == 0 && alternatesCount(NULL) == 0 && createString(&thing, 0) == NULL, "an Ink text's interpretations");
    check(insertAlternates(&thing, &thing, 1) == 0 && keyModifiers(&thing) == 0 && copy(&thing) == NULL, "an Ink text's menu items, modifiers and copy");
    HIRect box = bounds(&thing), frame = { 1, 2, 3, 4 };
    check(box.x == 0 && box.y == 0 && box.width == 0 && box.height == 0, "InkTextBounds");
    draw(&thing, &thing, &frame, 0);
    check(frame.x == 1 && frame.height == 4, "InkTextDraw");
    check(flatten(&thing, &thing, 0) == 0 && flatten(NULL, &thing, 0) == 0 && fromData(&thing, 0) == NULL, "flattening an Ink text");

    if (failures) return 1;
    printf("Ink: Ink Services passed\n");
    return 0;
}
