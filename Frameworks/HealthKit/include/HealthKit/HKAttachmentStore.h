#pragma once
#include <os/availability.h>
#import <HealthKit/HKAttachment.h>
#import <HealthKit/HKDefines.h>

@class HKHealthStore;
@class HKObject;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0))
@interface HKAttachmentStore : NSObject
- (nonnull instancetype)initWithHealthStore:(nonnull HKHealthStore *)healthStore;
- (void)addAttachmentToObject:(nonnull HKObject *)object name:(nonnull NSString *)name contentType:(nonnull UTType *)contentType URL:(nonnull NSURL *)URL metadata:(nullable NSDictionary<NSString *,id> *)metadata completion:(nonnull void (^)(HKAttachment * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_private));
- (void)removeAttachment:(nonnull HKAttachment *)attachment fromObject:(nonnull HKObject *)object completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_name("removeAttachment(_:from:completion:)"))) __attribute__((swift_async_error(zero_argument, 1)));
- (void)getAttachmentsForObject:(nonnull HKObject *)object completion:(nonnull void (^)(NSArray<HKAttachment *> * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_name("getAttachments(for:completion:)"))) __attribute__((swift_async_name("attachments(for:)")));
- (nonnull NSProgress *)getDataForAttachment:(nonnull HKAttachment *)attachment completion:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_name("getData(for:completion:)")));
- (nonnull NSProgress *)streamDataForAttachment:(nonnull HKAttachment *)attachment dataHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable __strong, BOOL))dataHandler;
@end

#ifdef __cplusplus
}
#endif
