//
//  Logging.swift
//  SwiftUICore
//
//  Audited for 6.0.87
//  Status: Complete
//  ID: EF4F47D847BB5F23A034A6658EC56E22 (SwiftUICore)

import Foundation

public import os.log

#if DEBUG
@usableFromInline
package let dso = { () -> UnsafeMutableRawPointer in
    let count = _dyld_image_count()
    for i in 0 ..< count {
        if let name = _dyld_get_image_name(i) {
            let swiftString = String(cString: name)
            if swiftString.hasSuffix("/SwiftUI") {
                if let header = _dyld_get_image_header(i) {
                    return UnsafeMutableRawPointer(mutating: UnsafeRawPointer(header))
                }
            }
        }
    }
    return UnsafeMutableRawPointer(mutating: #dsohandle)
}()
#endif


@usableFromInline
package enum Log {
    package static let subsystem: String = "org.swiftui.SwiftUI"
    
    @inline(__always)
    package static func log(_ message: @autoclosure () -> String, unless condition: @autoclosure () -> Bool, file: StaticString, line: UInt) {
        guard !condition() else { return }
        #if DEBUG
        os_log(.default, log: internalErrorsLog, "%s %s: %s", message(), file.description, line.description)
        #endif
    }
    
    @inline(__always)
    package static func log(_ message: @autoclosure () -> String, unless condition: @autoclosure () -> Bool, file: StaticString = #fileID) {
        log(message(), unless: condition(), file: file, line: #line)
    }
    
    @inline(__always)
    package static func log(_ message: @autoclosure () -> String, unless condition: @autoclosure () -> Bool) {
        log(message(), unless: condition(), file: #fileID)
    }
    
    @inline(__always)
    package static func log(_ message: @autoclosure () -> String) {
        log(message(), unless: false)
    }

    package static func internalWarning(_ message: @autoclosure () -> String, file: StaticString, line: UInt) {
        print("\(message()) - \(file): - please file a bug report")
    }
    
    package static func internalWarning(_ message: @autoclosure () -> String) {
        internalWarning(message(), file: #fileID, line: #line)
    }
    
    package static func internalError(_ message: @autoclosure () -> String, file: StaticString = #fileID, line: UInt = #line) {
        os_log(.fault, log: internalErrorsLog, "%s %s: %s", message(), file.description, line.description)
        print("\(message()) - \(file): - please file a bug report")
    }
    
    package static func internalError(_ message: @autoclosure () -> String) {
        internalError(message(), file: #fileID, line: #line)
    }

    @inline(__always)
    package static func internalError(_ message: StaticString, _ args: any CVarArg...) {
        os_log(.fault, log: internalErrorsLog, message, args)
    }

    package static func externalWarning(_ message: String) {
        unlocatedIssuesLog.fault("\(message)")
    }

    package static func eventDebug(_ message: String) {
        #if SWIFTUI_SUPPORT_2025_API
        os_log(log: events, "\(message)")
        #else
        os_log(log: eventDebuggingLog, "\(message)")
        #endif
    }
    
    @usableFromInline
    package static var runtimeIssuesLog: OSLog = OSLog(subsystem: "com.apple.runtime-issues", category: "SwiftUI")
    
    @usableFromInline
    package static func runtimeIssues(
        _ message: @autoclosure () -> StaticString,
        _ args: @autoclosure () -> [CVarArg] = []
    ) {
        let message = message()
        let args = args()

        #if DEBUG
        unsafeBitCast(
            os_log as (OSLogType, UnsafeRawPointer, OSLog, StaticString, CVarArg...) -> Void,
            to: ((OSLogType, UnsafeRawPointer, OSLog, StaticString, [CVarArg]) -> Void).self
        )(.fault, dso, runtimeIssuesLog, message, args)
        #else
        unsafeBitCast(
            os_log as (OSLogType, UnsafeRawPointer, OSLog, StaticString, CVarArg...) -> Void,
            to: ((OSLogType, UnsafeRawPointer, OSLog, StaticString, [CVarArg]) -> Void).self
        )(.fault, #dsohandle, runtimeIssuesLog, message, args)
        #endif
    }
    package static let propertyChangeLog: Logger = Logger(subsystem: subsystem, category: "Changed Body Properties")
    package static var unlocatedIssuesLog: Logger = Logger(subsystem: subsystem, category: "Invalid Configuration")

    @usableFromInline
    package static var internalErrorsLog: OSLog = OSLog(subsystem: subsystem, category: "SwiftUI")

    @usableFromInline
    package static var eventDebuggingLog: OSLog = OSLog(subsystem: "com.apple.diagnostics.events", category: "SwiftUI")

    // Added in v7 to replace eventDebuggingLog
    @usableFromInline
    package static var events: OSLog = OSLog(subsystem: subsystem, category: "Events")
    
    package static let focus: Logger? = EnableFocusLogging.isEnabled ? Logger(subsystem: subsystem, category: "Focus") : nil

    package static let archiving: Logger = Logger(subsystem: subsystem, category: "Archiving")
    package static let archivedToggle: Logger = Logger(subsystem: subsystem, category: "ArchivedToggle")
    package static let archivedButton: Logger = Logger(subsystem: subsystem, category: "ArchivedButton")
    package static let archivedPlaybackButton: Logger = Logger(subsystem: subsystem, category: "ArchivedPlaybackButton")
    package static let metadataExtraction: Logger = Logger(subsystem: subsystem, category: "MetadataExtraction")

    // Added in 6.4.41
    package static let unitTests: Logger = Logger(subsystem: subsystem, category: "UnitTests")

    // Added in 6.4.41
    package static let timelineScheduleSequences: Logger = Logger(subsystem: subsystem, category: "TimelineSchedule Sequences")

    #if DEBUG
    fileprivate static let development: Logger = Logger(subsystem: subsystem, category: "Development")
    #endif
}

@available(*, unavailable)
extension Log: Sendable {}

private struct EnableFocusLogging: UserDefaultKeyedFeature {
    static var key: String { "org.swiftui.SwiftUI.EnableFocusLogging" }

    static var cachedValue: Bool?
}

@_transparent
package func precondition(_ condition: @autoclosure () -> Bool, _ message: @autoclosure () -> String, file: StaticString = #fileID, line: UInt = #line) {
    guard condition() else {
        preconditionFailure(message(), file: file, line: line)
    }
}

@_transparent
package func preconditionFailure(_ message: @autoclosure () -> String, file: StaticString, line: UInt) -> Never {
    Swift.fatalError(message(), file: file, line: line)
}

@_transparent
package func preconditionFailure(_ message: @autoclosure () -> String) -> Never {
    preconditionFailure(message(), file: #fileID, line: #line)
}

extension os.OSLog {
    @usableFromInline
    static var runtimeIssuesLog: os.OSLog = OSLog(subsystem: "com.apple.runtime-issues", category: "SwiftUI")
}

// MARK: - SwiftUI addition: abstract and stub call

@_transparent
package func _swiftUIUnreachableCode(_ function: String = #function, file: StaticString = #fileID, line: UInt = #line) -> Never {
    preconditionFailure("", file: file, line: line)
}

@_transparent
package func _swiftUIBaseClassAbstractMethod(_ function: String = #function, file: StaticString = #fileID, line: UInt = #line) -> Never {
    preconditionFailure("abstract", file: file, line: line)
}

@_transparent
package func _swiftUIEmptyStub(_ function: String = #function, file: StaticString = #fileID, line: UInt = #line) {
    // Intentionally empty - stub implementation
}

// MARK: - SwiftUI addition: dev addition Log API

@_transparent
package func _swiftUIUnimplementedFailure(_ function: String = #function, file: StaticString = #fileID, line: UInt = #line) -> Never {
    preconditionFailure("Unimplemented yet", file: file, line: line)
}

@_transparent
package func _swiftUIPlatformUnimplementedFailure(_ function: String = #function, file: StaticString = #fileID, line: UInt = #line) -> Never {
    preconditionFailure("Unimplemented for this platform yet", file: file, line: line)
}

@_transparent
package func _swiftUIUnimplementedWarning(_ function: String = #function, file: StaticString = #fileID, line: UInt = #line) {
    #if DEBUG
    Log.development.warning("\(file):\(line): Warning: \(function) is unimplemented")
    #endif
}

@_transparent
package func _swiftUIPlatformUnimplementedWarning(_ function: String = #function, file: StaticString = #fileID, line: UInt = #line) {
    #if DEBUG
    Log.development.warning("\(file):\(line): Warning: \(function) is unimplemented on this platform")
    #endif
}
