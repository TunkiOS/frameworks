// Text services for dialogs in 32-bit programs: what a program keeps with a
// dialog for the Text Services Manager, and nothing done with it, as there
// are no input methods here.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import HIToolboxPrivate
import HIToolboxHeaders

/// IsTSMTEDialog: the program marks the dialog with its reference constant.
@c(IsTSMTEDialog)
public func isTSMTEDialog(_ dialog: OpaquePointer?) -> UInt8 {
    dialogModel(dialog) != nil && getWRefCon(dialog) == 0x746D_5445 ? 1 : 0     // kTSMTESignature, 'tmTE'
}

@c(GetTSMTEDialogDocumentID)
public func getTSMTEDialogDocumentID(_ dialog: OpaquePointer?) -> TSMDocumentID? {
    TSMDocumentID(bitPattern: dialogModel(dialog)?.textServices.document ?? 0)
}

@c(SetTSMTEDialogDocumentID)
public func setTSMTEDialogDocumentID(_ dialog: OpaquePointer?, _ document: TSMDocumentID?) {
    dialogModel(dialog)?.textServices.document = UInt(bitPattern: document)
}

@c(GetTSMTEDialogTSMTERecHandle)
public func getTSMTEDialogTSMTERecHandle(_ dialog: OpaquePointer?) -> TSMTERecHandle? {
    TSMTERecHandle(bitPattern: dialogModel(dialog)?.textServices.record ?? 0)
}

@c(SetTSMTEDialogTSMTERecHandle)
public func setTSMTEDialogTSMTERecHandle(_ dialog: OpaquePointer?, _ record: TSMTERecHandle?) {
    dialogModel(dialog)?.textServices.record = UInt(bitPattern: record)
}
#endif
