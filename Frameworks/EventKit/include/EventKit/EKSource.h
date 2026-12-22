#pragma once
#include <os/availability.h>
#import <EventKit/EventKitDefines.h>
#import <EventKit/EKObject.h>
#import <EventKit/EKTypes.h>

@class EKCalendar;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.8))
@interface EKSource : EKObject
@property (readonly, nonatomic) NSString * _Nonnull sourceIdentifier;
@property (readonly, nonatomic) EKSourceType sourceType;
@property (readonly, nonatomic) NSString * _Nonnull title;
@property (readonly, nonatomic) NSSet<EKCalendar *> *calendars API_UNAVAILABLE(macos);
- (nonnull NSSet<EKCalendar *> *)calendarsForEntityType:(EKEntityType)entityType API_AVAILABLE(macos(10.8));
@property (readonly, assign, nonatomic) BOOL isDelegate API_AVAILABLE(macos(13.0));
@end

#ifdef __cplusplus
}
#endif
