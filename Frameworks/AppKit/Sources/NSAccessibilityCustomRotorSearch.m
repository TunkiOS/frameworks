#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Written in Objective-C so that a new search's filter can read nil, as the
// system's does, although the property is declared never to be nil.

NS_ASSUME_NONNULL_BEGIN

@implementation NSAccessibilityCustomRotorSearchParameters {
    NSAccessibilityCustomRotorItemResult *_currentItem;
    NSAccessibilityCustomRotorSearchDirection _searchDirection;
    NSString *_filterString;
}

/// QUIRK: a new search starts from no item, backwards, with a filter that
/// reads nil, on macOS 27.0.1; pinned by AccessibilityStateTests.
- (nullable NSAccessibilityCustomRotorItemResult *)currentItem { return _currentItem; }
- (void)setCurrentItem:(nullable NSAccessibilityCustomRotorItemResult *)item { _currentItem = item; }

- (NSAccessibilityCustomRotorSearchDirection)searchDirection { return _searchDirection; }
- (void)setSearchDirection:(NSAccessibilityCustomRotorSearchDirection)direction { _searchDirection = direction; }

- (NSString *)filterString { return _filterString; }
- (void)setFilterString:(NSString *)filter { _filterString = [filter copy]; }

@end

NS_ASSUME_NONNULL_END

#endif
