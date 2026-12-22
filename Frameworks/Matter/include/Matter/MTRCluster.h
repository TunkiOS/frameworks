#pragma once
#include <os/availability.h>
#import <Matter/MTRDefines.h>

typedef void (^ResponseHandler)(id _Nullable __strong, NSError * _Nullable) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
typedef void (^StatusCompletion)(NSError * _Nullable) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
typedef void (^SubscriptionEstablishedHandler)(void) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
typedef void (^MTRStatusCompletion)(NSError * _Nullable);
typedef void (^MTRSubscriptionEstablishedHandler)(void);
@class MTRBaseDevice;
@class MTRDevice;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRCluster : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) NSNumber *endpointID __attribute__((swift_private)) API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRGenericBaseCluster : MTRCluster
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRGenericCluster : MTRCluster
@property (readonly, nonatomic, strong) MTRDevice * _Nonnull device;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRWriteParams : NSObject <NSCopying, NSSecureCoding>
@property (copy, nonatomic, nullable) NSNumber *timedWriteTimeout;
@property (copy, nonatomic, nullable) NSNumber *dataVersion;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRReadParams : NSObject <NSCopying, NSSecureCoding>
@property (getter=shouldFilterByFabric, assign, nonatomic) BOOL filterByFabric API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *minEventNumber API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (getter=shouldAssumeUnknownAttributesReportable, assign, nonatomic) BOOL assumeUnknownAttributesReportable API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRSubscribeParams : MTRReadParams <NSCopying, NSSecureCoding>
@property (getter=shouldReplaceExistingSubscriptions, assign, nonatomic) BOOL replaceExistingSubscriptions API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (getter=shouldResubscribeAutomatically, assign, nonatomic) BOOL resubscribeAutomatically API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull minInterval API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull maxInterval API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (getter=shouldReportEventsUrgently, assign, nonatomic) BOOL reportEventsUrgently API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
- (nonnull instancetype)initWithMinInterval:(nonnull NSNumber *)minInterval maxInterval:(nonnull NSNumber *)maxInterval;
@end

@interface MTRReadParams(Deprecated)
@property (copy, nonatomic, nullable) NSNumber *fabricFiltered API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

@interface MTRSubscribeParams(Deprecated)
@property (copy, nonatomic, nullable) NSNumber *keepPreviousSubscriptions API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *autoResubscribe API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nonnull instancetype)init __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
+ (nonnull instancetype)new __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
@end

#ifdef __cplusplus
}
#endif
