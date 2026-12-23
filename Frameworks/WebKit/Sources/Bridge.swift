import Foundation
import WebKitPrivate

// The functions of Internal.h, in Foundation's types.

private final class Page: NSObject {
    var load: PageLoad
    init(load: PageLoad) { self.load = load }
}

@_cdecl("WKPageMake")
func pageMake() -> AnyObject { Page(load: PageLoad()) }
@_cdecl("WKPageCopy")
func pageCopy(_ page: AnyObject) -> AnyObject { Page(load: (page as! Page).load) }
@_cdecl("WKPageBegin")
func pageBegin(_ page: AnyObject, _ address: NSString?) -> Int { (page as! Page).load.begin(address as String?) }
@_cdecl("WKPageAnswer")
func pageAnswer(_ page: AnyObject, _ number: Int, _ isAllowed: Bool) -> Bool { (page as! Page).load.answer(number, isAllowed: isAllowed) }
@_cdecl("WKPageFail")
func pageFail(_ page: AnyObject, _ number: Int) -> Bool { (page as! Page).load.fail(number) }
@_cdecl("WKPageStop")
func pageStop(_ page: AnyObject) { (page as! Page).load.stop() }
@_cdecl("WKPageSettle")
func pageSettle(_ page: AnyObject, _ number: Int) { (page as! Page).load.settle(number) }
@_cdecl("WKPageIsStopped")
func pageIsStopped(_ page: AnyObject) -> Bool { (page as! Page).load.isStopped }
@_cdecl("WKPageAddress")
func pageAddress(_ page: AnyObject) -> NSString? { (page as! Page).load.address as NSString? }
@_cdecl("WKPageIsLoading")
func pageIsLoading(_ page: AnyObject) -> Bool { (page as! Page).load.isLoading }
@_cdecl("WKPageProgress")
func pageProgress(_ page: AnyObject) -> Double { (page as! Page).load.progress }

@_cdecl("WKIsNativeScheme")
func isNativeScheme(_ scheme: NSString) -> Bool { Sites.isNative(scheme: scheme as String) }
@_cdecl("WKIsValidScheme")
func isValidScheme(_ scheme: NSString) -> Bool { Sites.isValid(scheme: scheme as String) }
@_cdecl("WKRegisteredName")
func registeredName(_ host: NSString) -> NSString { Sites.registered(host: host as String) as NSString }
@_cdecl("WKSendsCookie")
func sendsCookie(_ cookie: HTTPCookie, _ url: NSURL) -> Bool {
    guard let host = url.host else { return false }
    return Sites.sends(domain: cookie.domain, path: cookie.path, isSecure: cookie.isSecure, toHost: host, path: url.path ?? "", isEncrypted: ["https", "wss"].contains(url.scheme?.lowercased()))
}
@_cdecl("WKMistakeInRules")
func mistakeInRules(_ text: NSString) -> NSString? { ContentRules.mistake(in: text as String) as NSString? }
