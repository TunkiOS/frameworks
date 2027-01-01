// Ink.h in the 32-bit Ink on Linux, where there is no handwriting
// recognizer: the user's writing mode is nowhere, which is how a program
// learns that Ink isn't available, no phrase is ever in progress, and there
// is never an Ink text object, so the calls that read one answer empty.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

/// kInkWriteNowhere: the user has Ink turned off.
private let writeNowhere: UInt32 = 0x6E6F_7768

/// InkUserWritingMode: kInkWriteNowhere.
@c(InkUserWritingMode)
public func inkUserWritingMode() -> UInt32 { writeNowhere }

/// InkSetApplicationWritingMode: nothing, as there is nowhere to write.
@c(InkSetApplicationWritingMode)
public func inkSetApplicationWritingMode(_ iWriteWhere: UInt32) {}

/// InkSetApplicationRecognitionMode: nothing, as nothing is recognized.
@c(InkSetApplicationRecognitionMode)
public func inkSetApplicationRecognitionMode(_ iRecognitionType: UInt32) {}

/// InkSetPhraseTerminationMode: nothing, as no phrase is begun.
@c(InkSetPhraseTerminationMode)
public func inkSetPhraseTerminationMode(_ iSource: UInt32, _ iAllowedTerminationTypes: UInt32) {}

/// InkIsPhraseInProgress: false.
@c(InkIsPhraseInProgress)
public func inkIsPhraseInProgress() -> UInt8 { 0 }

/// InkSetDrawingMode: nothing, as no ink is drawn.
@c(InkSetDrawingMode)
public func inkSetDrawingMode(_ iDrawingMode: UInt32) {}

/// InkAddStrokeToCurrentPhrase: the stroke is dropped, as no phrase is kept.
@c(InkAddStrokeToCurrentPhrase)
public func inkAddStrokeToCurrentPhrase(_ iPointCount: UInt, _ iPointArray: UnsafeMutableRawPointer?) {}

/// InkTerminateCurrentPhrase: nothing, as no phrase is in progress.
@c(InkTerminateCurrentPhrase)
public func inkTerminateCurrentPhrase(_ iSource: UInt32) {}

// MARK: Ink text objects, of which there are none

/// InkTextAlternatesCount: 0.
@c(InkTextAlternatesCount)
public func inkTextAlternatesCount(_ iTextRef: UnsafeMutableRawPointer?) -> UInt { 0 }

/// InkTextCreateCFString: NULL, as no index is of an interpretation.
@c(InkTextCreateCFString)
public func inkTextCreateCFString(_ iTextRef: UnsafeMutableRawPointer?, _ iIndex: UInt) -> UnsafeMutableRawPointer? { nil }

/// InkTextInsertAlternatesInMenu: 0 items added.
@c(InkTextInsertAlternatesInMenu)
public func inkTextInsertAlternatesInMenu(_ iTextRef: UnsafeMutableRawPointer?, _ iMenuRef: UnsafeMutableRawPointer?, _ iAfterItem: UInt16) -> UInt {
    0
}

/// InkTextKeyModifiers: no modifiers.
@c(InkTextKeyModifiers)
public func inkTextKeyModifiers(_ iTextRef: UnsafeMutableRawPointer?) -> UInt32 { 0 }

/// InkTextCopy: NULL.
@c(InkTextCopy)
public func inkTextCopy(_ iTextRef: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { nil }

/// InkTextDraw: nothing.
@c(InkTextDraw)
public func inkTextDraw(_ iTextRef: UnsafeMutableRawPointer?, _ iContext: UnsafeMutableRawPointer?, _ iBounds: UnsafeRawPointer?, _ iFlags: UInt32) {}

/// InkTextFlatten: 0 bytes added.
@c(InkTextFlatten)
public func inkTextFlatten(_ iTextRef: UnsafeMutableRawPointer?, _ ioDataRef: UnsafeMutableRawPointer?, _ iIndex: Int) -> Int { 0 }

/// InkTextCreateFromCFData: NULL, as no data is of an Ink text object made here.
@c(InkTextCreateFromCFData)
public func inkTextCreateFromCFData(_ iFlattenedInkText: UnsafeRawPointer?, _ iIndex: Int) -> UnsafeMutableRawPointer? { nil }
#endif
