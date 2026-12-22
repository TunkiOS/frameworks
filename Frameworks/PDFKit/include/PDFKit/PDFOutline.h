#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>

@class PDFAction;
@class PDFDocument;
@class PDFDestination;
@class PDFOutlinePrivate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface PDFOutline : NSObject {
@private
    PDFOutlinePrivate *_private;
}
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@property (readonly, nonatomic, weak, nullable) PDFDocument *document;
@property (readonly, nonatomic, nullable) PDFOutline *parent API_AVAILABLE(macos(10.5));
@property (readonly, nonatomic) NSUInteger numberOfChildren;
@property (readonly, nonatomic) NSUInteger index API_AVAILABLE(macos(10.5));
- (nullable PDFOutline *)childAtIndex:(NSUInteger)index;
- (void)insertChild:(nonnull PDFOutline *)child atIndex:(NSUInteger)index API_AVAILABLE(macos(10.5));
- (void)removeFromParent API_AVAILABLE(macos(10.5));
@property (copy, nonatomic, nullable) NSString *label;
@property (nonatomic) BOOL isOpen API_AVAILABLE(macos(10.5));
@property (nonatomic, strong, nullable) PDFDestination *destination;
@property (nonatomic, strong, nullable) PDFAction *action API_AVAILABLE(macos(10.5));
@end

#ifdef __cplusplus
}
#endif
