#pragma once
#import <SpriteKit/SKNode.h>
/// Accessibility values a program can set on a node so that assistive technology can describe it.
/// Here the values are stored with the node and read back as set; nothing yet reports nodes to the system's accessibility services.
@interface SKNode (NSAccessibility)
/// Whether the node should be presented to assistive technology as an element of its own. NO by default.
@property (nonatomic, getter = isAccessibilityElement) BOOL accessibilityElement;
/// The kind of element the node acts as, such as a button or an image; nil until set.
@property (nonatomic, nullable, copy) NSString *accessibilityRole;
/// A localized, human-readable name for the node's role; nil until set.
@property (nonatomic, nullable, copy) NSString *accessibilityRoleDescription;
/// A narrower kind within the role; nil until set.
@property (nonatomic, nullable, copy) NSString *accessibilitySubrole;
/// The rectangle the node occupies on screen, as given to assistive technology; zero until set.
@property (nonatomic) CGRect accessibilityFrame;
/// The element that contains this one; held weakly.
@property (nonatomic, nullable, weak) id accessibilityParent;
/// The elements contained in this one; nil until set.
@property (nonatomic, nullable, copy) NSArray *accessibilityChildren;
/// A localized hint explaining what the node does; nil until set.
@property (nonatomic, nullable, copy) NSString *accessibilityHelp;
/// A short localized name for the node; nil until set.
@property (nonatomic, nullable, copy) NSString *accessibilityLabel;
/// Whether the element can be used, as told to assistive technology.
@property (nonatomic, getter = isAccessibilityEnabled) BOOL accessibilityEnabled;
/// The element found at a point. Not implemented yet: always returns nil.
- (nullable id)accessibilityHitTest:(CGPoint)point;
@end
