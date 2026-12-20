#pragma once
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// The crop node class.
SK_EXPORT @interface SKCropNode : SKNode
/// The mask node.
@property (nonatomic, retain, nullable) SKNode *maskNode;
@end
NS_ASSUME_NONNULL_END
