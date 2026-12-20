#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// A queue of pictures from a producer that supplies buffers of pixels in
/// memory. The latest picture inserted is the one shown.
typedef struct __CAImageQueue *CAImageQueueRef;

/// The pixel formats a buffer may be registered in.
typedef NS_ENUM(uint32_t, CAImageQueueFormat) {
    /// Alpha, red, green, blue.
    CAImageQueueFormatARGB = 0,
    /// Blue, green, red, alpha.
    CAImageQueueFormatBGRA = 1,
};

/// Called when an inserted picture has been copied and its buffer may be reused: the kind of picture, its buffer id and the producer's context.
typedef void (*CAImageQueueReleaseCallback)(uint32_t type, uint64_t id, void *_Nullable context);

/// Makes a queue that holds `capacity` pictures not yet collected, or 3 for 0. The caller owns it and gives it up with CFRelease.
CG_EXTERN CAImageQueueRef _Nullable CAImageQueueCreate(uint32_t width, uint32_t height, uint32_t capacity);
/// The type id of image queues.
CG_EXTERN CFTypeID CAImageQueueGetTypeID(void);
/// Registers a buffer of pixels, which stays the producer's; its id, or 0 when it is no good.
CG_EXTERN uint64_t CAImageQueueRegisterBuffer(CAImageQueueRef _Nullable queue, void *_Nullable bytes, size_t stride, size_t width, size_t height, uint32_t format);
/// Forgets a buffer.
CG_EXTERN void CAImageQueueDeleteBuffer(CAImageQueueRef _Nullable queue, uint64_t id);
/// Shows what a registered buffer holds now (type 3 is a registered buffer). False when the queue is full.
CG_EXTERN bool CAImageQueueInsertImage(CAImageQueueRef _Nullable queue, CFTimeInterval time, uint32_t type, uint64_t id, uint32_t flags, CAImageQueueReleaseCallback _Nullable release, void *_Nullable context);
/// Calls the release callbacks of the pictures that were copied; how many.
CG_EXTERN uint32_t CAImageQueueCollect(CAImageQueueRef _Nullable queue);
/// Shows nothing and collects every picture.
CG_EXTERN void CAImageQueueFlush(CAImageQueueRef _Nullable queue);
/// The displays showing the queue; none.
CG_EXTERN uint32_t CAImageQueueGetDisplayMask(CAImageQueueRef _Nullable queue);
/// Sets flags; accepted and not used.
CG_EXTERN void CAImageQueueSetFlags(CAImageQueueRef _Nullable queue, uint32_t mask, uint32_t flags);
/// Sets the owner; accepted and not used.
CG_EXTERN void CAImageQueueSetOwner(CAImageQueueRef _Nullable queue, void *_Nullable owner);
/// Sets the size; accepted and not used.
CG_EXTERN void CAImageQueueSetSize(CAImageQueueRef _Nullable queue, uint32_t width, uint32_t height);

NS_ASSUME_NONNULL_END
