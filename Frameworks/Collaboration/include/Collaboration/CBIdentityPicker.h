#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>

@class NSArray<__covariant ObjectType>;
@class NSString;
@class NSWindow;
@class CBIdentity;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface CBIdentityPicker : NSObject {
@private
    id _reserved[2];
}
@property (readwrite, copy, nonatomic, nullable) NSString *title;
@property (readwrite, nonatomic) BOOL allowsMultipleSelection;
- (NSInteger)runModal;
- (void)runModalForWindow:(nonnull NSWindow *)window modalDelegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo API_DEPRECATED("No longer supported.", macos(10.5, 10.11));
- (void)runModalForWindow:(nonnull NSWindow *)window completionHandler:(nullable void (^)(NSModalResponse))completionHandler;
@property (readonly, nonatomic) NSArray<CBIdentity *> * _Nonnull identities;
@end

#ifdef __cplusplus
}
#endif
