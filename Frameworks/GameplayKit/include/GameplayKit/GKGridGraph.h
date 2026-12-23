#pragma once
#include <os/availability.h>
#import <GameplayKit/GKGraph.h>

@class GKGridGraphNode;

#ifdef __cplusplus
extern "C" {
#endif

/// A graph of the cells of a grid, each connected with its neighbors.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKGridGraph<NodeType : GKGridGraphNode *> : GKGraph
/// The column and row of the first cell.
@property (readonly, nonatomic) vector_int2 gridOrigin;
/// How many columns there are.
@property (readonly, nonatomic) NSUInteger gridWidth;
/// How many rows there are.
@property (readonly, nonatomic) NSUInteger gridHeight;
/// Whether cells that only touch at a corner are neighbors.
@property (readonly, nonatomic) BOOL diagonalsAllowed;
/// Makes a full grid.
+ (nonnull instancetype)graphFromGridStartingAt:(vector_int2)position width:(int)width height:(int)height diagonalsAllowed:(BOOL)diagonalsAllowed;
/// Makes a full grid.
- (nonnull instancetype)initFromGridStartingAt:(vector_int2)position width:(int)width height:(int)height diagonalsAllowed:(BOOL)diagonalsAllowed;
/// Makes a full grid with nodes of a subclass.
+ (nonnull instancetype)graphFromGridStartingAt:(vector_int2)position width:(int)width height:(int)height diagonalsAllowed:(BOOL)diagonalsAllowed nodeClass:(nonnull Class)nodeClass;
/// Makes a full grid with nodes of a subclass.
- (nonnull instancetype)initFromGridStartingAt:(vector_int2)position width:(int)width height:(int)height diagonalsAllowed:(BOOL)diagonalsAllowed nodeClass:(nonnull Class)nodeClass;
/// The node of a cell, or nil if it is outside or was removed.
- (nullable NodeType)nodeAtGridPosition:(vector_int2)position;
/// Adds a node and connects it with its neighbors, both ways.
- (void)connectNodeToAdjacentNodes:(nonnull GKGridGraphNode *)node;
/// The class that stands for the type parameter of a generic class.
- (nonnull Class)classForGenericArgumentAtIndex:(NSUInteger)index;
@end

#ifdef __cplusplus
}
#endif
