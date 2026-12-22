#pragma once
#include <os/availability.h>
#include <OpenDirectory/OpenDirectory.h>
#ifdef __OBJC__

@class ODQuery;
@class ODNode;

@protocol ODQueryDelegate <NSObject>
- (void)query:(ODQuery *)inQuery foundResults:(NSArray *)inResults error:(NSError *)inError API_AVAILABLE(macos(10.6));
@end

@interface ODQuery : NSObject <NSCopying> {
@private
    void *_internal;
}
+ (ODQuery *)queryWithNode:(ODNode *)inNode forRecordTypes:(id)inRecordTypeOrList attribute:(ODAttributeType)inAttribute matchType:(ODMatchType)inMatchType queryValues:(id)inQueryValueOrList returnAttributes:(id)inReturnAttributeOrList maximumResults:(NSInteger)inMaximumResults error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (instancetype)initWithNode:(ODNode *)inNode forRecordTypes:(id)inRecordTypeOrList attribute:(ODAttributeType)inAttribute matchType:(ODMatchType)inMatchType queryValues:(id)inQueryValueOrList returnAttributes:(id)inReturnAttributeOrList maximumResults:(NSInteger)inMaximumResults error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (NSArray *)resultsAllowingPartial:(BOOL)inAllowPartialResults error:(NSError * *)outError API_AVAILABLE(macos(10.6));
@property (assign, readwrite, nonatomic) id<ODQueryDelegate> delegate API_AVAILABLE(macos(10.6));
- (void)scheduleInRunLoop:(NSRunLoop *)inRunLoop forMode:(NSString *)inMode API_AVAILABLE(macos(10.6));
- (void)removeFromRunLoop:(NSRunLoop *)inRunLoop forMode:(NSString *)inMode API_AVAILABLE(macos(10.6));
- (void)synchronize API_AVAILABLE(macos(10.6));
@property (readwrite, retain) NSOperationQueue *operationQueue API_AVAILABLE(macos(10.6));
@end

#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
int (ODQuery);
int (id);
int (NSArray);
#endif

#ifdef __cplusplus
}
#endif
