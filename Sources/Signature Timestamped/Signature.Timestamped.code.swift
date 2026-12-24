internal import Byte
internal import IETF_RFC_2104
internal import IETF_RFC_4648
public import Signature

extension Signature.Timestamped {
    public init(moment: String, code: [UInt8]) {
        self.init(moment: moment, codes: [code.lazy.map(Byte.init(bitPattern:)).hex.encoded(case: .lower)])
    }

    public init(of message: [UInt8], moment: String, secret: String) {
        self.init(moment: moment, code: Self.code(of: message, moment: moment, secret: secret))
    }

    public static func code(of message: [UInt8], moment: String, secret: String) -> [UInt8] {
        IETF.RFC.`2104`.HMAC(.sha256).code(for: signed(message, at: moment), key: Array(secret.utf8))
    }

    public func signs(_ message: [UInt8], secret: String) -> Bool {
        let signed = Self.signed(message, at: moment)
        let key = Array(secret.utf8)
        return codes.contains { code in
            guard let bytes = Self.bytes(code), bytes.count == 32 else { return false }
            return IETF.RFC.`2104`.HMAC(.sha256).verify(bytes, for: signed, key: key)
        }
    }

    public static func verifies(_ code: [UInt8], of message: [UInt8], moment: String, secret: String) -> Bool {
        IETF.RFC.`2104`.HMAC(.sha256).verify(code, for: signed(message, at: moment), key: Array(secret.utf8))
    }

    public static func bytes(_ code: String) -> [UInt8]? {
        guard let bytes = IETF.RFC.`4648`.Base16.decode(code, prefix: .rejected), !bytes.isEmpty, bytes.hex.encoded(case: .lower) == code else {
            return nil
        }
        return bytes.map(\.bitPattern)
    }

    static func signed(_ message: [UInt8], at moment: String) -> [UInt8] {
        var signed: [UInt8] = []
        signed.reserveCapacity(moment.utf8.count + 1 + message.count)
        signed.append(contentsOf: moment.utf8)
        signed.append(0x2E)
        signed.append(contentsOf: message)
        return signed
    }
}
