#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Table and column calls from the first releases, deprecated before Swift
// could call them. Each is said again in terms of the calls that replaced it.

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

@implementation NSTableView (NSTableViewLegacy)

- (void)selectColumn:(NSInteger)column byExtendingSelection:(BOOL)extend {
    [self selectColumnIndexes:column >= 0 ? [NSIndexSet indexSetWithIndex:(NSUInteger)column] : [NSIndexSet indexSet] byExtendingSelection:extend];
}

- (NSEnumerator *)selectedColumnEnumerator {
    NSMutableArray<NSNumber *> *columns = [NSMutableArray array];
    [self.selectedColumnIndexes enumerateIndexesUsingBlock:^(NSUInteger index, BOOL *stop) {
        [columns addObject:@(index)];
    }];
    return [columns objectEnumerator];
}

- (NSImage *)dragImageForRows:(NSArray *)dragRows event:(NSEvent *)dragEvent dragImageOffset:(NSPointPointer)dragImageOffset {
    NSMutableIndexSet *rows = [NSMutableIndexSet indexSet];
    for (id row in dragRows) {
        if ([row isKindOfClass:[NSNumber class]] && [row integerValue] >= 0) [rows addIndex:[row unsignedIntegerValue]];
    }
    return [self dragImageForRowsWithIndexes:rows tableColumns:self.tableColumns event:dragEvent offset:dragImageOffset];
}

// QUIRK: NO gives the last-column-only style, and the getter answers YES for
// the uniform, sequential and reverse sequential styles; observed on macOS
// 27.0.1 through NSTableView, pinned by ListControlTests.
- (void)setAutoresizesAllColumnsToFit:(BOOL)flag {
    self.columnAutoresizingStyle = flag ? NSTableViewUniformColumnAutoresizingStyle : NSTableViewLastColumnOnlyAutoresizingStyle;
}

- (BOOL)autoresizesAllColumnsToFit {
    switch (self.columnAutoresizingStyle) {
    case NSTableViewUniformColumnAutoresizingStyle:
    case NSTableViewSequentialColumnAutoresizingStyle:
    case NSTableViewReverseSequentialColumnAutoresizingStyle:
        return YES;
    default:
        return NO;
    }
}

@end

@implementation NSTableColumn (NSTableColumnLegacy)

- (void)setResizable:(BOOL)flag {
    self.resizingMask = flag ? (NSTableColumnAutoresizingMask | NSTableColumnUserResizingMask) : NSTableColumnNoResizing;
}

- (BOOL)isResizable {
    return self.resizingMask != NSTableColumnNoResizing;
}

@end

#pragma clang diagnostic pop
#endif
