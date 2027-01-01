// A C program that uses the Apple Event Manager through the framework's own
// headers where there is no Apple SDK under them: the declarations compile,
// have the sizes the library reads, and name the functions it exports.
#include <AE/AE.h>
#include <stdio.h>
#include <string.h>

static int failures = 0;

static void check(int passed, const char *what) {
    if (passed) return;
    printf("FAIL %s\n", what);
    failures++;
}

int main(void) {
    // A descriptor is its type and a pointer, four bytes in.
    check(sizeof(AEDesc) == 4 + sizeof(void *), "AEDesc's size");
    check(sizeof(AEKeyDesc) == 8 + sizeof(void *), "AEKeyDesc's size");
    check(typeSInt32 == 'long' && typeAEList == 'list' && keyDirectObject == '----' && kAEOpenDocuments == 'odoc', "the constants");

    SInt32 number = 7, read = 0;
    AEDesc made = { typeNull, NULL };
    check(AECreateDesc(typeSInt32, &number, sizeof number, &made) == 0, "AECreateDesc");
    check(made.descriptorType == typeSInt32 && AEGetDescDataSize(&made) == 4, "the descriptor made");
    check(AEGetDescData(&made, &read, sizeof read) == 0 && read == 7, "AEGetDescData");

    AEDescList list = { typeNull, NULL };
    long count = 0;
    check(AECreateList(NULL, 0, false, &list) == 0, "AECreateList");
    check(AEPutPtr(&list, 0, typeSInt32, &number, sizeof number) == 0 && AEPutDesc(&list, 0, &made) == 0, "AEPutPtr and AEPutDesc");
    check(AECountItems(&list, &count) == 0 && count == 2, "AECountItems");
    AEKeyword keyword = 0;
    DescType type = 0;
    Size size = 0;
    read = 0;
    check(AEGetNthPtr(&list, 2, typeSInt32, &keyword, &type, &read, sizeof read, &size) == 0 && type == typeSInt32 && size == 4 && read == 7,
          "AEGetNthPtr");

    // The variadic builders, declared with their error record.
    AEDesc built = { typeNull, NULL };
    AEBuildError error = { 0, 0 };
    check(AEBuildDesc(&built, &error, "[long(@), long(@)]", (SInt32)1, (SInt32)2) == 0 && built.descriptorType == typeAEList, "AEBuildDesc");
    count = 0;
    check(AECountItems(&built, &count) == 0 && count == 2, "the list built");

    check(AEDisposeDesc(&built) == 0 && AEDisposeDesc(&list) == 0 && AEDisposeDesc(&made) == 0 && made.descriptorType == typeNull, "AEDisposeDesc");
    if (failures == 0) printf("AE headers: passed\n");
    return failures != 0;
}
