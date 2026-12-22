#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ClassKit/CLSDefines.h>
#import <ClassKit/CLSContext.h>
#import <ClassKit/CLSActivity.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.3), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos)
@protocol CLSDataStoreDelegate <NSObject>
- (nullable __kindof CLSContext *)createContextForIdentifier:(nonnull NSString *)identifier parentContext:(nonnull __kindof CLSContext *)parentContext parentIdentifierPath:(nonnull NSArray<NSString *> *)parentIdentifierPath;
@end

API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos)
@interface CLSDataStore : NSObject
@property (readonly, nonatomic, strong, class) CLSDataStore * _Nonnull shared;
@property (readonly, nonatomic, strong) CLSContext * _Nonnull mainAppContext;
@property (readonly, nonatomic, strong, nullable) CLSContext *activeContext;
@property (readonly, nonatomic, strong, nullable) CLSActivity *runningActivity;
@property (nonatomic, weak, nullable) id<CLSDataStoreDelegate> delegate;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (void)saveWithCompletion:(nullable void (^)(NSError * _Nullable))completion;
- (void)completeAllAssignedActivitiesMatching:(nonnull NSArray<NSString *> *)contextPath API_AVAILABLE(ios(12.2), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
@end

API_AVAILABLE(ios(11.3), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos)
@interface CLSDataStore(Contexts)
- (void)contextsMatchingPredicate:(nonnull NSPredicate *)predicate completion:(nonnull void (^)(NSArray<CLSContext *> * _Nonnull __strong, NSError * _Nullable))completion;
- (void)contextsMatchingIdentifierPath:(nonnull NSArray<NSString *> *)identifierPath completion:(nonnull void (^)(NSArray<CLSContext *> * _Nonnull __strong, NSError * _Nullable))completion;
- (void)removeContext:(nonnull CLSContext *)context;
- (void)fetchActivityForURL:(nonnull NSURL *)url completion:(nonnull void (^)(CLSActivity * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(ios(14.5), macos(11.3), macCatalyst(14.5)) API_UNAVAILABLE(watchos, tvos);
@end

@interface CLSDataStore(StudentAPI)
- (void)checkIsAssignedDocument:(nonnull NSURL *)documentURL completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_name("checkIsAssignedDocument(_:completion:)"))) __attribute__((swift_async_name("isAssignedDocument(_:)"))) API_AVAILABLE(ios(26.4), macos(26.4), macCatalyst(26.4), visionos(26.4)) API_UNAVAILABLE(watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
