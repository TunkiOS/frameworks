#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) OSLogMessageComponentArgumentCategory : NSInteger;
typedef enum OSLogMessageComponentArgumentCategory OSLogMessageComponentArgumentCategory;

enum API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogMessageComponent.ArgumentCategory"))) OSLogMessageComponentArgumentCategory : NSInteger {
    OSLogMessageComponentArgumentCategoryUndefined,
    OSLogMessageComponentArgumentCategoryData,
    OSLogMessageComponentArgumentCategoryDouble,
    OSLogMessageComponentArgumentCategoryInt64,
    OSLogMessageComponentArgumentCategoryString,
    OSLogMessageComponentArgumentCategoryUInt64
};
#else

enum API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogMessageComponent.ArgumentCategory"))) {
    OSLogMessageComponentArgumentCategoryUndefined,
    OSLogMessageComponentArgumentCategoryData,
    OSLogMessageComponentArgumentCategoryDouble,
    OSLogMessageComponentArgumentCategoryInt64,
    OSLogMessageComponentArgumentCategoryString,
    OSLogMessageComponentArgumentCategoryUInt64
};
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default")))
@interface OSLogMessageComponent : NSObject <NSSecureCoding>
@property (readonly, nonatomic) NSString * _Nonnull formatSubstring API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) NSString * _Nonnull placeholder API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) OSLogMessageComponentArgumentCategory argumentCategory API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic, nullable) NSData *argumentDataValue API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) double argumentDoubleValue API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) int64_t argumentInt64Value API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic, nullable) NSNumber *argumentNumberValue API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic, nullable) NSString *argumentStringValue API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) uint64_t argumentUInt64Value API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@end

#endif

#ifdef __cplusplus
}
#endif
