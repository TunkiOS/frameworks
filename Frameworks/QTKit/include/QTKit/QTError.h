#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// The domain of the errors below.
QTKIT_EXTERN NSString * const QTKitErrorDomain;
/// User info: the capture input an error is about.
QTKIT_EXTERN NSString * const QTErrorCaptureInputKey;
/// User info: the capture output an error is about.
QTKIT_EXTERN NSString * const QTErrorCaptureOutputKey;
/// User info: the capture device an error is about.
QTKIT_EXTERN NSString * const QTErrorDeviceKey;
/// User info: the device that keeps another from being used.
QTKIT_EXTERN NSString * const QTErrorExcludingDeviceKey;
/// User info: the time at which an error happened.
QTKIT_EXTERN NSString * const QTErrorTimeKey;
/// User info: the size a file had reached.
QTKIT_EXTERN NSString * const QTErrorFileSizeKey;
/// User info: whether a recording can still be used. The misspelled name is the older one.
QTKIT_EXTERN NSString * const QTErrorRecordingSuccesfullyFinishedKey;
/// User info: whether a recording can still be used.
QTKIT_EXTERN NSString * const QTErrorRecordingSuccessfullyFinishedKey;

/// Error codes. Those from 1200 to 1299 end a recording.
enum {
    /// An error with no code of its own.
    QTErrorUnknown = -1,
    /// The input does not work with the session.
    QTErrorIncompatibleInput = 1002,
    /// The output does not work with the session.
    QTErrorIncompatibleOutput = 1003,
    /// The session's inputs and outputs do not work together.
    QTErrorInvalidInputsOrOutputs = 1100,
    /// Another session has the device open.
    QTErrorDeviceAlreadyUsedbyAnotherSession = 1101,
    /// The recording ended with nothing in it.
    QTErrorNoDataCaptured = 1200,
    /// The recording ended because the session was changed.
    QTErrorSessionConfigurationChanged = 1201,
    /// The recording ended because the disk was full.
    QTErrorDiskFull = 1202,
    /// The recording ended because the device was disconnected.
    QTErrorDeviceWasDisconnected = 1203,
    /// The recording ended because the format of its source changed.
    QTErrorMediaChanged = 1204,
    /// The recording reached its longest duration.
    QTErrorMaximumDurationReached = 1205,
    /// The recording reached its largest size.
    QTErrorMaximumFileSizeReached = 1206,
    /// The recording ended because its source had a gap.
    QTErrorMediaDiscontinuity = 1207,
    /// The recording reached the most samples its file can hold.
    QTErrorMaximumNumberOfSamplesForFileFormatReached = 1208,
    /// The device is not connected.
    QTErrorDeviceNotConnected = 1300,
    /// Another program is using the device.
    QTErrorDeviceInUseByAnotherApplication = 1301,
    /// The device cannot be used together with one that is open.
    QTErrorDeviceExcludedByAnotherDevice = 1302,
    /// Movies cannot be exported to that type of file.
    QTErrorInvalidDestinationFileTypeForExport = 1501,
    /// Movies of that type cannot be exported.
    QTErrorInvalidSourceFileTypeForExport = 1502,
    /// The export failed.
    QTErrorExportExecutionFailed = 1503,
    /// There is not enough room for the exported file.
    QTErrorExportInsufficientSpaceOnDevice = 1504,
    /// The file to export, or the folder to export to, does not exist.
    QTErrorExportNoSuchDirectoryOrFile = 1505,
    /// Reading or writing failed during the export.
    QTErrorExportIOError = 1506,
};

NS_ASSUME_NONNULL_END
