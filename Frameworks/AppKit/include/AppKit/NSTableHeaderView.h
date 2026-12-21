#import <Foundation/Foundation.h>
#import <AppKit/NSView.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSTableView;

NS_ASSUME_NONNULL_BEGIN

/// The strip above a table that shows its columns' titles. A click on a
/// title sorts the table by the column and tells the delegate.
NS_SWIFT_UI_ACTOR
@interface NSTableHeaderView : NSView

/// The table whose columns the header shows, or nil. Not retained.
@property (nullable, weak) NSTableView *tableView;
/// The column being dragged, or -1.
@property (readonly) NSInteger draggedColumn;
/// How far the dragged column has moved.
@property (readonly) CGFloat draggedDistance;
/// The column being resized, or -1.
@property (readonly) NSInteger resizedColumn;
/// The rectangle of a column's title, as high as the header.
- (NSRect)headerRectOfColumn:(NSInteger)column;
/// The column under a point, or -1.
- (NSInteger)columnAtPoint:(NSPoint)point;

@end

NS_ASSUME_NONNULL_END
