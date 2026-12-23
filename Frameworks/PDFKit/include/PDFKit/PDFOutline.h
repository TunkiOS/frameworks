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

/// An entry of the table of contents, with those under it.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface PDFOutline : NSObject {
@private
    PDFOutlinePrivate *_private;
}
/// Makes an entry with nothing under it.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// The document that it belongs to.
@property (readonly, nonatomic, weak, nullable) PDFDocument *document;
/// The entry that it is under, or nil at the top.
@property (readonly, nonatomic, nullable) PDFOutline *parent API_AVAILABLE(macos(10.5));
/// How many entries are under it.
@property (readonly, nonatomic) NSUInteger numberOfChildren;
/// Its place among the entries next to it.
@property (readonly, nonatomic) NSUInteger index API_AVAILABLE(macos(10.5));
/// One of the entries under it.
- (nullable PDFOutline *)childAtIndex:(NSUInteger)index;
/// Adds an entry under it.
- (void)insertChild:(nonnull PDFOutline *)child atIndex:(NSUInteger)index API_AVAILABLE(macos(10.5));
/// Takes it out of the table.
- (void)removeFromParent API_AVAILABLE(macos(10.5));
/// Its text.
@property (copy, nonatomic, nullable) NSString *label;
/// Whether what is under it is shown.
@property (nonatomic) BOOL isOpen API_AVAILABLE(macos(10.5));
/// The place it goes to.
@property (nonatomic, strong, nullable) PDFDestination *destination;
/// What happens on a click, if it isn't going to a place.
@property (nonatomic, strong, nullable) PDFAction *action API_AVAILABLE(macos(10.5));
@end

#ifdef __cplusplus
}
#endif
