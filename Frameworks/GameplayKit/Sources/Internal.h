#import <GameplayKit/GameplayKit.h>

// Initializers share a private one.
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

#define HIDDEN __attribute__((visibility("hidden")))

#pragma mark Random numbers

// A generator is one of the private module's, as an object.
extern HIDDEN id GKGeneratorSystem(void) NS_RETURNS_RETAINED;
extern HIDDEN id GKGeneratorLinear(uint64_t state) NS_RETURNS_RETAINED;
extern HIDDEN id GKGeneratorTwister(uint64_t seed) NS_RETURNS_RETAINED;
extern HIDDEN id GKGeneratorARC4(const uint8_t *seed, NSInteger length) NS_RETURNS_RETAINED;
extern HIDDEN id GKGeneratorCopy(id generator) NS_RETURNS_RETAINED;
extern HIDDEN uint32_t GKGeneratorNext(id generator);
extern HIDDEN float GKGeneratorUniform(id generator);
extern HIDDEN BOOL GKGeneratorBool(id generator);
extern HIDDEN NSUInteger GKGeneratorBelow(id generator, NSUInteger bound);
extern HIDDEN uint64_t GKGeneratorLinearState(id generator);
/// Copies the 312 words of a Mersenne Twister, and returns its position in them.
extern HIDDEN NSInteger GKGeneratorTwisterState(id generator, uint64_t *words);
extern HIDDEN id _Nullable GKGeneratorTwisterFromState(const uint64_t *words, NSInteger index) NS_RETURNS_RETAINED;
extern HIDDEN void GKGeneratorARC4Mix(id generator, const uint8_t *seed, NSInteger length);
extern HIDDEN void GKGeneratorARC4Drop(id generator, NSUInteger count);
/// Copies the 256 bytes and the two positions.
extern HIDDEN void GKGeneratorARC4State(id generator, uint8_t *bytes, uint8_t *positions);
extern HIDDEN id GKGeneratorARC4FromState(const uint8_t *bytes, const uint8_t *positions) NS_RETURNS_RETAINED;
extern HIDDEN void GKShuffledOrder(NSInteger count, NSInteger *order, NSUInteger (NS_NOESCAPE ^below)(NSUInteger bound));
extern HIDDEN double GKNormal(float first, float second, float mean, float deviation);

#pragma mark Agents

/// What moves an agent. The private module's `Vehicle` has the same memory.
typedef struct {
    vector_float3 position, forward, up, acceleration;
    float speed, mass, radius, maximumSpeed, maximumAcceleration, handedness;
} GKVehicle;

typedef NS_ENUM(NSInteger, GKSteeringKind) {
    GKSteeringSeek, GKSteeringFlee, GKSteeringAvoidBarriers, GKSteeringAvoid, GKSteeringSeparate, GKSteeringAlign, GKSteeringCohere,
    GKSteeringSpeed, GKSteeringIntercept, GKSteeringFollow, GKSteeringStay, GKSteeringWander,
};

extern HIDDEN void GKVehicleReset(GKVehicle *vehicle);
extern HIDDEN void GKVehicleTurn(GKVehicle *vehicle, vector_float3 direction);
extern HIDDEN void GKVehicleMove(GKVehicle *vehicle, vector_float3 force, float seconds);
extern HIDDEN vector_float3 GKVehicleSide(const GKVehicle *vehicle);
extern HIDDEN id GKRouteCreate(const vector_float3 *points, NSInteger count, float radius, BOOL cyclical) NS_RETURNS_RETAINED;
extern HIDDEN id GKBarriersCreate(void) NS_RETURNS_RETAINED;
extern HIDDEN void GKBarriersAddSphere(id barriers, vector_float3 center, float radius);
extern HIDDEN void GKBarriersAddPolygon(id barriers, const vector_float2 *points, NSInteger count);
/// The force of any kind but wandering. `extra` is the path or the barriers.
extern HIDDEN vector_float3 GKSteer(GKSteeringKind kind, const GKVehicle *vehicle, const GKVehicle *others, NSInteger count, float first, float second,
                                    BOOL forward, id _Nullable extra);

@interface GKComponent () {
@package
    __weak GKEntity *_owner;
}
@end

