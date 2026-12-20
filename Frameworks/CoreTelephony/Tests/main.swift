import Foundation
import CoreTelephony

let network = CTTelephonyNetworkInfo()
precondition(network.subscriberCellularProvider == nil)
precondition(network.currentRadioAccessTechnology == nil)
precondition(network.dataServiceIdentifier == nil)
precondition(CTCallCenter().currentCalls == nil)
