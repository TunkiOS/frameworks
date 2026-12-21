#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The properties the headers declare in the UnretainedReferences categories:
// the system declares them assign, unsafe_unretained or weak, an ownership a
// Swift implementation cannot give a computed property. Their accessors are
// written here and read or set what the Swift classes keep, through the
// private selectors declared below. Every reference the Swift classes keep for
// them is weak or held by the receiver, so none of these reads a freed object.

@interface NSCell (UnretainedStorage)
@property (nullable, weak, setter=set_compatCellControlView:) NSView *_compatCellControlView;
@end

@interface NSMenuItem (UnretainedStorage)
@property (nullable, weak, setter=set_compatItemMenu:) NSMenu *_compatItemMenu;
@property (nullable, readonly) NSMenuItem *_compatItemParent;
@end

@interface NSView (UnretainedStorage)
@property (nullable, readonly, weak) NSWindow *_compatViewWindow;
@property (nullable, readonly, weak) NSView *_compatViewSuperview;
@end

@interface NSWindow (UnretainedStorage)
@property (readonly) NSResponder *_compatWindowFirstResponder;
@end

@interface NSText (UnretainedStorage)
@property (nullable, weak, setter=set_compatTextDelegate:) id _compatTextDelegate;
@end

@interface NSLayoutManager (UnretainedStorage)
@property (nullable, weak, setter=set_compatManagerTextStorage:) NSTextStorage *_compatManagerTextStorage;
@property (nullable, readonly, weak) NSTextView *_compatManagerFirstTextView;
@end

@interface NSTextContainer (UnretainedStorage)
@property (nullable, weak, setter=set_compatContainerLayoutManager:) NSLayoutManager *_compatContainerLayoutManager;
@property (nullable, readonly, weak) NSTextLayoutManager *_compatContainerTextLayoutManager;
@end

@interface NSTextLayoutManager (UnretainedStorage)
@property (nullable, readonly, weak) NSTextContentManager *_compatLayoutContentManager;
@end

@interface NSTextView (UnretainedStorage)
@property (nullable, strong, setter=set_compatViewTextContainer:) NSTextContainer *_compatViewTextContainer;
@property (nullable, readonly) NSLayoutManager *_compatViewLayoutManager;
@property (nullable, readonly) NSTextStorage *_compatViewTextStorage;
@property (nullable, readonly, weak) NSTextLayoutManager *_compatViewTextLayoutManager;
@property (nullable, readonly, weak) NSTextContentStorage *_compatViewTextContentStorage;
@end

@implementation NSApplication (UnretainedReferences)
- (NSWindow *)keyWindow { return [NSWindow _compatKeyWindow]; }
- (NSWindow *)mainWindow { return [NSWindow _compatMainWindow]; }
@end

@implementation NSCell (UnretainedReferences)
- (NSView *)controlView { return self._compatCellControlView; }
- (void)setControlView:(NSView *)controlView { self._compatCellControlView = controlView; }
@end

@implementation NSEvent (UnretainedReferences)
- (NSWindow *)window {
    NSInteger number = self.windowNumber;
    return number > 0 ? [NSWindow _compatWindowWithNumber:number] : nil;
}
@end

@implementation NSMenuItem (UnretainedReferences)
- (NSMenu *)menu { return self._compatItemMenu; }
- (void)setMenu:(NSMenu *)menu { self._compatItemMenu = menu; }
- (NSMenuItem *)parentItem { return self._compatItemParent; }
@end

@implementation NSView (UnretainedReferences)
- (NSWindow *)window { return self._compatViewWindow; }
- (NSView *)superview { return self._compatViewSuperview; }
@end

@implementation NSWindow (UnretainedReferences)
- (NSResponder *)firstResponder { return self._compatWindowFirstResponder; }
@end

@implementation NSText (UnretainedReferences)
- (id<NSTextDelegate>)delegate { return self._compatTextDelegate; }
- (void)setDelegate:(id<NSTextDelegate>)delegate { self._compatTextDelegate = delegate; }
@end

@implementation NSLayoutManager (UnretainedReferences)
- (NSTextStorage *)textStorage { return self._compatManagerTextStorage; }
- (void)setTextStorage:(NSTextStorage *)textStorage { self._compatManagerTextStorage = textStorage; }
- (NSTextView *)firstTextView { return self._compatManagerFirstTextView; }
- (NSTextView *)textViewForBeginningOfSelection { return self._compatManagerFirstTextView; }
@end

@implementation NSTextContainer (UnretainedReferences)
- (NSLayoutManager *)layoutManager { return self._compatContainerLayoutManager; }
- (void)setLayoutManager:(NSLayoutManager *)layoutManager { self._compatContainerLayoutManager = layoutManager; }
- (NSTextLayoutManager *)textLayoutManager { return self._compatContainerTextLayoutManager; }
@end

@implementation NSTextLayoutManager (UnretainedReferences)
- (NSTextContentManager *)textContentManager { return self._compatLayoutContentManager; }
@end

@implementation NSTextView (UnretainedReferences)
- (NSTextContainer *)textContainer { return self._compatViewTextContainer; }
- (void)setTextContainer:(NSTextContainer *)textContainer { self._compatViewTextContainer = textContainer; }
- (NSLayoutManager *)layoutManager { return self._compatViewLayoutManager; }
- (NSTextStorage *)textStorage { return self._compatViewTextStorage; }
- (NSTextLayoutManager *)textLayoutManager { return self._compatViewTextLayoutManager; }
- (NSTextContentStorage *)textContentStorage { return self._compatViewTextContentStorage; }
@end
#endif
