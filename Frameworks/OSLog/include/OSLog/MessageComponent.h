#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) OSLogMessageComponentArgumentCategory : NSInteger;
typedef enum OSLogMessageComponentArgumentCategory OSLogMessageComponentArgumentCategory;

/// The type of an argument.
enum API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogMessageComponent.ArgumentCategory"))) OSLogMessageComponentArgumentCategory : NSInteger {
    /// There is no argument, or it can't be read.
    OSLogMessageComponentArgumentCategoryUndefined,
    /// Bytes.
    OSLogMessageComponentArgumentCategoryData,
    /// A number with a fraction.
    OSLogMessageComponentArgumentCategoryDouble,
    /// A whole number with a sign.
    OSLogMessageComponentArgumentCategoryInt64,
    /// Text.
    OSLogMessageComponentArgumentCategoryString,
    /// A whole number with no sign.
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

/// A piece of a format's text, with the placeholder after it and its argument.
API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default")))
@interface OSLogMessageComponent : NSObject <NSSecureCoding>
/// The text before the placeholder.
@property (readonly, nonatomic) NSString * _Nonnull formatSubstring API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// The placeholder as it was written, such as `%d`.
@property (readonly, nonatomic) NSString * _Nonnull placeholder API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// Which of the values below is the argument.
@property (readonly, nonatomic) OSLogMessageComponentArgumentCategory argumentCategory API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// The argument, if it is bytes.
@property (readonly, nonatomic, nullable) NSData *argumentDataValue API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// The argument, if it has a fraction.
@property (readonly, nonatomic) double argumentDoubleValue API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// The argument, if it is a whole number with a sign.
@property (readonly, nonatomic) int64_t argumentInt64Value API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// The argument as an object, if it is a number.
@property (readonly, nonatomic, nullable) NSNumber *argumentNumberValue API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// The argument as text, if it could be read.
@property (readonly, nonatomic, nullable) NSString *argumentStringValue API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
/// The argument, if it is a whole number with no sign.
@property (readonly, nonatomic) uint64_t argumentUInt64Value API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@end

#endif

#ifdef __cplusplus
}
#endif