@interface GKAgent () {
@package
    GKVehicle _vehicle;
}
@end

@interface GKBehavior ()
/// What the goals want of an agent, for a step of a time.
- (vector_float3)_forceOnAgent:(GKAgent *)agent seconds:(NSTimeInterval)seconds;
@end

@interface GKGoal ()
- (vector_float3)_forceOnAgent:(GKAgent *)agent seconds:(NSTimeInterval)seconds;
@end

@interface GKPath ()
- (id)_route;
@end

@interface GKPolygonObstacle ()
- (const vector_float2 *)_points;
@end

#pragma mark Graphs

extern HIDDEN NSArray *GKShortestPath(id start, id goal, NSArray *(NS_NOESCAPE ^neighbors)(id node), float (NS_NOESCAPE ^cost)(id from, id to),
                                      float (NS_NOESCAPE ^estimate)(id from, id to)) NS_RETURNS_RETAINED;
/// Moves the edges of a polygon out. The result has as many points.
extern HIDDEN void GKOutline(const vector_float2 *points, NSInteger count, float radius, vector_float2 *result);
/// Whether the line between two points goes through a polygon.
extern HIDDEN BOOL GKBlocks(const vector_float2 *points, NSInteger count, vector_float2 start, vector_float2 end);
extern HIDDEN BOOL GKContains(const vector_float2 *points, NSInteger count, vector_float2 point);
/// Calls the block with the three points of each triangle.
extern HIDDEN void GKTriangulate(vector_float2 minimum, vector_float2 maximum, const vector_float2 *points, const NSInteger *counts, NSInteger holes,
                                 void (NS_NOESCAPE ^triangle)(vector_float2 a, vector_float2 b, vector_float2 c));

@interface GKGraphNode () {
@package
    NSMutableArray<GKGraphNode *> *_connected;
    // The obstacle of a graph that the node is a corner of, and which corner.
    GKPolygonObstacle *_corner;
    NSInteger _cornerIndex;
}
- (void)_removeAllConnections;
@end

@interface GKGraph () {
@package
    NSMutableArray<GKGraphNode *> *_all;
}
@end

#pragma mark Decisions

/// A leaf is `@[action, examples]`, and a question `@[question, examples, answer, yes, no]`.
extern HIDDEN NSArray *GKLearnTree(const NSInteger *answers, const NSInteger *actions, NSInteger examples, NSInteger questions) NS_RETURNS_RETAINED;

typedef NSArray *_Nonnull (^GKMovesBlock)(id position);
typedef id _Nonnull (^GKMoveBlock)(id position, id move);
typedef NSInteger (^GKPositionBlock)(id position);
/// `outcome` is 1 if the player has won, -1 if they have lost, and 0 if it goes on.
extern HIDDEN void GKMinimax(id position, NSArray *moves, NSInteger depth, NSInteger *scores, GKMovesBlock movesIn, GKMoveBlock after,
                             GKPositionBlock isOwnTurn, GKPositionBlock score, GKPositionBlock outcome);
extern HIDDEN NSInteger GKMonteCarlo(id position, NSInteger budget, double exploration, NSInteger (^below)(NSInteger bound), GKMovesBlock movesIn,
                                     GKMoveBlock after, GKPositionBlock isOwnTurn, GKPositionBlock outcome);

#pragma mark Trees

extern HIDDEN id GKCellTreeCreate(vector_float3 minimum, vector_float3 maximum, float minimumSize) NS_RETURNS_RETAINED;
/// Adds an element, and returns the cell it is in.
extern HIDDEN id GKCellTreeAdd(id tree, id element, vector_float3 minimum, vector_float3 maximum) NS_RETURNS_RETAINED;
extern HIDDEN NSArray *GKCellTreeElements(id tree, vector_float3 minimum, vector_float3 maximum, BOOL whole) NS_RETURNS_RETAINED;
extern HIDDEN NSArray *GKCellTreeElementsAtPoint(id tree, vector_float3 point) NS_RETURNS_RETAINED;
extern HIDDEN BOOL GKCellTreeRemove(id tree, id element, id _Nullable cell);
extern HIDDEN void GKCellGetRegion(id cell, vector_float3 *minimum, vector_float3 *maximum);
extern HIDDEN id GKRectangleTreeCreate(NSInteger limit) NS_RETURNS_RETAINED;
extern HIDDEN void GKRectangleTreeAdd(id tree, id element, vector_float2 minimum, vector_float2 maximum, NSInteger split);
extern HIDDEN void GKRectangleTreeRemove(id tree, id element, vector_float2 minimum, vector_float2 maximum);
extern HIDDEN NSArray *GKRectangleTreeElements(id tree, vector_float2 minimum, vector_float2 maximum) NS_RETURNS_RETAINED;

