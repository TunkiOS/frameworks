#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFPage.h>

@class PDFPage;
typedef enum PDFSelectionGranularity PDFSelectionGranularity API_AVAILABLE(macos(15.0));

#ifdef __cplusplus
extern "C" {
#endif

enum PDFSelectionGranularity : NSUInteger {
    PDFSelectionGranularityCharacter,
    PDFSelectionGranularityWord,
    PDFSelectionGranularityLine
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface PDFSelection : NSObject <NSCopying>
- (nonnull instancetype)initWithDocument:(nonnull PDFDocument *)document API_AVAILABLE(macos(10.5)) __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) NSArray<PDFPage *> * _Nonnull pages;
@property (copy, nonatomic, nullable) NSColor *color API_AVAILABLE(macos(10.5));
@property (readonly, nonatomic, nullable) NSString *string;
@property (readonly, nonatomic, nullable) NSAttributedString *attributedString;
- (NSRect)boundsForPage:(nonnull PDFPage *)page;
- (NSUInteger)numberOfTextRangesOnPage:(nonnull PDFPage *)page API_AVAILABLE(macos(10.7));
- (NSRange)rangeAtIndex:(NSUInteger)index onPage:(nonnull PDFPage *)page API_AVAILABLE(macos(10.7));
- (nonnull NSArray<PDFSelection *> *)selectionsByLine API_AVAILABLE(macos(10.5));
- (void)addSelection:(nonnull PDFSelection *)selection;
- (void)addSelections:(nonnull NSArray<PDFSelection *> *)selections API_AVAILABLE(macos(10.5));
- (void)extendSelectionAtEnd:(NSInteger)succeed;
- (void)extendSelectionAtStart:(NSInteger)precede;
- (void)extendSelectionForLineBoundaries API_AVAILABLE(macos(10.13));
- (void)drawForPage:(nonnull PDFPage *)page active:(BOOL)active;
- (void)drawForPage:(nonnull PDFPage *)page withBox:(PDFDisplayBox)box active:(BOOL)active;
@end

#ifdef __cplusplus
}
#endif
