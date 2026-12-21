#ifndef MOBILEDEVICE_AFC_H
#define MOBILEDEVICE_AFC_H

#include <CoreFoundation/CoreFoundation.h>

CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/** A connection to a device's file service, made over a socket descriptor. */
typedef const struct __AFCConnection *AFCConnectionRef;

/** A request to the file service, and later its result. */
typedef const struct __AFCOperation *AFCOperationRef;

/** A file that is open on the device. */
typedef const struct __AFCFileDescriptor *AFCFileDescriptorRef;

/** Called on the scheduled run loop when an operation has finished. The code is 1. */
typedef void (*AFCConnectionCallback)(AFCConnectionRef connection, int code, AFCOperationRef operation);

/**
 * Makes a connection over a descriptor, such as the one of
 * AMDServiceConnectionGetSocket. The callback may be null. The context is
 * kept and unused. The caller releases the connection.
 */
CF_EXPORT AFCConnectionRef _Nullable AFCConnectionCreate(CFAllocatorRef _Nullable allocator, int socket, int flags,
                                                         AFCConnectionCallback _Nullable callback, void *_Nullable context);

/** Whether the connection can still be used. */
CF_EXPORT int AFCConnectionIsValid(AFCConnectionRef connection);

/** Makes the connection unusable. */
CF_EXPORT void AFCConnectionInvalidate(AFCConnectionRef connection);

/** The I/O timeout, in seconds; zero unless set (it is not used). */
CF_EXPORT long AFCConnectionGetIOTimeout(AFCConnectionRef connection);

/** The file system's block size on the device: 4096. */
CF_EXPORT long AFCConnectionGetFSBlockSize(AFCConnectionRef connection);

/** Replaces the callback and context; ignored, as the ones given at creation are used. */
CF_EXPORT void AFCConnectionSetCallBack(AFCConnectionRef connection, AFCConnectionCallback _Nullable callback, void *_Nullable context);

/** Accepted and ignored; the secure layer is below the descriptor. */
CF_EXPORT void AFCConnectionSetSecureContext(AFCConnectionRef connection, void *_Nullable context);

/** Accepted and ignored. */
CF_EXPORT void AFCConnectionSetDisposeSecureContextOnInvalidate(AFCConnectionRef connection, int dispose);

/** Reports finished operations to the callback on a run loop. */
CF_EXPORT void AFCConnectionScheduleWithRunLoop(AFCConnectionRef connection, CFRunLoopRef runLoop, CFStringRef mode);

/** Stops reporting on the run loop. */
CF_EXPORT void AFCConnectionUnscheduleFromRunLoop(AFCConnectionRef connection, CFRunLoopRef runLoop, CFStringRef mode);

/** Queues the operation to be carried out; the callback hears when it is done. */
CF_EXPORT int AFCConnectionSubmitOperation(AFCConnectionRef connection, AFCOperationRef operation);

/** Carries the operation out on the calling thread and waits. The timeout is not used. */
CF_EXPORT int AFCConnectionProcessOperation(AFCConnectionRef connection, AFCOperationRef operation, double timeout);

/** The operation's context. */
CF_EXPORT void *_Nullable AFCOperationGetContext(AFCOperationRef operation);

/** Sets the operation's context. */
CF_EXPORT void AFCOperationSetContext(AFCOperationRef operation, void *_Nullable context);

/** Zero when the operation succeeded; an AFC error number otherwise, and a pending error until it has been carried out. */
CF_EXPORT uint32_t AFCOperationGetResultStatus(AFCOperationRef operation);

/** The operation's result, owned by the operation: a dictionary, an array, data or a file descriptor; null if it has none. */
CF_EXPORT CFTypeRef _Nullable AFCOperationGetResultObject(AFCOperationRef operation);

/** Information about the device's file system, as a dictionary of strings. */
CF_EXPORT AFCOperationRef _Nullable AFCOperationCreateGetDeviceInfo(CFAllocatorRef _Nullable allocator, void *_Nullable context);

/** Information about a file, as a dictionary of strings. */
CF_EXPORT AFCOperationRef _Nullable AFCOperationCreateGetFileInfo(CFAllocatorRef _Nullable allocator, CFStringRef path, void *_Nullable context);

/** The names in a directory, as an array of strings. */
CF_EXPORT AFCOperationRef _Nullable AFCOperationCreateReadDirectory(CFAllocatorRef _Nullable allocator, CFStringRef path, void *_Nullable context);

/** Makes a directory. */
CF_EXPORT AFCOperationRef _Nullable AFCOperationCreateMakeDirectory(CFAllocatorRef _Nullable allocator, CFStringRef path, void *_Nullable context);

/** Removes a file or an empty directory. */
CF_EXPORT AFCOperationRef _Nullable AFCOperationCreateRemovePath(CFAllocatorRef _Nullable allocator, CFStringRef path, void *_Nullable context);

/** Removes a directory and everything in it. */
CF_EXPORT AFCOperationRef _Nullable AFCOperationCreateRemovePathAndContents(CFAllocatorRef _Nullable allocator, CFStringRef path, void *_Nullable context);

/** Renames a file or directory. */
CF_EXPORT AFCOperationRef _Nullable AFCOperationCreateRenamePath(CFAllocatorRef _Nullable allocator, CFStringRef from, CFStringRef to, void *_Nullable context);

/** Opens a file; the mode is 1 to read and 2 to write. The result object is an AFCFileDescriptorRef. */
CF_EXPORT AFCOperationRef _Nullable AFCOperationCreateOpenFile(CFAllocatorRef _Nullable allocator, CFStringRef path, long mode, void *_Nullable context);

/** The type of the file descriptor objects. */
CF_EXPORT CFTypeID AFCFileDescriptorGetTypeID(void);

/** Locks (true) or unlocks a file. */
CF_EXPORT AFCOperationRef _Nullable AFCFileDescriptorCreateLockOperation(AFCFileDescriptorRef file, long lock, void *_Nullable context);

/** Closes a file. */
CF_EXPORT AFCOperationRef _Nullable AFCFileDescriptorCreateCloseOperation(AFCFileDescriptorRef file, void *_Nullable context);

/**
 * Reads up to length bytes at the file's position. The result object is the
 * bytes as CFData, which are also copied to the buffer when there is one. The
 * deallocator is ignored.
 */
CF_EXPORT AFCOperationRef _Nullable AFCFileDescriptorCreateReadOperation(AFCFileDescriptorRef file, void *_Nullable buffer,
                                                                         void *_Nullable deallocator, long length, void *_Nullable context);

/** Writes the data at the file's position. */
CF_EXPORT AFCOperationRef _Nullable AFCFileDescriptorCreateWriteOperation(AFCFileDescriptorRef file, CFDataRef _Nullable data, void *_Nullable context);

/** Moves the file's position: whence 0 is from the start, 1 from the current position, 2 from the end. */
CF_EXPORT AFCOperationRef _Nullable AFCFileDescriptorCreateSetPositionOperation(AFCFileDescriptorRef file, long whence, long offset, void *_Nullable context);

/** Sets the size of a file. */
CF_EXPORT AFCOperationRef _Nullable AFCFileDescriptorCreateSetSizeOperation(AFCFileDescriptorRef file, long size, void *_Nullable context);

CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED

#endif
