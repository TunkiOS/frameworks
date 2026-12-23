import Foundation
import StoreKit

// A program without a store, against a build of this framework.

func check(_ condition: Bool, _ what: String, line: UInt = #line) { precondition(condition, "\(what) (line \(line))") }
func wait(_ what: String, line: UInt = #line, until condition: () -> Bool) {
    let end = Date(timeIntervalSinceNow: 20)
    while !condition(), end.timeIntervalSinceNow > 0 { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
    check(condition(), what, line: line)
}

func payments() {
    let payment = SKMutablePayment()
    check(payment.quantity == 1 && payment.applicationUsername == nil && !payment.simulatesAskToBuyInSandbox, "a new payment")
    payment.productIdentifier = "a"
    payment.quantity = 3
    let copy = payment.copy() as! SKPayment
    check(!(copy is SKMutablePayment) && copy == payment && copy.hash == payment.hash && copy.quantity == 3, "a copy")
    payment.quantity = 2
    check(copy != payment && copy.quantity == 3 && (copy.mutableCopy() as! SKMutablePayment) == copy, "its values are its own")
}

final class Observer: NSObject, SKPaymentTransactionObserver {
    var states: [SKPaymentTransactionState] = [], removed = 0, restored = false
    var last: SKPaymentTransaction?
    func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        states += transactions.map(\.transactionState)
        last = transactions.last
    }
    func paymentQueue(_ queue: SKPaymentQueue, removedTransactions transactions: [SKPaymentTransaction]) { removed += transactions.count }
    func paymentQueueRestoreCompletedTransactionsFinished(_ queue: SKPaymentQueue) { restored = true }
}

func queue() {
    let queue = SKPaymentQueue.default(), observer = Observer(), payment = SKMutablePayment()
    check(queue === SKPaymentQueue.default() && !SKPaymentQueue.canMakePayments() && queue.storefront == nil, "the queue")
    queue.add(observer)
    queue.add(observer)
    check(queue.transactionObservers.count == 1, "an observer is there once")
    payment.productIdentifier = "a"
    queue.add(payment)
    payment.productIdentifier = "b"
    check(queue.transactions.count == 1 && queue.transactions[0].transactionState == .purchasing, "a payment")
    wait("it fails") { observer.states == [.purchasing, .failed] }
    let transaction = observer.last!
    check((transaction.error as? SKError)?.code == .paymentNotAllowed && transaction.payment.productIdentifier == "a", "why it failed")
    check(queue.transactions == [transaction] && transaction.transactionIdentifier == nil, "it stays")
    queue.finishTransaction(transaction)
    queue.finishTransaction(transaction)
    wait("it is removed") { observer.removed == 1 && queue.transactions.isEmpty }
    check(transaction.transactionState == .failed, "it keeps its state")
    queue.restoreCompletedTransactions()
    wait("nothing to restore") { observer.restored }
    queue.remove(observer)
    check(queue.transactionObservers.isEmpty && observer.removed == 1, "no observer")
}

final class Products: NSObject, SKProductsRequestDelegate {
    var log: [String] = []
    func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
        log.append("\(response.products.count) \(response.invalidProductIdentifiers.joined())")
    }
    func requestDidFinish(_ request: SKRequest) { log.append("finished") }
    func request(_ request: SKRequest, didFailWithError error: Error) { log.append("failed \((error as NSError).code)") }
}

func requests() {
    let delegate = Products(), cancelled = SKProductsRequest(productIdentifiers: ["c"])
    cancelled.delegate = delegate
    cancelled.start()
    cancelled.cancel()
    let request = SKProductsRequest(productIdentifiers: ["b", "a"])
    request.delegate = delegate
    request.start()
    wait("the products") { delegate.log == ["0 ab", "finished"] }
    let receipt = SKReceiptRefreshRequest(receiptProperties: [SKReceiptPropertyIsExpired: true])
    check(receipt.receiptProperties?.count == 1, "the properties")
    receipt.delegate = delegate
    receipt.start()
    wait("no receipt") { delegate.log.last == "failed 1" }
}

func services() {
    var code: Int?
    SKStoreProductViewController().loadProduct(withParameters: [SKStoreProductParameterITunesItemIdentifier: 1]) { loaded, error in code = loaded ? nil : (error as NSError?)?.code }
    wait("no product to show") { code == SKError.storeProductNotAvailable.rawValue }
}

#if targetEnvironment(macCatalyst)
func ads() {
    var codes: [Int] = []
    func note(_ error: Error?) { codes.append((error as NSError?)?.code ?? -1) }
    SKAdNetwork.updatePostbackConversionValue(63, completionHandler: note)
    SKAdNetwork.updatePostbackConversionValue(64, coarseValue: .high, lockWindow: true, completionHandler: note)
    let ad = SKAdImpression()
    SKAdNetwork.startImpression(ad, completionHandler: note)
    ad.adNetworkIdentifier = "example.skadnetwork"
    ad.adImpressionIdentifier = "a"
    ad.signature = "b"
    ad.version = "4.0"
    ad.sourceIdentifier = 1234
    ad.sourceAppStoreItemIdentifier = 1
    ad.advertisedAppStoreItemIdentifier = 2
    ad.timestamp = 3
    SKAdNetwork.endImpression(ad, completionHandler: note)
    SKAdNetwork.startImpression(ad, completionHandler: note)
    SKAdNetwork.endImpression(ad, completionHandler: note)
    wait("the answers") { codes == [-1, 6, 2, 4, -1, -1] }

    let overlay = SKOverlay.AppConfiguration(appIdentifier: "1", position: .bottomRaised)
    overlay.setAdditionalValue("v", forKey: "k")
    check(overlay.additionalValue(forKey: "k") as? String == "v" && overlay.position == .bottomRaised, "an overlay's values")
}
ads()
#endif

for test in [payments, queue, requests, services] { test() }
print("StoreKit tests passed")
