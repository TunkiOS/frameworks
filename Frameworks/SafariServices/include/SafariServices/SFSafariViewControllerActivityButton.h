#pragma once
#import <Foundation/Foundation.h>
#import <SafariServices/SFFoundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// A button that runs an extension of the app beside the page. It is only kept.
__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0)) NS_SWIFT_NAME(SFSafariViewController.ActivityButton)
@interface SFSafariViewControllerActivityButton : NSObject <NSCopying, NSSecureCoding>

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// A button with an image for an extension.
- (instancetype)initWithTemplateImage:(UIImage *)templateImage extensionIdentifier:(NSString *)extensionIdentifier NS_DESIGNATED_INITIALIZER;
/// The image, of which only the shape counts.
@property (nonatomic, nullable, readonly, copy) UIImage *templateImage;
/// The bundle identifier of the extension.
@property (nonatomic, nullable, readonly, copy) NSString *extensionIdentifier;

@end

NS_ASSUME_NONNULL_END
