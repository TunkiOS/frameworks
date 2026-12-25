// Tests of AE through its public interface. Everything here stays in memory and in this process: no event goes
// to another program. Nearly all of it holds for the system's framework too: compiled with SYSTEM defined, the
// program tests that, and leaves out what the system stops the program for and what is a choice of this
// implementation. What was observed is of macOS 27.0.
#import <Foundation/Foundation.h>
#ifdef SYSTEM
#import <CoreServices/CoreServices.h>
#else
#import <AE/AE.h>
#endif
#include <dlfcn.h>
#include <unistd.h>

static int checks, failures;
#define CHECK(condition) \
    do { \
        checks++; \
        if (!(condition)) failures++, fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
    } while (0)

static AEDesc Long(SInt32 value) {
    AEDesc desc;
    AECreateDesc(typeSInt32, &value, sizeof value, &desc);
    return desc;
}

static AEDesc Text(const char *text) {
    AEDesc desc;
    AECreateDesc(typeChar, text, (Size)strlen(text), &desc);
    return desc;
}

/// A descriptor's data as an object, for comparing.
static NSData *Data(const AEDesc *desc) {
    NSMutableData *data = [NSMutableData dataWithLength:(NSUInteger)AEGetDescDataSize(desc)];
    AEGetDescData(desc, data.mutableBytes, (Size)data.length);
    return data;
}

/// A descriptor as text, or nothing where the Memory Manager is not loaded to hold the text.
static NSString *Printed(const AEDesc *desc) {
    Handle (*newHandle)(Size) = dlsym(RTLD_DEFAULT, "NewHandle");
    Size (*handleSize)(Handle) = dlsym(RTLD_DEFAULT, "GetHandleSize");
    void (*disposeHandle)(Handle) = dlsym(RTLD_DEFAULT, "DisposeHandle");
    if (!newHandle || !handleSize || !disposeHandle) return nil;
    Handle handle = NULL;
    if (AEPrintDescToHandle(desc, &handle) != noErr || !handle) return nil;
    // The text ends with a zero byte, which the handle's size counts.
    Size size = handleSize(handle);
    NSString *text = size > 0 && (*handle)[size - 1] == 0 ? [[NSString alloc] initWithBytes:*handle length:(NSUInteger)size - 1 encoding:NSUTF8StringEncoding] : nil;
    disposeHandle(handle);
    return text;
}

/// Checks what a descriptor prints as, where printing is possible.
#define CHECK_PRINTS(desc, expected) \
    do { \
        NSString *printed = Printed(desc); \
        if (printed) CHECK([printed isEqual:expected]); \
    } while (0)

static AEDesc Built(const char *text) {
    AEDesc desc;
    AEBuildError error;
    if (AEBuildDesc(&desc, &error, text) != noErr) AEInitializeDesc(&desc);
    return desc;
}

static void TestDescriptors(void) {
    CHECK(sizeof(AEDesc) == 12 && offsetof(AEDesc, dataHandle) == 4);
    CHECK(sizeof(AEKeyDesc) == 16 && sizeof(AEBuildError) == 8);

    AEDesc null;
    memset(&null, 0xFF, sizeof null);
    AEInitializeDesc(&null);
    CHECK(null.descriptorType == typeNull && null.dataHandle == NULL);
    CHECK(AEGetDescDataSize(&null) == 0);
    CHECK(AEDisposeDesc(&null) == noErr && AEDisposeDesc(&null) == noErr);

    AEDesc desc = Long(42);
    CHECK(desc.descriptorType == typeSInt32 && desc.dataHandle != NULL);
    CHECK(AEGetDescDataSize(&desc) == 4);
    SInt32 value = 0;
    CHECK(AEGetDescData(&desc, &value, sizeof value) == noErr && value == 42);
    UInt8 two[2] = {0, 0};
    CHECK(AEGetDescData(&desc, two, 2) == noErr && two[0] == 42);
    UInt8 part[2] = {9, 9};
    CHECK(AEGetDescDataRange(&desc, part, 1, 2) == noErr && part[0] == 0);
    CHECK(AEGetDescDataRange(&desc, part, -1, 2) == errAEBufferTooSmall);
    CHECK(!AECheckIsRecord(&desc));

    AEDesc copy;
    CHECK(AEDuplicateDesc(&desc, &copy) == noErr);
    CHECK(copy.descriptorType == typeSInt32 && copy.dataHandle != desc.dataHandle);
    Boolean same = false;
    CHECK(AECompareDesc(&desc, &copy, &same) == noErr && same);
    SInt16 small = 42;
    AEDesc shortDesc;
    AECreateDesc(typeSInt16, &small, sizeof small, &shortDesc);
    CHECK(AECompareDesc(&desc, &shortDesc, &same) == noErr && !same);

    CHECK(AEReplaceDescData(typeChar, "abc", 3, &copy) == noErr);
    CHECK(copy.descriptorType == typeChar && [Data(&copy) isEqual:[NSData dataWithBytes:"abc" length:3]]);
    CHECK(AEDisposeDesc(&copy) == noErr);
    CHECK(copy.descriptorType == typeNull && copy.dataHandle == NULL);

    AEDesc failed;
    CHECK(AECreateDesc(typeChar, NULL, 4, &failed) == paramErr);
    AEDesc empty;
    CHECK(AECreateDesc(typeChar, NULL, 0, &empty) == noErr && AEGetDescDataSize(&empty) == 0);
    AEDisposeDesc(&empty);
    AEDisposeDesc(&shortDesc);
    AEDisposeDesc(&desc);
}

static int disposals;
static void DisposeExternal(const void *data, Size length, SRefCon context) {
    (void)data, (void)length, (void)context;
    disposals++;
}

static void TestExternalData(void) {
    static const char bytes[4] = {'a', 'b', 'c', 'd'};
    AEDesc desc;
    disposals = 0;
    CHECK(AECreateDescFromExternalPtr(typeChar, bytes, 4, DisposeExternal, NULL, &desc) == noErr);
    // The bytes are let go of inside the call, and not again with the descriptor.
    CHECK(disposals == 1);
    CHECK([Data(&desc) isEqual:[NSData dataWithBytes:bytes length:4]]);
    AEDisposeDesc(&desc);
    CHECK(disposals == 1);
}

