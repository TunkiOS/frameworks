#pragma once
#include <os/availability.h>
#include <OpenDirectory/OpenDirectory.h>
#ifdef __OBJC__

@class ODQuery;
@class ODNode;

/// Gets what a query finds.
@protocol ODQueryDelegate <NSObject>
/// More records were found. With nil and no error the search is done.
- (void)query:(ODQuery *)inQuery foundResults:(NSArray *)inResults error:(NSError *)inError API_AVAILABLE(macos(10.6));
@end

/// A search for records.
@interface ODQuery : NSObject <NSCopying> {
@private
    void *_internal;
}
/// Makes a query for records whose attribute matches one of some values. With 0 there is no limit.
+ (ODQuery *)queryWithNode:(ODNode *)inNode forRecordTypes:(id)inRecordTypeOrList attribute:(ODAttributeType)inAttribute matchType:(ODMatchType)inMatchType queryValues:(id)inQueryValueOrList returnAttributes:(id)inReturnAttributeOrList maximumResults:(NSInteger)inMaximumResults error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Makes a query for records whose attribute matches one of some values. With 0 there is no limit.
- (instancetype)initWithNode:(ODNode *)inNode forRecordTypes:(id)inRecordTypeOrList attribute:(ODAttributeType)inAttribute matchType:(ODMatchType)inMatchType queryValues:(id)inQueryValueOrList returnAttributes:(id)inReturnAttributeOrList maximumResults:(NSInteger)inMaximumResults error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Waits for the records, all of them or those that are there.
- (NSArray *)resultsAllowingPartial:(BOOL)inAllowPartialResults error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// What gets the records of a query in the background.
@property (assign, readwrite, nonatomic) id<ODQueryDelegate> delegate API_AVAILABLE(macos(10.6));
/// Starts the query. The delegate is called by a run loop.
- (void)scheduleInRunLoop:(NSRunLoop *)inRunLoop forMode:(NSString *)inMode API_AVAILABLE(macos(10.6));
/// Ends the query in a run loop.
- (void)removeFromRunLoop:(NSRunLoop *)inRunLoop forMode:(NSString *)inMode API_AVAILABLE(macos(10.6));
/// Starts the query over, and forgets what was found.
- (void)synchronize API_AVAILABLE(macos(10.6));
/// The queue to call the delegate on, instead of a run loop.
@property (readwrite, retain) NSOperationQueue *operationQueue API_AVAILABLE(macos(10.6));
@end

#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
#endif

#ifdef __cplusplus
}
#endif
