#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Availability.h>
#import <OpenGLES/OpenGLESAvailability.h>

#define EAGL_MAJOR_VERSION 1
#define EAGL_MINOR_VERSION 0

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) EAGLRenderingAPI : NSUInteger;
typedef enum EAGLRenderingAPI EAGLRenderingAPI;

/// A version of OpenGL ES.
enum EAGLRenderingAPI : NSUInteger {
    /// OpenGL ES 1.1.
    kEAGLRenderingAPIOpenGLES1 = 1,
    /// OpenGL ES 2.0.
    kEAGLRenderingAPIOpenGLES2 = 2,
    /// OpenGL ES 3.0.
    kEAGLRenderingAPIOpenGLES3 = 3
};
/// Gives the version of EAGL, which is 1.0.
__attribute__((visibility("default"))) extern void EAGLGetVersion(unsigned int * _Nonnull major, unsigned int * _Nonnull minor) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));

/// Contexts that have the same textures, buffers and other objects.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0))
@interface EAGLSharegroup : NSObject {
@package
    struct _EAGLSharegroupPrivate *_private;
}
/// A name for people who look for a fault.
@property (copy, nonatomic, nullable) NSString *debugLabel API_AVAILABLE(ios(6.0));
@end

/// A state of OpenGL ES that a thread's calls change and draw with. It needs an implementation of EGL on the system, and none can be
/// made without.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0))
@interface EAGLContext : NSObject {
@public
    struct _EAGLContextPrivate *_private;
}
/// Not for use: a context needs a version.
- (nullable instancetype)init __attribute__((unavailable));
/// Makes a context with objects of its own, or nil if there is no such version here.
- (nullable instancetype)initWithAPI:(EAGLRenderingAPI)api;
/// Makes a context that has the objects of a group.
- (nullable instancetype)initWithAPI:(EAGLRenderingAPI)api sharegroup:(nonnull EAGLSharegroup *)sharegroup __attribute__((objc_designated_initializer));
/// Makes a context the one that the calling thread draws with, or none. It is retained meanwhile.
+ (BOOL)setCurrentContext:(nullable EAGLContext *)context;
/// The context that the calling thread draws with.
+ (nullable EAGLContext *)currentContext;
/// The version it was made for.
@property (readonly) EAGLRenderingAPI API;
/// The group whose objects it has.
@property (readonly, nonnull) EAGLSharegroup *sharegroup;
/// A name for people who look for a fault.
@property (copy, nonatomic, nullable) NSString *debugLabel API_AVAILABLE(ios(6.0));
/// Whether some of the work may be done on another thread. It is kept, and nothing depends on it.
@property (getter=isMultiThreaded, nonatomic) BOOL multiThreaded API_AVAILABLE(ios(7.1));
@end

#ifdef __cplusplus
}
#endif
