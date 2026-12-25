#import <UIKit/UIKit.h>

// The anchors and the constraint are CoreAutoLayout's. What is left here is what a view controller does as
// a content container.

@implementation UIViewController (UIKitContentContainer)
- (void)preferredContentSizeDidChangeForChildContentContainer:(id<UIContentContainer>)container {}
- (void)systemLayoutFittingSizeDidChangeForChildContentContainer:(id<UIContentContainer>)container {}
- (CGSize)sizeForChildContentContainer:(id<UIContentContainer>)container withParentContainerSize:(CGSize)parentSize { return parentSize; }
@end
