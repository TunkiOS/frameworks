#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const NSErrorDomain _Nonnull CSSearchQueryErrorDomain API_AVAILABLE(macos(10.12), ios(10.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
enum __attribute__((enum_extensibility(open))) CSSearchQueryErrorCode : NSInteger;
typedef enum CSSearchQueryErrorCode CSSearchQueryErrorCode;

enum API_AVAILABLE(macos(10.12), ios(10.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos) CSSearchQueryErrorCode : NSInteger {
    CSSearchQueryErrorCodeUnknown = -2000,
    CSSearchQueryErrorCodeIndexUnreachable = -2001,
    CSSearchQueryErrorCodeInvalidQuery = -2002,
    CSSearchQueryErrorCodeCancelled = -2003
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CSSearchQuerySourceOptions : NSUInteger;
typedef enum CSSearchQuerySourceOptions CSSearchQuerySourceOptions;

enum __attribute__((swift_name("CSSearchQueryContext.SourceOptions"))) API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) CSSearchQuerySourceOptions : NSUInteger {
    CSSearchQuerySourceOptionDefault = 0,
    CSSearchQuerySourceOptionAllowMail = 1 << 0
};
@class CSSearchableItem;

API_AVAILABLE(macos(13.0), ios(16.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchQueryContext : NSObject <NSSecureCoding, NSCopying>
@property (nonatomic, strong) NSArray<NSString *> * _Nonnull fetchAttributes;
@property (copy, nonatomic) NSArray<NSString *> * _Nonnull filterQueries;
@property (nonatomic, strong, nullable) NSString *keyboardLanguage;
@property (assign, nonatomic) CSSearchQuerySourceOptions sourceOptions API_UNAVAILABLE(ios, tvos, watchos, visionos);
@end

API_AVAILABLE(macos(10.12), ios(10.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchQuery : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithQueryString:(NSString * _Nonnull)queryString queryContext:(CSSearchQueryContext * _Nullable)queryContext __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(13.0), ios(16.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)initWithQueryString:(nonnull NSString *)queryString attributes:(NSArray<NSString *> * _Nullable)attributes API_DEPRECATED("No longer supported.", macos(10.12, 13.0), ios(10.0, 16.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, getter=isCancelled) BOOL cancelled;
@property (readonly) NSUInteger foundItemCount;
@property (copy, nullable) void (^foundItemsHandler)(NSArray<CSSearchableItem *> * _Nonnull);
@property (copy, nullable) void (^completionHandler)(NSError * _Nullable);
@property (copy) NSArray<NSFileProtectionType> * _Nonnull protectionClasses;
- (void)start;
- (void)cancel;
@end

#ifdef __cplusplus
}
#endif
