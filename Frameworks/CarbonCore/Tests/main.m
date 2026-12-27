// Tests of CarbonCore's 64-bit library through its public interface. Files are made in a folder of their own, which is
// removed at the end. All of it holds for the system's library too, unless said otherwise: compiled with SYSTEM
// defined, the program tests that. What was observed is of macOS 27.0.
#import <Foundation/Foundation.h>
#ifdef SYSTEM
#import <CoreServices/CoreServices.h>
#else
#import <CarbonCore/CarbonCore.h>
#endif
#include <pthread.h>
#include <sys/stat.h>
#include <sys/xattr.h>
#include <unistd.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wfour-char-constants"
#pragma clang diagnostic ignored "-Wmultichar"

static int checks, failures;
#define CHECK(condition) \
    do { \
        checks++; \
        if (!(condition)) failures++, fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
    } while (0)
#define CHECK_EQUAL(value, expected) \
    do { \
        long long value_ = (long long)(value), expected_ = (long long)(expected); \
        checks++; \
        if (value_ != expected_) failures++, fprintf(stderr, "FAIL line %d: %s is %lld, not %lld\n", __LINE__, #value, value_, expected_); \
    } while (0)

/// A Pascal string of a C one, good for the next 16 calls.
static const UInt8 *P(const char *text) {
    static UInt8 strings[16][256];
    static int next;
    UInt8 *string = strings[next++ % 16];
    string[0] = (UInt8)strlen(text);
    memcpy(string + 1, text, string[0]);
    return string;
}

// MARK: - Numbers

static wide Wide(SInt64 value) {
    wide result;
    memcpy(&result, &value, sizeof result);
    return result;
}
static SInt64 Value(wide value) {
    SInt64 result;
    memcpy(&result, &value, sizeof result);
    return result;
}

static void TestWide(void) {
    wide a = Wide(1LL << 32), b = Wide(-1);
    CHECK(WideAdd(&a, &b) == &a);
    CHECK_EQUAL(Value(a), 0xFFFFFFFF);
    CHECK_EQUAL(Value(*WideMultiply(-0x12345678, 0x7FFFFFFF, &a)), -0x12345678LL * 0x7FFFFFFF);
    CHECK_EQUAL(WideCompare(&a, &b), -1);
    a = Wide(1000000);
    CHECK_EQUAL(WideSquareRoot(&a), 1000);
    CHECK_EQUAL(Value(*WideShift(&a, 4)), 62500);
    CHECK_EQUAL(Value(*WideBitShift(&a, -4)), 1000000);

    SInt32 remainder = 77;
    a = Wide(100);
    CHECK_EQUAL(WideDivide(&a, 7, &remainder), 14);
    CHECK_EQUAL(remainder, 2);
    // A quotient that doesn't fit, and one by zero.
    a = Wide(1LL << 40);
    CHECK_EQUAL(WideDivide(&a, 1, &remainder), 0x7FFFFFFF);
    CHECK_EQUAL(remainder, (SInt32)0x80000000);
    CHECK_EQUAL(WideDivide(&a, 1, (SInt32 *)-1), (SInt32)0x80000000);
    // Just between two integers.
    a = Wide(5);
    CHECK_EQUAL(WideDivide(&a, 2, NULL), 2);
}

static void TestFixed(void) {
    CHECK_EQUAL(FixMul(0x18000, 0x20000), 0x30000);
    CHECK_EQUAL(FixDiv(0x10000, 0x40000), 0x4000);
    CHECK_EQUAL(FixRatio(1, 0), 0x7FFFFFFF);
    CHECK_EQUAL(FixRatio(-1, 0), (SInt32)0x80000000);
    CHECK_EQUAL(FixRound(0x18000), 2);
    CHECK_EQUAL(Long2Fix(40000), 0x7FFFFFFF);
    CHECK_EQUAL(Fix2Long(-0x18000), -1);
    CHECK_EQUAL(FracMul(0x40000000, 0x20000000), 0x20000000);
    CHECK_EQUAL(FracSqrt(0x10000000), 0x20000000);
    CHECK(Fix2X(0x18000) == 1.5 && X2Fix(1.5) == 0x18000 && Frac2X(0x20000000) == 0.5 && X2Frac(0.5) == 0x20000000);
}

static void TestNumbers(void) {
    decimal d;
    decform form = {.style = FIXEDDECIMAL, .digits = 2};
    double x = 1.625;
    num2dec(&form, x, &d);
    CHECK(d.sgn == 0 && d.exp == -2);
    CHECK(dec2num(&d) == 1.63);
    char text[DECSTROUTLEN + 1];
    dec2str(&form, &d, text);
    CHECK(!strcmp(text, "1.63"));
    short index = 0, isPrefix = 0;
    str2dec("-12.5e3x", &index, &d, &isPrefix);
    CHECK(d.sgn == 1 && index == 7 && isPrefix == 0 && dec2num(&d) == -12500);
    CHECK_EQUAL(dec2l(&d), -12500);
    CHECK_EQUAL(dec2s(&d), -12500);
    str2dec("NAN", &(short){0}, &d, &isPrefix);
    CHECK_EQUAL(dec2l(&d), 2147483648);
    CHECK(relation(1, 2) == LESSTHAN && relation(2, 1) == GREATERTHAN && relation(1, 1) == EQUALTO && relation(NAN, 1) == UNORDERED);
    CHECK(fabs(compound(0.01, 12) - pow(1.01, 12)) < 1e-14);
    CHECK(fabs(annuity(0.01, 12) - (1 - pow(1.01, -12)) / 0.01) < 1e-12);
    CHECK(randomx(&(double_t){1}) == 16807);
}

static void TestPascalStrings(void) {
    Str255 a;
    PLstrcpy(a, P("abc"));
    CHECK_EQUAL(PLstrlen(a), 3);
    CHECK(PLstrcat(a, P("de")) == a && a[0] == 5 && !memcmp(a + 1, "abcde", 5));
    CHECK(PLstrchr(a, 'c') == (Ptr)a + 3 && !PLstrchr(a, 'z'));
    CHECK(PLstrstr(a, P("cd")) == (Ptr)a + 3 && PLstrpbrk(a, P("xd")) == (Ptr)a + 4);
    // The difference of the bytes, and 1 or -1 for lengths.
    CHECK_EQUAL(PLstrcmp(P("abc"), P("abf")), -3);
    CHECK_EQUAL(PLstrcmp(P("abc"), P("ab")), 1);
    CHECK_EQUAL(PLstrcmp(P("ab"), P("abcd")), -1);
    CHECK_EQUAL(PLstrncmp(P("abc"), P("abf"), 2), 0);
    CHECK_EQUAL(PLstrncmp(P("abc"), P("abf"), 3), -3);
    CHECK_EQUAL(PLstrspn(P("aabc"), P("ab")), 3);
}

static void TestBits(void) {
    UInt8 bytes[2] = {0};
    BitSet(bytes, 9);
    CHECK(bytes[1] == 0x40 && BitTst(bytes, 9) && !BitTst(bytes, 1));
    BitClr(bytes, 9);
    CHECK(bytes[1] == 0);
    CHECK_EQUAL(BitAnd(12, 10), 8);
    CHECK_EQUAL(BitOr(12, 10), 14);
    CHECK_EQUAL(BitXor(12, 10), 6);
    // The count is taken modulo 32, and the sign stays.
    CHECK_EQUAL(BitShift(1, 4), 16);
    CHECK_EQUAL(BitShift(1, 33), 2);
    CHECK_EQUAL(BitShift(-16, -2), -4);
    UInt32 word = 5;
    CHECK(CompareAndSwap(5, 6, &word) && word == 6 && !CompareAndSwap(5, 7, &word));
    UInt8 flag = 0;
    CHECK(!TestAndSet(7, &flag) && flag == 1 && TestAndSet(7, &flag) && TestAndClear(7, &flag) && !flag);
}

static void TestDates(void) {
    LongDateTime seconds = 0;
    UTCDateTime utc = {0};
    CFAbsoluteTime when = 700000000;
    CHECK(UCConvertCFAbsoluteTimeToUTCDateTime(when, &utc) == noErr);
    CFAbsoluteTime back = 0;
    CHECK(UCConvertUTCDateTimeToCFAbsoluteTime(&utc, &back) == noErr && back == when);
    CHECK(UCConvertCFAbsoluteTimeToSeconds(when, (UInt32 *)&seconds) == noErr);
    CHECK(UCConvertSecondsToCFAbsoluteTime((UInt32)seconds, &back) == noErr && back == when);
}

static void TestClocks(void) {
    AbsoluteTime now = UpTime(), later = AddDurationToAbsolute(500, now);
    Nanoseconds span = AbsoluteDeltaToNanoseconds(later, now);
    UInt64 count;
    memcpy(&count, &span, sizeof count);
    CHECK(count > 499999000 && count < 500001000);
    // Below zero it counts microseconds.
    Duration duration = AbsoluteDeltaToDuration(later, now);
    CHECK(duration == 500 || (duration > -500010 && duration < -499990));
    UInt32 first = TickCount();
    unsigned long last = 0;
    Delay(3, &last);
    CHECK(last >= first + 3 && last < first + 60);
}

// MARK: - Memory

static void *OtherMemError(void *context) { return (void *)(intptr_t)MemError(); }

static void TestMemoryErrors(void) {
    CHECK(!NewHandle(-1));
    CHECK_EQUAL(MemError(), memSCErr);
    // Each thread has its own.
    pthread_t thread;
    void *other = (void *)1;
    pthread_create(&thread, NULL, OtherMemError, NULL);
    pthread_join(thread, &other);
    CHECK_EQUAL((intptr_t)other, 0);
    DisposeHandle(NULL);
    Handle handle = NULL;
    CHECK_EQUAL(HandToHand(&handle), nilHandleErr);
    handle = NewHandle(4);
    CHECK_EQUAL(MemError(), noErr);
    CHECK_EQUAL(PtrToXHand("abc", handle, -1), memSCErr);
    DisposeHandle(handle);
}

static void TestHandles(void) {
    Handle handle = NewHandleClear(8);
    CHECK(handle && GetHandleSize(handle) == 8 && !(*handle)[7]);
    HLock(handle);
    CHECK_EQUAL((UInt8)HGetState(handle), 0x80);
    // A little more fits where the handle is.
    char *place = *handle;
    SetHandleSize(handle, 10);
    CHECK(MemError() == noErr && *handle == place);
    HUnlock(handle);
    HSetState(handle, (SInt8)0xFF);
    CHECK_EQUAL((UInt8)HGetState(handle), 0xA0);
    HSetState(handle, 0);
    CHECK(PtrToXHand("abc", handle, 3) == noErr && PtrAndHand("de", handle, 2) == noErr && GetHandleSize(handle) == 5 && !memcmp(*handle, "abcde", 5));
    Handle copy = handle;
    CHECK(HandToHand(&copy) == noErr && copy != handle && !memcmp(*copy, "abcde", 5));
    CHECK(HandAndHand(copy, handle) == noErr && GetHandleSize(handle) == 10);
    EmptyHandle(copy);
    CHECK(!*copy);
    ReallocateHandle(copy, 6);
    CHECK(MemError() == noErr && GetHandleSize(copy) == 6 && IsHandleValid(copy));
    DisposeHandle(copy);
    DisposeHandle(handle);
}

static void TestPointers(void) {
    Ptr pointer = NewPtrClear(20);
    CHECK(pointer && GetPtrSize(pointer) >= 20 && IsPointerValid(pointer));
    SetPtrSize(pointer, 3);
    CHECK_EQUAL(MemError(), noErr);
    DisposePtr(pointer);
    char *other = malloc(8);
    CHECK(IsPointerValid(other) && GetPtrSize(other) == 0);
    free(other);
}

// MARK: - Collections

static OSErr Write(SInt32 size, void *data, void *context) {
    [(__bridge NSMutableData *)context appendBytes:data length:(NSUInteger)size];
    return noErr;
}
static NSUInteger readAt;
static OSErr ReadBack(SInt32 size, void *data, void *context) {
    [(__bridge NSData *)context getBytes:data range:NSMakeRange(readAt, (NSUInteger)size)];
    readAt += (NSUInteger)size;
    return noErr;
}

static void TestCollections(void) {
    Collection collection = NewCollection();
    CHECK(collection && CountCollectionOwners(collection) == 1 && CountCollectionItems(collection) == 0);
    CHECK_EQUAL(AddCollectionItem(collection, 'bbbb', 2, 3, "two"), noErr);
    CHECK_EQUAL(AddCollectionItem(collection, 'aaaa', 5, 4, "five"), noErr);
    CHECK_EQUAL(AddCollectionItem(collection, 'bbbb', 1, 3, "one"), noErr);
    // With no bytes the item is empty.
    CHECK_EQUAL(AddCollectionItem(collection, 'cccc', 1, 9, NULL), noErr);
    SInt32 size = 77;
    CHECK(GetCollectionItem(collection, 'cccc', 1, &size, NULL) == noErr && size == 0);
    char text[8] = "";
    size = sizeof text;
    CHECK(GetCollectionItem(collection, 'aaaa', 5, &size, text) == noErr && size == 4 && !memcmp(text, "five", 4));
    size = sizeof text;
    CHECK(GetTaggedCollectionItem(collection, 'bbbb', 1, &size, text) == noErr && !memcmp(text, "one", 3));
    CHECK_EQUAL(GetCollectionItem(collection, 'zzzz', 5, NULL, NULL), collectionItemNotFoundErr);
    CHECK_EQUAL(GetIndexedCollectionItem(collection, 99, NULL, NULL), collectionIndexRangeErr);
    CHECK_EQUAL(CountCollectionTags(collection), 3);
    CHECK_EQUAL(CountTaggedCollectionItems(collection, 'bbbb'), 2);

    NSMutableData *data = [NSMutableData data];
    CollectionFlattenUPP flatten = NewCollectionFlattenUPP(Write), unflatten = NewCollectionFlattenUPP(ReadBack);
    CHECK_EQUAL(FlattenCollection(collection, flatten, (__bridge void *)data), noErr);
    Collection copy = NewCollection();
    readAt = 0;
    CHECK_EQUAL(UnflattenCollection(copy, unflatten, (__bridge void *)data), noErr);
    CHECK_EQUAL(CountCollectionItems(copy), 4);
    DisposeCollectionFlattenUPP(flatten);
    DisposeCollectionFlattenUPP(unflatten);
    EmptyCollection(copy);
    CHECK_EQUAL(CountCollectionItems(copy), 0);
    DisposeCollection(copy);
    CHECK(CloneCollection(collection) == collection && CountCollectionOwners(collection) == 2);
    DisposeCollection(collection);
    DisposeCollection(collection);
}

static void TestCollectionAttributes(void) {
    Collection collection = NewCollection();
    AddCollectionItem(collection, 'aaaa', 1, 1, "x");
    CHECK_EQUAL(SetCollectionItemInfo(collection, 'aaaa', 1, 0x80000001, 0x80000001), noErr);
    CHECK_EQUAL(AddCollectionItem(collection, 'aaaa', 1, 1, "y"), collectionItemLockedErr);
    CHECK_EQUAL(RemoveCollectionItem(collection, 'aaaa', 1), noErr);
    AddCollectionItem(collection, 'aaaa', 1, 1, "x");
    SetIndexedCollectionItemInfo(collection, 1, 0xFFFFFFFF, 0xFFFFFFFF);
    SInt32 attributes = 0;
    CHECK_EQUAL(GetCollectionItemInfo(collection, 'aaaa', 1, NULL, NULL, &attributes), noErr);
    CHECK_EQUAL((UInt32)attributes, 0xC7FFFFFF);
    DisposeCollection(collection);
}

// MARK: - The system

static void TestGestalt(void) {
    SInt32 value = 0;
    CHECK(Gestalt(gestaltSystemVersionMajor, &value) == noErr && value == [NSProcessInfo processInfo].operatingSystemVersion.majorVersion);
    CHECK(Gestalt(gestaltPhysicalRAMSizeInMegabytes, &value) == noErr && value > 0);
    CHECK_EQUAL(Gestalt('zzzz', &value), gestaltUndefSelectorErr);
    CHECK_EQUAL(NewGestaltValue('tstv', 7), noErr);
    CHECK(Gestalt('tstv', &value) == noErr && value == 7);
    CHECK_EQUAL(SetGestaltValue('tstv', 8), noErr);
    CHECK(Gestalt('tstv', &value) == noErr && value == 8);
    CHECK_EQUAL(DeleteGestaltValue('tstv'), noErr);
    CHECK_EQUAL(Gestalt('tstv', &value), gestaltUndefSelectorErr);
}

static void TestSystem(void) {
    MachineLocation location;
    memset(&location, 0x11, sizeof location);
    ReadLocation(&location);
    SInt32 offset = (SInt32)[NSTimeZone localTimeZone].secondsFromGMT;
    CHECK_EQUAL((SInt32)(location.u.gmtDelta << 8) >> 8, offset);
    CHECK_EQUAL((location.u.gmtDelta >> 24) & 0xFF, [NSTimeZone localTimeZone].isDaylightSavingTime ? 0x80 : 0);
    CHECK_EQUAL(location.u.gmtDelta >> 32, offset < 0 ? -1 : 0);
    CHECK(!strcmp(GetMacOSStatusErrorString(fnfErr), "fnfErr") && !strcmp(GetMacOSStatusErrorString(123456), ""));
    CHECK_EQUAL(GetScriptManagerVariable(4), 7);
    CHECK(SetScriptManagerVariable(4, 5) == noErr && GetScriptManagerVariable(4) == 5);
    SetScriptManagerVariable(4, 7);
    // No handler is kept.
    CHECK(!InstallExceptionHandler((ExceptionHandlerTPP)CompareAndSwap) && !InstallExceptionHandler(NULL));
    UInt16 values[2] = {0x1234, 0x5678};
    CHECK_EQUAL(CoreEndianFlipData(0, 'zzzz', 0, values, sizeof values, true), handlerNotFoundErr);
}

static void TestLowMemory(void) {
    SInt16 old = LMGetMemErr();
    LMSetMemErr(-108);
    CHECK(LMGetMemErr() == -108 && MemError() == -108);
    LMSetMemErr(old);
    CHECK_EQUAL(LMGetBootDrive(), -100);
    CHECK_EQUAL(LMGetApFontID(), 3);
    CHECK_EQUAL(LMGetSysFontSize(), 13);
}

// MARK: - Threads and tasks

static int order;
static void *Cooperative(void *context) {
    int *steps = context;
    for (int step = 0; step < 2; step++) steps[step] = ++order, YieldToAnyThread();
    return context;
}

static void TestThreads(void) {
    ThreadID mainThread = 0, thread = 0;
    CHECK(GetCurrentThread(&mainThread) == noErr && mainThread != kNoThreadID);
    int steps[2] = {0};
    void *result = NULL;
    ThreadEntryUPP entry = NewThreadEntryUPP(Cooperative);
    CHECK_EQUAL(NewThread(kCooperativeThread, entry, steps, 0, 0, &result, &thread), noErr);
    CHECK_EQUAL(steps[0], 0);
    YieldToAnyThread();
    CHECK(steps[0] && !steps[1] && !result);
    YieldToAnyThread();
    YieldToAnyThread();
    CHECK(steps[1] && result == steps);
    CHECK_EQUAL(NewThread(kPreemptiveThread, entry, steps, 0, 0, NULL, &thread), paramErr);

    // To one that isn't ready.
    steps[0] = 0;
    CHECK_EQUAL(NewThread(kCooperativeThread, entry, steps, 0, kNewSuspend, NULL, &thread), noErr);
    ThreadState state = 0;
    CHECK(GetThreadState(thread, &state) == noErr && state == kStoppedThreadState);
    CHECK_EQUAL(YieldToThread(thread), noErr);
    CHECK_EQUAL(steps[0], 0);
    CHECK_EQUAL(DisposeThread(thread, NULL, false), noErr);
    CHECK_EQUAL(DisposeThread(thread, NULL, false), threadNotFoundErr);
    CHECK_EQUAL(ThreadEndCritical(), threadProtocolErr);
    DisposeThreadEntryUPP(entry);
}

static _Atomic int fired;
static void Fired(TMTaskPtr task) { fired++; }
static void Again(TMTaskPtr task) {
    usleep(20000);
    if (++fired < 5) PrimeTimeTask((QElemPtr)task, 50);
}

static void TestTimeTasks(void) {
    TMTask task;
    memset(&task, 0, sizeof task);
    task.tmAddr = NewTimerUPP(Fired);
    QElemPtr element = (QElemPtr)&task;
    CHECK_EQUAL(InstallTimeTask(element), noErr);
    fired = 0;
    CHECK_EQUAL(PrimeTimeTask(element, 20), noErr);
    // Doesn't put it off.
    CHECK_EQUAL(PrimeTimeTask(element, 5000), noErr);
    for (int wait = 0; wait < 100 && !fired; wait++) usleep(10000);
    CHECK_EQUAL(fired, 1);
    CHECK_EQUAL(RemoveTimeTask(element), noErr);

    // What is left, in microseconds, or in milliseconds when those are too many.
    InstallTimeTask(element);
    PrimeTimeTask(element, 5000);
    RemoveTimeTask(element);
    CHECK(task.tmCount < -4000000 && task.tmCount >= -5000000);
    InstallTimeTask(element);
    PrimeTimeTask(element, 3000000);
    RemoveTimeTask(element);
    CHECK(task.tmCount > 2990000 && task.tmCount <= 3000000);

    // An extended task counts from when it was due: five times 50 ms, though each call takes 20, the last one
    // too.
    UnsignedWide start, end;
    memset(&task, 0, sizeof task);
    task.tmAddr = NewTimerUPP(Again);
    fired = 0;
    Microseconds(&start);
    InstallXTimeTask(element);
    PrimeTimeTask(element, 50);
    for (int wait = 0; wait < 5000 && fired < 5; wait++) usleep(1000);
    Microseconds(&end);
    CHECK(fired == 5 && end.lo - start.lo >= 269000 && end.lo - start.lo < 330000);
    RemoveTimeTask(element);
}

static OSStatus Add(void *parameter) { return (OSStatus)(intptr_t)parameter + 1; }
static OSStatus Doze(void *parameter) {
    usleep(100000);
    return 3;
}

static void TestTasks(void) {
    MPQueueID queue;
    MPTaskID task;
    void *first = NULL, *second = NULL, *result = NULL;
    CHECK(MPProcessors() > 0);
    CHECK_EQUAL(MPCreateQueue(&queue), noErr);
    CHECK_EQUAL(MPWaitOnQueue(queue, &first, &second, &result, kDurationImmediate), kMPTimeoutErr);
    CHECK_EQUAL(MPCreateTask(Add, (void *)20, 0, queue, (void *)1, (void *)2, 0, &task), noErr);
    CHECK_EQUAL(MPWaitOnQueue(queue, &first, &second, &result, 5000), noErr);
    CHECK((intptr_t)first == 1 && (intptr_t)second == 2 && (intptr_t)result == 21);
    // One made suspended runs all the same.
    CHECK_EQUAL(MPCreateTask(Add, NULL, 0, queue, NULL, NULL, kMPCreateTaskSuspendedMask, &task), noErr);
    CHECK_EQUAL(MPWaitOnQueue(queue, NULL, NULL, &result, 5000), noErr);
    // One told to end goes on until it does.
    CHECK_EQUAL(MPCreateTask(Doze, NULL, 0, queue, NULL, NULL, 0, &task), noErr);
    CHECK_EQUAL(MPSetExceptionHandler(task, queue), kMPInvalidIDErr);
    CHECK_EQUAL(MPTerminateTask(task, -5), noErr);
    CHECK_EQUAL(MPTerminateTask(task, -5), kMPInsufficientResourcesErr);
    CHECK(MPWaitOnQueue(queue, NULL, NULL, &result, 5000) == noErr && (intptr_t)result == 3);
    CHECK_EQUAL(MPDeleteQueue(queue), noErr);

    MPSemaphoreID semaphore;
    CHECK_EQUAL(MPCreateSemaphore(2, 1, &semaphore), noErr);
    CHECK_EQUAL(MPWaitOnSemaphore(semaphore, kDurationImmediate), noErr);
    CHECK_EQUAL(MPWaitOnSemaphore(semaphore, kDurationImmediate), kMPTimeoutErr);
    CHECK_EQUAL(MPDeleteSemaphore(semaphore), noErr);
    MPEventID event;
    MPEventFlags flags = 0;
    CHECK(MPCreateEvent(&event) == noErr && MPSetEvent(event, 5) == noErr && MPWaitForEvent(event, &flags, 0) == noErr && flags == 5);
    CHECK_EQUAL(MPDeleteEvent(event), noErr);
    MPCriticalRegionID region;
    CHECK(MPCreateCriticalRegion(&region) == noErr && MPEnterCriticalRegion(region, kDurationForever) == noErr && MPExitCriticalRegion(region) == noErr);
    CHECK_EQUAL(MPDeleteCriticalRegion(region), noErr);
    char *block = MPAllocateAligned(100, kMPAllocate16ByteAligned, kMPAllocateClearMask);
    CHECK(block && !((uintptr_t)block & 15) && !block[99] && MPGetAllocatedBlockSize(block) >= 100);
    MPFree(block);
}

// MARK: - Text

static void TestCharacters(void) {
    UniChar digit = '7', letter = 'a';
    UCCharPropertyValue value = 99;
    CHECK(UCGetCharProperty(&digit, 1, kUCCharPropTypeDecimalDigitValue, &value) == noErr && value == 7);
    CHECK(UCGetCharProperty(&letter, 1, kUCCharPropTypeGenlCategory, &value) == noErr && value == kUCGenlCatLetterLowercase);
    CHECK(UCGetCharProperty(&letter, 1, kUCCharPropTypeDecimalDigitValue, &value) == paramErr && value == 0);
    // There is no such property.
    CHECK_EQUAL(UCGetCharProperty(&letter, 1, 77, &value), resNotFound);
}

static void TestEncodings(void) {
    TextEncoding encoding = CreateTextEncoding(kTextEncodingUnicodeDefault, 3, kUnicodeUTF8Format);
    CHECK_EQUAL(GetTextEncodingBase(encoding), kTextEncodingUnicodeDefault);
    CHECK_EQUAL(GetTextEncodingVariant(encoding), 3);
    CHECK_EQUAL(GetTextEncodingFormat(encoding), kUnicodeUTF8Format);
    // The numbers from 0xFF00 up stay as they are.
    CHECK_EQUAL(ResolveDefaultTextEncoding(0xFFFE), 0xFFFE);
    TextEncoding best = 0, other = 0;
    CHECK(NearestMacTextEncodings(kTextEncodingISOLatin1, &best, &other) == noErr && best == 0xFC && other == kTextEncodingMacRoman);
    ItemCount count = 0;
    CHECK(TECCountWebTextEncodings(verUS, &count) == noErr && count > 0);
    CHECK(TECCountWebTextEncodings(verJapan, &count) == noErr && count > 0);
    // Not every region has a list.
    CHECK(TECCountWebTextEncodings(100, &count) != noErr || count == 0);
    Str255 name;
    CHECK(TECGetTextEncodingInternetName(kTextEncodingShiftJIS, name) == noErr && PLstrcmp(name, P("Shift_JIS")) == 0);
    CHECK(TECGetTextEncodingFromInternetName(&encoding, P("utf-8")) == noErr && GetTextEncodingFormat(encoding) == kUnicodeUTF8Format);
    ScriptCode script = -9;
    LangCode language = -9;
    CHECK(RevertTextEncodingToScriptInfo(kTextEncodingMacJapanese, &script, &language, NULL) == noErr && script == 1);
    CHECK(UpgradeScriptInfoToTextEncoding(smJapanese, kTextLanguageDontCare, kTextRegionDontCare, NULL, &encoding) == noErr && encoding == kTextEncodingMacJapanese);
}

static void TestLocales(void) {
    LocaleRef locale = NULL;
    char text[64] = "";
    CHECK_EQUAL(LocaleRefFromLocaleString("fr_CA", &locale), noErr);
    CHECK(LocaleRefGetPartString(locale, kLocaleLanguageMask, sizeof text, text) == noErr && !strcmp(text, "fr"));
    CHECK(LocaleRefGetPartString(locale, kLocaleRegionMask, sizeof text, text) == noErr && strstr(text, "CA"));
    LangCode language = -9;
    RegionCode region = -9;
    CHECK(LocaleStringToLangAndRegionCodes("de_DE", &language, &region) == noErr && language == 2 && region == 3);
    CHECK(LocaleRefFromLangOrRegionCode(2, 3, &locale) == noErr);
    CHECK(LocaleRefGetPartString(locale, kLocaleAllPartsMask, sizeof text, text) == noErr && !strcmp(text, "de_DE"));
    // Numbers that stand for none.
    CHECK(LocaleRefFromLangOrRegionCode(500, 500, &locale) != noErr);
    CHECK(LocaleRefGetPartString(locale, kLocaleAllPartsMask, sizeof text, text) == noErr && !strcmp(text, "en_US"));
}

static void TestUnicodeConverter(void) {
    TextToUnicodeInfo toUnicode;
    UnicodeToTextInfo toText;
    CHECK_EQUAL(CreateTextToUnicodeInfoByEncoding(kTextEncodingMacRoman, &toUnicode), noErr);
    CHECK_EQUAL(CreateUnicodeToTextInfoByEncoding(kTextEncodingMacRoman, &toText), noErr);
    UniChar characters[16];
    ByteCount read = 0, written = 0;
    CHECK_EQUAL(ConvertFromTextToUnicode(toUnicode, 3, "a\x8E.", 0, 0, NULL, NULL, NULL, sizeof characters, &read, &written, characters), noErr);
    CHECK(read == 3 && written == 6 && characters[1] == 0xE9);
    char text[16];
    CHECK_EQUAL(ConvertFromUnicodeToText(toText, 6, characters, 0, 0, NULL, NULL, NULL, sizeof text, &read, &written, text), noErr);
    CHECK(read == 6 && written == 3 && !memcmp(text, "a\x8E.", 3));
    // Line feeds become returns only on the way to text.
    CHECK_EQUAL(ConvertFromTextToUnicode(toUnicode, 2, "a\n", kUnicodeMapLineFeedToReturnMask, 0, NULL, NULL, NULL, sizeof characters,
                                         &read, &written, characters), paramErr);
    characters[0] = '\n';
    // And only with loose mappings.
    CHECK(ConvertFromUnicodeToText(toText, 2, characters, kUnicodeMapLineFeedToReturnMask, 0, NULL, NULL, NULL, sizeof text, &read, &written, text) == noErr && text[0] == '\n');
    CHECK(ConvertFromUnicodeToText(toText, 2, characters, kUnicodeMapLineFeedToReturnMask | kUnicodeLooseMappingsMask, 0, NULL, NULL, NULL, sizeof text, &read, &written, text) == noErr);
    CHECK_EQUAL(text[0], '\r');
    UniChar chinese = 0x4E2D;
    CHECK_EQUAL(ConvertFromUnicodeToText(toText, 2, &chinese, 0, 0, NULL, NULL, NULL, sizeof text, &read, &written, text), kTECUnmappableElementErr);
    DisposeTextToUnicodeInfo(&toUnicode);
    DisposeUnicodeToTextInfo(&toText);
    CHECK(!toUnicode && !toText);
}

static void TestTextConverter(void) {
    TECObjectRef converter = NULL;
    TextEncoding utf8 = CreateTextEncoding(kTextEncodingUnicodeDefault, 0, kUnicodeUTF8Format), utf16 = CreateTextEncoding(kTextEncodingUnicodeDefault, 0, kUnicodeUTF16Format);
    CHECK_EQUAL(TECCreateConverter(&converter, utf8, utf16), noErr);
    UInt8 out[64];
    ByteCount read = 0, written = 0;
    CHECK_EQUAL(TECConvertText(converter, (ConstTextPtr) "\xC3\xA9", 2, &read, out, sizeof out, &written), noErr);
    CHECK(read == 2 && written == 2 && *(UniChar *)out == 0xE9);
    CHECK_EQUAL(TECDisposeConverter(converter), noErr);
    CHECK_EQUAL(TECCreateConverter(&converter, utf8, kTextEncodingShiftJIS), noErr);
    CHECK_EQUAL(TECConvertText(converter, (ConstTextPtr) "\xE3\x81\x82", 3, &read, out, sizeof out, &written), noErr);
    CHECK(written == 2 && out[0] == 0x82 && out[1] == 0xA0);
    TECDisposeConverter(converter);
    // Bytes that no character has.
    CHECK_EQUAL(TECCreateConverter(&converter, utf8, utf16), noErr);
    CHECK(TECConvertText(converter, (ConstTextPtr) "a\xFF" "b", 3, &read, out, sizeof out, &written) == noErr && written == 6 && ((UniChar *)out)[1] == 0xFFFD);
    TECDisposeConverter(converter);
    // A number that is no encoding, and a format of Unicode that there is no converter for.
    CHECK_EQUAL(TECCreateConverter(&converter, 0x777, utf16), kTextUnsupportedEncodingErr);
    CHECK_EQUAL(TECCreateConverter(&converter, kTextEncodingMultiRun, utf16), paramErr);
    CHECK_EQUAL(TECCreateConverter(&converter, CreateTextEncoding(kTextEncodingUnicodeDefault, 0, 9), utf16), kTextUnsupportedEncodingErr);
}

// MARK: Keys

/// A layout made for this, with three keys: "a", or "A" with Shift; the dead key of an acute accent; and "x". Offsets are
/// in the comments.
static const struct {
    UInt16 format, version;
    UInt32 features, keyboards;
    UInt32 first, last, modifiers, characters, states, terminators, sequences; // 12
    UInt16 modifierFormat, defaultTable;                                       // 40
    UInt32 combinations;
    UInt8 tables[4];
    UInt16 characterFormat, keys;                                              // 52
    UInt32 tableCount, tableOffsets[2];
    UInt16 plain[3], shifted[3];                                               // 68, 74
    UInt16 stateFormat, stateCount;                                            // 80
    UInt32 stateOffsets[2];
    UInt16 accent[4], letter[6];                                               // 92, 100
    UInt16 terminatorFormat, terminatorCount, terminator, end;                 // 112
} layout = {
    kUCKeyLayoutHeaderFormat, 0x100, 0, 1, 0, 0xFFFFFFFF, 40, 52, 80, 112, 0,
    kUCKeyModifiersToTableNumFormat, 0, 3, {0, 0, 1, 0},
    kUCKeyToCharTableIndexFormat, 3, 2, {68, 74}, {0x4001, 0x4000, 'x'}, {'A', 0x4000, 'X'},
    kUCKeyStateRecordsIndexFormat, 2, {92, 100}, {0xFFFF, 1, 0, 0}, {'a', 0, 1, kUCKeyStateEntryTerminalFormat, 1, 0xE1},
    kUCKeyStateTerminatorsFormat, 1, 0xB4, 0,
};

static NSString *Key(UInt16 key, UInt16 action, UInt32 modifiers, OptionBits options, UInt32 *dead) {
    UniChar characters[4];
    UniCharCount count = 9;
    CHECK_EQUAL(UCKeyTranslate((const UCKeyboardLayout *)&layout, key, action, modifiers, 40, options, dead, 4, &count, characters), noErr);
    return [NSString stringWithCharacters:characters length:MIN(count, 4)];
}

static void TestKeyTranslation(void) {
    UInt32 dead = 0;
    CHECK([Key(0, kUCKeyActionDown, 0, 0, &dead) isEqual:@"a"] && [Key(0, kUCKeyActionDown, 2, 0, &dead) isEqual:@"A"]);
    CHECK([Key(1, kUCKeyActionDown, 0, 0, &dead) isEqual:@""] && dead != 0);
    CHECK([Key(0, kUCKeyActionDown, 0, 0, &dead) isEqual:@"\u00E1"]);
    // A repeat completes the dead key again.
    CHECK([Key(0, kUCKeyActionAutoKey, 0, 0, &dead) isEqual:@"\u00E1"]);
    dead = 0;
    Key(1, kUCKeyActionDown, 0, 0, &dead);
    CHECK([Key(2, kUCKeyActionDown, 0, 0, &dead) isEqual:@"\u00B4x"] && dead == 0);
    CHECK([Key(1, kUCKeyActionDown, 0, kUCKeyTranslateNoDeadKeysMask, &dead) isEqual:@"\u00B4"] && dead == 0);
    // Letting a key go gives its text too.
    CHECK([Key(0, kUCKeyActionUp, 0, 0, &dead) isEqual:@"a"] && [Key(1, kUCKeyActionUp, 0, 0, &dead) isEqual:@"\u00B4"]);
}

// MARK: Comparing and breaking

static UniCharCount Characters(NSString *string, UniChar *characters) {
    [string getCharacters:characters range:NSMakeRange(0, string.length)];
    return string.length;
}

static SInt32 Compared(NSString *first, NSString *second, UCCollateOptions options, Boolean *equal) {
    UniChar a[32], b[32];
    SInt32 result = 99;
    CHECK_EQUAL(UCCompareTextDefault(options, a, Characters(first, a), b, Characters(second, b), equal, &result), noErr);
    return result;
}

static void TestCollation(void) {
    Boolean equal = 9;
    CHECK(Compared(@"a", @"b", 0, &equal) == -2 && !equal);
    CHECK(Compared(@"a", @"A", kUCCollateComposeInsensitiveMask | kUCCollateCaseInsensitiveMask, &equal) < 0 && equal);
    CHECK(Compared(@"file2", @"file10", kUCCollateDigitsOverrideMask | kUCCollateDigitsAsNumberMask, &equal) < 0 && !equal);
    // Without options that leave out differences, punctuation counts, though the order says it sorts alike.
    CHECK(Compared(@"a b", @"ab", 0, &equal) == -1 && !equal);
    CHECK(Compared(@"a", @"\uFF41", 0, &equal) == -1 && !equal);

    CollatorRef collator = NULL;
    CHECK_EQUAL(UCCreateCollator(NULL, 0, kUCCollateStandardOptions, &collator), noErr);
    UniChar a[8], b[8];
    UCCollationValue first[64], second[64];
    ItemCount firstCount = 0, secondCount = 0;
    SInt32 result = 0;
    CHECK_EQUAL(UCGetCollationKey(collator, a, Characters(@"abc", a), 64, &firstCount, first), noErr);
    CHECK_EQUAL(UCGetCollationKey(collator, b, Characters(@"Abd", b), 64, &secondCount, second), noErr);
    CHECK(UCCompareCollationKeys(first, firstCount, second, secondCount, &equal, &result) == noErr && result < 0 && !equal);
    CHECK(UCDisposeCollator(&collator) == noErr && !collator);
}

static void TestTextBreaks(void) {
    TextBreakLocatorRef locator = NULL;
    CHECK_EQUAL(UCCreateTextBreakLocator(NULL, 0, kUCTextBreakWordMask | kUCTextBreakParagraphMask | kUCTextBreakClusterMask, &locator), noErr);
    UniChar text[32];
    UniCharCount length = Characters(@"One two.\nThree", text);
    UniCharArrayOffset place = 99;
    CHECK(UCFindTextBreak(locator, kUCTextBreakWordMask, kUCTextBreakLeadingEdgeMask, text, length, 0, &place) == noErr && place == 3);
    CHECK(UCFindTextBreak(locator, kUCTextBreakParagraphMask, kUCTextBreakLeadingEdgeMask, text, length, 2, &place) == noErr && place == 9);
    // Going back, ahead of the return.
    CHECK(UCFindTextBreak(locator, kUCTextBreakParagraphMask, kUCTextBreakLeadingEdgeMask | kUCTextBreakGoBackwardsMask, text, length, 12, &place) == noErr);
    CHECK_EQUAL(place, 8);
    CHECK(UCDisposeTextBreakLocator(&locator) == noErr && !locator);
}

static Boolean Item(UInt32 index, void *list, void *context, CFStringRef *string, UCTypeSelectOptions *options) {
    NSArray *items = (__bridge NSArray *)list;
    if (index >= items.count) return false;
    *string = (__bridge CFStringRef)items[index];
    return true;
}

static void TestTypeSelect(void) {
    UCTypeSelectRef selector = NULL;
    NSArray *items = @[ @"apple", @"banana", @"cherry" ];
    CHECK_EQUAL(UCTypeSelectCreateSelector(NULL, 0, kUCCollateStandardOptions, &selector), noErr);
    Boolean updated = false;
    UInt32 found = 99;
    CHECK(UCTypeSelectAddKeyToSelector(selector, CFSTR("c"), 10, &updated) == noErr && updated);
    CHECK(UCTypeSelectFindItem(selector, 3, (__bridge void *)items, NULL, NewIndexToUCStringUPP(Item), &found) == noErr && found == 2);
    // A second without a key starts over.
    CHECK(!UCTypeSelectWouldResetBuffer(selector, CFSTR("b"), 10.5) && UCTypeSelectWouldResetBuffer(selector, CFSTR("b"), 11.5));
    CHECK(UCTypeSelectAddKeyToSelector(selector, CFSTR("b"), 20, &updated) == noErr);
    CHECK(UCTypeSelectFindItem(selector, 3, (__bridge void *)items, NULL, NewIndexToUCStringUPP(Item), &found) == noErr && found == 1);
    CHECK(UCTypeSelectReleaseSelector(&selector) == noErr && !selector);
}

// MARK: - Files

/// The folder for these tests' files.
static NSString *folder;

static NSString *Path(NSString *name) { return [folder stringByAppendingPathComponent:name]; }
static void Make(NSString *name, NSString *contents) { [contents writeToFile:Path(name) atomically:NO encoding:NSUTF8StringEncoding error:NULL]; }
static NSString *Contents(NSString *name) { return [NSString stringWithContentsOfFile:Path(name) encoding:NSUTF8StringEncoding error:NULL]; }
static BOOL Exists(NSString *name) { return access(Path(name).fileSystemRepresentation, F_OK) == 0; }
static FSRef Ref(NSString *name) {
    FSRef ref;
    memset(&ref, 0, sizeof ref);
    CHECK_EQUAL(FSPathMakeRef((const UInt8 *)Path(name).fileSystemRepresentation, &ref, NULL), noErr);
    return ref;
}
static NSString *PathOf(const FSRef *ref) {
    UInt8 path[PATH_MAX] = "";
    return FSRefMakePath(ref, path, sizeof path) == noErr ? @((char *)path) : nil;
}
static HFSUniStr255 Name(NSString *string) {
    HFSUniStr255 name;
    name.length = (UInt16)Characters(string, name.unicode);
    return name;
}

static void TestFileReferences(void) {
    Make(@"a file", @"x");
    FSRef file = Ref(@"a file"), parent = Ref(@""), other;
    CHECK([PathOf(&file) isEqual:Path(@"a file")]);
    // The system's reference is of no use after this.
    UInt8 path[PATH_MAX];
    FSRef spent = Ref(@"a file");
    CHECK_EQUAL(FSRefMakePath(&spent, path, 4), fnfErr);
    file = Ref(@"a file");
    HFSUniStr255 name = Name(@"a file"), missing = Name(@"missing");
    CHECK(FSMakeFSRefUnicode(&parent, name.length, name.unicode, kTextEncodingUnknown, &other) == noErr && FSCompareFSRefs(&file, &other) == noErr);
    CHECK_EQUAL(FSMakeFSRefUnicode(&parent, missing.length, missing.unicode, kTextEncodingUnknown, &other), fnfErr);
    // An empty name is the folder.
    CHECK(FSMakeFSRefUnicode(&parent, 0, missing.unicode, kTextEncodingUnknown, &other) == noErr && FSCompareFSRefs(&parent, &other) == noErr);
    CHECK(FSCompareFSRefs(&parent, &file) != noErr);
    Boolean isDirectory = false;
    CHECK(FSPathMakeRef((const UInt8 *)folder.fileSystemRepresentation, &other, &isDirectory) == noErr && isDirectory);
    CHECK_EQUAL(FSPathMakeRef((const UInt8 *)Path(@"missing").fileSystemRepresentation, &other, NULL), fnfErr);
    // It goes with a file that is renamed.
    name = Name(@"b file");
    CHECK_EQUAL(FSRenameUnicode(&file, name.length, name.unicode, kTextEncodingUnknown, &other), noErr);
    CHECK([PathOf(&file) isEqual:Path(@"b file")] && FSCompareFSRefs(&file, &other) == noErr);
    // What a reference holds is the same for CFURL, which has functions of its own for them.
    CFURLRef url = CFURLCreateFromFSRef(NULL, &file);
    CHECK(url && [((__bridge NSURL *)url).path.lastPathComponent isEqual:@"b file"]);
    if (url) CFRelease(url);
    CHECK(CFURLGetFSRef((__bridge CFURLRef)[NSURL fileURLWithPath:Path(@"b file")], &other) && FSCompareFSRefs(&file, &other) == noErr);
    unlink(Path(@"b file").fileSystemRepresentation);
    CHECK(!FSIsFSRefValid(&file) && FSIsFSRefValid(&parent));
}

static void TestCatalogInformation(void) {
    Make(@"info", @"12345");
    FSRef file = Ref(@"info"), parent;
    FSCatalogInfo info;
    HFSUniStr255 name;
    FSSpec spec;
    memset(&spec, 0x5A, sizeof spec);
    memset(&info, 0, sizeof info);
    CHECK_EQUAL(FSGetCatalogInfo(&file, kFSCatInfoGettableInfo, &info, &name, &spec, &parent), noErr);
    CHECK([[NSString stringWithCharacters:name.unicode length:name.length] isEqual:@"info"]);
    CHECK([PathOf(&parent) isEqual:folder]);
    CHECK(info.dataLogicalSize == 5 && !(info.nodeFlags & kFSNodeIsDirectoryMask) && info.sharingFlags == 0 && info.userPrivileges == 0);
    CHECK_EQUAL(info.textEncodingHint, kTextEncodingMacUnicode);
    // The specification isn't filled in.
    CHECK_EQUAL(((UInt8 *)&spec)[0], 0x5A);

    FileInfo *finder = (FileInfo *)&info.finderInfo;
    finder->fileType = 'TEXT', finder->fileCreator = 'ttxt';
    info.nodeFlags |= kFSNodeLockedMask;
    CHECK_EQUAL(FSSetCatalogInfo(&file, kFSCatInfoFinderInfo | kFSCatInfoNodeFlags, &info), noErr);
    UInt8 bytes[32] = {0};
    CHECK(getxattr(Path(@"info").fileSystemRepresentation, XATTR_FINDERINFO_NAME, bytes, 32, 0, 0) == 32 && !memcmp(bytes, "TEXTttxt", 8));
    struct stat status;
    CHECK(stat(Path(@"info").fileSystemRepresentation, &status) == 0 && status.st_flags & UF_IMMUTABLE);
    info.nodeFlags &= ~kFSNodeLockedMask;
    CHECK_EQUAL(FSSetCatalogInfo(&file, kFSCatInfoNodeFlags, &info), noErr);

    // The date of the content is set, that of the last use stays.
    FSCatalogInfo before, after;
    FSGetCatalogInfo(&file, kFSCatInfoAllDates, &before, NULL, NULL, NULL);
    after = before;
    after.contentModDate.lowSeconds -= 1000, after.accessDate.lowSeconds -= 5000;
    CHECK_EQUAL(FSSetCatalogInfo(&file, kFSCatInfoContentMod | kFSCatInfoAccessDate, &after), noErr);
    FSGetCatalogInfo(&file, kFSCatInfoAllDates, &info, NULL, NULL, NULL);
    CHECK_EQUAL(info.contentModDate.lowSeconds, before.contentModDate.lowSeconds - 1000);
    CHECK_EQUAL(info.accessDate.lowSeconds, before.accessDate.lowSeconds);
}

static void TestFileObjects(void) {
    FSRef parent = Ref(@""), file, made, other;
    HFSUniStr255 name = Name(@"made"), second = Name(@"second"), directory = Name(@"directory");
    CHECK_EQUAL(FSCreateFileUnicode(&parent, name.length, name.unicode, 0, NULL, &file, NULL), noErr);
    CHECK_EQUAL(FSCreateFileUnicode(&parent, name.length, name.unicode, 0, NULL, &file, NULL), dupFNErr);
    CHECK_EQUAL(FSCreateDirectoryUnicode(&parent, directory.length, directory.unicode, 0, NULL, &made, NULL, NULL), noErr);
    CHECK_EQUAL(FSRenameUnicode(&file, second.length, second.unicode, kTextEncodingUnknown, &other), noErr);
    CHECK(Exists(@"second") && !Exists(@"made"));
    CHECK_EQUAL(FSMoveObject(&other, &made, &file), noErr);
    CHECK(Exists(@"directory/second") && !Exists(@"second"));
    CHECK_EQUAL(FSDeleteObject(&made), fBsyErr);
    // Today's volumes can't.
    FSRef one = Ref(@"directory/second");
    Make(@"two", @"2");
    FSRef two = Ref(@"two");
    CHECK_EQUAL(FSExchangeObjects(&one, &two), paramErr);
    CHECK_EQUAL(FSDeleteObject(&one), noErr);
    CHECK_EQUAL(FSDeleteObject(&made), noErr);
    CHECK_EQUAL(FSDeleteObject(&made), fnfErr);
}

static void TestIterators(void) {
    mkdir(Path(@"many").fileSystemRepresentation, 0755);
    for (int index = 0; index < 5; index++) Make([NSString stringWithFormat:@"many/%d", index], @"");
    FSRef many = Ref(@"many"), refs[10];
    FSIterator iterator = NULL;
    CHECK_EQUAL(FSOpenIterator(&many, kFSIterateFlat, &iterator), noErr);
    ItemCount count = 0;
    Boolean changed = 9;
    CHECK(FSGetCatalogInfoBulk(iterator, 3, &count, &changed, 0, NULL, refs, NULL, NULL) == noErr && count == 3);
    // That the folder changed isn't told.
    Make(@"many/5", @"");
    OSErr status = FSGetCatalogInfoBulk(iterator, 10, &count, &changed, 0, NULL, refs, NULL, NULL);
    CHECK(status == errFSNoMoreItems && count >= 2 && !changed);
    CHECK_EQUAL(FSCloseIterator(iterator), noErr);
    CHECK_EQUAL(FSOpenIterator(&many, kFSIterateSubtree, &iterator), errFSBadIteratorFlags);
    CHECK_EQUAL(FSOpenIterator(&many, kFSIterateFlat, &iterator), noErr);
    FSSearchParams search = {.searchBits = 0};
    CHECK_EQUAL(FSCatalogSearch(iterator, &search, 10, &count, &changed, 0, NULL, refs, NULL, NULL), errFSOperationNotSupported);
    FSCloseIterator(iterator);
}

static void TestForks(void) {
    Make(@"fork", @"0123456789");
    FSRef file = Ref(@"fork");
    HFSUniStr255 data, resource;
    CHECK(FSGetDataForkName(&data) == noErr && data.length == 0 && FSGetResourceForkName(&resource) == noErr && resource.length == 13);
    FSIORefNum fork = 0, second = 0;
    // One writer at a time.
    CHECK_EQUAL(FSOpenFork(&file, 0, NULL, fsRdWrPerm, &fork), noErr);
    CHECK_EQUAL(FSOpenFork(&file, 0, NULL, fsRdWrPerm, &second), opWrErr);
    CHECK(FSOpenFork(&file, 0, NULL, fsRdPerm, &second) == noErr && FSCloseFork(second) == noErr);
    char bytes[32] = "";
    ByteCount actual = 0;
    CHECK(FSReadFork(fork, fsFromStart, 3, 4, bytes, &actual) == noErr && actual == 4 && !memcmp(bytes, "3456", 4));
    SInt64 place = 0;
    CHECK(FSGetForkPosition(fork, &place) == noErr && place == 7);
    CHECK(FSReadFork(fork, fsAtMark, 0, 10, bytes, &actual) == eofErr && actual == 3);
    // Before the start, and past the end.
    CHECK_EQUAL(FSSetForkPosition(fork, fsFromStart, -1), posErr);
    CHECK_EQUAL(FSSetForkPosition(fork, fsFromStart, 5), noErr);
    CHECK_EQUAL(FSSetForkPosition(fork, fsFromMark, -9), eofErr);
    CHECK_EQUAL(FSSetForkPosition(fork, fsFromStart, 50), eofErr);
    CHECK(FSGetForkPosition(fork, &place) == noErr && place == 10);
    CHECK(FSWriteFork(fork, fsFromStart, 8, 4, "ABCD", &actual) == noErr && actual == 4);
    CHECK(FSGetForkSize(fork, &place) == noErr && place == 12);
    CHECK_EQUAL(FSSetForkSize(fork, fsFromLEOF, -6), noErr);
    UInt64 allocated = 99;
    CHECK(FSAllocateFork(fork, kFSAllocDefaultFlags, fsFromStart, 0, 3, &allocated) == noErr && allocated == 0);
    CHECK_EQUAL(FSFlushFork(fork), noErr);
    CHECK_EQUAL(FSLockRange(fork, fsFromStart, 0, 2, NULL) == noErr, false);
    CHECK_EQUAL(FSCloseFork(fork), noErr);
    CHECK_EQUAL(FSCloseFork(fork), fnOpnErr);
    CHECK([Contents(@"fork") isEqual:@"012345"]);

    // Only one with bytes is there already.
    CHECK_EQUAL(FSCreateFork(&file, data.length, data.unicode), errFSForkExists);
    CHECK_EQUAL(FSCreateFork(&file, resource.length, resource.unicode), noErr);
    CHECK_EQUAL(FSOpenFork(&file, resource.length, resource.unicode, fsRdWrPerm, &fork), noErr);
    CHECK_EQUAL(FSWriteFork(fork, fsFromStart, 0, 3, "res", &actual), noErr);
    FSCloseFork(fork);
    CHECK(getxattr(Path(@"fork").fileSystemRepresentation, XATTR_RESOURCEFORK_NAME, bytes, 32, 0, 0) == 3 && !memcmp(bytes, "res", 3));
}

static void TestReplacing(void) {
    Make(@"old", @"old");
    Make(@"new", @"new");
    chmod(Path(@"old").fileSystemRepresentation, 0600);
    setxattr(Path(@"old").fileSystemRepresentation, "org.example.old", "o", 1, 0, 0);
    setxattr(Path(@"new").fileSystemRepresentation, "org.example.new", "n", 1, 0, 0);
    FSRef old = Ref(@"old"), replacement = Ref(@"new"), result;
    CHECK_EQUAL(FSReplaceObject(&old, &replacement, NULL, NULL, NULL, 0, &result), noErr);
    CHECK([Contents(@"old") isEqual:@"new"] && !Exists(@"new") && [PathOf(&result) isEqual:Path(@"old")]);
    const char *path = Path(@"old").fileSystemRepresentation;
    struct stat status;
    CHECK(getxattr(path, "org.example.old", NULL, 0, 0, 0) == 1 && getxattr(path, "org.example.new", NULL, 0, 0, 0) == 1);
    CHECK(stat(path, &status) == 0 && (status.st_mode & 0777) == 0600);
}

static void TestFileOperations(void) {
    mkdir(Path(@"tree").fileSystemRepresentation, 0755);
    mkdir(Path(@"target").fileSystemRepresentation, 0755);
    Make(@"tree/leaf", @"leaf");
    FSRef tree = Ref(@"tree"), target = Ref(@"target"), copy;
    CHECK_EQUAL(FSCopyObjectSync(&tree, &target, NULL, &copy, kFSFileOperationDefaultOptions), noErr);
    CHECK([Contents(@"target/tree/leaf") isEqual:@"leaf"] && [PathOf(&copy) isEqual:Path(@"target/tree")]);
    CHECK_EQUAL(FSCopyObjectSync(&tree, &target, CFSTR("other"), &copy, kFSFileOperationDefaultOptions), noErr);
    CHECK_EQUAL(FSMoveObjectSync(&copy, &tree, CFSTR("moved"), NULL, kFSFileOperationDefaultOptions), noErr);
    CHECK(Exists(@"tree/moved/leaf") && !Exists(@"target/other"));
    char *result = NULL;
    CHECK_EQUAL(FSPathCopyObjectSync(Path(@"tree/leaf").fileSystemRepresentation, Path(@"target").fileSystemRepresentation, CFSTR("leaf 2"), &result, 0), noErr);
    CHECK(result && [@(result) isEqual:Path(@"target/leaf 2")]);
    free(result);
    CHECK(FSPathCopyObjectSync(Path(@"missing").fileSystemRepresentation, Path(@"target").fileSystemRepresentation, NULL, NULL, 0) != noErr);
}

static void TestFileSecurity(void) {
    Make(@"secured", @"");
    chmod(Path(@"secured").fileSystemRepresentation, 0640);
    FSRef file = Ref(@"secured");
    FSCatalogInfo info;
    memset(&info, 0, sizeof info);
    CHECK_EQUAL(FSGetCatalogInfo(&file, kFSCatInfoPermissions, &info, NULL, NULL, NULL), noErr);
    CHECK((info.permissions.mode & 0777) == 0640 && info.permissions.userID == getuid());
    FSFileSecurityRef security = FSFileSecurityCreate(NULL);
    CHECK(security && CFGetTypeID(security) == FSFileSecurityGetTypeID());
    UInt16 mode = 0;
    CHECK(FSFileSecuritySetMode(security, 0755) == noErr && FSFileSecurityGetMode(security, &mode) == noErr && mode == 0755);
    UInt32 owner = 0;
    CHECK(FSFileSecurityGetOwner(security, &owner) != noErr);
    CHECK(FSFileSecuritySetOwner(security, 501) == noErr && FSFileSecurityGetOwner(security, &owner) == noErr && owner == 501);
    if (security) CFRelease(security);
}

static _Atomic int completed;
static void Completed(ParmBlkPtr block) { completed++; }

static void TestParameterBlocks(void) {
    Make(@"block", @"block");
    FSRef file = Ref(@"block"), other;
    FSCatalogInfo info;
    FSRefParam reference;
    memset(&reference, 0, sizeof reference);
    reference.ref = &file, reference.whichInfo = kFSCatInfoDataSizes, reference.catInfo = &info, reference.parentRef = &other;
    CHECK(PBGetCatalogInfoSync(&reference) == noErr && reference.ioResult == noErr && info.dataLogicalSize == 5 && [PathOf(&other) isEqual:folder]);
    FSForkIOParam fork;
    char bytes[8] = "";
    memset(&fork, 0, sizeof fork);
    fork.ref = &file, fork.permissions = fsRdPerm;
    CHECK_EQUAL(PBOpenForkSync(&fork), noErr);
    fork.positionMode = fsFromStart, fork.positionOffset = 1, fork.requestCount = 3, fork.buffer = bytes;
    CHECK(PBReadForkSync(&fork) == noErr && fork.actualCount == 3 && !strcmp(bytes, "loc"));
    // The block has the place after what was read.
    CHECK_EQUAL(fork.positionOffset, 4);
    fork.positionOffset = 0;
    fork.ioCompletion = NewIOCompletionUPP(Completed);
    PBReadForkAsync(&fork);
    for (int wait = 0; wait < 500 && !completed; wait++) usleep(10000);
    CHECK(completed == 1 && fork.ioResult == noErr);
    fork.ioCompletion = NULL;
    CHECK_EQUAL(PBCloseForkSync(&fork), noErr);
}

static void TestVolumes(void) {
    FSVolumeInfo info;
    HFSUniStr255 name;
    FSRef root, home = Ref(@"");
    FSCatalogInfo node;
    CHECK_EQUAL(FSGetCatalogInfo(&home, kFSCatInfoVolume, &node, NULL, NULL, NULL), noErr);
    CHECK_EQUAL(FSGetVolumeInfo(node.volume, 0, NULL, kFSVolInfoGettableInfo, &info, &name, &root), noErr);
    CHECK(info.totalBytes > info.freeBytes && info.blockSize > 0 && name.length > 0);
    // The system's volume is -100, and that of the data, where the users' files are, is the same.
    FSRef slash, users;
    FSPathMakeRef((const UInt8 *)"/", &slash, NULL), FSPathMakeRef((const UInt8 *)"/Users", &users, NULL);
    CHECK(FSGetCatalogInfo(&slash, kFSCatInfoVolume, &node, NULL, NULL, NULL) == noErr && node.volume == -100);
    CHECK(FSGetCatalogInfo(&users, kFSCatInfoVolume, &node, NULL, NULL, NULL) == noErr && node.volume == -100);
    CHECK_EQUAL(FSGetVolumeInfo(-9999, 0, NULL, 0, NULL, NULL, NULL), nsvErr);
    ByteCount size = 9;
    CHECK(FSGetVolumeMountInfoSize(-100, &size) != noErr);
    CFStringRef disk = NULL;
    FSVolumeRefNum volume = 0;
    CHECK(FSCopyDiskIDForVolume(-100, &disk) == noErr && disk && FSGetVolumeForDiskID(disk, &volume) == noErr && volume == -100);
    if (disk) CFRelease(disk);
}

static void TestFolders(void) {
    FSRef found;
    CHECK(FSFindFolder(kUserDomain, kPreferencesFolderType, kDontCreateFolder, &found) == noErr && [PathOf(&found).lastPathComponent isEqual:@"Preferences"]);
    CHECK(FSFindFolder(kSystemDomain, kFontsFolderType, kDontCreateFolder, &found) == noErr && [PathOf(&found) isEqual:@"/System/Library/Fonts"]);
    CHECK(FSFindFolder(kLocalDomain, kDomainLibraryFolderType, kDontCreateFolder, &found) == noErr && [PathOf(&found) isEqual:@"/Library"]);
    CHECK_EQUAL(FSFindFolder(kUserDomain, 'zzzz', kDontCreateFolder, &found), fnfErr);
    FolderType types[400];
    UInt32 count = 0;
    CHECK(GetFolderTypes(400, &count, types) == noErr && count > 50);
    CHECK_EQUAL(FSFindFolder(kOnSystemDisk, kSystemDesktopFolderType, kDontCreateFolder, &found), -4270);
    HFSUniStr255 name;
    CHECK_EQUAL(GetFolderNameUnicode(kOnSystemDisk, kPreferencesFolderType, NULL, &name), unimpErr);
    // A type of this program's own.
    CHECK_EQUAL(AddFolderDescriptor('tstf', 0, kRelativeFolder, kPreferencesFolderType, 0, 0, P("Test folder"), true), noErr);
    CHECK_EQUAL(FSFindFolder(kUserDomain, 'tstf', kDontCreateFolder, &found), fnfErr);
    CHECK_EQUAL(RemoveFolderDescriptor('tstf'), noErr);
}

static void TestAliases(void) {
    mkdir(Path(@"links").fileSystemRepresentation, 0755);
    Make(@"links/original", @"1");
    FSRef target = Ref(@"links/original"), from = Ref(@""), found;
    AliasHandle alias = NULL;
    Boolean changed = 9;
    CHECK_EQUAL(FSNewAlias(&from, &target, &alias), noErr);
    CHECK(alias && GetAliasSize(alias) == GetHandleSize((Handle)alias));
    CHECK(FSResolveAlias(NULL, alias, &found, &changed) == noErr && FSCompareFSRefs(&target, &found) == noErr);
    SetAliasUserType(alias, 'user');
    CHECK_EQUAL(GetAliasUserType(alias), 'user');
    // Says that the record changed, though it is the same.
    CHECK(FSUpdateAlias(&from, &target, alias, &changed) == noErr && changed);
    CFStringRef path = NULL;
    HFSUniStr255 name;
    CHECK(FSCopyAliasInfo(alias, &name, NULL, &path, NULL, NULL) == noErr && path && [(__bridge NSString *)path hasSuffix:@"links/original"]);
    if (path) CFRelease(path);

    // A target that was renamed isn't found; one that has its path now is.
    rename(Path(@"links/original").fileSystemRepresentation, Path(@"links/renamed").fileSystemRepresentation);
    CHECK_EQUAL(FSResolveAlias(NULL, alias, &found, &changed), fnfErr);
    Make(@"links/original", @"2");
    CHECK(FSResolveAlias(NULL, alias, &found, &changed) == noErr && [PathOf(&found) isEqual:Path(@"links/original")]);
    // One that is found by its place beside another file, which moved along with it.
    SetAliasUserType(alias, 0);
    mkdir(Path(@"moved").fileSystemRepresentation, 0755);
    Make(@"moved/from", @"");
    Make(@"links/from", @"");
    FSRef beside = Ref(@"links/from"), moved = Ref(@"moved/from");
    target = Ref(@"links/original");
    CHECK_EQUAL(FSUpdateAlias(&beside, &target, alias, &changed), noErr);
    rename(Path(@"links/original").fileSystemRepresentation, Path(@"moved/original").fileSystemRepresentation);
    CHECK(FSResolveAlias(&moved, alias, &found, &changed) == noErr && changed && [PathOf(&found) isEqual:Path(@"moved/original")]);
    // The record is for that one now.
    CHECK(FSResolveAlias(NULL, alias, &found, &changed) == noErr && [PathOf(&found) isEqual:Path(@"moved/original")]);
    // The record comes even where the target isn't there.
    AliasHandle missing = NULL;
    CHECK(FSNewAliasMinimalUnicode(&from, name.length, name.unicode, &missing, NULL) == fnfErr && missing);
    DisposeHandle((Handle)missing);
    DisposeHandle((Handle)alias);
    Boolean isAlias = 9, isFolder = 9;
    CHECK(FSIsAliasFile(&from, &isAlias, &isFolder) == noErr && !isAlias && isFolder);
}

static void TestResources(void) {
    FSRef parent = Ref(@""), file;
    HFSUniStr255 name = Name(@"resources"), fork;
    FSGetResourceForkName(&fork);
    CHECK_EQUAL(FSCreateResourceFile(&parent, name.length, name.unicode, 0, NULL, fork.length, fork.unicode, &file, NULL), noErr);
    ResFileRefNum reference = 0;
    CHECK_EQUAL(FSOpenResourceFile(&file, fork.length, fork.unicode, fsRdWrPerm, &reference), noErr);
    CHECK_EQUAL(CurResFile(), reference);
    Handle handle = NewHandle(5);
    memcpy(*handle, "hello", 5);
    AddResource(handle, 'tstr', 128, P("Greeting"));
    CHECK(ResError() == noErr && Count1Resources('tstr') == 1 && Unique1ID('tstr') != 128);
    CloseResFile(reference);

    reference = FSOpenResFile(&file, fsRdPerm);
    CHECK(ResError() == noErr && reference > 0);
    // Opened only for reading, the map doesn't say so.
    CHECK_EQUAL(GetResFileAttrs(reference) & mapReadOnly, 0);
    handle = Get1Resource('tstr', 128);
    CHECK(handle && GetHandleSize(handle) == 5 && !memcmp(*handle, "hello", 5) && Get1NamedResource('tstr', P("greeting")) == handle);
    short number = 0;
    ResType type = 0;
    Str255 text;
    GetResInfo(handle, &number, &type, text);
    CHECK(number == 128 && type == 'tstr' && PLstrcmp(text, P("Greeting")) == 0);
    // An ID that isn't there is no error, a name or an index is.
    CHECK(!Get1Resource('tstr', 99) && ResError() == noErr);
    CHECK(!Get1NamedResource('tstr', P("none")) && ResError() == resNotFound);
    CHECK(!Get1IndResource('tstr', 9) && ResError() == resNotFound);
    CloseResFile(reference);
}

static int notified;
static FNMessage lastMessage;
static void Changed(FNMessage message, OptionBits flags, void *context, FNSubscriptionRef subscription) { notified++, lastMessage = message; }

static void TestFileNotifications(void) {
    FSRef watched = Ref(@"");
    FNSubscriptionRef subscription = NULL;
    FNSubscriptionUPP changed = NewFNSubscriptionUPP(Changed);
    CHECK_EQUAL(FNSubscribe(&watched, changed, NULL, kNilOptions, &subscription), noErr);
    CHECK_EQUAL(FNNotify(&watched, kFNDirectoryModifiedMessage, kNilOptions), noErr);
    for (int wait = 0; wait < 30 && !notified; wait++) CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.1, true);
    CHECK(notified >= 1 && lastMessage == kFNDirectoryModifiedMessage);
    // There is no other message.
    CHECK_EQUAL(FNNotify(&watched, 99, kNilOptions), paramErr);
    CHECK_EQUAL(FNUnsubscribe(subscription), noErr);
}

