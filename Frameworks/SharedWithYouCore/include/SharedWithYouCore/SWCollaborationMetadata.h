#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <SharedWithYouCore/SWDefines.h>

@class SWCollaborationOptionsGroup;
@class SWCollaborationShareOptions;
typedef NSString *SWCollaborationIdentifier __attribute__((swift_wrapper(struct)));
typedef NSString *SWLocalCollaborationIdentifier __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((visibility("default")))
@interface SWCollaborationMetadata : NSObject <NSSecureCoding, NSCopying, NSMutableCopying>
@property (readonly, copy, nonatomic) SWCollaborationIdentifier _Nonnull collaborationIdentifier;
@property (readonly, copy, nonatomic) SWLocalCollaborationIdentifier _Nonnull localIdentifier;
@property (readwrite, copy, nonatomic, nullable) NSString *title;
@property (readwrite, copy, nonatomic, nullable) SWCollaborationShareOptions *defaultShareOptions;
@property (readwrite, copy, nonatomic, nullable) SWCollaborationShareOptions *userSelectedShareOptions;
@property (readwrite, copy, nonatomic, nullable) NSString *initiatorHandle;
@property (readwrite, nonatomic, strong, nullable) NSPersonNameComponents *initiatorNameComponents;
- (nonnull instancetype)initWithLocalIdentifier:(nonnull SWLocalCollaborationIdentifier)localIdentifier;
- (nonnull instancetype)initWithCollaborationIdentifier:(nonnull SWCollaborationIdentifier)collaborationIdentifier;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
