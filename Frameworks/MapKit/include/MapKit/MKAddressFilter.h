#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MKAddressFilterOption : NSUInteger;
typedef enum MKAddressFilterOption MKAddressFilterOption;

enum __attribute__((swift_name("MKAddressFilter.Options"))) API_AVAILABLE(ios(18.0), visionos(2.0), tvos(18.0), macos(15.0), watchos(11.0)) MKAddressFilterOption : NSUInteger {
    MKAddressFilterOptionCountry = 1 << 0,
    MKAddressFilterOptionAdministrativeArea = 1 << 1,
    MKAddressFilterOptionSubAdministrativeArea = 1 << 2,
    MKAddressFilterOptionLocality = 1 << 3,
    MKAddressFilterOptionSubLocality = 1 << 4,
    MKAddressFilterOptionPostalCode = 1 << 5
};

API_AVAILABLE(ios(18.0), visionos(2.0), tvos(18.0), macos(15.0), watchos(11.0))
@interface MKAddressFilter : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nonatomic, class) MKAddressFilter *filterIncludingAll NS_SWIFT_NAME(includingAll) __attribute__((swift_name("includingAll")));
@property (readonly, nonatomic, class) MKAddressFilter *filterExcludingAll NS_SWIFT_NAME(excludingAll) __attribute__((swift_name("excludingAll")));
- (nonnull instancetype)initIncludingOptions:(MKAddressFilterOption)options __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(including:)")));
- (nonnull instancetype)initExcludingOptions:(MKAddressFilterOption)options __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(excluding:)")));
- (BOOL)includesOptions:(MKAddressFilterOption)options __attribute__((swift_name("includes(_:)")));
- (BOOL)excludesOptions:(MKAddressFilterOption)options __attribute__((swift_name("excludes(_:)")));
@end

#ifdef __cplusplus
}
#endif
