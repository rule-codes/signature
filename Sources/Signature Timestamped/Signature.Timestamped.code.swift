internal import Byte
internal import IETF_RFC_2104
internal import IETF_RFC_4648
internal import NIST_FIPS_180
public import Signature

extension Signature.Timestamped {
    public init(moment: String, code: [UInt8]) {
        self.init(moment: moment, codes: [code.lazy.map(Byte.init(bitPattern:)).hex.encoded(case: .lower)])
    }

    public init(of message: [UInt8], moment: String, secret: String) {
        self.init(moment: moment, codes: [Self.hmac(of: message, at: moment, secret: secret).finalize().hex])
    }

    public static func code(of message: [UInt8], moment: String, secret: String) -> [UInt8] {
        let digest = hmac(of: message, at: moment, secret: secret).finalize()
        let bytes = digest.span
        var code: [UInt8] = []
        code.reserveCapacity(bytes.count)
        for index in bytes.indices {
            code.append(bytes[index].bitPattern)
        }
        return code
    }

    public func signs(_ message: [UInt8], secret: String) -> Bool {
        let expected = Self.hmac(of: message, at: moment, secret: secret).finalize()
        return codes.contains { NIST.FIPS.`180`.Digest(hex: $0) == expected }
    }

    public static func verifies(_ code: [UInt8], of message: [UInt8], moment: String, secret: String) -> Bool {
        hmac(of: message, at: moment, secret: secret).verify(code.span)
    }

    public static func bytes(_ code: String) -> [UInt8]? {
        guard let bytes = IETF.RFC.`4648`.Base16.decode(code, prefix: .rejected), !bytes.isEmpty, bytes.hex.encoded(case: .lower) == code else {
            return nil
        }
        return bytes.map { $0.bitPattern }
    }

    static func hmac(of message: [UInt8], at moment: String, secret: String) -> IETF.RFC.`2104`.HMAC.SHA256 {
        var hmac = IETF.RFC.`2104`.HMAC.SHA256(key: secret.utf8.span)
        let dot: InlineArray<1, UInt8> = [0x2E]
        hmac.update(moment.utf8.span)
        hmac.update(dot.span)
        hmac.update(message.span)
        return hmac
    }
}
