#pragma once
#include <os/availability.h>
#include <FSKit/FSKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSFileName : NSObject <NSSecureCoding, NSCopying>
@property (readonly) NSData * _Nonnull data API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (readonly, nullable) NSString *string API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (readonly, copy) NSString * _Nonnull debugDescription API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCString:(nonnull const char *)name API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((objc_designated_initializer)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
- (nonnull instancetype)initWithBytes:(nonnull const char *)bytes length:(NSUInteger)length API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((objc_designated_initializer)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
- (nonnull instancetype)initWithData:(nonnull NSData *)name API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
- (nonnull instancetype)initWithString:(nonnull NSString *)name API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
+ (nonnull instancetype)nameWithCString:(nonnull const char *)name API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
+ (nonnull instancetype)nameWithBytes:(nonnull const char *)bytes length:(NSUInteger)length API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
+ (nonnull instancetype)nameWithData:(nonnull NSData *)name API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
+ (nonnull instancetype)nameWithString:(nonnull NSString *)name API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
@end

#else
int (id);
int (id);
int (id);
int (id);
int (id);
int (id);
int (id);
int (id);
int (id);
#endif

#ifdef __cplusplus
}
#endif