static void TestLists(void) {
    AEDescList list;
    CHECK(AECreateList(NULL, 0, false, &list) == noErr);
    CHECK(list.descriptorType == typeAEList && !AECheckIsRecord(&list));
    long count = -1;
    CHECK(AECountItems(&list, &count) == noErr && count == 0);
    CHECK(AEGetDescDataSize(&list) == 40);

    SInt32 number = 1;
    CHECK(AEPutPtr(&list, 0, typeSInt32, &number, sizeof number) == noErr);
    number = 2;
    CHECK(AEPutPtr(&list, 2, typeSInt32, &number, sizeof number) == noErr);
    AEDesc text = Text("three");
    CHECK(AEPutDesc(&list, 0, &text) == noErr);
    CHECK(AECountItems(&list, &count) == noErr && count == 3);
    number = 20;
    CHECK(AEPutPtr(&list, 2, typeSInt32, &number, sizeof number) == noErr);
    CHECK(AECountItems(&list, &count) == noErr && count == 3);
    CHECK_PRINTS(&list, @"[ 1, 20, \"three\" ]");

    AEKeyword keyword = 1;
    DescType type = 0;
    Size size = 0;
    SInt32 read = 0;
    CHECK(AEGetNthPtr(&list, 2, typeSInt32, &keyword, &type, &read, sizeof read, &size) == noErr);
    CHECK(read == 20 && type == typeSInt32 && size == 4);
    CHECK(AEGetNthPtr(&list, 0, typeSInt32, &keyword, &type, &read, sizeof read, &size) == errAEDescNotFound);
    CHECK(AEGetNthPtr(&list, 4, typeSInt32, &keyword, &type, &read, sizeof read, &size) == errAEDescNotFound);
    // An item is converted to the type asked for.
    char digits[8] = {0};
    CHECK(AEGetNthPtr(&list, 2, typeChar, &keyword, &type, digits, sizeof digits, &size) == noErr);
    CHECK(type == typeChar && size == 2 && !strcmp(digits, "20"));
    CHECK(AEGetNthPtr(&list, 3, typeSInt32, &keyword, &type, &read, sizeof read, &size) == errAECoercionFail);

    AEDesc item;
    CHECK(AEGetNthDesc(&list, 3, typeWildCard, &keyword, &item) == noErr && item.descriptorType == typeChar);
    AEDisposeDesc(&item);
    CHECK(AESizeOfNthItem(&list, 3, &type, &size) == noErr && type == typeChar && size == 5);

    CHECK(AEDeleteItem(&list, 0) == paramErr);
    CHECK(AEDeleteItem(&list, 9) == errAEDescNotFound);
    CHECK(AEDeleteItem(&list, 1) == noErr);
    CHECK(AECountItems(&list, &count) == noErr && count == 2);
    CHECK(AEGetNthPtr(&list, 1, typeSInt32, &keyword, &type, &read, sizeof read, &size) == noErr && read == 20);

    // A list has no keywords, and data has no items.
    CHECK(AEPutParamPtr(&list, 'aaaa', typeSInt32, &number, sizeof number) == errAENotAEDesc);
    CHECK(AEGetParamDesc(&list, 'aaaa', typeWildCard, &item) == errAENotAEDesc);
    AEDesc data = Long(1);
    CHECK(AECountItems(&data, &count) == errAEWrongDataType);
    CHECK(AEGetNthDesc(&data, 1, typeWildCard, &keyword, &item) == errAEWrongDataType);
    AEDisposeDesc(&data);

    // A copy of the structure shares the list.
    AEDescList alias = list;
    CHECK(AEPutPtr(&alias, 0, typeSInt32, &number, sizeof number) == noErr);
    CHECK(AECountItems(&list, &count) == noErr && count == 3);

    AEDisposeDesc(&text);
    AEDisposeDesc(&list);
}

static void TestRecords(void) {
    AERecord record;
    CHECK(AECreateList(NULL, 0, true, &record) == noErr);
    CHECK(record.descriptorType == typeAERecord && AECheckIsRecord(&record));
    SInt32 number = 1;
    CHECK(AEPutParamPtr(&record, 'aaaa', typeSInt32, &number, sizeof number) == noErr);
    AEDesc text = Text("b");
    CHECK(AEPutParamDesc(&record, 'bbbb', &text) == noErr);
    number = 5;
    CHECK(AEPutParamPtr(&record, 'aaaa', typeSInt32, &number, sizeof number) == noErr);
    long count = 0;
    CHECK(AECountItems(&record, &count) == noErr && count == 2);
    CHECK_PRINTS(&record, @"{ 'aaaa':5, 'bbbb':\"b\" }");

    DescType type = 0;
    Size size = 0;
    SInt32 read = 0;
    CHECK(AEGetParamPtr(&record, 'aaaa', typeSInt32, &type, &read, sizeof read, &size) == noErr && read == 5);
    CHECK(AEGetParamPtr(&record, 'zzzz', typeSInt32, &type, &read, sizeof read, &size) == errAEDescNotFound);
    CHECK(AESizeOfParam(&record, 'bbbb', &type, &size) == noErr && type == typeChar && size == 1);
    AEKeyword keyword = 0;
    AEDesc item;
    CHECK(AEGetNthDesc(&record, 2, typeWildCard, &keyword, &item) == noErr && keyword == 'bbbb');
    AEDisposeDesc(&item);
    CHECK(AEPutPtr(&record, 0, typeSInt32, &number, sizeof number) == errAEWrongDataType);

    CHECK(AEDeleteParam(&record, 'zzzz') == errAEDescNotFound);
    CHECK(AEDeleteParam(&record, 'aaaa') == noErr);
    CHECK(AECountItems(&record, &count) == noErr && count == 1);

    // A record of another type is still a record.
    AEDesc typed;
    CHECK(AECoerceDesc(&record, 'abcd', &typed) == noErr);
    CHECK(typed.descriptorType == 'abcd' && AECheckIsRecord(&typed));
    CHECK_PRINTS(&typed, @"'abcd'{ 'bbbb':\"b\" }");
    AEDisposeDesc(&typed);
    AEDisposeDesc(&text);
    AEDisposeDesc(&record);
}

static void TestArrays(void) {
    AEDescList list;
    AECreateList(NULL, 0, false, &list);
    SInt32 numbers[3] = {7, 8, 9};
    CHECK(AEPutArray(&list, kAEDataArray, (const AEArrayData *)numbers, typeSInt32, sizeof(SInt32), 3) == noErr);
    long count = 0;
    CHECK(AECountItems(&list, &count) == noErr && count == 3);
    CHECK_PRINTS(&list, @"[ 7, 8, 9 ]");
    AEDisposeDesc(&list);

    AECreateList(NULL, 0, false, &list);
    AEDesc descs[2] = {Long(1), Text("x")};
    CHECK(AEPutArray(&list, kAEDescArray, (const AEArrayData *)descs, 0, 0, 2) == noErr);
    CHECK_PRINTS(&list, @"[ 1, \"x\" ]");
#ifndef SYSTEM
    // What the documentation says of reading a list back into an array. The system answered a parameter error.
    AEDesc back[2];
    DescType type = 0;
    Size size = 0;
    CHECK(AEGetArray(&list, kAEDescArray, (AEArrayDataPointer)back, sizeof back, &type, &size, &count) == noErr);
    CHECK(count == 2 && back[0].descriptorType == typeSInt32 && back[1].descriptorType == typeChar);
    AEDisposeDesc(&back[0]);
    AEDisposeDesc(&back[1]);
#endif
    AEDisposeDesc(&descs[0]);
    AEDisposeDesc(&descs[1]);
    AEDisposeDesc(&list);
}

static OSErr Coerced(DescType from, const void *data, Size size, DescType to, AEDesc *result) {
    return AECoercePtr(from, data, size, to, result);
}

