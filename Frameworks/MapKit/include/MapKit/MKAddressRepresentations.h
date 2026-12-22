#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKAddressRepresentationsContextStyle : NSInteger;
typedef enum MKAddressRepresentationsContextStyle MKAddressRepresentationsContextStyle;

/// How much to say besides the city.
enum __attribute__((swift_name("MKAddressRepresentations.ContextStyle"))) API_AVAILABLE(ios(26.0), visionos(26.0), macos(26.0), tvos(26.0), watchos(26.0)) MKAddressRepresentationsContextStyle : NSInteger {
    /// What someone needs who is where the device is.
    MKAddressRepresentationsContextStyleAutomatic,
    /// Little.
    MKAddressRepresentationsContextStyleShort,
    /// Everything.
    MKAddressRepresentationsContextStyleFull
};

/// An address in several ways.
API_AVAILABLE(ios(26.0), visionos(26.0), macos(26.0), tvos(26.0), watchos(26.0))
@interface MKAddressRepresentations : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// All of it, with or without the country, in one line or more.
- (nullable NSString *)fullAddressIncludingRegion:(BOOL)includingRegion singleLine:(BOOL)singleLine __attribute__((swift_name("fullAddress(includingRegion:singleLine:)")));
/// The city.
@property (readonly, copy, nonatomic, nullable) NSString *cityName;
/// The city, and what someone needs to know which one.
@property (readonly, copy, nonatomic, nullable) NSString *cityWithContext;
/// The city, and as much else as a style says.
- (nullable NSString *)cityWithContextUsingStyle:(MKAddressRepresentationsContextStyle)style __attribute__((swift_name("cityWithContext(_:)")));
/// The country.
@property (readonly, copy, nonatomic, nullable) NSString *regionName;
/// The country as a code of two letters.
@property (readonly, copy, nonatomic, nullable) NSString *regionCode __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
