#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <SharedWithYouCore/SWDefines.h>

@class SWCollaborationOptionsGroup;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((visibility("default")))
@interface SWCollaborationShareOptions : NSObject <NSCopying, NSSecureCoding>
@property (copy, nonatomic) NSArray<SWCollaborationOptionsGroup *> * _Nonnull optionsGroups;
@property (copy, nonatomic) NSString * _Nonnull summary;
- (nonnull instancetype)initWithOptionsGroups:(nonnull NSArray<SWCollaborationOptionsGroup *> *)optionsGroups summary:(nonnull NSString *)summary __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithOptionsGroups:(nonnull NSArray<SWCollaborationOptionsGroup *> *)optionsGroups;
+ (nonnull SWCollaborationShareOptions *)shareOptionsWithOptionsGroups:(nonnull NSArray<SWCollaborationOptionsGroup *> *)optionsGroups summary:(nonnull NSString *)summary;
+ (nonnull SWCollaborationShareOptions *)shareOptionsWithOptionsGroups:(nonnull NSArray<SWCollaborationOptionsGroup *> *)optionsGroups;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
