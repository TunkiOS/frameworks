#import <UIKit/UIKit.h>

// The equality, hash and description of values whose Swift sources have them under names of their own. A Swift
// override of NSObject's members would be a public one, and add a symbol to what UIKit exports, which the system's
// UIKit does not have.

@interface NSObject (ValueDescriptions)
- (BOOL)_compatIsEqual:(nullable id)object;
- (NSInteger)_compatHash;
- (nonnull NSString *)_compatDescription;
@end

#define Compared(Class) \
    @interface Class (ValueEquality) \
    @end \
    @implementation Class (ValueEquality) \
    - (BOOL)isEqual:(id)object { return [self _compatIsEqual:object]; } \
    - (NSUInteger)hash { return (NSUInteger)[self _compatHash]; } \
    @end

#define Described(Class) \
    @interface Class (ValueDescription) \
    @end \
    @implementation Class (ValueDescription) \
    - (NSString *)description { return [self _compatDescription]; } \
    @end

Compared(UIAccessibilityLocationDescriptor)
Compared(UICollectionViewUpdateItem)
Compared(UIEventAttribution)
Compared(UIImageAsset)
Compared(UITextInputMode)

Described(NSLayoutManager)
Described(NSTextContainer)
Described(UIAction)
Described(UIBarAppearance)
Described(UIBarButtonItemAppearance)
Described(UIBarButtonItemGroup)
Described(UIBarItem)
Described(UICollectionViewLayoutAttributes)
Described(UIContextualAction)
Described(UICubicTimingParameters)
Described(UIGestureRecognizer)
Described(UIImage)
Described(UILayoutGuide)
Described(UINavigationItem)
Described(UIPreviewParameters)
Described(UIPreviewTarget)
Described(UIResolvedShape)
Described(UIScene)
Described(UISceneActivationConditions)
Described(UISceneConfiguration)
Described(UISceneSession)
Described(UIScreen)
Described(UIShape)
Described(UISwipeActionsConfiguration)
Described(UITabBarItemAppearance)
Described(UITargetedPreview)
Described(UIView)
Described(UIWindowSceneActivationConfiguration)
Described(UIWindowSceneGeometry)
