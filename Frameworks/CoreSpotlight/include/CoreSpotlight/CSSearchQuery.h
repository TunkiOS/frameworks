#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of the errors of queries.
extern const NSErrorDomain _Nonnull CSSearchQueryErrorDomain API_AVAILABLE(macos(10.12), ios(10.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
enum __attribute__((enum_extensibility(open))) CSSearchQueryErrorCode : NSInteger;
typedef enum CSSearchQueryErrorCode CSSearchQueryErrorCode;

/// Why a query failed.
enum API_AVAILABLE(macos(10.12), ios(10.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos) CSSearchQueryErrorCode : NSInteger {
    /// It isn't known.
    CSSearchQueryErrorCodeUnknown = -2000,
    /// The index can't be reached.
    CSSearchQueryErrorCodeIndexUnreachable = -2001,
    /// The query's text isn't valid.
    CSSearchQueryErrorCodeInvalidQuery = -2002,
    /// It was cancelled.
    CSSearchQueryErrorCodeCancelled = -2003
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CSSearchQuerySourceOptions : NSUInteger;
typedef enum CSSearchQuerySourceOptions CSSearchQuerySourceOptions;

/// What else to search in.
enum __attribute__((swift_name("CSSearchQueryContext.SourceOptions"))) API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) CSSearchQuerySourceOptions : NSUInteger {
    /// Nothing but the program's own items.
    CSSearchQuerySourceOptionDefault = 0,
    /// The user's mail too.
    CSSearchQuerySourceOptionAllowMail = 1 << 0
};
@class CSSearchableItem;

/// How to search.
API_AVAILABLE(macos(13.0), ios(16.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchQueryContext : NSObject <NSSecureCoding, NSCopying>
/// The attributes that are needed of what is found.
@property (nonatomic, strong) NSArray<NSString *> * _Nonnull fetchAttributes;
/// Queries that must be true as well.
@property (copy, nonatomic) NSArray<NSString *> * _Nonnull filterQueries;
/// The language that the user types in.
@property (nonatomic, strong, nullable) NSString *keyboardLanguage;
/// What else to search in.
@property (assign, nonatomic) CSSearchQuerySourceOptions sourceOptions API_UNAVAILABLE(ios, tvos, watchos, visionos);
@end

/// A search in the program's items.
API_AVAILABLE(macos(10.12), ios(10.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchQuery : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes a query with a context.
- (nonnull instancetype)initWithQueryString:(NSString * _Nonnull)queryString queryContext:(CSSearchQueryContext * _Nullable)queryContext __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(13.0), ios(16.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Makes a query that needs some attributes of what is found.
- (nonnull instancetype)initWithQueryString:(nonnull NSString *)queryString attributes:(NSArray<NSString *> * _Nullable)attributes API_DEPRECATED("No longer supported.", macos(10.12, 13.0), ios(10.0, 16.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether it was cancelled.
@property (readonly, getter=isCancelled) BOOL cancelled;
/// How many items were found so far.
@property (readonly) NSUInteger foundItemCount;
/// Called with items as they are found.
@property (copy, nullable) void (^foundItemsHandler)(NSArray<CSSearchableItem *> * _Nonnull);
/// Called at the end, with an error if it failed.
@property (copy, nullable) void (^completionHandler)(NSError * _Nullable);
/// Which indexes to search in, by how their files are protected.
@property (copy) NSArray<NSFileProtectionType> * _Nonnull protectionClasses;
/// Starts the search. A query can be used only once.
- (void)start;
/// Ends the search.
- (void)cancel;
@end

#ifdef __cplusplus
}
#endif
