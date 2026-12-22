#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKAddressRepresentationsContextStyle : NSInteger;
typedef enum MKAddressRepresentationsContextStyle MKAddressRepresentationsContextStyle;

enum __attribute__((swift_name("MKAddressRepresentations.ContextStyle"))) API_AVAILABLE(ios(26.0), visionos(26.0), macos(26.0), tvos(26.0), watchos(26.0)) MKAddressRepresentationsContextStyle : NSInteger {
    MKAddressRepresentationsContextStyleAutomatic,
    MKAddressRepresentationsContextStyleShort,
    MKAddressRepresentationsContextStyleFull
};

API_AVAILABLE(ios(26.0), visionos(26.0), macos(26.0), tvos(26.0), watchos(26.0))
@interface MKAddressRepresentations : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nullable NSString *)fullAddressIncludingRegion:(BOOL)includingRegion singleLine:(BOOL)singleLine __attribute__((swift_name("fullAddress(includingRegion:singleLine:)")));
@property (readonly, copy, nonatomic, nullable) NSString *cityName;
@property (readonly, copy, nonatomic, nullable) NSString *cityWithContext;
- (nullable NSString *)cityWithContextUsingStyle:(MKAddressRepresentationsContextStyle)style __attribute__((swift_name("cityWithContext(_:)")));
@property (readonly, copy, nonatomic, nullable) NSString *regionName;
@property (readonly, copy, nonatomic, nullable) NSString *regionCode __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