static void TestCoercions(void) {
    AEDesc result;
    SInt32 number = 42;
    CHECK(Coerced(typeSInt32, &number, 4, typeChar, &result) == noErr && [Data(&result) isEqual:[@"42" dataUsingEncoding:NSASCIIStringEncoding]]);
    AEDisposeDesc(&result);
    CHECK(Coerced(typeSInt32, &number, 4, typeSInt16, &result) == noErr && AEGetDescDataSize(&result) == 2);
    AEDisposeDesc(&result);
    CHECK(Coerced(typeSInt32, &number, 4, typeIEEE64BitFloatingPoint, &result) == noErr);
    double real = 0;
    AEGetDescData(&result, &real, sizeof real);
    CHECK(real == 42);
    AEDisposeDesc(&result);
    // Only 0 and 1 are truth values.
    CHECK(Coerced(typeSInt32, &number, 4, typeBoolean, &result) == errAECoercionFail);
    CHECK(result.descriptorType == typeNull && result.dataHandle == NULL);
    number = 1;
    CHECK(Coerced(typeSInt32, &number, 4, typeBoolean, &result) == noErr && AEGetDescDataSize(&result) == 1);
    AEDisposeDesc(&result);

    // Text to a number rounds halves to the even number, and takes no space around the digits.
    SInt32 read = 0;
    CHECK(Coerced(typeChar, "2.5", 3, typeSInt32, &result) == noErr);
    AEGetDescData(&result, &read, 4);
    CHECK(read == 2);
    AEDisposeDesc(&result);
    CHECK(Coerced(typeChar, "3.5", 3, typeSInt32, &result) == noErr);
    AEGetDescData(&result, &read, 4);
    CHECK(read == 4);
    AEDisposeDesc(&result);
    CHECK(Coerced(typeChar, " 7 ", 3, typeSInt32, &result) == errAECoercionFail);
    CHECK(Coerced(typeChar, "seven", 5, typeSInt32, &result) == errAECoercionFail);
    read = 9;
    CHECK(Coerced(typeChar, "", 0, typeSInt32, &result) == noErr);
    AEGetDescData(&result, &read, 4);
    CHECK(read == 0);
    AEDisposeDesc(&result);

    // Text of four bytes is a type or an enumerator, and those are text. One is not the other.
    CHECK(Coerced(typeChar, "abcd", 4, typeType, &result) == noErr);
    OSType code = 0;
    AEGetDescData(&result, &code, 4);
    CHECK(code == 'abcd');
    AEDesc back;
    CHECK(AECoerceDesc(&result, typeChar, &back) == noErr && [Data(&back) isEqual:[NSData dataWithBytes:"abcd" length:4]]);
    AEDisposeDesc(&back);
    CHECK(AECoerceDesc(&result, typeEnumerated, &back) == errAECoercionFail);
    AEDisposeDesc(&result);
    CHECK(Coerced(typeChar, "abc", 3, typeType, &result) == errAECoercionFail);

    CHECK(Coerced(typeChar, "true", 4, typeBoolean, &result) == noErr);
    Boolean truth = false;
    AEGetDescData(&result, &truth, 1);
    CHECK(truth);
    AEDisposeDesc(&result);
    CHECK(Coerced(typeChar, "1", 1, typeBoolean, &result) == errAECoercionFail);

    double fraction = 3.7;
    CHECK(Coerced(typeIEEE64BitFloatingPoint, &fraction, 8, typeChar, &result) == noErr && [Data(&result) isEqual:[@"3.7" dataUsingEncoding:NSASCIIStringEncoding]]);
    AEDisposeDesc(&result);
    CHECK(Coerced(typeIEEE64BitFloatingPoint, &fraction, 8, typeSInt32, &result) == noErr);
    AEGetDescData(&result, &read, 4);
    CHECK(read == 4);
    AEDisposeDesc(&result);

    CHECK(Coerced(typeChar, "h\xC3\xA9", 3, typeUnicodeText, &result) == errAECoercionFail || result.descriptorType == typeUnicodeText);
    AEDisposeDesc(&result);
    CHECK(Coerced(typeUTF8Text, "h\xC3\xA9", 3, typeUnicodeText, &result) == noErr && AEGetDescDataSize(&result) == 4);
    AEDisposeDesc(&result);

    // Anything becomes a list of itself, and a list of one item becomes the item.
    number = 5;
    CHECK(Coerced(typeSInt32, &number, 4, typeAEList, &result) == noErr && result.descriptorType == typeAEList);
    long count = 0;
    CHECK(AECountItems(&result, &count) == noErr && count == 1);
    CHECK(AECoerceDesc(&result, typeSInt32, &back) == noErr && back.descriptorType == typeSInt32);
    AEDisposeDesc(&back);
    CHECK(AECoerceDesc(&result, typeAERecord, &back) == errAECoercionFail);
    AEDisposeDesc(&result);

    // The same type and the wildcard copy.
    CHECK(Coerced(typeSInt32, &number, 4, typeWildCard, &result) == noErr && result.descriptorType == typeSInt32);
    AEDisposeDesc(&result);
    CHECK(Coerced('abcd', "xy", 2, 'efgh', &result) == errAECoercionFail);
}

static int coercionCalls;
static OSErr CoercePointer(DescType type, const void *data, Size size, DescType to, SRefCon context, AEDesc *result) {
    (void)type, (void)data, (void)size;
    coercionCalls++;
    SInt32 value = (SInt32)(intptr_t)context;
    return AECreateDesc(to, &value, sizeof value, result);
}

static OSErr CoerceDescriptor(const AEDesc *from, DescType to, SRefCon context, AEDesc *result) {
    (void)context;
    coercionCalls++;
    SInt32 value = (SInt32)AEGetDescDataSize(from);
    return AECreateDesc(to, &value, sizeof value, result);
}

static void TestCoercionHandlers(void) {
    AECoercionHandlerUPP found = NULL;
    SRefCon context = NULL;
    Boolean takesDesc = true;
    CHECK(AEGetCoercionHandler('tst1', 'tst2', &found, &context, &takesDesc, false) == errAEHandlerNotFound);
    CHECK(AERemoveCoercionHandler('tst1', 'tst2', NULL, false) == errAEHandlerNotFound);

    CHECK(AEInstallCoercionHandler('tst1', 'tst2', (AECoercionHandlerUPP)CoercePointer, (SRefCon)77, false, false) == noErr);
    CHECK(AEGetCoercionHandler('tst1', 'tst2', &found, &context, &takesDesc, false) == noErr);
    CHECK(found == (AECoercionHandlerUPP)CoercePointer && context == (SRefCon)77 && !takesDesc);
    CHECK(AEGetCoercionHandler('tst1', 'tst2', &found, &context, &takesDesc, true) == errAEHandlerNotFound);

    AEDesc result;
    coercionCalls = 0;
    CHECK(AECoercePtr('tst1', "xy", 2, 'tst2', &result) == noErr && coercionCalls == 1);
    SInt32 value = 0;
    AEGetDescData(&result, &value, 4);
    CHECK(result.descriptorType == 'tst2' && value == 77);
    AEDisposeDesc(&result);
    // A handler that takes data also serves a descriptor.
    AEDesc source;
    AECreateDesc('tst1', "xy", 2, &source);
    CHECK(AECoerceDesc(&source, 'tst2', &result) == noErr && coercionCalls == 2);
    AEDisposeDesc(&result);

    CHECK(AEInstallCoercionHandler('tst1', typeWildCard, (AECoercionHandlerUPP)CoerceDescriptor, NULL, true, false) == noErr);
    CHECK(AECoercePtr('tst1', "xyz", 3, 'tst3', &result) == noErr && coercionCalls == 3);
    AEGetDescData(&result, &value, 4);
    CHECK(value == 3);
    AEDisposeDesc(&result);

    // A handler comes before the conversions that are built in.
    CHECK(AEInstallCoercionHandler(typeSInt32, 'tst4', (AECoercionHandlerUPP)CoercePointer, (SRefCon)5, false, false) == noErr);
    SInt32 number = 1;
    CHECK(AECoercePtr(typeSInt32, &number, 4, 'tst4', &result) == noErr && coercionCalls == 4);
    AEDisposeDesc(&result);

    // Asking finds only the pair a handler was installed under.
    CHECK(AEGetCoercionHandler('tst1', 'tst9', &found, &context, &takesDesc, false) == errAEHandlerNotFound);
    // Removing takes the handler whichever function the call names.
    CHECK(AERemoveCoercionHandler('tst1', 'tst2', (AECoercionHandlerUPP)CoerceDescriptor, false) == noErr);
    CHECK(AEGetCoercionHandler('tst1', 'tst2', &found, &context, &takesDesc, false) == errAEHandlerNotFound);
    CHECK(AERemoveCoercionHandler('tst1', typeWildCard, (AECoercionHandlerUPP)CoerceDescriptor, false) == noErr);
    CHECK(AERemoveCoercionHandler(typeSInt32, 'tst4', NULL, false) == noErr);
    CHECK(AECoercePtr('tst1', "xy", 2, 'tst2', &result) == errAECoercionFail);
    AEDisposeDesc(&source);
}

