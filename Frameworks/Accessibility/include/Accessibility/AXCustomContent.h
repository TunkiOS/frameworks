#pragma once
#include <os/availability.h>
#include <Accessibility/AXFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) AXCustomContentImportance : NSUInteger;
typedef enum AXCustomContentImportance AXCustomContentImportance;

enum __attribute__((swift_name("AXCustomContent.Importance"))) API_AVAILABLE(ios(14.0), tvos(14.0), watchos(7.0), macos(11.0)) AXCustomContentImportance : NSUInteger {
    AXCustomContentImportanceDefault,
    AXCustomContentImportanceHigh
};
#else
typedef NSUInteger AXCustomContentImportance;

enum __attribute__((swift_name("AXCustomContent.Importance"))) API_AVAILABLE(ios(14.0), tvos(14.0), watchos(7.0), macos(11.0)) {
    AXCustomContentImportanceDefault,
    AXCustomContentImportanceHigh
};
#endif
#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), tvos(14.0), watchos(7.0), macos(11.0))
@interface AXCustomContent : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)customContentWithLabel:(nonnull NSString *)label value:(nonnull NSString *)value;
+ (nonnull instancetype)customContentWithAttributedLabel:(nonnull NSAttributedString *)label attributedValue:(nonnull NSAttributedString *)value;
@property (readonly, copy, nonatomic) NSString * _Nonnull label;
@property (readonly, copy, nonatomic) NSAttributedString * _Nonnull attributedLabel;
@property (readonly, copy, nonatomic) NSString * _Nonnull value;
@property (readonly, copy, nonatomic) NSAttributedString * _Nonnull attributedValue;
@property (assign, nonatomic) AXCustomContentImportance importance;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#else
int (id);
int (id);
int (id);
#endif
#ifdef __OBJC__
typedef NSArray<AXCustomContent *> * _Nullable (^AXCustomContentReturnBlock)(void);

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0))
@protocol AXCustomContentProvider <NSObject>
@property (copy, nonatomic, null_resettable) NSArray<AXCustomContent *> *accessibilityCustomContent;
@optional
@property (copy, nonatomic, nullable) AXCustomContentReturnBlock accessibilityCustomContentBlock API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@end

#endif

#ifdef __cplusplus
}
#endif
