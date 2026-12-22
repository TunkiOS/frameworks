#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) OSLogEntrySignpostType : NSInteger;
typedef enum OSLogEntrySignpostType OSLogEntrySignpostType;

enum API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogEntrySignpost.SignpostType"))) OSLogEntrySignpostType : NSInteger {
    OSLogEntrySignpostTypeUndefined,
    OSLogEntrySignpostTypeIntervalBegin,
    OSLogEntrySignpostTypeIntervalEnd,
    OSLogEntrySignpostTypeEvent
};
#else

enum API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogEntrySignpost.SignpostType"))) {
    OSLogEntrySignpostTypeUndefined,
    OSLogEntrySignpostTypeIntervalBegin,
    OSLogEntrySignpostTypeIntervalEnd,
    OSLogEntrySignpostTypeEvent
};
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default")))
@interface OSLogEntrySignpost : OSLogEntry <OSLogEntryFromProcess, OSLogEntryWithPayload>
@property (readonly, nonatomic) os_signpost_id_t signpostIdentifier API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) NSString * _Nonnull signpostName API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) OSLogEntrySignpostType signpostType API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@end

#endif

#ifdef __cplusplus
}
#endif
