#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreAudioTypes/CoreAudioTypes.h>

/// The number of a frame in a file or a stream.
typedef int64_t AVAudioFramePosition;
/// How many frames.
typedef uint32_t AVAudioFrameCount;
/// How many packets.
typedef uint32_t AVAudioPacketCount;
/// How many channels.
typedef uint32_t AVAudioChannelCount;
/// Called when a node is done with something.
typedef void (^AVAudioNodeCompletionHandler)(void);
/// The number of an input or output of a node.
typedef NSUInteger AVAudioNodeBus;
/// A time in beats.
typedef double AVMusicTimeStamp;

#ifdef __cplusplus
extern "C" {
#endif

/// A place, in meters.
struct AVAudio3DPoint {
    /// To the right.
    float x;
    /// Up.
    float y;
    /// To the back.
    float z;
};
typedef struct AVAudio3DPoint AVAudio3DPoint;
/// A direction.
typedef struct AVAudio3DPoint AVAudio3DVector;

/// Where somebody looks, as directions.
struct AVAudio3DVectorOrientation {
    /// What is ahead.
    AVAudio3DVector forward;
    /// What is above.
    AVAudio3DVector up;
};
typedef struct AVAudio3DVectorOrientation AVAudio3DVectorOrientation;

/// Where somebody looks, as angles in degrees.
struct AVAudio3DAngularOrientation {
    /// To the side, where positive is to the right.
    float yaw;
    /// Up or down, where positive is up.
    float pitch;
    /// With the head to a shoulder, where positive is to the right.
    float roll;
};
typedef struct AVAudio3DAngularOrientation AVAudio3DAngularOrientation;

/// Makes a place out of its coordinates.
NS_INLINE AVAudio3DPoint AVAudioMake3DPoint(float x, float y, float z) { return (AVAudio3DPoint){x, y, z}; }
/// Makes a direction out of its parts.
NS_INLINE AVAudio3DVector AVAudioMake3DVector(float x, float y, float z) { return (AVAudio3DVector){x, y, z}; }
/// Makes an orientation out of the directions ahead and up.
NS_INLINE AVAudio3DVectorOrientation AVAudioMake3DVectorOrientation(AVAudio3DVector forward, AVAudio3DVector up) {
    return (AVAudio3DVectorOrientation){forward, up};
}
/// Makes an orientation out of angles in degrees.
NS_INLINE AVAudio3DAngularOrientation AVAudioMake3DAngularOrientation(float yaw, float pitch, float roll) {
    return (AVAudio3DAngularOrientation){yaw, pitch, roll};
}

#ifdef __cplusplus
}
#endif
