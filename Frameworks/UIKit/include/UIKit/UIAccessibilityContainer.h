#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The elements a container gives an assistive technology in place of
/// itself, through methods it overrides. The defaults have none.
@interface NSObject (UIAccessibilityContainer)
/// How many elements the container holds: 0 by default.
- (NSInteger)accessibilityElementCount API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// The element at an index: nil by default.
- (nullable id)accessibilityElementAtIndex:(NSInteger)index API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
/// The index of an element: NSNotFound by default.
- (NSInteger)indexOfAccessibilityElement:(id)element API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;
@end

NS_ASSUME_NONNULL_END
