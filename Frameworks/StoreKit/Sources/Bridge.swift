import Foundation
import StoreKitPrivate

// The functions of Bridge.h, in Foundation's types.

private final class Payments: NSObject {
    var list = PaymentList()
}
private func payments(_ value: AnyObject) -> Payments { value as! Payments }

@_cdecl("SKNewPayments")
func newPayments() -> Unmanaged<AnyObject> { .passRetained(Payments()) }

@_cdecl("SKAddTransaction")
func addTransaction(_ value: AnyObject) -> Int { payments(value).list.add() }

@_cdecl("SKTransactionState")
func transactionState(_ value: AnyObject, _ number: Int) -> Int { payments(value).list.state(number)?.rawValue ?? 0 }

@_cdecl("SKEndTransaction")
func endTransaction(_ value: AnyObject, _ number: Int, _ state: Int) -> Bool {
    PaymentList.State(rawValue: state).map { payments(value).list.end(number, $0) } ?? false
}

@_cdecl("SKFinishTransaction")
func finishTransaction(_ value: AnyObject, _ number: Int) -> Int { payments(value).list.finish(number).rawValue }

#if !os(macOS)
private let lock = NSLock()
nonisolated(unsafe) private var attribution = AdAttribution()

@_cdecl("SKCheckConversionValue")
func checkConversionValue(_ value: Int) -> Int { AdAttribution.check(conversionValue: value)?.rawValue ?? -1 }

@_cdecl("SKChangeImpression")
func changeImpression(_ impression: NSObject, _ begins: Bool) -> Int {
    func text(_ key: String) -> String? { impression.value(forKey: key) as? String }
    func number(_ key: String) -> Int? { (impression.value(forKey: key) as? NSNumber)?.intValue }
    var ad = AdAttribution.Impression()
    ad.network = text("adNetworkIdentifier")
    ad.identifier = text("adImpressionIdentifier")
    ad.signature = text("signature")
    ad.version = text("version")
    ad.sourceApp = number("sourceAppStoreItemIdentifier")
    ad.advertisedApp = number("advertisedAppStoreItemIdentifier")
    ad.campaign = number("adCampaignIdentifier")
    ad.source = number("sourceIdentifier")
    ad.timestamp = number("timestamp")
    return lock.withLock { begins ? attribution.begin(ad) : attribution.end(ad) }?.rawValue ?? -1
}
#endif
