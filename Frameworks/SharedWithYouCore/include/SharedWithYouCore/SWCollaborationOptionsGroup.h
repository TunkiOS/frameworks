#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <SharedWithYouCore/SWDefines.h>
#ifdef __OBJC__

@class SWCollaborationOption;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
__attribute__((visibility("default"))) extern NSString *const _Nonnull UTCollaborationOptionsTypeIdentifier API_AVAILABLE(ios(16.0), macos(13.0));
#else
__attribute__((visibility("default"))) extern int *const _Nonnull UTCollaborationOptionsTypeIdentifier API_AVAILABLE(ios(16.0), macos(13.0));
#endif
#ifdef __OBJC__

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((visibility("default")))
@interface SWCollaborationOptionsGroup : NSObject <NSCopying, NSSecureCoding>
@property (copy, nonatomic) NSString * _Nonnull title;
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
@property (copy, nonatomic) NSString * _Nonnull footer;
@property (copy, nonatomic) NSArray<SWCollaborationOption *> * _Nonnull options;
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier options:(nonnull NSArray<SWCollaborationOption *> *)options __attribute__((objc_designated_initializer));
+ (nonnull SWCollaborationOptionsGroup *)optionsGroupWithIdentifier:(nonnull NSString *)identifier options:(nonnull NSArray<SWCollaborationOption *> *)options;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#else
int (id);
int (SWCollaborationOptionsGroup);
int (id);
int (id);
#endif

#ifdef __cplusplus
}
#endif
