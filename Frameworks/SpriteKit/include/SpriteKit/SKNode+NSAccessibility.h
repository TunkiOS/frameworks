#pragma once
#import <SpriteKit/SKNode.h>
/// Additions to node class (accessibility).
@interface SKNode (NSAccessibility)
/// Whether it is accessibility element.
@property (nonatomic, getter = isAccessibilityElement) BOOL accessibilityElement;
/// The accessibility role.
@property (nonatomic, nullable, copy) NSString *accessibilityRole;
/// The accessibility role description.
@property (nonatomic, nullable, copy) NSString *accessibilityRoleDescription;
/// The accessibility subrole.
@property (nonatomic, nullable, copy) NSString *accessibilitySubrole;
/// The accessibility frame.
@property (nonatomic) CGRect accessibilityFrame;
/// The accessibility parent.
@property (nonatomic, nullable, weak) id accessibilityParent;
/// The accessibility children.
@property (nonatomic, nullable, copy) NSArray *accessibilityChildren;
/// The accessibility help.
@property (nonatomic, nullable, copy) NSString *accessibilityHelp;
/// The accessibility label.
@property (nonatomic, nullable, copy) NSString *accessibilityLabel;
/// Whether it is accessibility enabled.
@property (nonatomic, getter = isAccessibilityEnabled) BOOL accessibilityEnabled;
/// Instance method: accessibility hit test.
- (nullable id)accessibilityHitTest:(CGPoint)point;
@end