static void TestFlattening(void) {
    AEDesc desc = Long(0x01020304);
    Size size = AESizeOfFlattenedDesc(&desc);
    CHECK(size == 20);
    UInt8 buffer[64];
    Size actual = 0;
    CHECK(AEFlattenDesc(&desc, (Ptr)buffer, sizeof buffer, &actual) == noErr && actual == 20);
    static const UInt8 expected[20] = {'d', 'l', 'e', '2', 0, 0, 0, 0, 'l', 'o', 'n', 'g', 0, 0, 0, 4, 1, 2, 3, 4};
    CHECK(!memcmp(buffer, expected, 20));
    CHECK(AEFlattenDesc(&desc, (Ptr)buffer, 10, &actual) == errAEBufferTooSmall);
    AEDesc back;
    CHECK(AEUnflattenDesc((Ptr)expected, &back) == noErr);
    Boolean same = false;
    CHECK(AECompareDesc(&desc, &back, &same) == noErr && same);
    AEDisposeDesc(&back);
    CHECK(AEUnflattenDescFromBytes(expected, 20, &back) == noErr && back.descriptorType == typeSInt32);
    AEDisposeDesc(&back);
    CHECK(AEUnflattenDescFromBytes(expected, 18, &back) == memFullErr);
    static const UInt8 junk[20] = {'j', 'u', 'n', 'k'};
    CHECK(AEUnflattenDescFromBytes(junk, 20, &back) == paramErr);
    AEDisposeDesc(&desc);

    AEDesc list = Built("[1, \"two\", {aaaa:[3]}]");
    size = AESizeOfFlattenedDesc(&list);
    NSMutableData *flat = [NSMutableData dataWithLength:(NSUInteger)size];
    CHECK(AEFlattenDesc(&list, flat.mutableBytes, size, &actual) == noErr && actual == size);
    CHECK(AEUnflattenDescFromBytes(flat.bytes, size, &back) == noErr);
    CHECK_PRINTS(&back, @"[ 1, \"two\", { 'aaaa':[ 3 ] } ]");
    CHECK(AEGetDescDataSize(&back) == AEGetDescDataSize(&list));
    AEDisposeDesc(&back);
    AEDisposeDesc(&list);
}

/// What the flattened form of a list says, with one of its words changed, or what it answers.
static OSStatus Unflattened(const char *source, NSUInteger place, UInt32 word, AEDesc *result) {
    AEDesc desc = Built(source);
    NSMutableData *flat = [Data(&desc) mutableCopy];
    AEDisposeDesc(&desc);
    word = CFSwapInt32HostToBig(word);
    if (place) [flat replaceBytesInRange:NSMakeRange(place, 4) withBytes:&word];
    return AEUnflattenDescFromBytes(flat.bytes, (Size)flat.length, result);
}

static void TestDataOfCollections(void) {
    // The data of anything with items is its flattened form, and makes the same thing again.
    const char *sources[] = {"[1,[2,abcd{aaaa:3}]]", "{aaaa:1,bbbb:abcd{cccc:efgh{dddd:2}}}", "abcd{aaaa:1}", "[]", "{}"};
    for (size_t index = 0; index < sizeof sources / sizeof sources[0]; index++) {
        AEDesc desc = Built(sources[index]), again, back;
        NSData *data = Data(&desc);
        CHECK(AESizeOfFlattenedDesc(&desc) == (Size)data.length);
        CHECK(AECreateDesc(desc.descriptorType, data.bytes, (Size)data.length, &again) == noErr);
        CHECK(AEUnflattenDescFromBytes(data.bytes, (Size)data.length, &back) == noErr);
        Boolean same = false;
        CHECK(AECompareDesc(&desc, &again, &same) == noErr && same);
        CHECK(AECompareDesc(&desc, &back, &same) == noErr && same);
        CHECK(AECheckIsRecord(&again) == AECheckIsRecord(&desc));
        AEDisposeDesc(&back);
        AEDisposeDesc(&again);
        AEDisposeDesc(&desc);
    }

    // A record of a type of its own has the short header, and an item that is one stays one.
    AEDesc typed = Built("abcd{aaaa:1}");
    static const UInt8 expected[38] = {'d', 'l', 'e', '2', 0, 0, 0, 0, 'a', 'b', 'c', 'd', 0, 0, 0, 22, 0, 0, 0, 1, 0, 0, 0, 0,
                                       'a', 'a', 'a', 'a', 's', 'h', 'o', 'r', 0, 0, 0, 2, 0, 1};
    CHECK([Data(&typed) isEqual:[NSData dataWithBytes:expected length:sizeof expected]]);
    AEDescList list;
    AECreateList(NULL, 0, false, &list);
    CHECK(AEPutPtr(&list, 0, 'abcd', expected, sizeof expected) == noErr);
    AEDesc item, back;
    AEKeyword keyword;
    CHECK(AEGetNthDesc(&list, 1, typeWildCard, &keyword, &item) == noErr && AECheckIsRecord(&item));
    AEDisposeDesc(&item);
    CHECK(AEReplaceDescData('abcd', expected, sizeof expected, &typed) == noErr && AECheckIsRecord(&typed));
    AEDisposeDesc(&typed);
    AEDisposeDesc(&list);

    // An empty one can't be told from data.
    typed = Built("abcd{}");
    NSData *data = Data(&typed);
    CHECK(data.length == 24 && AECheckIsRecord(&typed));
    CHECK(AECreateDesc('abcd', data.bytes, (Size)data.length, &back) == noErr);
    CHECK(!AECheckIsRecord(&back) && AEGetDescDataSize(&back) == 8);
    AEDisposeDesc(&back);
    AEDisposeDesc(&typed);

    // Other bytes of a list's type are data, and no list.
    long count = 0;
    CHECK(AECreateDesc(typeAEList, "junkjunk", 8, &back) == noErr && AEGetDescDataSize(&back) == 8);
    CHECK(AECountItems(&back, &count) == errAEWrongDataType);
    CHECK_PRINTS(&back, @"[  ]");
    AEDisposeDesc(&back);

    CHECK(Unflattened("[1,2]", 0, 0, &back) == noErr);
    AEDisposeDesc(&back);
    CHECK(Unflattened("[1,2]", 32, 3, &back) == errAEDescNotFound && back.descriptorType == typeNull);
    CHECK(Unflattened("[1,2]", 44, 400, &back) == errAECorruptData);
    CHECK(Unflattened("[1,2]", 32, 1, &back) == noErr && AECountItems(&back, &count) == noErr && count == 1);
    AEDisposeDesc(&back);
    CHECK(Unflattened("[1,2]", 4, 1, &back) == paramErr);
    CHECK(AEUnflattenDescFromBytes("dle2", 4, &back) == memFullErr);
}

