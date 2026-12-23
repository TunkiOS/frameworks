#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) OSLogEntrySignpostType : NSInteger;
typedef enum OSLogEntrySignpostType OSLogEntrySignpostType;

/// What a signpost marks.
enum API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogEntrySignpost.SignpostType"))) OSLogEntrySignpostType : NSInteger {
    /// It isn't known.
    OSLogEntrySignpostTypeUndefined,
    /// The start of an interval.
    OSLogEntrySignpostTypeIntervalBegin,
    /// The end of an interval.
    OSLogEntrySignpostTypeIntervalEnd,
    /// A single moment.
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

/// A mark for measuring time.
API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default")))
@interface OSLogEntrySignpost : OSLogEntry <OSLogEntryFromProcess, OSLogEntryWithPayload>
/// What the start and the end of an interval have in common.
@property (readonly, nonatomic) os_signpost_id_t signpostIdentifier API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// The name that was given to it.
@property (readonly, nonatomic) NSString * _Nonnull signpostName API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// What it marks.
@property (readonly, nonatomic) OSLogEntrySignpostType signpostType API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@end

#endif

#ifdef __cplusplus
}
#endif
