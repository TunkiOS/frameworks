import Foundation
import ToneLibraryPrivate

@_cdecl("NSStringFromTLAlertType") @implementation
public func NSStringFromTLAlertType(_ type: TLAlertType) -> String { AlertKinds.name(type.rawValue) }

@_cdecl("NSStringFromTLAlertPlaybackCompletionType") @implementation
public func NSStringFromTLAlertPlaybackCompletionType(_ type: TLAlertPlaybackCompletionType) -> String { AlertKinds.endingName(type.rawValue) }
