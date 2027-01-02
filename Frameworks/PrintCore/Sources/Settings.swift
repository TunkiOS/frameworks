import Foundation
import PrintCorePrivate

/// Adds a reference to a printing object. Nothing is allowed.
@_cdecl("PMRetain") public func retain(_ object: AnyObject?) -> Int32 {
    if let object { _ = Unmanaged.passRetained(object) }
    return 0
}

/// Gives up a reference to a printing object. Nothing is allowed.
@_cdecl("PMRelease") public func release(_ object: UnsafeRawPointer?) -> Int32 {
    if let object { Unmanaged<AnyObject>.fromOpaque(object).release() }
    return 0
}

/// New print settings with nothing in them.
@_cdecl("PMCreatePrintSettings") public func createSettings(_ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in try place(out).pointee = owned(PrintSettings()) }
}

/// Makes settings hold what others do.
@_cdecl("PMCopyPrintSettings") public func copySettings(_ source: AnyObject?, _ target: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        let source = try settings(source)
        try settings(target).model = source.model
    }
}

/// The number of copies.
@_cdecl("PMGetCopies") public func getCopies(_ object: AnyObject?, _ out: Out<UInt32>) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try settings(object).model
        try store(out, otherwise: 0) { () throws(PrintStatus) in try model.copies() }
    }
}

/// Sets the number of copies. Locking has no effect, as on the system.
@_cdecl("PMSetCopies") public func setCopies(_ object: AnyObject?, _ copies: UInt32, _ lock: UInt8) -> Int32 {
    status { () throws(PrintStatus) in try settings(object).model.setCopies(copies) }
}

/// Whether each copy is printed whole before the next.
@_cdecl("PMGetCollate") public func getCollate(_ object: AnyObject?, _ out: Out<UInt8>) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try settings(object).model
        try store(out, otherwise: 0) { () throws(PrintStatus) in try model.collate() ? 1 : 0 }
    }
}

/// Sets whether each copy is printed whole before the next.
@_cdecl("PMSetCollate") public func setCollate(_ object: AnyObject?, _ collate: UInt8) -> Int32 {
    status { () throws(PrintStatus) in try settings(object).model.setCollate(collate != 0) }
}

/// How the two sides of a sheet are used: one side when it was never set.
@_cdecl("PMGetDuplex") public func getDuplex(_ object: AnyObject?, _ out: Out<UInt32>) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try settings(object).model
        try store(out, otherwise: 1) { () throws(PrintStatus) in try model.duplex() }
    }
}

/// Sets how the two sides of a sheet are used.
@_cdecl("PMSetDuplex") public func setDuplex(_ object: AnyObject?, _ mode: UInt32) -> Int32 {
    status { () throws(PrintStatus) in try settings(object).model.setDuplex(mode) }
}

/// The first page to print.
@_cdecl("PMGetFirstPage") public func getFirstPage(_ object: AnyObject?, _ out: Out<UInt32>) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try settings(object).model
        try store(out, otherwise: 0) { () throws(PrintStatus) in try model.firstPage() }
    }
}

/// Sets the first page to print, which has to be in the page range.
@_cdecl("PMSetFirstPage") public func setFirstPage(_ object: AnyObject?, _ page: UInt32, _ lock: UInt8) -> Int32 {
    status { () throws(PrintStatus) in try settings(object).model.setFirstPage(page) }
}

/// The last page to print.
@_cdecl("PMGetLastPage") public func getLastPage(_ object: AnyObject?, _ out: Out<UInt32>) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try settings(object).model
        try store(out, otherwise: 0) { () throws(PrintStatus) in try model.lastPage() }
    }
}

/// Sets the last page to print, which has to be in the page range.
@_cdecl("PMSetLastPage") public func setLastPage(_ object: AnyObject?, _ page: UInt32, _ lock: UInt8) -> Int32 {
    status { () throws(PrintStatus) in try settings(object).model.setLastPage(page) }
}

/// The pages that may be chosen from. Either end may be left out.
@_cdecl("PMGetPageRange")
public func getPageRange(_ object: AnyObject?, _ first: Out<UInt32>, _ last: Out<UInt32>) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try settings(object).model
        first?.pointee = 0
        last?.pointee = 0
        let range = try model.pageRange()
        first?.pointee = range.lowerBound
        last?.pointee = range.upperBound
    }
}

/// Sets the pages that may be chosen from.
@_cdecl("PMSetPageRange") public func setPageRange(_ object: AnyObject?, _ first: UInt32, _ last: UInt32) -> Int32 {
    status { () throws(PrintStatus) in try settings(object).model.setPageRange(first, last) }
}

