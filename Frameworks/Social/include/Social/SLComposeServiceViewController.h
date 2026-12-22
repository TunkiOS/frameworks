#pragma once
#include <os/availability.h>
#import <Social/SocialDefines.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios)
@interface SLComposeServiceViewController : NSViewController <NSTextViewDelegate>
- (void)presentationAnimationDidFinish;
@property (readonly) NSTextView *textView;
@property (readonly, atomic) NSString *contentText;
@property (copy, atomic) NSString *placeholder;
- (void)didSelectPost;
- (void)didSelectCancel;
- (void)cancel;
- (BOOL)isContentValid;
- (void)validateContent;
@property (atomic, strong) NSNumber *charactersRemaining;
@end

#ifdef __cplusplus
}
#endif
