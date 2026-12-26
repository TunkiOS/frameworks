/* What the inline functions and macros of the sysroot's CoreFoundation and
   Foundation headers do. foundation.txt is what the macOS SDK's give, on
   macOS 27.0; Scripts/test-sysroot-headers.sh compares both with it. Built
   without automatic reference counting. */
#import <Foundation/Foundation.h>

static void counts(void) {
    CFMutableArrayRef array = CFArrayCreateMutable(NULL, 0, NULL);
    CFRetain(array);
    CFRetain(array);
    @autoreleasepool {
        (void)CFBridgingRelease(array);
        printf("CFBridgingRelease: %ld in the pool", CFGetRetainCount(array));
    }
    printf(", %ld after it\n", CFGetRetainCount(array));
    CFBridgingRetain((id)array);
    printf("CFBridgingRetain: %ld\n", CFGetRetainCount(array));
}

static void bytes(void) {
    printf("byte order: %ld %ld\n", NSHostByteOrder(), (long)CFByteOrderGetCurrent());
    printf("NSSwapped: %x %llx\n", NSConvertHostFloatToSwapped(1.0f).v, NSConvertHostDoubleToSwapped(1.0).v);
    printf("NSSwap big: %x %llx\n", NSSwapHostFloatToBig(1.0f).v, NSSwapHostDoubleToBig(1.0).v);
    printf("NSSwap little: %x %llx\n", NSSwapHostFloatToLittle(1.0f).v, NSSwapHostDoubleToLittle(1.0).v);
    printf("CFSwapped: %x %llx\n", CFConvertFloatHostToSwapped(1.0f).v, CFConvertDoubleHostToSwapped(1.0).v);
    printf("back: %g %g\n", CFConvertFloatSwappedToHost(CFConvertFloatHostToSwapped(1.5f)),
           NSSwapBigDoubleToHost(NSSwapHostDoubleToBig(2.5)));
    printf("integers: %x %x %llx %lx\n", NSSwapShort(0x1234), CFSwapInt32HostToBig(0x12345678),
           CFSwapInt64LittleToHost(0x123456789abcdefULL), NSSwapHostLongToBig(1));
}

static void strings(void) {
    UniChar units[2] = { 7, 7 };
    int two = CFStringGetSurrogatePairForLongCharacter(0x1F600, units);
    printf("surrogates: %d %x %x", two, units[0], units[1]);
    int one = CFStringGetSurrogatePairForLongCharacter(0x41, units);
    printf(", %d %x", one, units[0]);
    printf(", %x\n", CFStringGetLongCharacterForSurrogatePair(0xD83D, 0xDE00));
    printf("not pairs: %x %x %x\n", CFStringGetLongCharacterForSurrogatePair(0xD83D, 0x41),
           CFStringGetLongCharacterForSurrogatePair(0xDC00, 0xDC00), CFStringGetLongCharacterForSurrogatePair(0, 0));
    /* QUIRK: past the end of Unicode there is no pair and the unit is the
       low 16 bits, and the units may be null. */
    units[0] = units[1] = 7;
    int past = CFStringGetSurrogatePairForLongCharacter(0x110000, units);
    printf("no pair: %d %x %x, null: %d %d\n", past, units[0], units[1], CFStringGetSurrogatePairForLongCharacter(0x1F600, NULL),
           CFStringGetSurrogatePairForLongCharacter(0x110000, NULL));
    past = CFStringGetSurrogatePairForLongCharacter(0x10FFFFF, units);
    printf("far past: %d %x\n", past, units[0]);
    printf("are surrogates: %d %d %d %d\n", CFStringIsSurrogateHighCharacter(0xDBFF), CFStringIsSurrogateHighCharacter(0xDC00),
           CFStringIsSurrogateLowCharacter(0xDC00), CFStringIsSurrogateLowCharacter(0xE000));

    /* 300 characters outside every 8-bit encoding, read backwards. */
    NSMutableString *string = [NSMutableString string];
    for (int i = 0; i < 300; i++) [string appendFormat:@"%C", (unichar)(0x400 + i)];
    CFStringInlineBuffer buffer;
    CFStringInitInlineBuffer((CFStringRef)string, &buffer, CFRangeMake(10, 200));
    unsigned hash = 0;
    for (int i = 199; i >= 0; i--) hash = hash * 31 + CFStringGetCharacterFromInlineBuffer(&buffer, i);
    printf("inline buffer: %u, outside it %d %d\n", hash, CFStringGetCharacterFromInlineBuffer(&buffer, -1),
           CFStringGetCharacterFromInlineBuffer(&buffer, 200));

    /* Forwards, and back and forth over the ends of what is buffered. */
    CFStringInitInlineBuffer((CFStringRef)string, &buffer, CFRangeMake(5, 290));
    hash = 0;
    for (int i = 0; i < 290; i++)
        for (int j = i; j >= 0 && j > i - 3; j--) hash = hash * 31 + CFStringGetCharacterFromInlineBuffer(&buffer, j);
    printf("inline buffer, both ways: %u\n", hash);

    puts([NSLocalizedString(@"no such key", @"") UTF8String]);
#define MADE [NSString stringWithFormat:@"key %d", 1]
    puts([NSLocalizedString(MADE, @"") UTF8String]);
    puts([NSLocalizedStringFromTable(MADE, MADE, @"") UTF8String]);
    puts([NSLocalizedStringWithDefaultValue(MADE, nil, [NSBundle mainBundle], @"default", @"") UTF8String]);
    puts([[(id)CFCopyLocalizedString(CFSTR("nor this one"), "") autorelease] UTF8String]);
}

