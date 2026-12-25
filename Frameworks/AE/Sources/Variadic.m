// What Swift can't express: functions that take their arguments one after another, and reading such arguments.
#import <AE/AE.h>
#include <stdarg.h>

#define HIDDEN __attribute__((visibility("hidden")))

HIDDEN OSStatus AEBuildDescriptorFromList(AEDesc *dst, AEBuildError *error, const char *src, va_list *list);
HIDDEN OSStatus AEBuildParametersFromList(AppleEvent *event, AEBuildError *error, const char *format, va_list *list);
HIDDEN OSStatus AEBuildAppleEventFromList(AEEventClass theClass, AEEventID theID, DescType addressType, const void *addressData,
                                          Size addressLength, SInt16 returnID, SInt32 transactionID, AppleEvent *result,
                                          AEBuildError *error, const char *paramsFmt, va_list *list);

HIDDEN SInt32 AEArgumentInt32(va_list *list) { return va_arg(*list, SInt32); }
HIDDEN SInt64 AEArgumentInt64(va_list *list) { return va_arg(*list, SInt64); }
HIDDEN long AEArgumentLong(va_list *list) { return va_arg(*list, long); }
HIDDEN double AEArgumentDouble(va_list *list) { return va_arg(*list, double); }
HIDDEN const void *AEArgumentPointer(va_list *list) { return va_arg(*list, const void *); }

/// Builds a descriptor from text and a list of arguments.
OSStatus vAEBuildDesc(AEDesc *dst, AEBuildError *error, const char *src, va_list args) {
    va_list list;
    va_copy(list, args);
    OSStatus status = AEBuildDescriptorFromList(dst, error, src, &list);
    va_end(list);
    return status;
}

/// Builds a descriptor from text and the arguments after it.
OSStatus AEBuildDesc(AEDesc *dst, AEBuildError *error, const char *src, ...) {
    va_list list;
    va_start(list, src);
    OSStatus status = AEBuildDescriptorFromList(dst, error, src, &list);
    va_end(list);
    return status;
}

/// Adds the parameters that text and a list of arguments describe to an event.
OSStatus vAEBuildParameters(AppleEvent *event, AEBuildError *error, const char *format, va_list args) {
    va_list list;
    va_copy(list, args);
    OSStatus status = AEBuildParametersFromList(event, error, format, &list);
    va_end(list);
    return status;
}

/// Adds the parameters that text and the arguments after it describe to an event.
OSStatus AEBuildParameters(AppleEvent *event, AEBuildError *error, const char *format, ...) {
    va_list list;
    va_start(list, format);
    OSStatus status = AEBuildParametersFromList(event, error, format, &list);
    va_end(list);
    return status;
}

/// Makes an event with the parameters that text and a list of arguments describe.
OSStatus vAEBuildAppleEvent(AEEventClass theClass, AEEventID theID, DescType addressType, const void *addressData, Size addressLength,
                            SInt16 returnID, SInt32 transactionID, AppleEvent *result, AEBuildError *error, const char *paramsFmt,
                            va_list args) {
    va_list list;
    va_copy(list, args);
    OSStatus status = AEBuildAppleEventFromList(theClass, theID, addressType, addressData, addressLength, returnID, transactionID, result,
                                                error, paramsFmt, &list);
    va_end(list);
    return status;
}

/// Makes an event with the parameters that text and the arguments after it describe.
OSStatus AEBuildAppleEvent(AEEventClass theClass, AEEventID theID, DescType addressType, const void *addressData, Size addressLength,
                           SInt16 returnID, SInt32 transactionID, AppleEvent *result, AEBuildError *error, const char *paramsFmt, ...) {
    va_list list;
    va_start(list, paramsFmt);
    OSStatus status = AEBuildAppleEventFromList(theClass, theID, addressType, addressData, addressLength, returnID, transactionID, result,
                                                error, paramsFmt, &list);
    va_end(list);
    return status;
}
