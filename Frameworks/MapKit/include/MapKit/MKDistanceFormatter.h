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

/// What distances are given in.
enum API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.2)) MKDistanceFormatterUnits : NSUInteger {
    /// What the locale uses.
    MKDistanceFormatterUnitsDefault,
    /// Meters and kilometers.
    MKDistanceFormatterUnitsMetric,
    /// Feet and miles.
    MKDistanceFormatterUnitsImperial,
    /// Yards and miles.
    MKDistanceFormatterUnitsImperialWithYards
};
enum __attribute__((enum_extensibility(open))) MKDistanceFormatterUnitStyle : NSUInteger;
typedef enum MKDistanceFormatterUnitStyle MKDistanceFormatterUnitStyle;

/// How units are written.
enum API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.2)) MKDistanceFormatterUnitStyle : NSUInteger {
    /// As there is room.
    MKDistanceFormatterUnitStyleDefault = 0,
    /// Short.
    MKDistanceFormatterUnitStyleAbbreviated,
    /// As words.
    MKDistanceFormatterUnitStyleFull
};

/// Turns distances into text.
__attribute__((visibility("default"))) API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.2))
@interface MKDistanceFormatter : NSFormatter
/// A distance in meters as text.
- (nonnull NSString *)stringFromDistance:(CLLocationDistance)distance;
/// The meters that a text says, or a negative number if it can't be read.
- (CLLocationDistance)distanceFromString:(nonnull NSString *)distance;
/// Whose language to use.
@property (copy, atomic, null_resettable) NSLocale *locale;
/// What distances are given in.
@property (assign, atomic) MKDistanceFormatterUnits units;
/// How units are written.
@property (assign, atomic) MKDistanceFormatterUnitStyle unitStyle;
@end

#ifdef __cplusplus
}
#endif
