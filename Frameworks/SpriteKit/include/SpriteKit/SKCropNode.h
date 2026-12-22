#pragma once
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// A node that clips what its children draw to the visible pixels of a separate mask node.
/// See https://developer.apple.com/documentation/spritekit/skcropnode
SK_EXPORT @interface SKCropNode : SKNode
/// The node drawn as the mask: children show only where it leaves pixels that are not transparent. It is not part of the tree and is never drawn itself. Nil, the default, shows the children uncropped.
@property (nonatomic, retain, nullable) SKNode *maskNode;
@end
NS_ASSUME_NONNULL_END
