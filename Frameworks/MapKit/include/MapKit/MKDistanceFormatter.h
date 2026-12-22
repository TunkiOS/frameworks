#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <CoreLocation/CoreLocation.h>

@class MKDistanceFormatter;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKDistanceFormatterUnits : NSUInteger;
typedef enum MKDistanceFormatterUnits MKDistanceFormatterUnits;

enum API_AVAILABLE(macos(10.9), tvos(9.2)) MKDistanceFormatterUnits : NSUInteger {
    MKDistanceFormatterUnitsDefault,
    MKDistanceFormatterUnitsMetric,
    MKDistanceFormatterUnitsImperial,
    MKDistanceFormatterUnitsImperialWithYards
};
enum __attribute__((enum_extensibility(open))) MKDistanceFormatterUnitStyle : NSUInteger;
typedef enum MKDistanceFormatterUnitStyle MKDistanceFormatterUnitStyle;

enum API_AVAILABLE(macos(10.9), tvos(9.2)) MKDistanceFormatterUnitStyle : NSUInteger {
    MKDistanceFormatterUnitStyleDefault = 0,
    MKDistanceFormatterUnitStyleAbbreviated,
    MKDistanceFormatterUnitStyleFull
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9), tvos(9.2))
@interface MKDistanceFormatter : NSFormatter
- (nonnull NSString *)stringFromDistance:(CLLocationDistance)distance;
- (CLLocationDistance)distanceFromString:(nonnull NSString *)distance;
@property (copy, atomic, null_resettable) NSLocale *locale;
@property (assign, atomic) MKDistanceFormatterUnits units;
@property (assign, atomic) MKDistanceFormatterUnitStyle unitStyle;
@end

#ifdef __cplusplus
}
#endif
