// The pointers that stand for callback functions. On the machines this runs on such a pointer is the function
// itself: making one gives the function back, letting go of one does nothing, and invoking one calls it.

// MARK: - CollectionException

/// The pointer for a function that is told of a collection's errors: the function itself.
@_cdecl("NewCollectionExceptionUPP")
public func newCollectionException(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that is told of a collection's errors, which keeps nothing.
@_cdecl("DisposeCollectionExceptionUPP")
public func disposeCollectionException(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that is told of a collection's errors, through its pointer.
@_cdecl("InvokeCollectionExceptionUPP")
public func invokeCollectionException(_ c: UnsafeMutableRawPointer?, _ status: Int16, _ pointer: UnsafeRawPointer?) -> Int16 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?, Int16) -> Int16).self)(c, status)
}

// MARK: - CollectionFlatten

/// The pointer for a function that moves the bytes of a flattened collection: the function itself.
@_cdecl("NewCollectionFlattenUPP")
public func newCollectionFlatten(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that moves the bytes of a flattened collection, which keeps nothing.
@_cdecl("DisposeCollectionFlattenUPP")
public func disposeCollectionFlatten(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that moves the bytes of a flattened collection, through its pointer.
@_cdecl("InvokeCollectionFlattenUPP")
public func invokeCollectionFlatten(_ size: Int32, _ data: UnsafeMutableRawPointer?, _ refCon: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> Int16 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (Int32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int16).self)(size, data, refCon)
}

// MARK: - ComponentMPWorkFunction

/// The pointer for a function that does a component's work in another task: the function itself.
@_cdecl("NewComponentMPWorkFunctionUPP")
public func newComponentMPWorkFunction(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that does a component's work in another task, which keeps nothing.
@_cdecl("DisposeComponentMPWorkFunctionUPP")
public func disposeComponentMPWorkFunction(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that does a component's work in another task, through its pointer.
@_cdecl("InvokeComponentMPWorkFunctionUPP")
public func invokeComponentMPWorkFunction(_ globalRefCon: UnsafeMutableRawPointer?, _ header: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> Int32 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int32).self)(globalRefCon, header)
}

// MARK: - ComponentRoutine

/// The pointer for a function that is a component's dispatcher: the function itself.
@_cdecl("NewComponentRoutineUPP")
public func newComponentRoutine(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that is a component's dispatcher, which keeps nothing.
@_cdecl("DisposeComponentRoutineUPP")
public func disposeComponentRoutine(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that is a component's dispatcher, through its pointer.
@_cdecl("InvokeComponentRoutineUPP")
public func invokeComponentRoutine(_ cp: UnsafeMutableRawPointer?, _ componentStorage: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> Int32 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int32).self)(cp, componentStorage)
}

// MARK: - DebugAssertOutputHandler

/// The pointer for a function that shows failed assertions: the function itself.
@_cdecl("NewDebugAssertOutputHandlerUPP")
public func newDebugAssertOutputHandler(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that shows failed assertions, which keeps nothing.
@_cdecl("DisposeDebugAssertOutputHandlerUPP")
public func disposeDebugAssertOutputHandler(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that shows failed assertions, through its pointer.
@_cdecl("InvokeDebugAssertOutputHandlerUPP")
public func invokeDebugAssertOutputHandler(_ componentSignature: UInt32, _ options: UInt32, _ assertionString: UnsafeRawPointer?, _ exceptionLabelString: UnsafeRawPointer?, _ errorString: UnsafeRawPointer?, _ fileName: UnsafeRawPointer?, _ lineNumber: Int, _ value: UnsafeMutableRawPointer?, _ outputMsg: UnsafeRawPointer?, _ pointer: UnsafeRawPointer?) {
    guard let pointer else { return }
    unsafeBitCast(pointer, to: (@convention(c) (UInt32, UInt32, UnsafeRawPointer?, UnsafeRawPointer?, UnsafeRawPointer?, UnsafeRawPointer?, Int, UnsafeMutableRawPointer?, UnsafeRawPointer?) -> Void).self)(componentSignature, options, assertionString, exceptionLabelString, errorString, fileName, lineNumber, value, outputMsg)
}

// MARK: - DebugComponentCallback

/// The pointer for a function that reads or changes a debugging option: the function itself.
@_cdecl("NewDebugComponentCallbackUPP")
public func newDebugComponentCallback(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that reads or changes a debugging option, which keeps nothing.
@_cdecl("DisposeDebugComponentCallbackUPP")
public func disposeDebugComponentCallback(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that reads or changes a debugging option, through its pointer.
@_cdecl("InvokeDebugComponentCallbackUPP")
public func invokeDebugComponentCallback(_ optionSelectorNum: Int32, _ command: UInt32, _ optionSetting: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) {
    guard let pointer else { return }
    unsafeBitCast(pointer, to: (@convention(c) (Int32, UInt32, UnsafeMutableRawPointer?) -> Void).self)(optionSelectorNum, command, optionSetting)
}

// MARK: - DebuggerDisposeThread

/// The pointer for a function that tells a debugger that a thread ended: the function itself.
@_cdecl("NewDebuggerDisposeThreadUPP")
public func newDebuggerDisposeThread(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that tells a debugger that a thread ended, which keeps nothing.
@_cdecl("DisposeDebuggerDisposeThreadUPP")
public func disposeDebuggerDisposeThread(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that tells a debugger that a thread ended, through its pointer.
@_cdecl("InvokeDebuggerDisposeThreadUPP")
public func invokeDebuggerDisposeThread(_ threadDeleted: UInt, _ pointer: UnsafeRawPointer?) {
    guard let pointer else { return }
    unsafeBitCast(pointer, to: (@convention(c) (UInt) -> Void).self)(threadDeleted)
}

// MARK: - DebuggerNewThread

/// The pointer for a function that tells a debugger of a new thread: the function itself.
@_cdecl("NewDebuggerNewThreadUPP")
public func newDebuggerNewThread(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that tells a debugger of a new thread, which keeps nothing.
@_cdecl("DisposeDebuggerNewThreadUPP")
public func disposeDebuggerNewThread(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that tells a debugger of a new thread, through its pointer.
@_cdecl("InvokeDebuggerNewThreadUPP")
public func invokeDebuggerNewThread(_ threadCreated: UInt, _ pointer: UnsafeRawPointer?) {
    guard let pointer else { return }
    unsafeBitCast(pointer, to: (@convention(c) (UInt) -> Void).self)(threadCreated)
}

// MARK: - DebuggerThreadScheduler

/// The pointer for a function that lets a debugger choose the next thread: the function itself.
@_cdecl("NewDebuggerThreadSchedulerUPP")
public func newDebuggerThreadScheduler(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that lets a debugger choose the next thread, which keeps nothing.
@_cdecl("DisposeDebuggerThreadSchedulerUPP")
public func disposeDebuggerThreadScheduler(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that lets a debugger choose the next thread, through its pointer.
@_cdecl("InvokeDebuggerThreadSchedulerUPP")
public func invokeDebuggerThreadScheduler(_ schedulerInfo: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> UInt {
    guard let pointer else { return 0 }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?) -> UInt).self)(schedulerInfo)
}

// MARK: - DeferredTask

/// The pointer for a function that is a deferred task: the function itself.
@_cdecl("NewDeferredTaskUPP")
public func newDeferredTask(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that is a deferred task, which keeps nothing.
@_cdecl("DisposeDeferredTaskUPP")
public func disposeDeferredTask(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that is a deferred task, through its pointer.
@_cdecl("InvokeDeferredTaskUPP")
public func invokeDeferredTask(_ dtParam: Int, _ pointer: UnsafeRawPointer?) {
    guard let pointer else { return }
    unsafeBitCast(pointer, to: (@convention(c) (Int) -> Void).self)(dtParam)
}

// MARK: - ExceptionHandler

/// The pointer for a function that handles a machine exception: the function itself.
@_cdecl("NewExceptionHandlerUPP")
public func newExceptionHandler(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that handles a machine exception, which keeps nothing.
@_cdecl("DisposeExceptionHandlerUPP")
public func disposeExceptionHandler(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that handles a machine exception, through its pointer.
@_cdecl("InvokeExceptionHandlerUPP")
public func invokeExceptionHandler(_ theException: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> Int32 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?) -> Int32).self)(theException)
}

// MARK: - FNSubscription

/// The pointer for a function that is told of changes in a folder: the function itself.
@_cdecl("NewFNSubscriptionUPP")
public func newFNSubscription(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that is told of changes in a folder, which keeps nothing.
@_cdecl("DisposeFNSubscriptionUPP")
public func disposeFNSubscription(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that is told of changes in a folder, through its pointer.
@_cdecl("InvokeFNSubscriptionUPP")
public func invokeFNSubscription(_ message: UInt32, _ flags: UInt32, _ refcon: UnsafeMutableRawPointer?, _ subscription: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) {
    guard let pointer else { return }
    unsafeBitCast(pointer, to: (@convention(c) (UInt32, UInt32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void).self)(message, flags, refcon, subscription)
}

// MARK: - FSVolumeEject

/// The pointer for a function that is told that a volume was ejected: the function itself.
@_cdecl("NewFSVolumeEjectUPP")
public func newFSVolumeEject(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that is told that a volume was ejected, which keeps nothing.
@_cdecl("DisposeFSVolumeEjectUPP")
public func disposeFSVolumeEject(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that is told that a volume was ejected, through its pointer.
@_cdecl("InvokeFSVolumeEjectUPP")
public func invokeFSVolumeEject(_ volumeOp: UnsafeMutableRawPointer?, _ clientData: UnsafeMutableRawPointer?, _ err: Int32, _ volumeRefNum: Int16, _ dissenter: Int32, _ pointer: UnsafeRawPointer?) {
    guard let pointer else { return }
    unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, Int32, Int16, Int32) -> Void).self)(volumeOp, clientData, err, volumeRefNum, dissenter)
}

// MARK: - FSVolumeMount

/// The pointer for a function that is told that a volume was mounted: the function itself.
@_cdecl("NewFSVolumeMountUPP")
public func newFSVolumeMount(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that is told that a volume was mounted, which keeps nothing.
@_cdecl("DisposeFSVolumeMountUPP")
public func disposeFSVolumeMount(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that is told that a volume was mounted, through its pointer.
@_cdecl("InvokeFSVolumeMountUPP")
public func invokeFSVolumeMount(_ volumeOp: UnsafeMutableRawPointer?, _ clientData: UnsafeMutableRawPointer?, _ err: Int32, _ mountedVolumeRefNum: Int16, _ pointer: UnsafeRawPointer?) {
    guard let pointer else { return }
    unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, Int32, Int16) -> Void).self)(volumeOp, clientData, err, mountedVolumeRefNum)
}

// MARK: - FSVolumeUnmount

/// The pointer for a function that is told that a volume was unmounted: the function itself.
@_cdecl("NewFSVolumeUnmountUPP")
public func newFSVolumeUnmount(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that is told that a volume was unmounted, which keeps nothing.
@_cdecl("DisposeFSVolumeUnmountUPP")
public func disposeFSVolumeUnmount(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that is told that a volume was unmounted, through its pointer.
@_cdecl("InvokeFSVolumeUnmountUPP")
public func invokeFSVolumeUnmount(_ volumeOp: UnsafeMutableRawPointer?, _ clientData: UnsafeMutableRawPointer?, _ err: Int32, _ volumeRefNum: Int16, _ dissenter: Int32, _ pointer: UnsafeRawPointer?) {
    guard let pointer else { return }
    unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, Int32, Int16, Int32) -> Void).self)(volumeOp, clientData, err, volumeRefNum, dissenter)
}

// MARK: - FolderManagerNotification

/// The pointer for a function that is told of changes to folders: the function itself.
@_cdecl("NewFolderManagerNotificationUPP")
public func newFolderManagerNotification(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that is told of changes to folders, which keeps nothing.
@_cdecl("DisposeFolderManagerNotificationUPP")
public func disposeFolderManagerNotification(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that is told of changes to folders, through its pointer.
@_cdecl("InvokeFolderManagerNotificationUPP")
public func invokeFolderManagerNotification(_ message: UInt32, _ arg: UnsafeMutableRawPointer?, _ userRefCon: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> Int32 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UInt32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int32).self)(message, arg, userRefCon)
}

// MARK: - GetMissingComponentResource

/// The pointer for a function that finds a resource a component lacks: the function itself.
@_cdecl("NewGetMissingComponentResourceUPP")
public func newGetMissingComponentResource(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that finds a resource a component lacks, which keeps nothing.
@_cdecl("DisposeGetMissingComponentResourceUPP")
public func disposeGetMissingComponentResource(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that finds a resource a component lacks, through its pointer.
@_cdecl("InvokeGetMissingComponentResourceUPP")
public func invokeGetMissingComponentResource(_ c: UnsafeMutableRawPointer?, _ resType: UInt32, _ resID: Int16, _ refCon: UnsafeMutableRawPointer?, _ resource: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> Int16 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?, UInt32, Int16, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int16).self)(c, resType, resID, refCon, resource)
}

// MARK: - IOCompletion

/// The pointer for a function that is called when a file request is done: the function itself.
@_cdecl("NewIOCompletionUPP")
public func newIOCompletion(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that is called when a file request is done, which keeps nothing.
@_cdecl("DisposeIOCompletionUPP")
public func disposeIOCompletion(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that is called when a file request is done, through its pointer.
@_cdecl("InvokeIOCompletionUPP")
public func invokeIOCompletion(_ paramBlock: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) {
    guard let pointer else { return }
    unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?) -> Void).self)(paramBlock)
}

// MARK: - IndexToUCString

/// The pointer for a function that gives the text of a list's item: the function itself.
@_cdecl("NewIndexToUCStringUPP")
public func newIndexToUCString(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that gives the text of a list's item, which keeps nothing.
@_cdecl("DisposeIndexToUCStringUPP")
public func disposeIndexToUCString(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that gives the text of a list's item, through its pointer.
@_cdecl("InvokeIndexToUCStringUPP")
public func invokeIndexToUCString(_ index: UInt32, _ listDataPtr: UnsafeMutableRawPointer?, _ refcon: UnsafeMutableRawPointer?, _ outString: UnsafeMutableRawPointer?, _ tsOptions: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> UInt8 {
    guard let pointer else { return 0 }
    return unsafeBitCast(pointer, to: (@convention(c) (UInt32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> UInt8).self)(index, listDataPtr, refcon, outString, tsOptions)
}

// MARK: - ResErr

/// The pointer for a function that is told of Resource Manager errors: the function itself.
@_cdecl("NewResErrUPP")
public func newResErr(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that is told of Resource Manager errors, which keeps nothing.
@_cdecl("DisposeResErrUPP")
public func disposeResErr(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that is told of Resource Manager errors, through its pointer.
@_cdecl("InvokeResErrUPP")
public func invokeResErr(_ thErr: Int16, _ pointer: UnsafeRawPointer?) {
    guard let pointer else { return }
    unsafeBitCast(pointer, to: (@convention(c) (Int16) -> Void).self)(thErr)
}

// MARK: - SelectorFunction

/// The pointer for a function that answers a Gestalt selector: the function itself.
@_cdecl("NewSelectorFunctionUPP")
public func newSelectorFunction(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that answers a Gestalt selector, which keeps nothing.
@_cdecl("DisposeSelectorFunctionUPP")
public func disposeSelectorFunction(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that answers a Gestalt selector, through its pointer.
@_cdecl("InvokeSelectorFunctionUPP")
public func invokeSelectorFunction(_ selector: UInt32, _ response: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> Int16 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UInt32, UnsafeMutableRawPointer?) -> Int16).self)(selector, response)
}

// MARK: - ThreadEntry

/// The pointer for a function that is a thread's body: the function itself.
@_cdecl("NewThreadEntryUPP")
public func newThreadEntry(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that is a thread's body, which keeps nothing.
@_cdecl("DisposeThreadEntryUPP")
public func disposeThreadEntry(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that is a thread's body, through its pointer.
@_cdecl("InvokeThreadEntryUPP")
public func invokeThreadEntry(_ threadParam: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    guard let pointer else { return nil }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?).self)(threadParam)
}

// MARK: - ThreadScheduler

/// The pointer for a function that chooses the next thread: the function itself.
@_cdecl("NewThreadSchedulerUPP")
public func newThreadScheduler(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that chooses the next thread, which keeps nothing.
@_cdecl("DisposeThreadSchedulerUPP")
public func disposeThreadScheduler(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that chooses the next thread, through its pointer.
@_cdecl("InvokeThreadSchedulerUPP")
public func invokeThreadScheduler(_ schedulerInfo: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> UInt {
    guard let pointer else { return 0 }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?) -> UInt).self)(schedulerInfo)
}

// MARK: - ThreadSwitch

/// The pointer for a function that is called when a thread is switched to or from: the function itself.
@_cdecl("NewThreadSwitchUPP")
public func newThreadSwitch(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that is called when a thread is switched to or from, which keeps nothing.
@_cdecl("DisposeThreadSwitchUPP")
public func disposeThreadSwitch(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that is called when a thread is switched to or from, through its pointer.
@_cdecl("InvokeThreadSwitchUPP")
public func invokeThreadSwitch(_ threadBeingSwitched: UInt, _ switchProcParam: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) {
    guard let pointer else { return }
    unsafeBitCast(pointer, to: (@convention(c) (UInt, UnsafeMutableRawPointer?) -> Void).self)(threadBeingSwitched, switchProcParam)
}

// MARK: - ThreadTermination

/// The pointer for a function that is called when a thread ends: the function itself.
@_cdecl("NewThreadTerminationUPP")
public func newThreadTermination(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that is called when a thread ends, which keeps nothing.
@_cdecl("DisposeThreadTerminationUPP")
public func disposeThreadTermination(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that is called when a thread ends, through its pointer.
@_cdecl("InvokeThreadTerminationUPP")
public func invokeThreadTermination(_ threadTerminated: UInt, _ terminationProcParam: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) {
    guard let pointer else { return }
    unsafeBitCast(pointer, to: (@convention(c) (UInt, UnsafeMutableRawPointer?) -> Void).self)(threadTerminated, terminationProcParam)
}

// MARK: - Timer

/// The pointer for a function that is called when a timer task is due: the function itself.
@_cdecl("NewTimerUPP")
public func newTimer(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that is called when a timer task is due, which keeps nothing.
@_cdecl("DisposeTimerUPP")
public func disposeTimer(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that is called when a timer task is due, through its pointer.
@_cdecl("InvokeTimerUPP")
public func invokeTimer(_ tmTaskPtr: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) {
    guard let pointer else { return }
    unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?) -> Void).self)(tmTaskPtr)
}

// MARK: - UnicodeToTextFallback

/// The pointer for a function that converts what a text encoding lacks: the function itself.
@_cdecl("NewUnicodeToTextFallbackUPP")
public func newUnicodeToTextFallback(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that converts what a text encoding lacks, which keeps nothing.
@_cdecl("DisposeUnicodeToTextFallbackUPP")
public func disposeUnicodeToTextFallback(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that converts what a text encoding lacks, through its pointer.
@_cdecl("InvokeUnicodeToTextFallbackUPP")
public func invokeUnicodeToTextFallback(_ iSrcUniStr: UnsafeMutableRawPointer?, _ iSrcUniStrLen: UInt, _ oSrcConvLen: UnsafeMutableRawPointer?, _ oDestStr: UnsafeMutableRawPointer?, _ iDestStrLen: UInt, _ oDestConvLen: UnsafeMutableRawPointer?, _ iInfoPtr: UnsafeMutableRawPointer?, _ iUnicodeMappingPtr: UnsafeRawPointer?, _ pointer: UnsafeRawPointer?) -> Int32 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?, UInt, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UInt, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UnsafeRawPointer?) -> Int32).self)(iSrcUniStr, iSrcUniStrLen, oSrcConvLen, oDestStr, iDestStrLen, oDestConvLen, iInfoPtr, iUnicodeMappingPtr)
}

// MARK: - ComponentFunction

/// The pointer for a function that does one of a component's jobs: the function itself.
@_cdecl("NewComponentFunctionUPP")
public func newComponentFunction(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that does one of a component's jobs, which keeps nothing.
@_cdecl("DisposeComponentFunctionUPP")
public func disposeComponentFunction(_ pointer: UnsafeRawPointer?) {}
