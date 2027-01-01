#pragma once
#include <AE/AEPortableTypes.h>
#include <stdarg.h>
#include <CoreFoundation/CFString.h>
#if defined(__APPLE__)
#include <Availability.h>
#endif

typedef UInt32 AEBuildErrorCode;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    aeBuildSyntaxNoErr = 0,
    aeBuildSyntaxBadToken = 1,
    aeBuildSyntaxBadEOF = 2,
    aeBuildSyntaxNoEOF = 3,
    aeBuildSyntaxBadNegative = 4,
    aeBuildSyntaxMissingQuote = 5,
    aeBuildSyntaxBadHex = 6,
    aeBuildSyntaxOddHex = 7,
    aeBuildSyntaxNoCloseHex = 8,
    aeBuildSyntaxUncoercedHex = 9,
    aeBuildSyntaxNoCloseString = 10,
    aeBuildSyntaxBadDesc = 11,
    aeBuildSyntaxBadData = 12,
    aeBuildSyntaxNoCloseParen = 13,
    aeBuildSyntaxNoCloseBracket = 14,
    aeBuildSyntaxNoCloseBrace = 15,
    aeBuildSyntaxNoKey = 16,
    aeBuildSyntaxNoColon = 17,
    aeBuildSyntaxCoercedList = 18,
    aeBuildSyntaxUncoercedDoubleAt = 19
};

#pragma pack(push, 2)
struct AEBuildError {
    AEBuildErrorCode fError;
    UInt32 fErrorPos;
};
#pragma pack(pop)
typedef struct AEBuildError AEBuildError;
extern OSStatus AEBuildDesc(AEDesc *dst, AEBuildError *error, const char *src, ...) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus vAEBuildDesc(AEDesc *dst, AEBuildError *error, const char *src, va_list args) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEBuildParameters(AppleEvent *event, AEBuildError *error, const char *format, ...) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus vAEBuildParameters(AppleEvent *event, AEBuildError *error, const char *format, va_list args) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEBuildAppleEvent(AEEventClass theClass, AEEventID theID, DescType addressType, const void *addressData, Size addressLength, SInt16 returnID, SInt32 transactionID, AppleEvent *result, AEBuildError *error, const char *paramsFmt, ...) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus vAEBuildAppleEvent(AEEventClass theClass, AEEventID theID, DescType addressType, const void *addressData, Size addressLength, SInt16 returnID, SInt32 transactionID, AppleEvent *resultEvt, AEBuildError *error, const char *paramsFmt, va_list args) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEPrintDescToHandle(const AEDesc *desc, Handle *result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
struct OpaqueAEStreamRef;
typedef struct OpaqueAEStreamRef *AEStreamRef;
extern AEStreamRef AEStreamOpen(void) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEStreamClose(AEStreamRef ref, AEDesc *desc) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEStreamOpenDesc(AEStreamRef ref, DescType newType) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEStreamWriteData(AEStreamRef ref, const void *data, Size length) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEStreamCloseDesc(AEStreamRef ref) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEStreamWriteDesc(AEStreamRef ref, DescType newType, const void *data, Size length) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEStreamWriteAEDesc(AEStreamRef ref, const AEDesc *desc) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEStreamOpenList(AEStreamRef ref) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEStreamCloseList(AEStreamRef ref) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEStreamOpenRecord(AEStreamRef ref, DescType newType) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEStreamSetRecordType(AEStreamRef ref, DescType newType) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEStreamCloseRecord(AEStreamRef ref) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEStreamWriteKeyDesc(AEStreamRef ref, AEKeyword key, DescType newType, const void *data, Size length) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEStreamOpenKeyDesc(AEStreamRef ref, AEKeyword key, DescType newType) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEStreamWriteKey(AEStreamRef ref, AEKeyword key) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern AEStreamRef AEStreamCreateEvent(AEEventClass clazz, AEEventID id, DescType targetType, const void *targetData, Size targetLength, SInt16 returnID, SInt32 transactionID) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern AEStreamRef AEStreamOpenEvent(AppleEvent *event) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEStreamOptionalParam(AEStreamRef ref, AEKeyword key) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
