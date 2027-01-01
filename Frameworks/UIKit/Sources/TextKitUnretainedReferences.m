#import <UIKit/UIKit.h>

// The TextKit properties the headers declare in the UnretainedReferences
// categories: the system declares them assign or weak, an ownership a Swift
// implementation cannot give a computed property. Their accessors are written
// here and read or set what the Swift classes keep weakly, through the private
// selectors declared below, so none of them reads a freed object.

@interface NSLayoutManager (UnretainedStorage)
@property (nullable, weak, setter=set_compatManagerTextStorage:) NSTextStorage *_compatManagerTextStorage;
@end

@interface NSTextContainer (UnretainedStorage)
@property (nullable, weak, setter=set_compatContainerLayoutManager:) NSLayoutManager *_compatContainerLayoutManager;
@property (nullable, readonly, weak) NSTextLayoutManager *_compatContainerTextLayoutManager;
@end

@interface NSTextLayoutManager (UnretainedStorage)
@property (nullable, readonly, weak) NSTextContentManager *_compatLayoutContentManager;
@end

@interface NSTextElement (UnretainedStorage)
@property (nullable, readonly, weak) NSTextElement *_compatParentElement;
@end

@interface NSTextLayoutFragment (UnretainedStorage)
@property (nullable, readonly, weak) NSTextLayoutManager *_compatFragmentLayoutManager;
@end

@implementation NSLayoutManager (UnretainedReferences)
- (NSTextStorage *)textStorage { return self._compatManagerTextStorage; }
- (void)setTextStorage:(NSTextStorage *)textStorage { self._compatManagerTextStorage = textStorage; }
@end

@implementation NSTextContainer (UnretainedReferences)
- (NSLayoutManager *)layoutManager { return self._compatContainerLayoutManager; }
- (void)setLayoutManager:(NSLayoutManager *)layoutManager { self._compatContainerLayoutManager = layoutManager; }
- (NSTextLayoutManager *)textLayoutManager { return self._compatContainerTextLayoutManager; }
@end

@implementation NSTextLayoutManager (UnretainedReferences)
- (NSTextContentManager *)textContentManager { return self._compatLayoutContentManager; }
@end

@implementation NSTextElement (UnretainedReferences)
- (NSTextElement *)parentElement { return self._compatParentElement; }
@end

@implementation NSTextLayoutFragment (UnretainedReferences)

/// None: a fragment is the layout of an element. QUIRK: `init` answers nil rather than stopping the program; observed on
/// Mac Catalyst 27.0, pinned by runObjectDefaultTests. Swift cannot override an initializer that never fails with one that does, so it is here.
- (instancetype)init {
    return nil;
}
- (NSTextLayoutManager *)textLayoutManager { return self._compatFragmentLayoutManager; }
@end

@implementation NSTextListElement (UnretainedReferences)
- (NSTextListElement *)parentElement {
    id parent = [super parentElement];
    return [parent isKindOfClass:[NSTextListElement class]] ? parent : nil;
}
@end
