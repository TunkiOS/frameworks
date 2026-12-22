// Placeholder bodies for what GameplayKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <GameplayKit/GameplayKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"SceneKit\"");
__asm__(".linker_option \"-framework\", \"SpriteKit\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "GameplayKit: %s is not implemented\n", name);
    abort();
}


@implementation GKARC4RandomSource
- (NSData *)seed { Stop(__func__); }
- (void)setSeed:(NSData *)value { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithSeed:(nonnull NSData *)seed { Stop(__func__); }
- (void)dropValuesWithCount:(NSUInteger)count { Stop(__func__); }
@end

@implementation GKAgent
- (id<GKAgentDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<GKAgentDelegate>)value { Stop(__func__); }
- (GKBehavior *)behavior { Stop(__func__); }
- (void)setBehavior:(GKBehavior *)value { Stop(__func__); }
- (float)mass { Stop(__func__); }
- (void)setMass:(float)value { Stop(__func__); }
- (float)radius { Stop(__func__); }
- (void)setRadius:(float)value { Stop(__func__); }
- (float)speed { Stop(__func__); }
- (void)setSpeed:(float)value { Stop(__func__); }
- (float)maxAcceleration { Stop(__func__); }
- (void)setMaxAcceleration:(float)value { Stop(__func__); }
- (float)maxSpeed { Stop(__func__); }
- (void)setMaxSpeed:(float)value { Stop(__func__); }
@end

@implementation GKAgent2D
- (vector_float2)position { Stop(__func__); }
- (void)setPosition:(vector_float2)value { Stop(__func__); }
- (vector_float2)velocity { Stop(__func__); }
- (float)rotation { Stop(__func__); }
- (void)setRotation:(float)value { Stop(__func__); }
- (void)updateWithDeltaTime:(NSTimeInterval)seconds { Stop(__func__); }
@end

@implementation GKAgent3D
- (vector_float3)position { Stop(__func__); }
- (void)setPosition:(vector_float3)value { Stop(__func__); }
- (vector_float3)velocity { Stop(__func__); }
- (BOOL)rightHanded { Stop(__func__); }
- (void)setRightHanded:(BOOL)value { Stop(__func__); }
- (matrix_float3x3)rotation { Stop(__func__); }
- (void)setRotation:(matrix_float3x3)value { Stop(__func__); }
- (void)updateWithDeltaTime:(NSTimeInterval)seconds { Stop(__func__); }
@end

@implementation GKBehavior
- (NSInteger)goalCount { Stop(__func__); }
+ (nonnull instancetype)behaviorWithGoal:(nonnull GKGoal *)goal weight:(float)weight { Stop(__func__); }
+ (nonnull instancetype)behaviorWithGoals:(nonnull NSArray<GKGoal *> *)goals { Stop(__func__); }
+ (nonnull instancetype)behaviorWithGoals:(nonnull NSArray<GKGoal *> *)goals andWeights:(nonnull NSArray<NSNumber *> *)weights { Stop(__func__); }
+ (nonnull instancetype)behaviorWithWeightedGoals:(nonnull NSDictionary<GKGoal *,NSNumber *> *)weightedGoals { Stop(__func__); }
- (void)setWeight:(float)weight forGoal:(nonnull GKGoal *)goal { Stop(__func__); }
- (float)weightForGoal:(nonnull GKGoal *)goal { Stop(__func__); }
- (void)removeGoal:(nonnull GKGoal *)goal { Stop(__func__); }
- (void)removeAllGoals { Stop(__func__); }
- (nonnull GKGoal *)objectAtIndexedSubscript:(NSUInteger)idx { Stop(__func__); }
- (void)setObject:(nonnull NSNumber *)weight forKeyedSubscript:(nonnull GKGoal *)goal { Stop(__func__); }
- (nullable NSNumber *)objectForKeyedSubscript:(nonnull GKGoal *)goal { Stop(__func__); }
- (NSUInteger)countByEnumeratingWithState:(nonnull NSFastEnumerationState *)state objects:(__unsafe_unretained id _Nullable * _Nonnull)buffer count:(NSUInteger)len { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation GKBillowNoiseSource
- (double)persistence { Stop(__func__); }
- (void)setPersistence:(double)value { Stop(__func__); }
+ (nonnull instancetype)billowNoiseSourceWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount persistence:(double)persistence lacunarity:(double)lacunarity seed:(int32_t)seed { Stop(__func__); }
- (nonnull instancetype)initWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount persistence:(double)persistence lacunarity:(double)lacunarity seed:(int32_t)seed { Stop(__func__); }
@end

@implementation GKCheckerboardNoiseSource
- (double)squareSize { Stop(__func__); }
- (void)setSquareSize:(double)value { Stop(__func__); }
+ (nonnull instancetype)checkerboardNoiseWithSquareSize:(double)squareSize { Stop(__func__); }
- (nonnull instancetype)initWithSquareSize:(double)squareSize { Stop(__func__); }
@end

@implementation GKCircleObstacle
- (float)radius { Stop(__func__); }
- (void)setRadius:(float)value { Stop(__func__); }
- (vector_float2)position { Stop(__func__); }
- (void)setPosition:(vector_float2)value { Stop(__func__); }
+ (nonnull instancetype)obstacleWithRadius:(float)radius { Stop(__func__); }
- (nonnull instancetype)initWithRadius:(float)radius { Stop(__func__); }
@end

@implementation GKCoherentNoiseSource
- (double)frequency { Stop(__func__); }
- (void)setFrequency:(double)value { Stop(__func__); }
- (NSInteger)octaveCount { Stop(__func__); }
- (void)setOctaveCount:(NSInteger)value { Stop(__func__); }
- (double)lacunarity { Stop(__func__); }
- (void)setLacunarity:(double)value { Stop(__func__); }
- (int32_t)seed { Stop(__func__); }
- (void)setSeed:(int32_t)value { Stop(__func__); }
@end

@implementation GKComponent
- (GKEntity *)entity { Stop(__func__); }
- (void)updateWithDeltaTime:(NSTimeInterval)seconds { Stop(__func__); }
- (void)didAddToEntity { Stop(__func__); }
- (void)willRemoveFromEntity { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation GKComponentSystem
- (Class)componentClass { Stop(__func__); }
- (NSArray<id> *)components { Stop(__func__); }
- (nonnull id)objectAtIndexedSubscript:(NSUInteger)idx { Stop(__func__); }
- (nonnull instancetype)initWithComponentClass:(nonnull Class)cls { Stop(__func__); }
- (void)addComponent:(nonnull id)component { Stop(__func__); }
- (void)addComponentWithEntity:(nonnull GKEntity *)entity { Stop(__func__); }
- (void)removeComponentWithEntity:(nonnull GKEntity *)entity { Stop(__func__); }
- (void)removeComponent:(nonnull id)component { Stop(__func__); }
- (void)updateWithDeltaTime:(NSTimeInterval)seconds { Stop(__func__); }
- (nonnull Class)classForGenericArgumentAtIndex:(NSUInteger)index { Stop(__func__); }
- (NSUInteger)countByEnumeratingWithState:(nonnull NSFastEnumerationState *)state objects:(__unsafe_unretained id _Nullable * _Nonnull)buffer count:(NSUInteger)len { Stop(__func__); }
@end

@implementation GKCompositeBehavior
- (NSInteger)behaviorCount { Stop(__func__); }
+ (nonnull instancetype)behaviorWithBehaviors:(nonnull NSArray<GKBehavior *> *)behaviors { Stop(__func__); }
+ (nonnull instancetype)behaviorWithBehaviors:(nonnull NSArray<GKBehavior *> *)behaviors andWeights:(nonnull NSArray<NSNumber *> *)weights { Stop(__func__); }
- (void)setWeight:(float)weight forBehavior:(nonnull GKBehavior *)behavior { Stop(__func__); }
- (float)weightForBehavior:(nonnull GKBehavior *)behavior { Stop(__func__); }
- (void)removeBehavior:(nonnull GKBehavior *)behavior { Stop(__func__); }
- (void)removeAllBehaviors { Stop(__func__); }
- (nonnull GKBehavior *)objectAtIndexedSubscript:(NSUInteger)idx { Stop(__func__); }
- (void)setObject:(nonnull NSNumber *)weight forKeyedSubscript:(nonnull GKBehavior *)behavior { Stop(__func__); }
- (nonnull NSNumber *)objectForKeyedSubscript:(nonnull GKBehavior *)behavior { Stop(__func__); }
@end

@implementation GKConstantNoiseSource
- (double)value { Stop(__func__); }
- (void)setValue:(double)value { Stop(__func__); }
+ (nonnull instancetype)constantNoiseWithValue:(double)value { Stop(__func__); }
- (nonnull instancetype)initWithValue:(double)value { Stop(__func__); }
@end

@implementation GKCylindersNoiseSource
- (double)frequency { Stop(__func__); }
- (void)setFrequency:(double)value { Stop(__func__); }
+ (nonnull instancetype)cylindersNoiseWithFrequency:(double)frequency { Stop(__func__); }
- (nonnull instancetype)initWithFrequency:(double)frequency { Stop(__func__); }
@end

@implementation GKDecisionNode
- (nonnull instancetype)createBranchWithValue:(nonnull NSNumber *)value attribute:(nonnull id<NSObject>)attribute { Stop(__func__); }
- (nonnull instancetype)createBranchWithPredicate:(nonnull NSPredicate *)predicate attribute:(nonnull id<NSObject>)attribute { Stop(__func__); }
- (nonnull instancetype)createBranchWithWeight:(NSInteger)weight attribute:(nonnull id<NSObject>)attribute { Stop(__func__); }
@end

@implementation GKDecisionTree
- (GKDecisionNode *)rootNode { Stop(__func__); }
- (GKRandomSource *)randomSource { Stop(__func__); }
- (void)setRandomSource:(GKRandomSource *)value { Stop(__func__); }
- (nonnull instancetype)initWithAttribute:(nonnull id<NSObject>)attribute { Stop(__func__); }
- (nonnull instancetype)initWithExamples:(nonnull NSArray<NSArray<id<NSObject>> *> *)examples actions:(nonnull NSArray<id<NSObject>> *)actions attributes:(nonnull NSArray<id<NSObject>> *)attributes { Stop(__func__); }
- (nonnull instancetype)initWithURL:(nonnull NSURL *)url error:(NSError * _Nullable)error { Stop(__func__); }
- (BOOL)exportToURL:(nonnull NSURL *)url error:(NSError * _Nullable)error { Stop(__func__); }
- (nullable id<NSObject>)findActionForAnswers:(nonnull NSDictionary<id<NSObject>,id<NSObject>> *)answers { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation GKEntity
+ (nonnull instancetype)entity { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (void)updateWithDeltaTime:(NSTimeInterval)seconds { Stop(__func__); }
- (NSArray<GKComponent *> *)components { Stop(__func__); }
- (void)addComponent:(nonnull GKComponent *)component { Stop(__func__); }
- (void)removeComponentForClass:(nonnull Class)componentClass { Stop(__func__); }
- (nullable GKComponent *)componentForClass:(nonnull Class)componentClass { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation GKGaussianDistribution
- (float)mean { Stop(__func__); }
- (float)deviation { Stop(__func__); }
- (nonnull instancetype)initWithRandomSource:(nonnull id<GKRandom>)source lowestValue:(NSInteger)lowestInclusive highestValue:(NSInteger)highestInclusive { Stop(__func__); }
- (nonnull instancetype)initWithRandomSource:(nonnull id<GKRandom>)source mean:(float)mean deviation:(float)deviation { Stop(__func__); }
@end

@implementation GKGoal
+ (nonnull instancetype)goalToSeekAgent:(nonnull GKAgent *)agent { Stop(__func__); }
+ (nonnull instancetype)goalToFleeAgent:(nonnull GKAgent *)agent { Stop(__func__); }
+ (nonnull instancetype)goalToAvoidObstacles:(nonnull NSArray<GKObstacle *> *)obstacles maxPredictionTime:(NSTimeInterval)maxPredictionTime { Stop(__func__); }
+ (nonnull instancetype)goalToAvoidAgents:(nonnull NSArray<GKAgent *> *)agents maxPredictionTime:(NSTimeInterval)maxPredictionTime { Stop(__func__); }
+ (nonnull instancetype)goalToSeparateFromAgents:(nonnull NSArray<GKAgent *> *)agents maxDistance:(float)maxDistance maxAngle:(float)maxAngle { Stop(__func__); }
+ (nonnull instancetype)goalToAlignWithAgents:(nonnull NSArray<GKAgent *> *)agents maxDistance:(float)maxDistance maxAngle:(float)maxAngle { Stop(__func__); }
+ (nonnull instancetype)goalToCohereWithAgents:(nonnull NSArray<GKAgent *> *)agents maxDistance:(float)maxDistance maxAngle:(float)maxAngle { Stop(__func__); }
+ (nonnull instancetype)goalToReachTargetSpeed:(float)targetSpeed { Stop(__func__); }
+ (nonnull instancetype)goalToWander:(float)speed { Stop(__func__); }
+ (nonnull instancetype)goalToInterceptAgent:(nonnull GKAgent *)target maxPredictionTime:(NSTimeInterval)maxPredictionTime { Stop(__func__); }
+ (nonnull instancetype)goalToFollowPath:(nonnull GKPath *)path maxPredictionTime:(NSTimeInterval)maxPredictionTime forward:(BOOL)forward { Stop(__func__); }
+ (nonnull instancetype)goalToStayOnPath:(nonnull GKPath *)path maxPredictionTime:(NSTimeInterval)maxPredictionTime { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation GKGraph
- (NSArray<GKGraphNode *> *)nodes { Stop(__func__); }
+ (nonnull instancetype)graphWithNodes:(nonnull NSArray<GKGraphNode *> *)nodes { Stop(__func__); }
- (nonnull instancetype)initWithNodes:(nonnull NSArray<GKGraphNode *> *)nodes { Stop(__func__); }
- (void)connectNodeToLowestCostNode:(nonnull GKGraphNode *)node bidirectional:(BOOL)bidirectional { Stop(__func__); }
- (void)removeNodes:(nonnull NSArray<GKGraphNode *> *)nodes { Stop(__func__); }
- (void)addNodes:(nonnull NSArray<GKGraphNode *> *)nodes { Stop(__func__); }
- (nonnull NSArray<__kindof GKGraphNode *> *)findPathFromNode:(nonnull GKGraphNode *)startNode toNode:(nonnull GKGraphNode *)endNode { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation GKGraphNode
- (NSArray<GKGraphNode *> *)connectedNodes { Stop(__func__); }
- (void)addConnectionsToNodes:(nonnull NSArray<GKGraphNode *> *)nodes bidirectional:(BOOL)bidirectional { Stop(__func__); }
- (void)removeConnectionsToNodes:(nonnull NSArray<GKGraphNode *> *)nodes bidirectional:(BOOL)bidirectional { Stop(__func__); }
- (float)estimatedCostToNode:(nonnull GKGraphNode *)node { Stop(__func__); }
- (float)costToNode:(nonnull GKGraphNode *)node { Stop(__func__); }
- (nonnull NSArray<__kindof GKGraphNode *> *)findPathToNode:(nonnull GKGraphNode *)goalNode { Stop(__func__); }
- (nonnull NSArray<__kindof GKGraphNode *> *)findPathFromNode:(nonnull GKGraphNode *)startNode { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation GKGraphNode2D
- (vector_float2)position { Stop(__func__); }
- (void)setPosition:(vector_float2)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithPoint:(vector_float2)point { Stop(__func__); }
- (nonnull instancetype)initWithPoint:(vector_float2)point { Stop(__func__); }
@end

@implementation GKGraphNode3D
- (vector_float3)position { Stop(__func__); }
- (void)setPosition:(vector_float3)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithPoint:(vector_float3)point { Stop(__func__); }
- (nonnull instancetype)initWithPoint:(vector_float3)point { Stop(__func__); }
@end

@implementation GKGridGraph
- (vector_int2)gridOrigin { Stop(__func__); }
- (NSUInteger)gridWidth { Stop(__func__); }
- (NSUInteger)gridHeight { Stop(__func__); }
- (BOOL)diagonalsAllowed { Stop(__func__); }
+ (nonnull instancetype)graphFromGridStartingAt:(vector_int2)position width:(int)width height:(int)height diagonalsAllowed:(BOOL)diagonalsAllowed { Stop(__func__); }
- (nonnull instancetype)initFromGridStartingAt:(vector_int2)position width:(int)width height:(int)height diagonalsAllowed:(BOOL)diagonalsAllowed { Stop(__func__); }
+ (nonnull instancetype)graphFromGridStartingAt:(vector_int2)position width:(int)width height:(int)height diagonalsAllowed:(BOOL)diagonalsAllowed nodeClass:(nonnull Class)nodeClass { Stop(__func__); }
- (nonnull instancetype)initFromGridStartingAt:(vector_int2)position width:(int)width height:(int)height diagonalsAllowed:(BOOL)diagonalsAllowed nodeClass:(nonnull Class)nodeClass { Stop(__func__); }
- (nullable id)nodeAtGridPosition:(vector_int2)position { Stop(__func__); }
- (void)connectNodeToAdjacentNodes:(nonnull GKGridGraphNode *)node { Stop(__func__); }
- (nonnull Class)classForGenericArgumentAtIndex:(NSUInteger)index { Stop(__func__); }
@end

@implementation GKGridGraphNode
- (vector_int2)gridPosition { Stop(__func__); }
+ (nonnull instancetype)nodeWithGridPosition:(vector_int2)gridPosition { Stop(__func__); }
- (nonnull instancetype)initWithGridPosition:(vector_int2)gridPosition { Stop(__func__); }
@end

@implementation GKLinearCongruentialRandomSource
- (uint64_t)seed { Stop(__func__); }
- (void)setSeed:(uint64_t)value { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithSeed:(uint64_t)seed { Stop(__func__); }
@end

@implementation GKMersenneTwisterRandomSource
- (uint64_t)seed { Stop(__func__); }
- (void)setSeed:(uint64_t)value { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithSeed:(uint64_t)seed { Stop(__func__); }
@end

@implementation GKMeshGraph
- (NSArray<GKPolygonObstacle *> *)obstacles { Stop(__func__); }
- (float)bufferRadius { Stop(__func__); }
- (GKMeshGraphTriangulationMode)triangulationMode { Stop(__func__); }
- (void)setTriangulationMode:(GKMeshGraphTriangulationMode)value { Stop(__func__); }
- (NSUInteger)triangleCount { Stop(__func__); }
+ (nonnull instancetype)graphWithBufferRadius:(float)bufferRadius minCoordinate:(vector_float2)min maxCoordinate:(vector_float2)max nodeClass:(nonnull Class)nodeClass { Stop(__func__); }
- (nonnull instancetype)initWithBufferRadius:(float)bufferRadius minCoordinate:(vector_float2)min maxCoordinate:(vector_float2)max nodeClass:(nonnull Class)nodeClass { Stop(__func__); }
+ (nonnull instancetype)graphWithBufferRadius:(float)bufferRadius minCoordinate:(vector_float2)min maxCoordinate:(vector_float2)max { Stop(__func__); }
- (nonnull instancetype)initWithBufferRadius:(float)bufferRadius minCoordinate:(vector_float2)min maxCoordinate:(vector_float2)max { Stop(__func__); }
- (void)addObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles { Stop(__func__); }
- (void)removeObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles { Stop(__func__); }
- (void)connectNodeUsingObstacles:(nonnull id)node { Stop(__func__); }
- (void)triangulate { Stop(__func__); }
- (GKTriangle)triangleAtIndex:(NSUInteger)index { Stop(__func__); }
- (nonnull Class)classForGenericArgumentAtIndex:(NSUInteger)index { Stop(__func__); }
@end

@implementation GKMinmaxStrategist
- (NSInteger)maxLookAheadDepth { Stop(__func__); }
- (void)setMaxLookAheadDepth:(NSInteger)value { Stop(__func__); }
- (nullable id<GKGameModelUpdate>)bestMoveForPlayer:(nonnull id<GKGameModelPlayer>)player { Stop(__func__); }
- (nullable id<GKGameModelUpdate>)randomMoveForPlayer:(nonnull id<GKGameModelPlayer>)player fromNumberOfBestMoves:(NSInteger)numMovesToConsider { Stop(__func__); }
- (id<GKGameModel>)gameModel { Stop(__func__); }
- (void)setGameModel:(id<GKGameModel>)value { Stop(__func__); }
- (id<GKRandom>)randomSource { Stop(__func__); }
- (void)setRandomSource:(id<GKRandom>)value { Stop(__func__); }
- (nullable id<GKGameModelUpdate>)bestMoveForActivePlayer { Stop(__func__); }
@end

@implementation GKMonteCarloStrategist
- (NSUInteger)budget { Stop(__func__); }
- (void)setBudget:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)explorationParameter { Stop(__func__); }
- (void)setExplorationParameter:(NSUInteger)value { Stop(__func__); }
- (id<GKGameModel>)gameModel { Stop(__func__); }
- (void)setGameModel:(id<GKGameModel>)value { Stop(__func__); }
- (id<GKRandom>)randomSource { Stop(__func__); }
- (void)setRandomSource:(id<GKRandom>)value { Stop(__func__); }
- (nullable id<GKGameModelUpdate>)bestMoveForActivePlayer { Stop(__func__); }
@end

@implementation GKNSPredicateRule
- (NSPredicate *)predicate { Stop(__func__); }
- (nonnull instancetype)initWithPredicate:(nonnull NSPredicate *)predicate { Stop(__func__); }
- (BOOL)evaluatePredicateWithSystem:(nonnull GKRuleSystem *)system { Stop(__func__); }
@end

@implementation GKNoise
- (NSDictionary<NSNumber *,NSColor *> *)gradientColors { Stop(__func__); }
- (void)setGradientColors:(NSDictionary<NSNumber *,NSColor *> *)value { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)noiseWithNoiseSource:(nonnull GKNoiseSource *)noiseSource { Stop(__func__); }
+ (nonnull instancetype)noiseWithNoiseSource:(nonnull GKNoiseSource *)noiseSource gradientColors:(nonnull NSDictionary<NSNumber *,NSColor *> *)gradientColors { Stop(__func__); }
- (nonnull instancetype)initWithNoiseSource:(nonnull GKNoiseSource *)noiseSource { Stop(__func__); }
- (nonnull instancetype)initWithNoiseSource:(nonnull GKNoiseSource *)noiseSource gradientColors:(nonnull NSDictionary<NSNumber *,NSColor *> *)gradientColors { Stop(__func__); }
+ (nonnull instancetype)noiseWithComponentNoises:(nonnull NSArray<GKNoise *> *)noises selectionNoise:(nonnull GKNoise *)selectionNoise { Stop(__func__); }
+ (nonnull instancetype)noiseWithComponentNoises:(nonnull NSArray<GKNoise *> *)noises selectionNoise:(nonnull GKNoise *)selectionNoise componentBoundaries:(nonnull NSArray<NSNumber *> *)componentBoundaries boundaryBlendDistances:(nonnull NSArray<NSNumber *> *)blendDistances { Stop(__func__); }
- (float)valueAtPosition:(vector_float2)position { Stop(__func__); }
- (void)applyAbsoluteValue { Stop(__func__); }
- (void)clampWithLowerBound:(double)lowerBound upperBound:(double)upperBound { Stop(__func__); }
- (void)raiseToPower:(double)power { Stop(__func__); }
- (void)invert { Stop(__func__); }
- (void)applyTurbulenceWithFrequency:(double)frequency power:(double)power roughness:(int)roughness seed:(int32_t)seed { Stop(__func__); }
- (void)remapValuesToCurveWithControlPoints:(nonnull NSDictionary<NSNumber *,NSNumber *> *)controlPoints { Stop(__func__); }
- (void)remapValuesToTerracesWithPeaks:(nonnull NSArray<NSNumber *> *)peakInputValues terracesInverted:(BOOL)inverted { Stop(__func__); }
- (void)moveBy:(vector_double3)delta { Stop(__func__); }
- (void)scaleBy:(vector_double3)factor { Stop(__func__); }
- (void)rotateBy:(vector_double3)radians { Stop(__func__); }
- (void)addWithNoise:(nonnull GKNoise *)noise { Stop(__func__); }
- (void)multiplyWithNoise:(nonnull GKNoise *)noise { Stop(__func__); }
- (void)minimumWithNoise:(nonnull GKNoise *)noise { Stop(__func__); }
- (void)maximumWithNoise:(nonnull GKNoise *)noise { Stop(__func__); }
- (void)raiseToPowerWithNoise:(nonnull GKNoise *)noise { Stop(__func__); }
- (void)displaceXWithNoise:(nonnull GKNoise *)xDisplacementNoise yWithNoise:(nonnull GKNoise *)yDisplacementNoise zWithNoise:(nonnull GKNoise *)zDisplacementNoise { Stop(__func__); }
@end

@implementation GKNoiseMap
- (vector_double2)size { Stop(__func__); }
- (vector_double2)origin { Stop(__func__); }
- (vector_int2)sampleCount { Stop(__func__); }
- (BOOL)isSeamless { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)noiseMapWithNoise:(nonnull GKNoise *)noise { Stop(__func__); }
+ (nonnull instancetype)noiseMapWithNoise:(nonnull GKNoise *)noise size:(vector_double2)size origin:(vector_double2)origin sampleCount:(vector_int2)sampleCount seamless:(BOOL)seamless { Stop(__func__); }
- (nonnull instancetype)initWithNoise:(nonnull GKNoise *)noise { Stop(__func__); }
- (nonnull instancetype)initWithNoise:(nonnull GKNoise *)noise size:(vector_double2)size origin:(vector_double2)origin sampleCount:(vector_int2)sampleCount seamless:(BOOL)seamless { Stop(__func__); }
- (float)valueAtPosition:(vector_int2)position { Stop(__func__); }
- (float)interpolatedValueAtPosition:(vector_float2)position { Stop(__func__); }
- (void)setValue:(float)value atPosition:(vector_int2)position { Stop(__func__); }
@end

@implementation GKNoiseSource
@end

@implementation GKObstacle
@end

@implementation GKObstacleGraph
- (NSArray<GKPolygonObstacle *> *)obstacles { Stop(__func__); }
- (float)bufferRadius { Stop(__func__); }
+ (nonnull instancetype)graphWithObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles bufferRadius:(float)bufferRadius { Stop(__func__); }
- (nonnull instancetype)initWithObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles bufferRadius:(float)bufferRadius { Stop(__func__); }
+ (nonnull instancetype)graphWithObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles bufferRadius:(float)bufferRadius nodeClass:(nonnull Class)nodeClass { Stop(__func__); }
- (nonnull instancetype)initWithObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles bufferRadius:(float)bufferRadius nodeClass:(nonnull Class)nodeClass { Stop(__func__); }
- (void)connectNodeUsingObstacles:(nonnull id)node { Stop(__func__); }
- (void)connectNodeUsingObstacles:(nonnull id)node ignoringObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstaclesToIgnore { Stop(__func__); }
- (void)connectNodeUsingObstacles:(nonnull id)node ignoringBufferRadiusOfObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstaclesBufferRadiusToIgnore { Stop(__func__); }
- (void)addObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles { Stop(__func__); }
- (void)removeObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles { Stop(__func__); }
- (void)removeAllObstacles { Stop(__func__); }
- (nonnull NSArray<id> *)nodesForObstacle:(nonnull GKPolygonObstacle *)obstacle { Stop(__func__); }
- (void)lockConnectionFromNode:(nonnull id)startNode toNode:(nonnull id)endNode { Stop(__func__); }
- (void)unlockConnectionFromNode:(nonnull id)startNode toNode:(nonnull id)endNode { Stop(__func__); }
- (BOOL)isConnectionLockedFromNode:(nonnull id)startNode toNode:(nonnull id)endNode { Stop(__func__); }
- (nonnull Class)classForGenericArgumentAtIndex:(NSUInteger)index { Stop(__func__); }
@end

@implementation GKOctree
+ (nonnull instancetype)octreeWithBoundingBox:(GKBox)box minimumCellSize:(float)minCellSize { Stop(__func__); }
- (nonnull instancetype)initWithBoundingBox:(GKBox)box minimumCellSize:(float)minCellSize { Stop(__func__); }
- (nonnull GKOctreeNode *)addElement:(nonnull id)element withPoint:(vector_float3)point { Stop(__func__); }
- (nonnull GKOctreeNode *)addElement:(nonnull id)element withBox:(GKBox)box { Stop(__func__); }
- (nonnull NSArray<id> *)elementsAtPoint:(vector_float3)point { Stop(__func__); }
- (nonnull NSArray<id> *)elementsInBox:(GKBox)box { Stop(__func__); }
- (BOOL)removeElement:(nonnull id)element { Stop(__func__); }
- (BOOL)removeElement:(nonnull id)element withNode:(nonnull GKOctreeNode *)node { Stop(__func__); }
@end

@implementation GKOctreeNode
- (struct GKBox)box { Stop(__func__); }
@end

@implementation GKPath
- (float)radius { Stop(__func__); }
- (void)setRadius:(float)value { Stop(__func__); }
- (NSUInteger)numPoints { Stop(__func__); }
- (BOOL)isCyclical { Stop(__func__); }
- (void)setCyclical:(BOOL)value { Stop(__func__); }
+ (nonnull instancetype)pathWithPoints:(nonnull vector_float2 *)points count:(size_t)count radius:(float)radius cyclical:(BOOL)cyclical { Stop(__func__); }
- (nonnull instancetype)initWithPoints:(nonnull vector_float2 *)points count:(size_t)count radius:(float)radius cyclical:(BOOL)cyclical { Stop(__func__); }
+ (nonnull instancetype)pathWithFloat3Points:(nonnull vector_float3 *)points count:(size_t)count radius:(float)radius cyclical:(BOOL)cyclical { Stop(__func__); }
- (nonnull instancetype)initWithFloat3Points:(nonnull vector_float3 *)points count:(size_t)count radius:(float)radius cyclical:(BOOL)cyclical { Stop(__func__); }
+ (nonnull instancetype)pathWithGraphNodes:(nonnull NSArray<GKGraphNode *> *)graphNodes radius:(float)radius { Stop(__func__); }
- (nonnull instancetype)initWithGraphNodes:(nonnull NSArray<GKGraphNode *> *)graphNodes radius:(float)radius { Stop(__func__); }
- (vector_float2)pointAtIndex:(NSUInteger)index { Stop(__func__); }
- (vector_float2)float2AtIndex:(NSUInteger)index { Stop(__func__); }
- (vector_float3)float3AtIndex:(NSUInteger)index { Stop(__func__); }
@end

@implementation GKPerlinNoiseSource
- (double)persistence { Stop(__func__); }
- (void)setPersistence:(double)value { Stop(__func__); }
+ (nonnull instancetype)perlinNoiseSourceWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount persistence:(double)persistence lacunarity:(double)lacunarity seed:(int32_t)seed { Stop(__func__); }
- (nonnull instancetype)initWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount persistence:(double)persistence lacunarity:(double)lacunarity seed:(int32_t)seed { Stop(__func__); }
@end

@implementation GKPolygonObstacle
- (NSUInteger)vertexCount { Stop(__func__); }
+ (nonnull instancetype)obstacleWithPoints:(nonnull vector_float2 *)points count:(size_t)numPoints { Stop(__func__); }
- (nonnull instancetype)initWithPoints:(nonnull vector_float2 *)points count:(size_t)numPoints { Stop(__func__); }
- (vector_float2)vertexAtIndex:(NSUInteger)index { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation GKQuadtree
+ (nonnull instancetype)quadtreeWithBoundingQuad:(GKQuad)quad minimumCellSize:(float)minCellSize { Stop(__func__); }
- (nonnull instancetype)initWithBoundingQuad:(GKQuad)quad minimumCellSize:(float)minCellSize { Stop(__func__); }
- (nonnull GKQuadtreeNode *)addElement:(nonnull id)element withPoint:(vector_float2)point { Stop(__func__); }
- (nonnull GKQuadtreeNode *)addElement:(nonnull id)element withQuad:(GKQuad)quad { Stop(__func__); }
- (nonnull NSArray<id> *)elementsAtPoint:(vector_float2)point { Stop(__func__); }
- (nonnull NSArray<id> *)elementsInQuad:(GKQuad)quad { Stop(__func__); }
- (BOOL)removeElement:(nonnull id)element { Stop(__func__); }
- (BOOL)removeElement:(nonnull id)data withNode:(nonnull GKQuadtreeNode *)node { Stop(__func__); }
@end

@implementation GKQuadtreeNode
- (GKQuad)quad { Stop(__func__); }
@end

@implementation GKRTree
- (NSUInteger)queryReserve { Stop(__func__); }
- (void)setQueryReserve:(NSUInteger)value { Stop(__func__); }
+ (nonnull instancetype)treeWithMaxNumberOfChildren:(NSUInteger)maxNumberOfChildren { Stop(__func__); }
- (nonnull instancetype)initWithMaxNumberOfChildren:(NSUInteger)maxNumberOfChildren { Stop(__func__); }
- (void)addElement:(nonnull id)element boundingRectMin:(vector_float2)boundingRectMin boundingRectMax:(vector_float2)boundingRectMax splitStrategy:(GKRTreeSplitStrategy)splitStrategy { Stop(__func__); }
- (void)removeElement:(nonnull id)element boundingRectMin:(vector_float2)boundingRectMin boundingRectMax:(vector_float2)boundingRectMax { Stop(__func__); }
- (nonnull NSArray<id> *)elementsInBoundingRectMin:(vector_float2)rectMin rectMax:(vector_float2)rectMax { Stop(__func__); }
@end

@implementation GKRandomDistribution
- (NSInteger)lowestValue { Stop(__func__); }
- (NSInteger)highestValue { Stop(__func__); }
- (NSUInteger)numberOfPossibleOutcomes { Stop(__func__); }
- (nonnull instancetype)initWithRandomSource:(nonnull id<GKRandom>)source lowestValue:(NSInteger)lowestInclusive highestValue:(NSInteger)highestInclusive { Stop(__func__); }
- (NSInteger)nextInt { Stop(__func__); }
- (NSUInteger)nextIntWithUpperBound:(NSUInteger)upperBound { Stop(__func__); }
- (float)nextUniform { Stop(__func__); }
- (BOOL)nextBool { Stop(__func__); }
+ (nonnull instancetype)distributionWithLowestValue:(NSInteger)lowestInclusive highestValue:(NSInteger)highestInclusive { Stop(__func__); }
+ (nonnull instancetype)distributionForDieWithSideCount:(NSInteger)sideCount { Stop(__func__); }
+ (nonnull instancetype)d6 { Stop(__func__); }
+ (nonnull instancetype)d20 { Stop(__func__); }
@end

@implementation GKRandomSource
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder { Stop(__func__); }
+ (nonnull GKRandomSource *)sharedRandom { Stop(__func__); }
- (nonnull NSArray *)arrayByShufflingObjectsInArray:(nonnull NSArray *)array { Stop(__func__); }
- (NSInteger)nextInt { Stop(__func__); }
- (NSUInteger)nextIntWithUpperBound:(NSUInteger)upperBound { Stop(__func__); }
- (float)nextUniform { Stop(__func__); }
- (BOOL)nextBool { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation GKRidgedNoiseSource
+ (nonnull instancetype)ridgedNoiseSourceWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount lacunarity:(double)lacunarity seed:(int32_t)seed { Stop(__func__); }
- (nonnull instancetype)initWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount lacunarity:(double)lacunarity seed:(int32_t)seed { Stop(__func__); }
@end

@implementation GKRule
- (NSInteger)salience { Stop(__func__); }
- (void)setSalience:(NSInteger)value { Stop(__func__); }
- (BOOL)evaluatePredicateWithSystem:(nonnull GKRuleSystem *)system { Stop(__func__); }
- (void)performActionWithSystem:(nonnull GKRuleSystem *)system { Stop(__func__); }
+ (nonnull instancetype)ruleWithPredicate:(nonnull NSPredicate *)predicate assertingFact:(nonnull id<NSObject>)fact grade:(float)grade { Stop(__func__); }
+ (nonnull instancetype)ruleWithPredicate:(nonnull NSPredicate *)predicate retractingFact:(nonnull id<NSObject>)fact grade:(float)grade { Stop(__func__); }
+ (nonnull instancetype)ruleWithBlockPredicate:(nonnull BOOL (^)(GKRuleSystem * _Nonnull))predicate action:(nonnull void (^)(GKRuleSystem * _Nonnull))action { Stop(__func__); }
@end

@implementation GKRuleSystem
- (nonnull instancetype)init { Stop(__func__); }
- (void)evaluate { Stop(__func__); }
- (NSMutableDictionary *)state { Stop(__func__); }
- (NSArray<GKRule *> *)rules { Stop(__func__); }
- (void)addRule:(nonnull GKRule *)rule { Stop(__func__); }
- (void)addRulesFromArray:(nonnull NSArray<GKRule *> *)rules { Stop(__func__); }
- (void)removeAllRules { Stop(__func__); }
- (NSArray<GKRule *> *)agenda { Stop(__func__); }
- (NSArray<GKRule *> *)executed { Stop(__func__); }
- (NSArray *)facts { Stop(__func__); }
- (float)gradeForFact:(nonnull id<NSObject>)fact { Stop(__func__); }
- (float)minimumGradeForFacts:(nonnull NSArray *)facts { Stop(__func__); }
- (float)maximumGradeForFacts:(nonnull NSArray *)facts { Stop(__func__); }
- (void)assertFact:(nonnull id<NSObject>)fact { Stop(__func__); }
- (void)assertFact:(nonnull id<NSObject>)fact grade:(float)grade { Stop(__func__); }
- (void)retractFact:(nonnull id<NSObject>)fact { Stop(__func__); }
- (void)retractFact:(nonnull id<NSObject>)fact grade:(float)grade { Stop(__func__); }
- (void)reset { Stop(__func__); }
@end

@implementation GKSCNNodeComponent
+ (nonnull instancetype)componentWithNode:(nonnull SCNNode *)node { Stop(__func__); }
- (nonnull instancetype)initWithNode:(nonnull SCNNode *)node { Stop(__func__); }
- (SCNNode *)node { Stop(__func__); }
@end

@implementation GKSKNodeComponent
+ (nonnull instancetype)componentWithNode:(nonnull SKNode *)node { Stop(__func__); }
- (nonnull instancetype)initWithNode:(nonnull SKNode *)node { Stop(__func__); }
- (SKNode *)node { Stop(__func__); }
- (void)setNode:(SKNode *)value { Stop(__func__); }
@end

@implementation GKScene
+ (nullable instancetype)sceneWithFileNamed:(nonnull NSString *)filename { Stop(__func__); }
+ (nullable instancetype)sceneWithFileNamed:(nonnull NSString *)filename rootNode:(nonnull id<GKSceneRootNodeType>)rootNode { Stop(__func__); }
- (NSArray<GKEntity *> *)entities { Stop(__func__); }
- (id<GKSceneRootNodeType>)rootNode { Stop(__func__); }
- (void)setRootNode:(id<GKSceneRootNodeType>)value { Stop(__func__); }
- (NSDictionary<NSString *,GKGraph *> *)graphs { Stop(__func__); }
- (void)addEntity:(nonnull GKEntity *)entity { Stop(__func__); }
- (void)removeEntity:(nonnull GKEntity *)entity { Stop(__func__); }
- (void)addGraph:(nonnull GKGraph *)graph name:(nonnull NSString *)name { Stop(__func__); }
- (void)removeGraph:(nonnull NSString *)name { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation GKShuffledDistribution
@end

@implementation GKSphereObstacle
- (float)radius { Stop(__func__); }
- (void)setRadius:(float)value { Stop(__func__); }
- (vector_float3)position { Stop(__func__); }
- (void)setPosition:(vector_float3)value { Stop(__func__); }
+ (nonnull instancetype)obstacleWithRadius:(float)radius { Stop(__func__); }
- (nonnull instancetype)initWithRadius:(float)radius { Stop(__func__); }
@end

@implementation GKSpheresNoiseSource
- (double)frequency { Stop(__func__); }
- (void)setFrequency:(double)value { Stop(__func__); }
+ (nonnull instancetype)spheresNoiseWithFrequency:(double)frequency { Stop(__func__); }
- (nonnull instancetype)initWithFrequency:(double)frequency { Stop(__func__); }
@end

@implementation GKState
- (GKStateMachine *)stateMachine { Stop(__func__); }
+ (nonnull instancetype)state { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (BOOL)isValidNextState:(nonnull Class)stateClass { Stop(__func__); }
- (void)didEnterWithPreviousState:(nullable GKState *)previousState { Stop(__func__); }
- (void)updateWithDeltaTime:(NSTimeInterval)seconds { Stop(__func__); }
- (void)willExitWithNextState:(nonnull GKState *)nextState { Stop(__func__); }
@end

@implementation GKStateMachine
- (GKState *)currentState { Stop(__func__); }
+ (nonnull instancetype)stateMachineWithStates:(nonnull NSArray<GKState *> *)states { Stop(__func__); }
- (nonnull instancetype)initWithStates:(nonnull NSArray<GKState *> *)states { Stop(__func__); }
- (void)updateWithDeltaTime:(NSTimeInterval)sec { Stop(__func__); }
- (nullable GKState *)stateForClass:(nonnull Class)stateClass { Stop(__func__); }
- (BOOL)canEnterState:(nonnull Class)stateClass { Stop(__func__); }
- (BOOL)enterState:(nonnull Class)stateClass { Stop(__func__); }
@end

@implementation GKVoronoiNoiseSource
- (double)frequency { Stop(__func__); }
- (void)setFrequency:(double)value { Stop(__func__); }
- (double)displacement { Stop(__func__); }
- (void)setDisplacement:(double)value { Stop(__func__); }
- (BOOL)isDistanceEnabled { Stop(__func__); }
- (void)setDistanceEnabled:(BOOL)value { Stop(__func__); }
- (int32_t)seed { Stop(__func__); }
- (void)setSeed:(int32_t)value { Stop(__func__); }
+ (nonnull instancetype)voronoiNoiseWithFrequency:(double)frequency displacement:(double)displacement distanceEnabled:(BOOL)distanceEnabled seed:(int32_t)seed { Stop(__func__); }
- (nonnull instancetype)initWithFrequency:(double)frequency displacement:(double)displacement distanceEnabled:(BOOL)distanceEnabled seed:(int32_t)seed { Stop(__func__); }
@end

@implementation NSArray (GameplayKitPlaceholders)
- (nonnull NSArray<id> *)shuffledArrayWithRandomSource:(nonnull GKRandomSource *)randomSource { Stop(__func__); }
- (nonnull NSArray<id> *)shuffledArray { Stop(__func__); }
@end

@implementation SCNNode (GameplayKitPlaceholders)
- (GKEntity *)entity { Stop(__func__); }
- (void)setEntity:(GKEntity *)value { Stop(__func__); }
@end

@implementation SKNode (GameplayKitPlaceholders)
+ (nonnull NSArray<GKPolygonObstacle *> *)obstaclesFromSpriteTextures:(nonnull NSArray<SKNode *> *)sprites accuracy:(float)accuracy { Stop(__func__); }
+ (nonnull NSArray<GKPolygonObstacle *> *)obstaclesFromNodeBounds:(nonnull NSArray<SKNode *> *)nodes { Stop(__func__); }
+ (nonnull NSArray<GKPolygonObstacle *> *)obstaclesFromNodePhysicsBodies:(nonnull NSArray<SKNode *> *)nodes { Stop(__func__); }
- (GKEntity *)entity { Stop(__func__); }
- (void)setEntity:(GKEntity *)value { Stop(__func__); }
@end

@implementation SKTexture (GameplayKitPlaceholders)
+ (nonnull instancetype)textureWithNoiseMap:(nonnull GKNoiseMap *)noiseMap { Stop(__func__); }
@end

@implementation SKTileMapNode (GameplayKitPlaceholders)
+ (nonnull NSArray<SKTileMapNode *> *)tileMapNodesWithTileSet:(nonnull SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize fromNoiseMap:(nonnull GKNoiseMap *)noiseMap tileTypeNoiseMapThresholds:(nonnull NSArray<NSNumber *> *)thresholds { Stop(__func__); }
@end
