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

    puts([NSLocalizedString(@"no such key", @"") UTF8String]);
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
    NSRect rect = NSMakeRect(1, 2, 3, 4);
    printf("rectangles: %g %g %g %g %g %g\n", NSMinX(rect), NSMidX(rect), NSMaxX(rect), NSMinY(rect), NSMidY(rect), NSMaxY(rect));
    int once = 0;
    printf("MIN, MAX, ABS: %d %d %g", MIN(3, MAX(1, 2)), ABS(-4), MAX(2.5, 1));
    printf(", %d evaluated once: %d\n", MAX(++once, 0), once);
}

static void assertions(void) {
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
        assertions();
    }
    return 0;
}
