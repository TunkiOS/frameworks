#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDate.h>
#import <CoreData/NSPersistentStoreRequest.h>
#import <CoreData/NSPersistentStoreResult.h>

NS_ASSUME_NONNULL_BEGIN

@class NSPersistentHistoryTransaction;
@class NSPersistentHistoryToken;

/// A request that reads or deletes a store's persistent history.
API_AVAILABLE(macosx(10.13),ios(11.0),tvos(11.0),watchos(4.0))
@interface NSPersistentHistoryChangeRequest : NSPersistentStoreRequest {
}

/// A request for the history recorded after the date.
+ (nonnull instancetype)fetchHistoryAfterDate:(NSDate *)date;
/// A request for the history recorded after the token; all of it when the token is nil.
+ (nonnull instancetype)fetchHistoryAfterToken:(nullable NSPersistentHistoryToken *)token;
/// A request for the history recorded after the transaction; all of it when nil.
+ (nonnull instancetype)fetchHistoryAfterTransaction:(nullable NSPersistentHistoryTransaction *)transaction;
/// A request for the history that matches a fetch request over transactions or changes.
+ (nonnull instancetype)fetchHistoryWithFetchRequest:(NSFetchRequest *)fetchRequest API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0));

/// A request that deletes the history recorded before the date.
+ (nonnull instancetype)deleteHistoryBeforeDate:(NSDate *)date;
/// A request that deletes the history recorded before the token; all of it when nil.
+ (nonnull instancetype)deleteHistoryBeforeToken:(nullable NSPersistentHistoryToken *)token;
/// A request that deletes the history recorded before the transaction; all of it when nil.
+ (nonnull instancetype)deleteHistoryBeforeTransaction:(nullable NSPersistentHistoryTransaction *)transaction;

/// What the request's result holds.
@property NSPersistentHistoryResultType resultType;
/// The token the request was made with, if any.
@property (nullable,readonly,strong) NSPersistentHistoryToken *token;
/// The fetch request that narrows the history, if any.
@property (nullable,nonatomic,strong) NSFetchRequest *fetchRequest API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0));

@end

NS_ASSUME_NONNULL_END
