#pragma once
#include <os/availability.h>
#include <Accessibility/AXFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) AXCustomContentImportance : NSUInteger;
typedef enum AXCustomContentImportance AXCustomContentImportance;

/// How much an assistive technology makes of the content.
enum __attribute__((swift_name("AXCustomContent.Importance"))) API_AVAILABLE(ios(14.0), tvos(14.0), watchos(7.0), macos(11.0)) AXCustomContentImportance : NSUInteger {
    AXCustomContentImportanceDefault,
    AXCustomContentImportanceHigh
};
#else
typedef NSUInteger AXCustomContentImportance;

/// How much an assistive technology makes of the content.
enum __attribute__((swift_name("AXCustomContent.Importance"))) API_AVAILABLE(ios(14.0), tvos(14.0), watchos(7.0), macos(11.0)) {
    AXCustomContentImportanceDefault,
    AXCustomContentImportanceHigh
};
#endif
#ifdef __OBJC__

/// Something an element says beyond its label and value, for assistive technologies to read when asked. Its text can't change.
__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), tvos(14.0), watchos(7.0), macos(11.0))
@interface AXCustomContent : NSObject <NSCopying, NSSecureCoding>
/// Content of plain text.
+ (nonnull instancetype)customContentWithLabel:(nonnull NSString *)label value:(nonnull NSString *)value;
/// Content of attributed text.
+ (nonnull instancetype)customContentWithAttributedLabel:(nonnull NSAttributedString *)label attributedValue:(nonnull NSAttributedString *)value;
/// What the content is about, without attributes.
@property (readonly, copy, nonatomic) NSString * _Nonnull label;
/// What the content is about.
@property (readonly, copy, nonatomic) NSAttributedString * _Nonnull attributedLabel;
/// What it says, without attributes.
@property (readonly, copy, nonatomic) NSString * _Nonnull value;
/// What it says.
@property (readonly, copy, nonatomic) NSAttributedString * _Nonnull attributedValue;
/// Default unless it is set.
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
/// What gives an element's content when it is asked for.
typedef NSArray<AXCustomContent *> * _Nullable (^AXCustomContentReturnBlock)(void);

/// An element with content.
API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0))
@protocol AXCustomContentProvider <NSObject>
/// The content, in the order it is read.
@property (copy, nonatomic, null_resettable) NSArray<AXCustomContent *> *accessibilityCustomContent;
@optional
/// What gives the content.
@property (copy, nonatomic, nullable) AXCustomContentReturnBlock accessibilityCustomContentBlock API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@end

#endif

#ifdef __cplusplus
}
#endif
