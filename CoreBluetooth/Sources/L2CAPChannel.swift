import Foundation

@objc @implementation
extension CBL2CAPChannel {
    public override init() { super.init() }

    fileprivate var remote: CBPeer?
    fileprivate var input: InputStream?
    fileprivate var output: OutputStream?
    fileprivate var number: UInt16 = 0

    var peer: CBPeer { remote! }
    var inputStream: InputStream { input! }
    var outputStream: OutputStream { output! }
    @objc(PSM)
    var psm: UInt16 { number }
}

extension CBL2CAPChannel {
    /// Makes a channel object over a pair of streams.
    @nonobjc convenience init(peer: CBPeer, input: InputStream, output: OutputStream, psm: UInt16) {
        self.init()
        remote = peer
        self.input = input
        self.output = output
        number = psm
    }
}