static void TestPrinting(void) {
    if (!dlsym(RTLD_DEFAULT, "NewHandle")) return;
    AEDesc null;
    AEInitializeDesc(&null);
    CHECK_PRINTS(&null, @"null()");
    struct {
        const char *source;
        NSString *printed;
    } cases[] = {
        {"42", @"42"},
        {"-70000", @"-70000"},
        {"\"say \\\"hi\\\"\"", @"\"say \\\"hi\\\"\""},
        {"'abcd'", @"'abcd'"},
        {"type(abcd)", @"'abcd'"},
        {"[]", @"[  ]"},
        {"{}", @"{  }"},
        {"abcd{aaaa:1}", @"'abcd'{ 'aaaa':1 }"},
        {"rawd($0102FF$)", @"'rawd'($0102FF$)"},
        {"true()", @"'true'(\"true\")"},
        {"fals()", @"'fals'(\"false\")"},
        {"bool(1)", @"1"},
        {"doub(2)", @"2"},
        {"utf8(\"abc\")", @"'utf8'\"abc\""},
        {"utxt(\"abc\")", @"'utxt'(\"abc\")"},
        {"keyw(abcd)", @"'keyw'(\"abcd\")"},
        {"[1,[2,3],{aaaa:[4]}]", @"[ 1, [ 2, 3 ], { 'aaaa':[ 4 ] } ]"},
    };
    for (size_t index = 0; index < sizeof cases / sizeof cases[0]; index++) {
        AEDesc desc = Built(cases[index].source);
        NSString *printed = Printed(&desc);
        checks++;
        if (![printed isEqual:cases[index].printed]) {
            failures++;
            fprintf(stderr, "FAIL: %s prints as %s\n", cases[index].source, printed.UTF8String);
        }
        AEDisposeDesc(&desc);
    }
    double real = 1.5;
    AEDesc fraction;
    AECreateDesc(typeIEEE64BitFloatingPoint, &real, sizeof real, &fraction);
    CHECK_PRINTS(&fraction, @"1.5");
    AEDisposeDesc(&fraction);
    pid_t pid = getpid();
    AEDesc process;
    AECreateDesc(typeKernelProcessID, &pid, sizeof pid, &process);
    NSString *expected = [NSString stringWithFormat:@"'kpid'[pid=%d]", pid];
    CHECK_PRINTS(&process, expected);
    AEDisposeDesc(&process);
}

static void TestBuilding(void) {
    AEDesc desc;
    AEBuildError error = {99, 99};
    CHECK(AEBuildDesc(&desc, &error, "42") == noErr && desc.descriptorType == typeSInt16);
    CHECK(error.fError == aeBuildSyntaxNoErr);
    AEDisposeDesc(&desc);
    CHECK(AEBuildDesc(&desc, NULL, "70000") == noErr && desc.descriptorType == typeSInt32);
    AEDisposeDesc(&desc);
    CHECK(AEBuildDesc(&desc, NULL, "abc") == noErr && desc.descriptorType == typeEnumerated);
    OSType code = 0;
    AEGetDescData(&desc, &code, 4);
    CHECK(code == 'abc ');
    AEDisposeDesc(&desc);
    CHECK(AEBuildDesc(&desc, NULL, "()") == noErr && desc.descriptorType == typeNull);
    CHECK(AEBuildDesc(&desc, NULL, "(1)") == noErr && desc.descriptorType == typeSInt32);
    AEDisposeDesc(&desc);
    CHECK(AEBuildDesc(&desc, NULL, "{aaaa:1, aaaa:2}") == noErr);
    long count = 0;
    CHECK(AECountItems(&desc, &count) == noErr && count == 1);
    AEDisposeDesc(&desc);

    // Arguments: a descriptor, numbers, text, and bytes with their length.
    AEDesc inner = Text("in");
    CHECK(AEBuildDesc(&desc, &error, "[@, long(@), TEXT(@), doub(@), rawd(@), comp(@), bool(@)]", &inner, 7, "seven", 1.5, 3L, "xyz", 9LL, 1) == noErr);
    CHECK(AECountItems(&desc, &count) == noErr && count == 7);
    AEKeyword keyword;
    AEDesc item;
    CHECK(AEGetNthDesc(&desc, 1, typeWildCard, &keyword, &item) == noErr && item.descriptorType == typeChar);
    AEDisposeDesc(&item);
    SInt32 number = 0;
    DescType type;
    Size size;
    CHECK(AEGetNthPtr(&desc, 2, typeWildCard, &keyword, &type, &number, 4, &size) == noErr && type == typeSInt32 && number == 7);
    char text[8] = {0};
    CHECK(AEGetNthPtr(&desc, 3, typeWildCard, &keyword, &type, text, 8, &size) == noErr && size == 5 && !strcmp(text, "seven"));
    double real = 0;
    CHECK(AEGetNthPtr(&desc, 4, typeWildCard, &keyword, &type, &real, 8, &size) == noErr && real == 1.5);
    CHECK(AEGetNthPtr(&desc, 5, typeWildCard, &keyword, &type, text, 8, &size) == noErr && type == 'rawd' && size == 3 && !memcmp(text, "xyz", 3));
    SInt64 wide = 0;
    CHECK(AEGetNthPtr(&desc, 6, typeWildCard, &keyword, &type, &wide, 8, &size) == noErr && type == typeSInt64 && wide == 9);
    CHECK(AESizeOfNthItem(&desc, 7, &type, &size) == noErr && type == typeBoolean && size == 1);
    AEDisposeDesc(&desc);
    AEDisposeDesc(&inner);

    // A number in parentheses is converted to the type before them, which can fail.
    CHECK(AEBuildDesc(&desc, &error, "shor(70000)") == errAECoercionFail);

    struct {
        const char *source;
        UInt32 code, position;
    } errors[] = {
        {"[1,", aeBuildSyntaxBadDesc, 3},       {"{aaaa 1}", aeBuildSyntaxNoColon, 7},
        {"1 2", aeBuildSyntaxNoEOF, 2},         {"$0102$", aeBuildSyntaxUncoercedHex, 6},
        {"@@", aeBuildSyntaxUncoercedDoubleAt, 1}, {"[1 2]", aeBuildSyntaxNoCloseBracket, 3},
        {"{aaaa:1", aeBuildSyntaxNoCloseBrace, 7}, {"long(5", aeBuildSyntaxNoCloseParen, 6},
        {"abcd[1,2]", aeBuildSyntaxCoercedList, 5}, {"rawd($012$)", aeBuildSyntaxOddHex, 10},
        {"{:1}", aeBuildSyntaxNoKey, 2},        {"long([1])", aeBuildSyntaxBadData, 6},
    };
    for (size_t index = 0; index < sizeof errors / sizeof errors[0]; index++) {
        AEBuildError found = {0, 0};
        OSStatus status = AEBuildDesc(&desc, &found, errors[index].source);
        checks++;
        if (status != -1740 || found.fError != errors[index].code || found.fErrorPos != errors[index].position) {
            failures++;
            fprintf(stderr, "FAIL: %s gives status %d, error %u at %u\n", errors[index].source, (int)status, (unsigned)found.fError, (unsigned)found.fErrorPos);
        }
    }
}

