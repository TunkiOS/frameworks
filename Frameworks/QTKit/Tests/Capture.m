// Checks the capture classes as a program sees them, without opening a device. With
// COMPARE_SYSTEM it runs against the system's QTKit, to see what that one still has.
#import <AVFoundation/AVFoundation.h>
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>
#import <objc/runtime.h>

static int failures;
#define CHECK(condition) do { if (!(condition)) { failures++; fprintf(stderr, "%s:%d: %s\n", __FILE__, __LINE__, #condition); } } while (0)

/// The classes with what they inherit from, and every method the headers declare for them.
static struct { NSString *name, *parent, *classMethods, *methods; } const declared[] = {
    {@"QTCaptureAudioPreviewOutput", @"QTCaptureOutput",
     @"",
     @"outputDeviceUniqueID setOutputDeviceUniqueID: volume setVolume:"},
    {@"QTCaptureConnection", @"NSObject",
     @"",
     @"owner mediaType formatDescription isEnabled setEnabled: connectionAttributes setConnectionAttributes: "
     "attributeIsReadOnly: attributeForKey: setAttribute:forKey:"},
    {@"QTCaptureDecompressedAudioOutput", @"QTCaptureOutput",
     @"",
     @"delegate setDelegate: outputAudioSampleBuffer:fromConnection:"},
    {@"QTCaptureDecompressedVideoOutput", @"QTCaptureOutput",
     @"",
     @"pixelBufferAttributes setPixelBufferAttributes: minimumVideoFrameInterval setMinimumVideoFrameInterval: "
     "automaticallyDropsLateVideoFrames setAutomaticallyDropsLateVideoFrames: delegate setDelegate: "
     "outputVideoFrame:withSampleBuffer:fromConnection:"},
    {@"QTCaptureDevice", @"NSObject",
     @"inputDevices inputDevicesWithMediaType: defaultInputDeviceWithMediaType: deviceWithUniqueID:",
     @"uniqueID modelUniqueID localizedDisplayName formatDescriptions hasMediaType: deviceAttributes "
     "setDeviceAttributes: attributeIsReadOnly: attributeForKey: setAttribute:forKey: isConnected "
     "isInUseByAnotherApplication isOpen open: close"},
    {@"QTCaptureDeviceInput", @"QTCaptureInput",
     @"deviceInputWithDevice:",
     @"initWithDevice: device"},
    {@"QTCaptureFileOutput", @"QTCaptureOutput",
     @"",
     @"outputFileURL recordToOutputFileURL: recordToOutputFileURL:bufferDestination: isRecordingPaused pauseRecording "
     "resumeRecording compressionOptionsForConnection: setCompressionOptions:forConnection: maximumVideoSize "
     "setMaximumVideoSize: minimumVideoFrameInterval setMinimumVideoFrameInterval: recordedDuration recordedFileSize "
     "maximumRecordedDuration setMaximumRecordedDuration: maximumRecordedFileSize setMaximumRecordedFileSize: "
     "delegate setDelegate:"},
    {@"QTCaptureInput", @"NSObject",
     @"",
     @"connections"},
    {@"QTCaptureLayer", @"CALayer",
     @"layerWithSession:",
     @"initWithSession: setSession: session"},
    {@"QTCaptureMovieFileOutput", @"QTCaptureFileOutput",
     @"",
     @""},
    {@"QTCaptureOutput", @"NSObject",
     @"",
     @"connections"},
    {@"QTCaptureSession", @"NSObject",
     @"",
     @"inputs addInput:error: removeInput: outputs addOutput:error: removeOutput: isRunning startRunning stopRunning"},
    {@"QTCaptureVideoPreviewOutput", @"QTCaptureOutput",
     @"",
     @"pixelBufferAttributes setPixelBufferAttributes: delegate setDelegate: "
     "outputVideoFrame:withSampleBuffer:fromConnection:"},
    {@"QTCaptureView", @"NSView",
     @"",
     @"captureSession setCaptureSession: availableVideoPreviewConnections videoPreviewConnection "
     "setVideoPreviewConnection: fillColor setFillColor: preservesAspectRatio setPreservesAspectRatio: previewBounds "
     "delegate setDelegate:"},
};

static void checkDeclarations(void) {
    for (size_t index = 0; index < sizeof declared / sizeof *declared; index++) {
        Class class = NSClassFromString(declared[index].name);
        CHECK([NSStringFromClass([class superclass]) isEqual:declared[index].parent]);
#ifndef COMPARE_SYSTEM
        for (NSString *name in [declared[index].classMethods componentsSeparatedByString:@" "])
            if (name.length > 0 && ![class respondsToSelector:NSSelectorFromString(name)]) {
                failures++;
                fprintf(stderr, "+[%s %s] is missing\n", declared[index].name.UTF8String, name.UTF8String);
            }
        for (NSString *name in [declared[index].methods componentsSeparatedByString:@" "])
            if (name.length > 0 && ![class instancesRespondToSelector:NSSelectorFromString(name)]) {
                failures++;
                fprintf(stderr, "-[%s %s] is missing\n", declared[index].name.UTF8String, name.UTF8String);
            }
#endif
    }
    CHECK([QTCaptureDevice conformsToProtocol:@protocol(NSCoding)]);
}