#pragma mark Noise

extern HIDDEN id GKNoiseConstant(double value) NS_RETURNS_RETAINED;
extern HIDDEN id GKNoiseSpheres(double frequency) NS_RETURNS_RETAINED;
extern HIDDEN id GKNoiseCylinders(double frequency) NS_RETURNS_RETAINED;
extern HIDDEN id GKNoiseCheckerboard(double size) NS_RETURNS_RETAINED;
/// 0 is Perlin noise, 1 billow and 2 ridged.
extern HIDDEN id GKNoiseCoherent(NSInteger shape, double frequency, NSInteger octaves, double persistence, double lacunarity, int32_t seed) NS_RETURNS_RETAINED;
extern HIDDEN id GKNoiseVoronoi(double frequency, double displacement, BOOL distance, int32_t seed) NS_RETURNS_RETAINED;
extern HIDDEN float GKNoiseValue(id noise, double x, double y);
typedef NS_ENUM(NSInteger, GKNoiseChange) {
    GKNoiseChangeAbsolute, GKNoiseChangeClamp, GKNoiseChangePower, GKNoiseChangeInvert, GKNoiseChangeMove, GKNoiseChangeScale, GKNoiseChangeRotate,
    GKNoiseChangeAdd, GKNoiseChangeMultiply, GKNoiseChangeMinimum, GKNoiseChangeMaximum, GKNoiseChangePowerNoise,
};
extern HIDDEN id GKNoiseChanged(id noise, GKNoiseChange change, double x, double y, double z, id _Nullable other) NS_RETURNS_RETAINED;
extern HIDDEN id GKNoiseDisplaced(id noise, id x, id y, id z) NS_RETURNS_RETAINED;
extern HIDDEN id GKNoiseTurbulent(id noise, double frequency, double power, NSInteger roughness, int32_t seed) NS_RETURNS_RETAINED;
extern HIDDEN id GKNoiseCurved(id noise, const double *from, const double *to, NSInteger count) NS_RETURNS_RETAINED;
extern HIDDEN id GKNoiseTerraced(id noise, const double *peaks, NSInteger count, BOOL inverted) NS_RETURNS_RETAINED;
extern HIDDEN id GKNoiseSelected(NSArray *noises, id selection, const double *boundaries, NSInteger boundaryCount, const double *blends, NSInteger blendCount) NS_RETURNS_RETAINED;
extern HIDDEN id GKNoiseGridCreate(id _Nullable noise, vector_double2 size, vector_double2 origin, vector_int2 samples, BOOL seamless) NS_RETURNS_RETAINED;
extern HIDDEN float GKNoiseGridValue(id grid, NSInteger column, NSInteger row);
extern HIDDEN void GKNoiseGridSetValue(id grid, NSInteger column, NSInteger row, float value);
extern HIDDEN float GKNoiseGridInterpolated(id grid, vector_float2 place);

@interface GKNoiseSource ()
/// The private module's noise for this source as it is now.
- (id)_noise;
@end

@interface GKNoise ()
- (id)_noise;
@end

@interface GKNoiseMap ()
/// The colors of the noise the map was made of.
- (NSDictionary<NSNumber *, NSColor *> *)_colors;
@end

#pragma mark Images

/// The outlines of the parts of an image that are not clear, from a byte for each pixel, the lowest row first. The block gets
/// each as points in pixels.
extern HIDDEN void GKTraceOutlines(const uint8_t *mask, NSInteger width, NSInteger height, float tolerance,
                                   void (NS_NOESCAPE ^outline)(const vector_float2 *points, NSInteger count));