static AppleEvent NewEvent(AEEventClass eventClass, AEEventID eventID) {
    pid_t pid = getpid();
    AEDesc target;
    AECreateDesc(typeKernelProcessID, &pid, sizeof pid, &target);
    AppleEvent event;
    AECreateAppleEvent(eventClass, eventID, &target, kAutoGenerateReturnID, kAnyTransactionID, &event);
    AEDisposeDesc(&target);
    return event;
}

static void TestEvents(void) {
    AppleEvent event = NewEvent('tstc', 'tsti');
    CHECK(event.descriptorType == typeAppleEvent && AECheckIsRecord(&event));
    long count = -1;
    CHECK(AECountItems(&event, &count) == noErr && count == 0);

    DescType type = 0;
    Size size = 0;
    OSType code = 0;
    CHECK(AEGetAttributePtr(&event, keyEventClassAttr, typeType, &type, &code, 4, &size) == noErr && code == 'tstc');
    CHECK(AEGetAttributePtr(&event, keyEventIDAttr, typeType, &type, &code, 4, &size) == noErr && code == 'tsti');
    SInt16 returnID = 0;
    CHECK(AEGetAttributePtr(&event, keyReturnIDAttr, typeSInt16, &type, &returnID, 2, &size) == noErr && returnID != 0);
    AEDesc address;
    CHECK(AEGetAttributeDesc(&event, keyAddressAttr, typeWildCard, &address) == noErr && address.descriptorType == typeKernelProcessID);
    AEDisposeDesc(&address);
    CHECK(AESizeOfAttribute(&event, keyEventClassAttr, &type, &size) == noErr && type == typeType && size == 4);
    CHECK(AEGetAttributePtr(&event, 'zzzz', typeWildCard, &type, &code, 4, &size) == errAEDescNotFound);

    // An event's parameters are its items, apart from its attributes.
    SInt32 number = 9;
    CHECK(AEPutParamPtr(&event, keyDirectObject, typeSInt32, &number, 4) == noErr);
    CHECK(AEPutAttributePtr(&event, 'subj', typeChar, "s", 1) == noErr);
    CHECK(AECountItems(&event, &count) == noErr && count == 1);
    CHECK(AEGetParamPtr(&event, 'subj', typeWildCard, &type, &code, 4, &size) == errAEDescNotFound);
    CHECK(AEGetAttributePtr(&event, 'subj', typeWildCard, &type, &code, 4, &size) == noErr && type == typeChar && size == 1);
    CHECK_PRINTS(&event, @"'tstc'\\'tsti'{ '----':9, &'subj':\"s\" }");

    AEBuildError error;
    AEDesc inner = Text("in");
    CHECK(AEBuildParameters(&event, &error, "aaaa:@, ~bbbb:\"opt\"", &inner) == noErr);
    CHECK(AECountItems(&event, &count) == noErr && count == 3);
    AEDisposeDesc(&inner);
    AEDisposeDesc(&event);

    AEDesc data = Long(1);
    CHECK(AEGetAttributePtr(&data, keyEventClassAttr, typeType, &type, &code, 4, &size) != noErr);
    AEDisposeDesc(&data);

    pid_t pid = getpid();
    CHECK(AEBuildAppleEvent('tstc', 'tstb', typeKernelProcessID, &pid, sizeof pid, kAutoGenerateReturnID, kAnyTransactionID, &event, &error, "'----':long(@), ~opti:[1,2]", 5) == noErr);
    CHECK(AECountItems(&event, &count) == noErr && count == 2);
    // Printing marks a parameter that may be left unread only when it is the first.
    CHECK_PRINTS(&event, @"'tstc'\\'tstb'{ '----':5, 'opti':[ 1, 2 ] }");
    AEDesc optional;
    CHECK(AEGetAttributeDesc(&event, keyOptionalKeywordAttr, typeAEList, &optional) == noErr);
    CHECK_PRINTS(&optional, @"[ 'keyw'(\"opti\") ]");
    AEDisposeDesc(&optional);
    AEDisposeDesc(&event);
}

static int handlerCalls;
static OSErr answer;
static OSErr HandleEvent(const AppleEvent *event, AppleEvent *reply, SRefCon context) {
    handlerCalls++;
    DescType type;
    Size size;
    SInt32 number = 0;
    AEGetParamPtr(event, keyDirectObject, typeSInt32, &type, &number, 4, &size);
    number += (SInt32)(intptr_t)context;
    if (reply->descriptorType == typeAppleEvent) AEPutParamPtr(reply, keyDirectObject, typeSInt32, &number, 4);
    return answer;
}

static OSErr SystemHandler(const AppleEvent *event, AppleEvent *reply, SRefCon context) {
    (void)event, (void)reply, (void)context;
    handlerCalls += 100;
    return noErr;
}

static void TestHandlers(void) {
    AEEventHandlerUPP found = NULL;
    SRefCon context = NULL;
    CHECK(AEGetEventHandler('tstc', 'tsti', &found, &context, false) == errAEHandlerNotFound);
    CHECK(AERemoveEventHandler('tstc', 'tsti', NULL, false) == errAEHandlerNotFound);
    CHECK(AEInstallEventHandler('tstc', typeWildCard, HandleEvent, (SRefCon)1000, false) == noErr);
    // Asking finds only the pair a handler was installed under.
    CHECK(AEGetEventHandler('tstc', 'tsti', &found, &context, false) == errAEHandlerNotFound);
    CHECK(AEGetEventHandler('tstc', typeWildCard, &found, &context, false) == noErr && found == HandleEvent && context == (SRefCon)1000);
    CHECK(AEGetEventHandler('tstc', typeWildCard, &found, &context, true) == errAEHandlerNotFound);
    CHECK(AERemoveEventHandler('tstc', typeWildCard, SystemHandler, false) == noErr);
    CHECK(AEGetEventHandler('tstc', typeWildCard, &found, &context, false) == noErr);

    CHECK(AEGetSpecialHandler('tsts', &found, false) == errAEHandlerNotFound);
    CHECK(AEInstallSpecialHandler('tsts', HandleEvent, false) == noErr);
    CHECK(AEGetSpecialHandler('tsts', &found, false) == noErr && found == HandleEvent);
    CHECK(AERemoveSpecialHandler('tsts', HandleEvent, false) == noErr);
    CHECK(AERemoveSpecialHandler('tsts', HandleEvent, false) == errAEHandlerNotFound);

    long version = 0;
    CHECK(AEManagerInfo(keyAEVersion, &version) == noErr && version == 0x03000001);
    CHECK(AEManagerInfo('zzzz', &version) == paramErr);

    CHECK(NewAEEventHandlerUPP(HandleEvent) == HandleEvent);
    DisposeAEEventHandlerUPP(HandleEvent);
}