static void TestBackup(void) {
    mkdir(Path(@"excluded").fileSystemRepresentation, 0755);
    Make(@"excluded/child", @"");
    CFURLRef item = (__bridge CFURLRef)[NSURL fileURLWithPath:Path(@"excluded")], child = (__bridge CFURLRef)[NSURL fileURLWithPath:Path(@"excluded/child")];
    Boolean byPath = 9;
    CHECK(!CSBackupIsItemExcluded(item, &byPath) && !byPath);
    CHECK_EQUAL(CSBackupSetItemExcluded(item, true, false), noErr);
    CHECK(CSBackupIsItemExcluded(item, &byPath) && !byPath && CSBackupIsItemExcluded(child, NULL));
    CHECK_EQUAL(CSBackupSetItemExcluded(item, false, false), noErr);
    CHECK(!CSBackupIsItemExcluded(item, NULL));
    CHECK_EQUAL(CSBackupSetItemExcluded((__bridge CFURLRef)[NSURL fileURLWithPath:Path(@"missing")], true, false), 100000 + ENOENT);
    CHECK_EQUAL(CSBackupSetItemExcluded((__bridge CFURLRef)[NSURL URLWithString:@"http://example.org/"], true, false), writErr);
}

// MARK: - Components

static OSStatus openResult;
static short lastSelector;
static ComponentResult Sum(Handle storage, long a, long b) { return (ComponentResult)(a + b + (storage ? 1000 : 0)); }
static ComponentResult Work(ComponentParameters *parameters, Handle storage) {
    lastSelector = parameters->what;
    switch (parameters->what) {
        case kComponentOpenSelect: return openResult;
        case kComponentCloseSelect: return noErr;
        case kComponentVersionSelect: return 7;
        case 5: return CallComponentFunctionWithStorage(storage, parameters, NewComponentFunctionUPP((ProcPtr)Sum, 0xFF0));
        default: return badComponentSelector;
    }
}

