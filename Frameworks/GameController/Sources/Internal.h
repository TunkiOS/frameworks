#import <GameController/GameController.h>

// What the classes share. The values of a controller's elements are in a model of the private module's; the classes refer
// to an element by its place in the model's layout.

#pragma clang diagnostic ignored "-Wunguarded-availability"
#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

#define HIDDEN __attribute__((visibility("hidden")))

/// The kinds of layout, with the numbers of the private module's.
typedef NS_ENUM(NSInteger, GCLayout) { GCLayoutGamepad, GCLayoutExtended, GCLayoutExtendedSnapshot, GCLayoutStandard, GCLayoutMicro, GCLayoutEmpty };
/// The kinds of element, and the formats of archived gamepads.
typedef NS_ENUM(NSInteger, GCElementKind) { GCElementButton, GCElementAxis, GCElementPad };
typedef NS_ENUM(NSInteger, GCArchive) { GCArchiveExtended, GCArchiveStandard, GCArchiveMicro };

/// Told of each element that has another value: its place, its value or its x and y, whether it is down, and whether that changed.
typedef void (^GCChange)(NSInteger element, float x, float y, BOOL pressed, BOOL pressChanged);

/// A model with every element at rest.
extern HIDDEN id GCModelCreate(GCLayout layout) NS_RETURNS_RETAINED;
/// Another model with the same values.
extern HIDDEN id GCModelCopy(id model) NS_RETURNS_RETAINED;
extern HIDDEN NSInteger GCModelCount(id model);
extern HIDDEN GCElementKind GCModelKind(id model, NSInteger element);
/// The place of the pad that an element belongs to, or -1.
extern HIDDEN NSInteger GCModelParent(id model, NSInteger element);
extern HIDDEN BOOL GCModelIsAnalog(id model, NSInteger element);
extern HIDDEN BOOL GCModelHasSystemGesture(id model, NSInteger element);
extern HIDDEN NSString *GCModelLabel(id model, NSInteger element) NS_RETURNS_RETAINED;
extern HIDDEN NSString *GCModelSymbol(id model, NSInteger element) NS_RETURNS_RETAINED;
/// The names of an element, its own first.
extern HIDDEN NSArray<NSString *> *GCModelNames(id model, NSInteger element) NS_RETURNS_RETAINED;
extern HIDDEN float GCModelValue(id model, NSInteger element);
/// When an element last changed, and when any did.
extern HIDDEN double GCModelTime(id model, NSInteger element);
extern HIDDEN double GCModelLastTime(id model);
extern HIDDEN void GCModelSet(id model, NSInteger element, float value, NS_NOESCAPE GCChange change);
extern HIDDEN void GCModelSetPad(id model, NSInteger element, float x, float y, NS_NOESCAPE GCChange change);
extern HIDDEN void GCModelTake(id model, id other, NS_NOESCAPE GCChange change);
/// Gives the model what a gamepad reports at a time.
extern HIDDEN void GCModelRead(id model, id reading, double time, NS_NOESCAPE GCChange change);
/// Gives a button its value, or a pad its x and y, at a time.
extern HIDDEN void GCModelPut(id model, NSInteger element, float x, float y, double time, NS_NOESCAPE GCChange change);
extern HIDDEN NSData *GCModelArchive(id model, GCArchive format) NS_RETURNS_RETAINED;
extern HIDDEN void GCModelUnarchive(id model, GCArchive format, NSData *data);
/// Reads archived data into a structure, if it is of the version asked for. No version is 0.
extern HIDDEN BOOL GCArchiveRead(NSData *data, void *structure, NSInteger size, NSInteger version);

/// Opens the platform library and begins to report its gamepads, on the main queue, or does nothing if it has none.
extern HIDDEN void GCGamepadsStart(void (^connected)(uint64_t identifier, NSString *name, NSString *category, BOOL connected),
                                   void (^changed)(uint64_t identifier, id reading));
/// Lets the platform report what is new, if this is the main thread.
extern HIDDEN void GCGamepadsUpdate(void);

@interface GCControllerElement () {
    @package
    id _model;
    NSInteger _index;
    __weak GCPhysicalInputProfile *_profile;
}
- (void)setModel:(id)model index:(NSInteger)index collection:(GCControllerElement *)collection profile:(GCPhysicalInputProfile *)profile;
/// The queue its handlers run on.
- (dispatch_queue_t)queue;
/// Whether a program may set its values: they are set by the device for a controller that is connected.
- (BOOL)isSettable;
/// This element, or the one of the same pad that has the place.
- (GCControllerElement *)elementAt:(NSInteger)index;
/// Runs the handlers for a change, later and in order.
- (void)reportX:(float)x y:(float)y pressed:(BOOL)pressed pressChanged:(BOOL)pressChanged;
@end

@interface GCControllerDirectionPad () {
    @package
    NSArray<GCControllerElement *> *_parts;
}
@end

@interface GCPhysicalInputProfile () {
    @package
    id _model;
    /// Every element, by its place in the model.
    NSArray<GCControllerElement *> *_list;
    BOOL _isLive;
}
@property (readwrite, nonatomic, weak) id<GCDevice> device;
/// The layout of a new profile of this class.
+ (GCLayout)layout;
- (instancetype)initWithModel:(id)model device:(id<GCDevice>)device;
/// The handler that the subclass declares, as a block that takes the profile and the element.
- (void (^)(id profile, GCControllerElement *element))changeHandler;
/// Changes the model with a block, runs the handlers and returns the elements that changed.
- (NSArray<GCControllerElement *> *)change:(NS_NOESCAPE void (^)(id model, GCChange change))body;
@end

@interface GCControllerInputState () {
    @package
    id _model;
    __weak id<GCDevice> _device;
    NSArray *_list;
    GCPhysicalInputElementCollection *_elements, *_buttons, *_dpads, *_none;
}
- (instancetype)initWithModel:(id)model device:(id<GCDevice>)device;
@end
@interface GCControllerLiveInput ()
/// Runs the handlers for the elements that changed, by the places of those that contain them, and queues the state.
- (void)changed:(NSIndexSet *)places;
@end

@interface GCPhysicalInputElementCollection ()
- (instancetype)initWithElements:(NSArray *)elements;
@end

@interface GCMotion () {
    @package
    __weak GCController *_controller;
}
@end

@interface GCController () {
    @package
    uint64_t _identifier;
}
- (instancetype)initWithProfile:(GCPhysicalInputProfile *)profile name:(NSString *)name category:(NSString *)category snapshot:(BOOL)snapshot;
/// Changes the values of a connected controller with a block, tells the program, and returns whether anything changed.
- (BOOL)change:(NS_NOESCAPE void (^)(id model, GCChange change))body;
/// Connects the controller, or disconnects it, on the main thread.
- (void)join;
- (void)leave;
@end
