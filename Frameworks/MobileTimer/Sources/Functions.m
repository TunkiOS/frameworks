// Swift can't export a function that returns a string or a block to C.
#import <MobileTimer/MTFunctions.h>

extern NSString *MobileTimerLengthText(double seconds, BOOL *hasHours, BOOL showsHundredths) NS_RETURNS_RETAINED __attribute__((visibility("hidden")));

NSString *FormatTime(NSTimeInterval seconds, BOOL *hasHours, BOOL showsHundredths) {
    return MobileTimerLengthText(seconds, hasHours, showsHundredths);
}

MTDateProvider MTCurrentDateProvider(void) {
    return ^{ return [NSDate date]; };
}
