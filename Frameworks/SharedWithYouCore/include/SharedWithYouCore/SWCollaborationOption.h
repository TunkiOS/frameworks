#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <SharedWithYouCore/SWDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((visibility("default")))
@interface SWCollaborationOption : NSObject <NSCopying, NSSecureCoding>
@property (copy, nonatomic) NSString * _Nonnull title;
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
@property (copy, nonatomic) NSString * _Nonnull subtitle;
@property (getter=isSelected, assign, nonatomic) BOOL selected;
@property (copy, nonatomic) NSArray<NSString *> * _Nonnull requiredOptionsIdentifiers;
- (nonnull instancetype)initWithTitle:(nonnull NSString *)title identifier:(nonnull NSString *)identifier __attribute__((objc_designated_initializer)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull SWCollaborationOption *)optionWithTitle:(nonnull NSString *)title identifier:(nonnull NSString *)identifier;
@end

#ifdef __cplusplus
}
#endif
