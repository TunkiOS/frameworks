import Foundation
import WebKitLegacyPrivate

// The functions of Internal.h, in Foundation's types.

private final class List: NSObject {
    var pages = BackForwardPages<AnyObject>()
}
private func pages(_ list: AnyObject) -> BackForwardPages<AnyObject> { (list as! List).pages }

@_cdecl("WLListMake")
func listMake() -> AnyObject { List() }
@_cdecl("WLListAdd")
func listAdd(_ list: AnyObject, _ item: AnyObject) { (list as! List).pages.add(item) }
@_cdecl("WLListItem")
func listItem(_ list: AnyObject, _ offset: Int) -> AnyObject? { pages(list).page(at: offset) }
@_cdecl("WLListMove")
func listMove(_ list: AnyObject, _ offset: Int) { (list as! List).pages.move(by: offset) }
@_cdecl("WLListMoveTo")
func listMove(_ list: AnyObject, to item: AnyObject) { (list as! List).pages.move { $0 === item } }
@_cdecl("WLListItems")
func listItems(_ list: AnyObject, _ isForward: Bool, _ limit: Int) -> NSArray { (isForward ? pages(list).forward(limit: limit) : pages(list).back(limit: limit)) as NSArray }
@_cdecl("WLListCount")
func listCount(_ list: AnyObject, _ isForward: Bool) -> Int { isForward ? pages(list).forwardCount : pages(list).backCount }
@_cdecl("WLListContains")
func listContains(_ list: AnyObject, _ item: AnyObject) -> Bool { pages(list).pages.contains { $0 === item } }
@_cdecl("WLListCapacity")
func listCapacity(_ list: AnyObject) -> Int { pages(list).capacity }
@_cdecl("WLListSetCapacity")
func listSetCapacity(_ list: AnyObject, _ capacity: Int) { (list as! List).pages.capacity = capacity }

private final class Visited: NSObject {
    var pages = VisitedPages<AnyObject>()
}
private func visited(_ history: AnyObject) -> VisitedPages<AnyObject> { (history as! Visited).pages }

@_cdecl("WLVisitedMake")
func visitedMake() -> AnyObject { Visited() }
@_cdecl("WLVisitedAdd")
func visitedAdd(_ history: AnyObject, _ item: AnyObject, _ address: NSString, _ time: Double) {
    (history as! Visited).pages.add(item, address: address as String, date: Date(timeIntervalSinceReferenceDate: time))
}
@_cdecl("WLVisitedRemove")
func visitedRemove(_ history: AnyObject, _ address: NSString) { (history as! Visited).pages.remove(address: address as String) }
@_cdecl("WLVisitedRemoveAll")
func visitedRemoveAll(_ history: AnyObject) { (history as! Visited).pages.removeAll() }
@_cdecl("WLVisitedItem")
func visitedItem(_ history: AnyObject, _ address: NSString) -> AnyObject? { visited(history).page(address: address as String) }
@_cdecl("WLVisitedItems")
func visitedItems(_ history: AnyObject) -> NSArray { visited(history).pages as NSArray }
@_cdecl("WLVisitedDays")
func visitedDays(_ history: AnyObject) -> NSArray { visited(history).days(calendar: .current) as NSArray }
@_cdecl("WLVisitedItemsOnDay")
func visitedItems(_ history: AnyObject, on day: NSDate) -> NSArray { visited(history).pages(on: day as Date, calendar: .current) as NSArray }
@_cdecl("WLVisitedKept")
func visitedKept(_ times: NSArray, _ days: Int, _ limit: Int) -> NSArray {
    let dates = (times as? [Double] ?? []).map(Date.init(timeIntervalSinceReferenceDate:))
    return VisitedPages<AnyObject>.kept(dates: dates, now: Date(), days: days, limit: limit, calendar: .current) as NSArray
}

/// They are 0 when the text can't change any more.
@_cdecl("WLLargerText")
func largerText(_ scale: Float) -> Float { TextScale.larger(scale) ?? 0 }
@_cdecl("WLSmallerText")
func smallerText(_ scale: Float) -> Float { TextScale.smaller(scale) ?? 0 }

@_cdecl("WLPageTypes")
func pageTypes() -> NSArray { ContentTypes.page as NSArray }
@_cdecl("WLIsShown")
func isShown(_ type: NSString, _ types: NSArray) -> Bool { ContentTypes.isShown(type as String, pageTypes: Set(types as? [String] ?? [])) }
@_cdecl("WLIsPage")
func isPage(_ type: NSString, _ types: NSArray) -> Bool { ContentTypes.isPage(type as String, pageTypes: Set(types as? [String] ?? [])) }