static Component Register(OSType type, OSType subtype, UInt32 flags, SInt16 global, Handle name) {
    ComponentDescription description = {type, subtype, 'test', flags, 0};
    return RegisterComponent(&description, NewComponentRoutineUPP(Work), global, name, NULL, NULL);
}

static void TestComponents(void) {
    Handle name = NewHandle(4), info = NewHandle(2);
    memcpy(*name, P("abc"), 4);
    SInt32 seed = GetComponentListModSeed();
    ComponentDescription looking = {'tstc', 0, 0, 0, 0}, found;
    // The system asks those registered before the first look through the list.
    CHECK_EQUAL(CountComponents(&looking), 0);
    lastSelector = 0;
    // One isn't asked whether it is to be registered, and is added a second time.
    Component component = Register('tstc', 'aaaa', cmpWantsRegisterMessage, 0, name);
    CHECK(component && lastSelector == 0 && GetComponentListModSeed() != seed);
    Component again = Register('tstc', 'aaaa', cmpWantsRegisterMessage, registerComponentNoDuplicates, name);
    CHECK(again && again != component);
    CHECK_EQUAL(CountComponents(&looking), 2);
    CHECK(FindNextComponent(NULL, &looking) == again && FindNextComponent(again, &looking) == component && !FindNextComponent(component, &looking));
    CHECK_EQUAL(SetDefaultComponent(component, 0), noErr);
    CHECK(FindNextComponent(NULL, &looking) == component);
    // It has a name but no information.
    Handle text = NewHandle(0);
    CHECK_EQUAL(GetComponentInfo(component, &found, text, info, NULL), noErr);
    CHECK(found.componentSubType == 'aaaa' && found.componentFlags == cmpWantsRegisterMessage && found.componentFlagsMask != 0);
    CHECK_EQUAL(GetHandleSize(text), 4);
    CHECK(!memcmp(*text, P("abc"), 4));
    CHECK_EQUAL(GetHandleSize(info), 2);

    ComponentInstance instance = OpenComponent(component);
    CHECK(instance && CountComponentInstances(component) == 1);
    CHECK_EQUAL(CallComponentVersion(instance), 7);
    CHECK_EQUAL(CallComponentCanDo(instance, 5), badComponentSelector);
    struct {
        UInt8 flags, size;
        SInt16 what;
        UInt32 padding;
        long parameters[3];
    } call = {0, 24, 5, 0, {(long)instance, 30, 12}};
    CHECK_EQUAL(CallComponentDispatch((ComponentParameters *)&call), 42);
    SetComponentInstanceStorage(instance, info);
    CHECK(GetComponentInstanceStorage(instance) == info);
    CHECK_EQUAL(CallComponentDispatch((ComponentParameters *)&call), 1042);
    SetComponentInstanceError(instance, -5);
    CHECK_EQUAL(GetComponentInstanceError(instance), -5);
    CHECK_EQUAL(GetComponentInstanceError(instance), noErr);
    CHECK_EQUAL(UnregisterComponent(component), validInstancesExist);
    CHECK_EQUAL(CloseComponent(instance), noErr);
    CHECK_EQUAL(CloseComponent(instance), invalidComponentID);

    openResult = -1234;
    CHECK(OpenAComponent(component, &instance) == -1234 && !instance && CountComponentInstances(component) == 0);
    openResult = noErr;
    CHECK(CaptureComponent(component, again) == component && FindNextComponent(NULL, &looking) == again);
    CHECK_EQUAL(UncaptureComponent(component), noErr);
    CHECK_EQUAL(UncaptureComponent(component), componentNotCaptured);
    CHECK_EQUAL(OpenADefaultComponent('none', 0, &instance), cantFindHandler);
    CHECK(UnregisterComponent(component) == noErr && UnregisterComponent(again) == noErr);
    CHECK_EQUAL(UnregisterComponent(component), invalidComponentID);
    DisposeHandle(name), DisposeHandle(info), DisposeHandle(text);
}

