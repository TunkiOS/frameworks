#pragma once
#include <os/availability.h>
#import <SceneKit/SCNNode.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNReferenceLoadingPolicy : NSInteger;
typedef enum SCNReferenceLoadingPolicy SCNReferenceLoadingPolicy;

/// When a reference reads its file.
enum API_AVAILABLE(macos(10.11), ios(9.0)) SCNReferenceLoadingPolicy : NSInteger {
    /// As soon as it is read itself.
    SCNReferenceLoadingPolicyImmediate = 0,
    /// When told.
    SCNReferenceLoadingPolicyOnDemand = 1
};

/// A node whose children are in another file.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(9.0))
@interface SCNReferenceNode : SCNNode
/// Makes one for a file, without reading it.
- (nullable instancetype)initWithURL:(nonnull NSURL *)referenceURL __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// Makes one for a file, without reading it.
+ (nullable instancetype)referenceNodeWithURL:(nonnull NSURL *)referenceURL;
/// The file.
@property (copy, nonatomic) NSURL * _Nonnull referenceURL;
/// When it reads the file.
@property (nonatomic) SCNReferenceLoadingPolicy loadingPolicy;
/// Reads the file, if it isn't yet.
- (void)load;
/// Takes the nodes read away.
- (void)unload;
/// Whether the file is read.
@property (readonly, getter=isLoaded) BOOL loaded;
@end

#ifdef __cplusplus
}
#endif