static void checkConstants(void) {
    CHECK([QTCaptureDeviceSuspendedAttribute isEqual:@"suspended"] && [QTCaptureDeviceLinkedDevicesAttribute isEqual:@"linkedDevices"]);
    CHECK([QTCaptureDeviceAvailableInputSourcesAttribute isEqual:@"availableInputSources"]);
    CHECK([QTCaptureDeviceInputSourceIdentifierAttribute isEqual:@"inputSourceIdentifier"]);
    CHECK([QTCaptureConnectionAudioAveragePowerLevelsAttribute isEqual:@"audioAveragePowerLevels"]);
    CHECK([QTCaptureConnectionAudioPeakHoldLevelsAttribute isEqual:@"audioPeakHoldLevels"]);
    CHECK([QTCaptureConnectionAudioMasterVolumeAttribute isEqual:@"audioMasterVolume"]);
    CHECK([QTCaptureConnectionAudioVolumesAttribute isEqual:@"audioVolumes"]);
    CHECK([QTCaptureConnectionEnabledAudioChannelsAttribute isEqual:@"enabledAudioChannels"]);
}

static void checkLists(void) {
    AVAuthorizationStatus camera = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    CHECK([[QTCaptureDevice inputDevices] isKindOfClass:[NSArray class]]);
    CHECK([[QTCaptureDevice inputDevicesWithMediaType:@"none"] isEqual:@[]]);
    CHECK([QTCaptureDevice defaultInputDeviceWithMediaType:@"none"] == nil && [QTCaptureDevice deviceWithUniqueID:@"none"] == nil);
#ifdef COMPARE_SYSTEM
    // On macOS 27 the system's framework has its classes and hardly a method of theirs: there are no
    // devices, whatever is connected, and no capture object but the view can be made.
    CHECK([QTCaptureDevice inputDevices].count == 0 && [QTCaptureDevice defaultInputDeviceWithMediaType:QTMediaTypeSound] == nil);
    for (NSString *name in @[@"QTCaptureSession", @"QTCaptureMovieFileOutput", @"QTCaptureDecompressedVideoOutput", @"QTCaptureVideoPreviewOutput",
                             @"QTCaptureDecompressedAudioOutput", @"QTCaptureAudioPreviewOutput"])
        CHECK([NSClassFromString(name) new] == nil);
    QTCaptureView *view = [[QTCaptureView alloc] initWithFrame:NSMakeRect(0, 0, 10, 10)];
    CHECK(view != nil && view.fillColor == nil && !view.preservesAspectRatio && view.captureSession == nil);
#else
    for (QTCaptureDevice *device in [QTCaptureDevice inputDevices]) {
        CHECK(device.uniqueID.length > 0 && device.modelUniqueID != nil && device.localizedDisplayName.length > 0 && device.isConnected && !device.isOpen);
        CHECK([QTCaptureDevice deviceWithUniqueID:device.uniqueID] == device && device.formatDescriptions.count > 0);
        CHECK([device hasMediaType:QTMediaTypeVideo] || [device hasMediaType:QTMediaTypeSound] || [device hasMediaType:QTMediaTypeMuxed]);
        CHECK([device valueForKey:QTCaptureDeviceLinkedDevicesAttribute] != nil && [device attributeIsReadOnly:QTCaptureDeviceLinkedDevicesAttribute]);
    }
    // Nothing connected gives nothing, and says nothing against it.
    QTCaptureSession *session = [QTCaptureSession new];
    QTCaptureMovieFileOutput *output = [QTCaptureMovieFileOutput new];
    NSError *error = nil;
    CHECK([session addOutput:output error:&error] && error == nil && output.connections.count == 0 && [session.outputs isEqual:@[output]]);
    CHECK(![session addOutput:output error:&error] && error.code == QTErrorIncompatibleOutput && [error.domain isEqual:QTKitErrorDomain]);
    CHECK(![session addOutput:[QTCaptureOutput new] error:NULL] && ![session addInput:[QTCaptureInput new] error:NULL]);
    CHECK([QTCaptureInput new].connections.count == 0 && [QTCaptureOutput new].connections.count == 0);
    [session startRunning];
    CHECK(session.isRunning);
    [session stopRunning];
    [session removeOutput:output];
    CHECK(!session.isRunning && session.outputs.count == 0);
    QTCaptureLayer *layer = [QTCaptureLayer layerWithSession:session];
    CHECK([layer isKindOfClass:[QTCaptureLayer class]] && layer.session == session && [[QTCaptureLayer layer] session] == nil);
    // An object that isn't a device answers without one.
    QTCaptureDevice *none = [QTCaptureDevice new];
    CHECK(none.uniqueID == nil && ![none open:&error] && error.code == QTErrorDeviceNotConnected);
#endif
    CHECK([AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo] == camera);
}

int main(void) {
    @autoreleasepool {
        checkDeclarations();
        checkConstants();
        checkLists();
    }
    if (failures == 0) puts("QTKit capture: all checks passed");
    return failures == 0 ? 0 : 1;
}