int main(void) {
    @autoreleasepool {
        // The path without symbolic links, as references give it.
        char path[PATH_MAX], real[PATH_MAX];
        strlcpy(path, [NSTemporaryDirectory() stringByAppendingPathComponent:@"CarbonCoreTests.XXXXXX"].fileSystemRepresentation, sizeof path);
        if (!mkdtemp(path) || !realpath(path, real)) return 1;
        folder = @(real);
        TestWide();
        TestFixed();
        TestNumbers();
        TestPascalStrings();
        TestBits();
        TestDates();
        TestClocks();
        TestMemoryErrors();
        TestHandles();
        TestPointers();
        TestCollections();
        TestCollectionAttributes();
        TestGestalt();
        TestSystem();
        TestLowMemory();
        TestThreads();
        TestTimeTasks();
        TestTasks();
        TestCharacters();
        TestEncodings();
        TestLocales();
        TestUnicodeConverter();
        TestTextConverter();
        TestKeyTranslation();
        TestCollation();
        TestTextBreaks();
        TestTypeSelect();
        TestFileReferences();
        TestCatalogInformation();
        TestFileObjects();
        TestIterators();
        TestForks();
        TestReplacing();
        TestFileOperations();
        TestFileSecurity();
        TestParameterBlocks();
        TestVolumes();
        TestFolders();
        TestAliases();
        TestResources();
        TestFileNotifications();
        TestBackup();
        TestComponents();
        [[NSFileManager defaultManager] removeItemAtPath:folder error:NULL];
        printf("CarbonCore: %d checks, %d failures\n", checks, failures);
    }
    return failures ? 1 : 0;
}
