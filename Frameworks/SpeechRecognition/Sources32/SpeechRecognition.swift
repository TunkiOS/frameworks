// SpeechRecognition.h in the 32-bit SpeechRecognition on Linux, where there is
// no speech recognizer: a recognition system can't be opened, so there is
// never a speech object, and every call fails as unimplemented. A call that
// gives an object or a count back clears it first, for a program that reads
// it without looking at the result.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

/// unimpErr.
private let unimplemented: Int16 = -4

/// SROpenRecognitionSystem: unimpErr, with no object given.
@c(SROpenRecognitionSystem)
public func srOpenRecognitionSystem(_ system: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ systemID: UInt32) -> Int16 {
    system?.pointee = nil
    return unimplemented
}

/// SRCloseRecognitionSystem: unimpErr.
@c(SRCloseRecognitionSystem)
public func srCloseRecognitionSystem(_ system: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// SRSetProperty: unimpErr.
@c(SRSetProperty)
public func srSetProperty(_ srObject: UnsafeMutableRawPointer?, _ selector: UInt32, _ property: UnsafeMutableRawPointer?, _ propertyLen: Int) -> Int16 { unimplemented }

/// SRGetProperty: unimpErr.
@c(SRGetProperty)
public func srGetProperty(_ srObject: UnsafeMutableRawPointer?, _ selector: UInt32, _ property: UnsafeMutableRawPointer?, _ propertyLen: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// SRReleaseObject: unimpErr.
@c(SRReleaseObject)
public func srReleaseObject(_ srObject: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// SRGetReference: unimpErr, with no object given.
@c(SRGetReference)
public func srGetReference(_ srObject: UnsafeMutableRawPointer?, _ newObjectRef: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    newObjectRef?.pointee = nil
    return unimplemented
}

/// SRNewRecognizer: unimpErr, with no object given.
@c(SRNewRecognizer)
public func srNewRecognizer(_ system: UnsafeMutableRawPointer?, _ recognizer: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ sourceID: UInt32) -> Int16 {
    recognizer?.pointee = nil
    return unimplemented
}

/// SRStartListening: unimpErr.
@c(SRStartListening)
public func srStartListening(_ recognizer: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// SRStopListening: unimpErr.
@c(SRStopListening)
public func srStopListening(_ recognizer: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// SRSetLanguageModel: unimpErr.
@c(SRSetLanguageModel)
public func srSetLanguageModel(_ recognizer: UnsafeMutableRawPointer?, _ languageModel: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// SRGetLanguageModel: unimpErr, with no object given.
@c(SRGetLanguageModel)
public func srGetLanguageModel(_ recognizer: UnsafeMutableRawPointer?, _ languageModel: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    languageModel?.pointee = nil
    return unimplemented
}

/// SRContinueRecognition: unimpErr.
@c(SRContinueRecognition)
public func srContinueRecognition(_ recognizer: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// SRCancelRecognition: unimpErr.
@c(SRCancelRecognition)
public func srCancelRecognition(_ recognizer: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// SRIdle: unimpErr.
@c(SRIdle)
public func srIdle() -> Int16 { unimplemented }

/// SRNewLanguageModel: unimpErr, with no object given.
@c(SRNewLanguageModel)
public func srNewLanguageModel(_ system: UnsafeMutableRawPointer?, _ model: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ name: UnsafeMutableRawPointer?, _ nameLength: Int) -> Int16 {
    model?.pointee = nil
    return unimplemented
}

/// SRNewPath: unimpErr, with no object given.
@c(SRNewPath)
public func srNewPath(_ system: UnsafeMutableRawPointer?, _ path: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    path?.pointee = nil
    return unimplemented
}

/// SRNewPhrase: unimpErr, with no object given.
@c(SRNewPhrase)
public func srNewPhrase(_ system: UnsafeMutableRawPointer?, _ phrase: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ text: UnsafeMutableRawPointer?, _ textLength: Int) -> Int16 {
    phrase?.pointee = nil
    return unimplemented
}

/// SRNewWord: unimpErr, with no object given.
@c(SRNewWord)
public func srNewWord(_ system: UnsafeMutableRawPointer?, _ word: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ text: UnsafeMutableRawPointer?, _ textLength: Int) -> Int16 {
    word?.pointee = nil
    return unimplemented
}

/// SRPutLanguageObjectIntoHandle: unimpErr.
@c(SRPutLanguageObjectIntoHandle)
public func srPutLanguageObjectIntoHandle(_ languageObject: UnsafeMutableRawPointer?, _ lobjHandle: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// SRPutLanguageObjectIntoDataFile: unimpErr.
@c(SRPutLanguageObjectIntoDataFile)
public func srPutLanguageObjectIntoDataFile(_ languageObject: UnsafeMutableRawPointer?, _ fRefNum: Int16) -> Int16 { unimplemented }

/// SRNewLanguageObjectFromHandle: unimpErr, with no object given.
@c(SRNewLanguageObjectFromHandle)
public func srNewLanguageObjectFromHandle(_ system: UnsafeMutableRawPointer?, _ languageObject: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ lObjHandle: UnsafeMutableRawPointer?) -> Int16 {
    languageObject?.pointee = nil
    return unimplemented
}

/// SRNewLanguageObjectFromDataFile: unimpErr, with no object given.
@c(SRNewLanguageObjectFromDataFile)
public func srNewLanguageObjectFromDataFile(_ system: UnsafeMutableRawPointer?, _ languageObject: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ fRefNum: Int16) -> Int16 {
    languageObject?.pointee = nil
    return unimplemented
}

/// SREmptyLanguageObject: unimpErr.
@c(SREmptyLanguageObject)
public func srEmptyLanguageObject(_ languageObject: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// SRChangeLanguageObject: unimpErr.
@c(SRChangeLanguageObject)
public func srChangeLanguageObject(_ languageObject: UnsafeMutableRawPointer?, _ text: UnsafeMutableRawPointer?, _ textLength: Int) -> Int16 { unimplemented }

/// SRAddLanguageObject: unimpErr.
@c(SRAddLanguageObject)
public func srAddLanguageObject(_ base: UnsafeMutableRawPointer?, _ addon: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// SRAddText: unimpErr.
@c(SRAddText)
public func srAddText(_ base: UnsafeMutableRawPointer?, _ text: UnsafeMutableRawPointer?, _ textLength: Int, _ refCon: Int) -> Int16 { unimplemented }

/// SRRemoveLanguageObject: unimpErr.
@c(SRRemoveLanguageObject)
public func srRemoveLanguageObject(_ base: UnsafeMutableRawPointer?, _ toRemove: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// SRCountItems: unimpErr, with a count of 0.
@c(SRCountItems)
public func srCountItems(_ container: UnsafeMutableRawPointer?, _ count: UnsafeMutablePointer<Int>?) -> Int16 {
    count?.pointee = 0
    return unimplemented
}

/// SRGetIndexedItem: unimpErr, with no object given.
@c(SRGetIndexedItem)
public func srGetIndexedItem(_ container: UnsafeMutableRawPointer?, _ item: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ index: Int) -> Int16 {
    item?.pointee = nil
    return unimplemented
}

/// SRSetIndexedItem: unimpErr.
@c(SRSetIndexedItem)
public func srSetIndexedItem(_ container: UnsafeMutableRawPointer?, _ item: UnsafeMutableRawPointer?, _ index: Int) -> Int16 { unimplemented }

/// SRRemoveIndexedItem: unimpErr.
@c(SRRemoveIndexedItem)
public func srRemoveIndexedItem(_ container: UnsafeMutableRawPointer?, _ index: Int) -> Int16 { unimplemented }

/// SRDrawText: unimpErr.
@c(SRDrawText)
public func srDrawText(_ recognizer: UnsafeMutableRawPointer?, _ dispText: UnsafeMutableRawPointer?, _ dispLength: Int) -> Int16 { unimplemented }

/// SRDrawRecognizedText: unimpErr.
@c(SRDrawRecognizedText)
public func srDrawRecognizedText(_ recognizer: UnsafeMutableRawPointer?, _ dispText: UnsafeMutableRawPointer?, _ dispLength: Int) -> Int16 { unimplemented }

/// SRSpeakText: unimpErr.
@c(SRSpeakText)
public func srSpeakText(_ recognizer: UnsafeMutableRawPointer?, _ speakText: UnsafeMutableRawPointer?, _ speakLength: Int) -> Int16 { unimplemented }

/// SRSpeakAndDrawText: unimpErr.
@c(SRSpeakAndDrawText)
public func srSpeakAndDrawText(_ recognizer: UnsafeMutableRawPointer?, _ text: UnsafeMutableRawPointer?, _ textLength: Int) -> Int16 { unimplemented }

/// SRStopSpeech: unimpErr.
@c(SRStopSpeech)
public func srStopSpeech(_ recognizer: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// SRProcessBegin: unimpErr.
@c(SRProcessBegin)
public func srProcessBegin(_ recognizer: UnsafeMutableRawPointer?, _ failed: UInt8) -> Int16 { unimplemented }

/// SRProcessEnd: unimpErr.
@c(SRProcessEnd)
public func srProcessEnd(_ recognizer: UnsafeMutableRawPointer?, _ failed: UInt8) -> Int16 { unimplemented }

/// SRSpeechBusy: false, as nothing speaks.
@c(SRSpeechBusy)
public func srSpeechBusy(_ recognizer: UnsafeMutableRawPointer?) -> UInt8 { 0 }

// MARK: The callback's universal procedure pointer, which is its procedure

/// NewSRCallBackUPP: the procedure itself.
@c(NewSRCallBackUPP)
public func newSRCallBackUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposeSRCallBackUPP: nothing to free.
@c(DisposeSRCallBackUPP)
public func disposeSRCallBackUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// InvokeSRCallBackUPP: calls the procedure with the callback's record.
@c(InvokeSRCallBackUPP)
public func invokeSRCallBackUPP(_ param: UnsafeMutableRawPointer?, _ userUPP: UnsafeMutableRawPointer?) {
    userUPP.map { unsafeBitCast($0, to: (@convention(c) (UnsafeMutableRawPointer?) -> Void).self)(param) }
}
#endif
