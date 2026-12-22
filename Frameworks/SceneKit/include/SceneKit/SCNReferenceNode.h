#pragma once
#include <os/availability.h>
#import <SceneKit/SCNNode.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNReferenceLoadingPolicy : NSInteger;
typedef enum SCNReferenceLoadingPolicy SCNReferenceLoadingPolicy;

enum API_AVAILABLE(macos(10.11), ios(9.0)) SCNReferenceLoadingPolicy : NSInteger {
    SCNReferenceLoadingPolicyImmediate = 0,
    SCNReferenceLoadingPolicyOnDemand = 1
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(9.0))
@interface SCNReferenceNode : SCNNode
- (nullable instancetype)initWithURL:(nonnull NSURL *)referenceURL __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
+ (nullable instancetype)referenceNodeWithURL:(nonnull NSURL *)referenceURL;
@property (copy, nonatomic) NSURL * _Nonnull referenceURL;
@property (nonatomic) SCNReferenceLoadingPolicy loadingPolicy;
- (void)load;
- (void)unload;
@property (readonly, getter=isLoaded) BOOL loaded;
@end

#ifdef __cplusplus
}
#endif
