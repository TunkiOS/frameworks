#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MKAddressFilterOption : NSUInteger;
typedef enum MKAddressFilterOption MKAddressFilterOption;

/// Parts of an address.
enum __attribute__((swift_name("MKAddressFilter.Options"))) API_AVAILABLE(ios(18.0), visionos(2.0), tvos(18.0), macos(15.0), watchos(11.0)) MKAddressFilterOption : NSUInteger {
    /// The country.
    MKAddressFilterOptionCountry = 1 << 0,
    /// The state or province.
    MKAddressFilterOptionAdministrativeArea = 1 << 1,
    /// The county.
    MKAddressFilterOptionSubAdministrativeArea = 1 << 2,
    /// The city.
    MKAddressFilterOptionLocality = 1 << 3,
    /// The part of the city.
    MKAddressFilterOptionSubLocality = 1 << 4,
    /// The postal code.
    MKAddressFilterOptionPostalCode = 1 << 5
};

/// Which parts of addresses to find.
API_AVAILABLE(ios(18.0), visionos(2.0), tvos(18.0), macos(15.0), watchos(11.0))
@interface MKAddressFilter : NSObject <NSSecureCoding, NSCopying>
/// All of them.
@property (readonly, nonatomic, class) MKAddressFilter *filterIncludingAll NS_SWIFT_NAME(includingAll) __attribute__((swift_name("includingAll")));
/// None of them.
@property (readonly, nonatomic, class) MKAddressFilter *filterExcludingAll NS_SWIFT_NAME(excludingAll) __attribute__((swift_name("excludingAll")));
/// Only some of them.
- (nonnull instancetype)initIncludingOptions:(MKAddressFilterOption)options __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(including:)")));
/// All but some of them.
- (nonnull instancetype)initExcludingOptions:(MKAddressFilterOption)options __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(excluding:)")));
/// Whether these are found.
- (BOOL)includesOptions:(MKAddressFilterOption)options __attribute__((swift_name("includes(_:)")));
/// Whether these are left out.
- (BOOL)excludesOptions:(MKAddressFilterOption)options __attribute__((swift_name("excludes(_:)")));
@end

#ifdef __cplusplus
}
#endif