// MARK: Values by key

/// The value under a key, which the settings own.
private func value(_ object: AnyObject?, _ key: String?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        let settings = try settings(object)
        guard let key else { throw .invalidParameter }
        try store(out, otherwise: nil) { () throws(PrintStatus) in
            guard let value = settings.model.ticket.values[key] else { throw .keyNotFound }
            return settings.hold(value.object, key)
        }
    }
}

private func setValue(_ object: AnyObject?, _ key: String?, _ value: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        let settings = try settings(object)
        guard let key else { throw .invalidParameter }
        guard let value else {
            settings.model.ticket.values[key] = nil
            return
        }
        guard let value = TicketValue(value) else { throw .invalidType }
        settings.model.ticket.values[key] = value
    }
}

/// The value under a key, or -9589 when there is none.
@_cdecl("PMPrintSettingsGetValue")
public func getValue(_ object: AnyObject?, _ key: AnyObject?, _ out: ObjectOut) -> Int32 { value(object, string(key), out) }

/// Sets the value under a key, or takes it out when given nothing. Only property list values can be set.
@_cdecl("PMPrintSettingsSetValue")
public func setValue(_ object: AnyObject?, _ key: AnyObject?, _ value: AnyObject?, _ locked: UInt8) -> Int32 {
    setValue(object, string(key), value)
}

/// The name the job is shown under.
@_cdecl("PMPrintSettingsGetJobName") public func getJobName(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    value(object, SettingsModel.Key.jobName, out)
}

/// Sets the name the job is shown under.
@_cdecl("PMPrintSettingsSetJobName") public func setJobName(_ object: AnyObject?, _ name: AnyObject?) -> Int32 {
    status { () throws(PrintStatus) in
        let settings = try settings(object)
        guard let name = string(name) else { throw .invalidParameter }
        settings.model.ticket.values[SettingsModel.Key.jobName] = .text(name)
    }
}

/// All settings, by key.
@_cdecl("PMPrintSettingsCopyAsDictionary") public func copyDictionary(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try settings(object).model
        try place(out).pointee = owned(TicketValue.record(model.ticket.values).object)
    }
}

/// The keys of all settings, in no particular order.
@_cdecl("PMPrintSettingsCopyKeys") public func copyKeys(_ object: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try settings(object).model
        try place(out).pointee = owned(NSArray(array: model.ticket.values.keys.map(stringObject)))
    }
}

// MARK: Other forms

/// The settings as data to keep in a file.
@_cdecl("PMPrintSettingsCreateDataRepresentation")
public func createSettingsData(_ object: AnyObject?, _ out: ObjectOut, _ format: Int32) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try settings(object).model
        try store(out, otherwise: nil) { () throws(PrintStatus) in owned(try savedData(model.ticket, format)) }
    }
}

/// Settings from kept data.
@_cdecl("PMPrintSettingsCreateWithDataRepresentation")
public func createSettings(_ data: AnyObject?, _ out: ObjectOut) -> Int32 {
    status { () throws(PrintStatus) in
        guard let data = bytes(data) else { throw .invalidParameter }
        try store(out, otherwise: nil) { () throws(PrintStatus) in
            owned(PrintSettings(SettingsModel(saved: try savedRecord(data))))
        }
    }
}

/// Stores a line of options that the caller frees.
private func storeOptions(_ line: String, _ out: Out<UnsafeMutablePointer<CChar>?>) throws(PrintStatus) {
    try place(out).pointee = strdup(line)
}

/// The settings as options of the lp command, in a string the caller frees.
@_cdecl("PMPrintSettingsToOptions")
public func settingsToOptions(_ object: AnyObject?, _ out: Out<UnsafeMutablePointer<CChar>?>) -> Int32 {
    status { () throws(PrintStatus) in try storeOptions(JobOptions.line(try settings(object).model), out) }
}

/// The settings, paper and orientation as options of the lp command, in a string the caller frees.
@_cdecl("PMPrintSettingsToOptionsWithPrinterAndPageFormat")
public func settingsToOptions(
    _ object: AnyObject?, _ printerObject: AnyObject?, _ format: AnyObject?, _ out: Out<UnsafeMutablePointer<CChar>?>
) -> Int32 {
    status { () throws(PrintStatus) in
        let model = try settings(object).model
        _ = try printer(printerObject)
        let format = format == nil ? nil : try pageFormat(format).model
        try storeOptions(JobOptions.line(model, format: format), out)
    }
}
