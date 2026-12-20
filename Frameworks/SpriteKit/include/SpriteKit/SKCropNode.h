#pragma once
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// A node that draws its children only where a mask node is opaque.
SK_EXPORT @interface SKCropNode : SKNode
/// The node whose alpha channel masks the children; nil disables masking.
@property (nonatomic, retain, nullable) SKNode *maskNode;
@end
NS_ASSUME_NONNULL_END
