#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFPage.h>

@class PDFPage;
typedef enum PDFSelectionGranularity PDFSelectionGranularity API_AVAILABLE(macos(15.0));

#ifdef __cplusplus
extern "C" {
#endif

/// What a selection is made of.
enum PDFSelectionGranularity : NSUInteger {
    /// Characters.
    PDFSelectionGranularityCharacter,
    /// Whole words.
    PDFSelectionGranularityWord,
    /// Whole lines.
    PDFSelectionGranularityLine
};

/// Some of a document's text, on one page or on several.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface PDFSelection : NSObject <NSCopying>
/// Makes a selection of nothing.
- (nonnull instancetype)initWithDocument:(nonnull PDFDocument *)document API_AVAILABLE(macos(10.5)) __attribute__((objc_designated_initializer));
/// The pages that it is on.
@property (readonly, nonatomic) NSArray<PDFPage *> * _Nonnull pages;
/// The color to draw it in, or nil for the usual one.
@property (copy, nonatomic, nullable) NSColor *color API_AVAILABLE(macos(10.5));
/// The text.
@property (readonly, nonatomic, nullable) NSString *string;
/// The text with its styles.
@property (readonly, nonatomic, nullable) NSAttributedString *attributedString;
/// The rectangle around it on a page.
- (NSRect)boundsForPage:(nonnull PDFPage *)page;
/// How many pieces it has on a page.
- (NSUInteger)numberOfTextRangesOnPage:(nonnull PDFPage *)page API_AVAILABLE(macos(10.7));
/// The characters of a piece.
- (NSRange)rangeAtIndex:(NSUInteger)index onPage:(nonnull PDFPage *)page API_AVAILABLE(macos(10.7));
/// A selection for each line.
- (nonnull NSArray<PDFSelection *> *)selectionsByLine API_AVAILABLE(macos(10.5));
/// Adds another one.
- (void)addSelection:(nonnull PDFSelection *)selection;
/// Adds others.
- (void)addSelections:(nonnull NSArray<PDFSelection *> *)selections API_AVAILABLE(macos(10.5));
/// Makes it longer by some characters, or shorter.
- (void)extendSelectionAtEnd:(NSInteger)succeed;
/// Makes it start earlier by some characters, or later.
- (void)extendSelectionAtStart:(NSInteger)precede;
/// Makes it longer, up to the ends of its lines.
- (void)extendSelectionForLineBoundaries API_AVAILABLE(macos(10.13));
/// Draws it on a page, in the color of the front window or in gray.
- (void)drawForPage:(nonnull PDFPage *)page active:(BOOL)active;
/// Draws it on a page, whose given part is at the origin.
- (void)drawForPage:(nonnull PDFPage *)page withBox:(PDFDisplayBox)box active:(BOOL)active;
@end

#ifdef __cplusplus
}
#endif
