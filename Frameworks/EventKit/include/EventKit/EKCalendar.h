#pragma once
#include <os/availability.h>
#import <EventKit/EventKitDefines.h>
#import <EventKit/EKObject.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <EventKit/EKTypes.h>

@class EKEventStore;
@class EKSource;
@class NSColor;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.8))
@interface EKCalendar : EKObject
+ (nonnull EKCalendar *)calendarWithEventStore:(nonnull EKEventStore *)eventStore API_UNAVAILABLE(macos);
+ (nonnull EKCalendar *)calendarForEntityType:(EKEntityType)entityType eventStore:(nonnull EKEventStore *)eventStore API_AVAILABLE(macos(10.8));
@property (nonatomic, strong, null_unspecified) EKSource *source;
@property (readonly, nonatomic) NSString *calendarIdentifier API_AVAILABLE(macos(10.8));
@property (copy, nonatomic) NSString * _Nonnull title;
@property (readonly, nonatomic) EKCalendarType type;
@property (readonly, nonatomic) BOOL allowsContentModifications;
@property (readonly, getter=isSubscribed, nonatomic) BOOL subscribed API_AVAILABLE(macos(10.8));
@property (readonly, getter=isImmutable, nonatomic) BOOL immutable API_AVAILABLE(macos(10.8));
@property (nonatomic, null_unspecified) CGColorRef CGColor API_AVAILABLE(ios(4.0), macos(10.15), watchos(2.0));
@property (copy, nonatomic, null_unspecified) NSColor *color API_AVAILABLE(macos(10.8));
@property (readonly, nonatomic) EKCalendarEventAvailabilityMask supportedEventAvailabilities;
@property (readonly, nonatomic) EKEntityMask allowedEntityTypes API_AVAILABLE(macos(10.8));
@end

#ifdef __cplusplus
}
#endif