static void TestSending(void) {
    // The handler for the class, installed by TestHandlers, is called inside the call that sends.
    AppleEvent event = NewEvent('tstc', 'tsti');
    SInt32 number = 7;
    AEPutParamPtr(&event, keyDirectObject, typeSInt32, &number, 4);
    AppleEvent reply;
    handlerCalls = 0;
    answer = noErr;
    CHECK(AESendMessage(&event, &reply, kAEWaitReply, kAEDefaultTimeout) == noErr);
    CHECK(handlerCalls == 1);
    CHECK(reply.descriptorType == typeAppleEvent);
    DescType type;
    Size size;
    OSType code = 0;
    CHECK(AEGetAttributePtr(&reply, keyEventClassAttr, typeType, &type, &code, 4, &size) == noErr && code == kCoreEventClass);
    CHECK(AEGetAttributePtr(&reply, keyEventIDAttr, typeType, &type, &code, 4, &size) == noErr && code == kAEAnswer);
    number = 0;
    CHECK(AEGetParamPtr(&reply, keyDirectObject, typeSInt32, &type, &number, 4, &size) == noErr && number == 1007);
    AEDisposeDesc(&reply);

    // The handler's answer is the answer of sending.
    answer = -1234;
    CHECK(AESendMessage(&event, &reply, kAEWaitReply, kAEDefaultTimeout) == -1234 && handlerCalls == 2);
    AEDisposeDesc(&reply);
    answer = noErr;
    CHECK(AESendMessage(&event, &reply, kAENoReply, kAEDefaultTimeout) == noErr && handlerCalls == 3);
    AEDisposeDesc(&reply);

    // The system's handlers serve what the application's leave unhandled.
    CHECK(AEInstallEventHandler('tstc', 'tsti', SystemHandler, NULL, true) == noErr);
    answer = errAEEventNotHandled;
    CHECK(AESendMessage(&event, &reply, kAEWaitReply, kAEDefaultTimeout) == noErr && handlerCalls == 104);
    AEDisposeDesc(&reply);
    CHECK(AERemoveEventHandler('tstc', 'tsti', SystemHandler, true) == noErr);
    CHECK(AESendMessage(&event, &reply, kAEWaitReply, kAEDefaultTimeout) == errAEEventNotHandled && handlerCalls == 105);
    AEDisposeDesc(&reply);
    AEDisposeDesc(&event);

    CHECK(AERemoveEventHandler('tstc', typeWildCard, HandleEvent, false) == noErr);
    event = NewEvent('tstc', 'tsti');
    CHECK(AESendMessage(&event, &reply, kAEWaitReply, kAEDefaultTimeout) == errAEEventNotHandled);
    AEDisposeDesc(&reply);

    pid_t pid = getpid();
    AEDesc target;
    AECreateDesc(typeKernelProcessID, &pid, sizeof pid, &target);
    CHECK(AEDeterminePermissionToAutomateTarget(&target, typeWildCard, typeWildCard, false) == noErr);
    AEDisposeDesc(&target);
#ifndef SYSTEM
    // The system stops the program for something that is no event.
    AEDesc record = Built("{aaaa:1}");
    CHECK(AESendMessage(&record, &reply, kAEWaitReply, kAEDefaultTimeout) == errAENotAppleEvent);
    AEDisposeDesc(&record);
    // No other process is reached.
    pid = 1;
    AECreateDesc(typeKernelProcessID, &pid, sizeof pid, &target);
    AEDisposeDesc(&event);
    AECreateAppleEvent('tstc', 'tsti', &target, kAutoGenerateReturnID, kAnyTransactionID, &event);
    CHECK(AESendMessage(&event, &reply, kAENoReply, kAEDefaultTimeout) == procNotFound);
    AEDisposeDesc(&target);
#endif
    AEDisposeDesc(&event);
}

static int accessorCalls;
static DescType seenContainerClass[4];
static OSErr Access(DescType desiredClass, const AEDesc *container, DescType containerClass, DescType form, const AEDesc *selection, AEDesc *token, SRefCon context) {
    (void)form;
    if (accessorCalls < 4) seenContainerClass[accessorCalls] = containerClass;
    accessorCalls++;
    SInt32 index = 0, outer = 0;
    AEGetDescData(selection, &index, sizeof index);
    if (container->descriptorType == 'tokn') AEGetDescData(container, &outer, sizeof outer);
    SInt32 value = outer * 10 + index + (SInt32)(intptr_t)context;
    (void)desiredClass;
    return AECreateDesc('tokn', &value, sizeof value, token);
}

static void TestObjects(void) {
    CHECK(AEObjectInit() == noErr);
    AEDesc null;
    AEInitializeDesc(&null);
    AEDesc key = Long(2);
    AEDesc outer;
    CHECK(CreateObjSpecifier('docu', &null, formAbsolutePosition, &key, false, &outer) == noErr);
    CHECK(outer.descriptorType == typeObjectSpecifier && AECheckIsRecord(&outer));
    CHECK_PRINTS(&outer, @"'obj '{ 'want':'docu', 'from':null(), 'form':'indx', 'seld':2 }");
    AEDesc innerKey = Long(3);
    AEDesc inner;
    CHECK(CreateObjSpecifier('cwor', &outer, formAbsolutePosition, &innerKey, true, &inner) == noErr);
    // Asked to, making a specifier lets go of the key. The container's structure stays as it was.
    CHECK(innerKey.descriptorType == typeNull && innerKey.dataHandle == NULL);
    CHECK(outer.descriptorType == typeObjectSpecifier && outer.dataHandle != NULL);
    AEDesc start = Long(1), stop = Long(2), disposed;
    CHECK(CreateRangeDescriptor(&start, &stop, true, &disposed) == noErr);
    CHECK(start.dataHandle == NULL && stop.descriptorType == typeNull && stop.dataHandle == NULL);
    AEDisposeDesc(&disposed);

    AEDesc offset;
    CHECK(CreateOffsetDescriptor(-1, &offset) == noErr && offset.descriptorType == typeSInt32);
    AEDesc first = Long(1), last = Long(5), range;
    CHECK(CreateRangeDescriptor(&first, &last, false, &range) == noErr && range.descriptorType == typeRangeDescriptor);
    CHECK_PRINTS(&range, @"'rang'{ 'star':1, 'stop':5 }");
    AEDesc comparison;
    CHECK(CreateCompDescriptor(kAEEquals, &first, &last, false, &comparison) == noErr && comparison.descriptorType == typeCompDescriptor);
    CHECK_PRINTS(&comparison, @"'cmpd'{ 'relo':'=   ', 'obj1':1, 'obj2':5 }");
    AEDesc terms = Built("[1]"), logical;
    CHECK(CreateLogicalDescriptor(&terms, kAEAND, false, &logical) == noErr && logical.descriptorType == typeLogicalDescriptor);
    CHECK_PRINTS(&logical, @"'logi'{ 'term':[ 1 ], 'logc':'AND ' }");

    AEDesc token;
    CHECK(AEResolve(&first, kAEIDoMinimum, &token) == errAENotAnObjSpec);
    CHECK(AEResolve(&inner, kAEIDoMinimum, &token) == errAEAccessorNotFound);

    OSLAccessorUPP found = NULL;
    SRefCon context = NULL;
    CHECK(AEGetObjectAccessor('docu', typeNull, &found, &context, false) == errAEAccessorNotFound);
    CHECK(AEInstallObjectAccessor('docu', typeNull, Access, (SRefCon)100, false) == noErr);
    CHECK(AEInstallObjectAccessor('cwor', 'tokn', Access, NULL, false) == noErr);
    CHECK(AEGetObjectAccessor('docu', typeNull, &found, &context, false) == noErr && found == Access && context == (SRefCon)100);
    accessorCalls = 0;
    CHECK(AEResolve(&inner, kAEIDoMinimum, &token) == noErr && accessorCalls == 2);
    SInt32 value = 0;
    AEGetDescData(&token, &value, sizeof value);
    // The document is found first, and the word then in it, as a thing in a document.
    CHECK(token.descriptorType == 'tokn' && value == 1023);
    CHECK(seenContainerClass[0] == typeNull && seenContainerClass[1] == 'docu');
    CHECK(AEDisposeToken(&token) == noErr && token.dataHandle == NULL);

    AEDesc direct;
    CHECK(AECallObjectAccessor('docu', &null, typeNull, formAbsolutePosition, &key, &direct) == noErr);
    AEGetDescData(&direct, &value, sizeof value);
    CHECK(value == 102);
    AEDisposeDesc(&direct);

    CHECK(AERemoveObjectAccessor('docu', typeNull, Access, false) == noErr);
    CHECK(AERemoveObjectAccessor('cwor', 'tokn', Access, false) == noErr);
    CHECK(AERemoveObjectAccessor('cwor', 'tokn', Access, false) == errAEAccessorNotFound);

    AEDesc all[] = {key, outer, inner, offset, first, last, range, comparison, terms, logical};
    for (size_t index = 0; index < sizeof all / sizeof all[0]; index++) AEDisposeDesc(&all[index]);
}

