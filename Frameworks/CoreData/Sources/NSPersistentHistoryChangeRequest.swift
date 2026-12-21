import Foundation

@objc @implementation
extension NSPersistentHistoryChangeRequest {
    // QUIRK: a new history request returns transactions and their changes (result type 5).
    // Observed on macOS 27 by reading resultType of +fetchHistoryAfterDate:; pinned by the
    // "requests" block of Tests/main.swift.
    @nonobjc final private var storedResultType: NSPersistentHistoryResultType = NSPersistentHistoryResultType(rawValue: 5)!
    @nonobjc final private var storedToken: NSPersistentHistoryToken?
    @nonobjc final private var storedFetchRequest: NSFetchRequest<any NSFetchRequestResult>?
    @nonobjc final private var storedDate: NSDate?
    @nonobjc final private var storedTransaction: NSPersistentHistoryTransaction?
    @nonobjc final private var storedDeletes = false

    /// A new request of this class, made through Objective-C's `+new`.
    @nonobjc final private class func make() -> Self {
        (self as AnyObject).perform(NSSelectorFromString("new"))!.takeRetainedValue() as! Self
    }

    /// A request for the history recorded after the date.
    @objc(fetchHistoryAfterDate:)
    class func fetchHistory(after date: Date) -> Self {
        let request = make()
        request.storedDate = date as NSDate
        return request
    }

    /// A request for the history recorded after the token; all of it when nil.
    @objc(fetchHistoryAfterToken:)
    class func fetchHistory(after token: NSPersistentHistoryToken?) -> Self {
        let request = make()
        request.storedToken = token
        return request
    }

    /// A request for the history recorded after the transaction; all of it when nil.
    @objc(fetchHistoryAfterTransaction:)
    class func fetchHistory(after transaction: NSPersistentHistoryTransaction?) -> Self {
        let request = make()
        request.storedTransaction = transaction
        return request
    }

    /// A request for the history the fetch request matches.
    @objc(fetchHistoryWithFetchRequest:)
    class func fetchHistory(withFetch fetchRequest: NSFetchRequest<any NSFetchRequestResult>) -> Self {
        let request = make()
        request.storedFetchRequest = fetchRequest
        return request
    }

    /// A request deleting the history recorded before the date.
    @objc(deleteHistoryBeforeDate:)
    class func deleteHistory(before date: Date) -> Self {
        let request = make()
        request.storedDate = date as NSDate
        request.storedDeletes = true
        return request
    }

    /// A request deleting the history recorded before the token; all of it when nil.
    @objc(deleteHistoryBeforeToken:)
    class func deleteHistory(before token: NSPersistentHistoryToken?) -> Self {
        let request = make()
        request.storedToken = token
        request.storedDeletes = true
        return request
    }

    /// A request deleting the history recorded before the transaction; all of it when nil.
    @objc(deleteHistoryBeforeTransaction:)
    class func deleteHistory(before transaction: NSPersistentHistoryTransaction?) -> Self {
        let request = make()
        request.storedTransaction = transaction
        request.storedDeletes = true
        return request
    }

    /// What the request returns.
    @objc(resultType)
    var resultType: NSPersistentHistoryResultType {
        get { storedResultType }
        set { storedResultType = newValue }
    }

    /// The token the request was made with, if any.
    @objc(token)
    var token: NSPersistentHistoryToken? { storedToken }

    /// The fetch request narrowing the history, if any.
    @objc(fetchRequest)
    var fetchRequest: NSFetchRequest<any NSFetchRequestResult>? {
        get { storedFetchRequest }
        set { storedFetchRequest = newValue }
    }
}
