#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const CalAlarmActionDisplay API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern NSString *const CalAlarmActionEmail API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern NSString *const CalAlarmActionProcedure API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern NSString *const CalAlarmActionSound API_DEPRECATED("No longer supported.", macos(10.5, 10.8));

@interface CalAlarm : NSObject <NSCopying>
+ (id)alarm API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (void)setAcknowledged:(NSDate *)date API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (NSDate *)acknowledged API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (void)setRelatedTo:(NSString *)relatedTo API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (NSString *)relatedTo API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy, nonatomic) NSString *action API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy, nonatomic) NSString *sound API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy, nonatomic) NSString *emailAddress API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy, nonatomic) NSURL *url API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (nonatomic) NSTimeInterval relativeTrigger API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy, nonatomic) NSDate *absoluteTrigger API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (NSDate *)triggerDateRelativeTo:(NSDate *)date API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@end

#ifdef __cplusplus
}
#endif
