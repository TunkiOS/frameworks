import Foundation

@objc @implementation
extension NSPersistentCloudKitContainerEventRequest {
    @nonobjc final private var storedResultType: NSPersistentCloudKitContainerEventResult.ResultType = NSPersistentCloudKitContainerEventResult.ResultType(rawValue: 0)!
    @nonobjc final private var storedDate: NSDate?
    @nonobjc final private var storedEvent: NSPersistentCloudKitContainer.Event?
    @nonobjc final private var storedFetchRequest: NSFetchRequest<any NSFetchRequestResult>?

    /// A new request of this class, made through Objective-C's `+new`.
    @nonobjc final private class func make() -> Self {
        (self as AnyObject).perform(NSSelectorFromString("new"))!.takeRetainedValue() as! Self
    }

    /// What the request returns; the events themselves by default.
    @objc(resultType)
    var resultType: NSPersistentCloudKitContainerEventResult.ResultType {
        get { storedResultType }
        set { storedResultType = newValue }
    }

    /// A request for the events that started after the date.
    @objc(fetchEventsAfterDate:)
    class func fetchEvents(after date: Date) -> Self {
        let request = make()
        request.storedDate = date as NSDate
        return request
    }

    /// A request for the events after the event; all of them when nil.
    @objc(fetchEventsAfterEvent:)
    class func fetchEvents(after event: NSPersistentCloudKitContainer.Event?) -> Self {
        let request = make()
        request.storedEvent = event
        return request
    }

    /// A request for the events the fetch request matches.
    @objc(fetchEventsMatchingFetchRequest:)
    class func fetchEvents(matchingFetch fetchRequest: NSFetchRequest<any NSFetchRequestResult>) -> Self {
        let request = make()
        request.storedFetchRequest = fetchRequest
        return request
    }

    /// A fetch request for events, for narrowing an event request.
    @objc(fetchRequestForEvents)
    class func fetchForEvents() -> NSFetchRequest<any NSFetchRequestResult> {
        makeFetchRequest("NSPersistentCloudKitContainerEvent")
    }
}
