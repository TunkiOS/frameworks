#pragma once
#import <SpriteKit/SKNode.h>
/// Accessibility attributes that let assistive technology describe a node.
@interface SKNode (NSAccessibility)
/// Whether the node is exposed to assistive technology as an element.
@property (nonatomic, getter = isAccessibilityElement) BOOL accessibilityElement;
/// The role of the node, such as a button or image.
@property (nonatomic, nullable, copy) NSString *accessibilityRole;
/// A localized phrase describing the node's role.
@property (nonatomic, nullable, copy) NSString *accessibilityRoleDescription;
/// A more specific refinement of the node's role.
@property (nonatomic, nullable, copy) NSString *accessibilitySubrole;
/// The node's frame in screen coordinates, as reported to assistive technology.
@property (nonatomic) CGRect accessibilityFrame;
/// The accessibility object that contains this node.
@property (nonatomic, nullable, weak) id accessibilityParent;
/// The accessibility objects contained in this node.
@property (nonatomic, nullable, copy) NSArray *accessibilityChildren;
/// A localized description of what the node does.
@property (nonatomic, nullable, copy) NSString *accessibilityHelp;
/// A localized, concise name for the node.
@property (nonatomic, nullable, copy) NSString *accessibilityLabel;
/// Whether the node is enabled for user interaction, as reported to assistive technology.
@property (nonatomic, getter = isAccessibilityEnabled) BOOL accessibilityEnabled;
/// Returns the accessibility element at the given point, or nil.
- (nullable id)accessibilityHitTest:(CGPoint)point;
@end