static void values(void) {
    /* QUIRK: "not a number" has no digits and a minus sign. */
    NSDecimal nan = [[NSDecimalNumber notANumber] decimalValue], zero = [[NSDecimalNumber zero] decimalValue];
    printf("NSDecimalIsNotANumber: %d %d\n", NSDecimalIsNotANumber(&nan), NSDecimalIsNotANumber(&zero));
    printf("notification flags: %lx %lx %lx\n", CFUserNotificationCheckBoxChecked(3), CFUserNotificationSecureTextField(2),
           CFUserNotificationPopUpSelection(5));
    NSRange range = NSMakeRange(3, 2);
    printf("ranges: %d %d %d %lu %d\n", NSLocationInRange(2, range), NSLocationInRange(4, range), NSLocationInRange(5, range),
           (unsigned long)NSMaxRange(range), NSEqualRanges(range, NSMakeRange(3, 1)));
    NSRange rest = NSMakeRange(5, NSUIntegerMax);
    printf("to the end: %d %d %d %d\n", NSLocationInRange(0, rest), NSLocationInRange(4, rest), NSLocationInRange(5, rest),
           NSLocationInRange(1000, rest));
    NSRect rect = NSMakeRect(1, 2, 3, 4);
    printf("rectangles: %g %g %g %g %g %g\n", NSMinX(rect), NSMidX(rect), NSMaxX(rect), NSMinY(rect), NSMidY(rect), NSMaxY(rect));
    int once = 0;
    printf("MIN, MAX, ABS: %d %d %g", MIN(3, MAX(1, 2)), ABS(-4), MAX(2.5, 1));
    printf(", %d evaluated once: %d\n", MAX(++once, 0), once);
    volatile double none = NAN;
    printf("MIN, MAX of no number: %g %g %g %g\n", MIN(none, 1.0), MIN(1.0, none), MAX(none, 1.0), MAX(1.0, none));
}

/* Instance variables with names the macros might have used for their own. */
@interface Names : NSObject {
    int _least, _other, _most, _signed, left, right, value;
}
@end
@implementation Names
- (void)print {
    _least = left = 1, _other = right = 9, _most = 20, _signed = value = -4;
    printf("names: %d %d %d %d", MIN(5, _least), MAX(5, _most), MIN(_other, _least), ABS(_signed));
    printf(" %d %d %d %d\n", MIN(right, left), MAX(left, right), ABS(value), MAX(MIN(left, right), MIN(MAX(left, 3), right)));
}
@end

/* Prints what a failed assertion tells its handler of where it is. */
@interface Handler : NSAssertionHandler
@end
@implementation Handler
- (void)handleFailureInFunction:(NSString *)function file:(NSString *)file lineNumber:(NSInteger)line
                    description:(NSString *)format, ... {
    printf("%s in %s, %d\n", function.UTF8String, file.lastPathComponent.UTF8String, line > 0);
}
@end
static void fails(int number) {
    NSCAssert(number == 0, @"told");
}

static void assertions(void) {
    NSMutableDictionary *thread = [[NSThread currentThread] threadDictionary];
    [thread setObject:[[Handler new] autorelease] forKey:NSAssertionHandlerKey];
    fails(1);
    [thread removeObjectForKey:NSAssertionHandlerKey];
#define LIST @[@1, @2]
    NSCParameterAssert(LIST);
    NSCAssert1(LIST, @"%@", LIST);
    @try { NSCAssert(1 == 2, @"code %d", 4); }
    @catch (NSException *e) { printf("%s: %s\n", e.name.UTF8String, e.reason.UTF8String); }
    @try { NSCParameterAssert(1 == 2); }
    @catch (NSException *e) { printf("%s: %s\n", e.name.UTF8String, e.reason.UTF8String); }
    NSCAssert1(1 == 1, @"%d", 1);
    NSCAssert(1 == 1, @"holds");
}

int main(void) {
    @autoreleasepool {
        counts();
        bytes();
        strings();
        values();
        [[[Names new] autorelease] print];
        assertions();
    }
    return 0;
}
