#pragma once
#include <os/availability.h>
#import <GameplayKit/GKGraph.h>

@class GKGridGraphNode;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKGridGraph<NodeType : GKGridGraphNode *> : GKGraph
@property (readonly, nonatomic) vector_int2 gridOrigin;
@property (readonly, nonatomic) NSUInteger gridWidth;
@property (readonly, nonatomic) NSUInteger gridHeight;
@property (readonly, nonatomic) BOOL diagonalsAllowed;
+ (nonnull instancetype)graphFromGridStartingAt:(vector_int2)position width:(int)width height:(int)height diagonalsAllowed:(BOOL)diagonalsAllowed;
- (nonnull instancetype)initFromGridStartingAt:(vector_int2)position width:(int)width height:(int)height diagonalsAllowed:(BOOL)diagonalsAllowed;
+ (nonnull instancetype)graphFromGridStartingAt:(vector_int2)position width:(int)width height:(int)height diagonalsAllowed:(BOOL)diagonalsAllowed nodeClass:(nonnull Class)nodeClass;
- (nonnull instancetype)initFromGridStartingAt:(vector_int2)position width:(int)width height:(int)height diagonalsAllowed:(BOOL)diagonalsAllowed nodeClass:(nonnull Class)nodeClass;
- (nullable NodeType)nodeAtGridPosition:(vector_int2)position;
- (void)connectNodeToAdjacentNodes:(nonnull GKGridGraphNode *)node;
- (nonnull Class)classForGenericArgumentAtIndex:(NSUInteger)index;
@end

#ifdef __cplusplus
}
#endif