static void TestStreams(void) {
    AEStreamRef stream = AEStreamOpen();
    CHECK(stream != NULL);
    CHECK(AEStreamOpenList(stream) == noErr);
    SInt32 number = 1;
    CHECK(AEStreamWriteDesc(stream, typeSInt32, &number, 4) == noErr);
    CHECK(AEStreamOpenRecord(stream, 'abcd') == noErr);
    CHECK(AEStreamWriteKeyDesc(stream, 'aaaa', typeChar, "x", 1) == noErr);
    CHECK(AEStreamWriteKey(stream, 'bbbb') == noErr);
    CHECK(AEStreamOpenDesc(stream, typeChar) == noErr);
    CHECK(AEStreamWriteData(stream, "he", 2) == noErr && AEStreamWriteData(stream, "llo", 3) == noErr);
    CHECK(AEStreamCloseDesc(stream) == noErr);
    // A list can't be closed while the record in it is open.
    CHECK(AEStreamCloseList(stream) == errAEStreamBadNesting);
    CHECK(AEStreamSetRecordType(stream, 'efgh') == noErr);
    CHECK(AEStreamCloseRecord(stream) == noErr);
    AEDesc inner = Text("in");
    CHECK(AEStreamWriteAEDesc(stream, &inner) == noErr);
    CHECK(AEStreamCloseList(stream) == noErr);
    AEDesc result;
    CHECK(AEStreamClose(stream, &result) == noErr && result.descriptorType == typeAEList);
    CHECK_PRINTS(&result, @"[ 1, 'efgh'{ 'aaaa':\"x\", 'bbbb':\"hello\" }, \"in\" ]");
    AEDisposeDesc(&result);
    AEDisposeDesc(&inner);

    // Nothing written is an error. One list still open is closed with the stream, and two are an error.
    stream = AEStreamOpen();
    CHECK(AEStreamClose(stream, &result) == errAEStreamBadNesting && result.descriptorType == typeNull);
    stream = AEStreamOpen();
    CHECK(AEStreamWriteData(stream, "x", 1) == errAEStreamBadNesting);
    CHECK(AEStreamOpenList(stream) == noErr);
    CHECK(AEStreamWriteDesc(stream, typeSInt32, &number, 4) == noErr);
    CHECK(AEStreamClose(stream, &result) == noErr);
    CHECK_PRINTS(&result, @"[ 1 ]");
    AEDisposeDesc(&result);
    stream = AEStreamOpen();
    CHECK(AEStreamOpenList(stream) == noErr && AEStreamOpenList(stream) == noErr);
    CHECK(AEStreamWriteDesc(stream, typeSInt32, &number, 4) == noErr);
    CHECK(AEStreamClose(stream, &result) == errAEStreamBadNesting && result.descriptorType == typeNull);

    // The first value at the top is the result.
    stream = AEStreamOpen();
    CHECK(AEStreamWriteDesc(stream, typeSInt32, &number, 4) == noErr);
    CHECK(AEStreamWriteDesc(stream, typeChar, "x", 1) == noErr);
    CHECK(AEStreamClose(stream, &result) == noErr && result.descriptorType == typeSInt32);
    AEDisposeDesc(&result);

    pid_t pid = getpid();
    stream = AEStreamCreateEvent('tstc', 'tsts', typeKernelProcessID, &pid, sizeof pid, kAutoGenerateReturnID, kAnyTransactionID);
    CHECK(stream != NULL);
    CHECK(AEStreamWriteKeyDesc(stream, 'aaaa', typeSInt32, &number, 4) == noErr);
    CHECK(AEStreamOptionalParam(stream, 'aaaa') == noErr);
    CHECK(AEStreamClose(stream, &result) == noErr && result.descriptorType == typeAppleEvent);
    CHECK_PRINTS(&result, @"'tstc'\\'tsts'{ ~'aaaa':1 }");

    // A stream opened on an event takes the event, and gives it back with what was written.
    stream = AEStreamOpenEvent(&result);
    CHECK(stream != NULL && result.descriptorType == typeNull && result.dataHandle == NULL);
    CHECK(AEStreamWriteKeyDesc(stream, 'bbbb', typeChar, "b", 1) == noErr);
    AEDesc event;
    CHECK(AEStreamClose(stream, &event) == noErr && event.descriptorType == typeAppleEvent);
    long count = 0;
    CHECK(AECountItems(&event, &count) == noErr && count == 2);
    AEDisposeDesc(&event);
}

int main(void) {
    @autoreleasepool {
#ifdef SYSTEM
        // Printing needs the Memory Manager, which the system's umbrella framework brings with it.
        CHECK(dlsym(RTLD_DEFAULT, "NewHandle") != NULL);
#endif
        TestDescriptors();
        TestExternalData();
        TestLists();
        TestRecords();
        TestArrays();
        TestCoercions();
        TestCoercionHandlers();
        TestFlattening();
        TestDataOfCollections();
        TestPrinting();
        TestBuilding();
        TestEvents();
        TestHandlers();
        TestSending();
        TestObjects();
        TestStreams();
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
}
