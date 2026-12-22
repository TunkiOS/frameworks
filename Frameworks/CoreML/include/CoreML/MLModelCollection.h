#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLModelCollectionEntry.h>
#import <CoreML/MLExport.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(macos, tvos, watchos) __attribute__((visibility("default")))
@interface MLModelCollection : NSObject
@property (readonly, copy, nonatomic) NSString *identifier API_UNAVAILABLE(macos);
@property (readonly, copy, nonatomic) NSDictionary<NSString *,MLModelCollectionEntry *> *entries API_UNAVAILABLE(macos);
@property (readonly, copy, nonatomic) NSString *deploymentID API_UNAVAILABLE(macos);
+ (nonnull NSProgress *)beginAccessingModelCollectionWithIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(MLModelCollection * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_private)) API_UNAVAILABLE(macos);
+ (void)endAccessingModelCollectionWithIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))completionHandler __attribute__((swift_private)) __attribute__((swift_async_name("endAccessing(identifier:)"))) API_UNAVAILABLE(macos);
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull id)new __attribute__((unavailable));
@end

API_UNAVAILABLE(macos, tvos, watchos) __attribute__((visibility("default"))) extern const NSNotificationName MLModelCollectionDidChangeNotification;

#ifdef __cplusplus
}
#endif
