import Signature
import Signature_Timestamped
import Testing

@Suite
struct `Signature.Timestamped Tests` {
    static let message = Array("{}".utf8)
    static let code = "3dd49b2593d0f9a349e9e71c4bde3e2b862c2be4003fe9b4ba81332029310158"

    @Test
    func `the code is HMAC-SHA256 of the moment, a dot and the message, in lowercase hexadecimal`() {
        let signature = Signature.Timestamped(of: Self.message, moment: "1", secret: "k")

        #expect(signature.description == "t=1,v1=" + Self.code)
        #expect(Signature.Timestamped(signature.description) == signature)
        #expect(signature.signs(Self.message, secret: "k"))
        #expect(!signature.signs(Self.message, secret: "l"))
    }

    @Test
    func `a header states a moment once and each code, with blanks and other names passed over`() {
        #expect(Signature.Timestamped("t=a, v1=b ,v0=c,v1=d,e") == .init(moment: "a", codes: ["b", "d"]))
        for header in ["", "t=1", "v1=a", "t=,v1=a", "t=1,v1=", "t=1,t=1,v1=a"] {
            #expect(Signature.Timestamped(header) == nil, "\(header)")
        }
    }

    @Test
    func `only a whole code signs, and a leading half is verified as bytes`() throws {
        let short = String(Self.code.prefix(32))
        for code in [short, Self.code.uppercased(), Self.code + "00", " "] {
            #expect(!Signature.Timestamped(moment: "1", codes: [code]).signs(Self.message, secret: "k"), "\(code)")
        }
        let bytes = try #require(Signature.Timestamped.bytes(short))
        #expect(Signature.Timestamped.verifies(bytes, of: Self.message, moment: "1", secret: "k"))
        #expect(!Signature.Timestamped.verifies(Array(bytes.dropLast()), of: Self.message, moment: "1", secret: "k"))
    }

    @Test
    func `hexadecimal is read only as pairs of lowercase digits`() {
        #expect(Signature.Timestamped.bytes("00af") == [0x00, 0xAF])
        for code in ["", "a", "AF", "0x00", "00 af", "é"] {
            #expect(Signature.Timestamped.bytes(code) == nil, "\(code)")
        }
    }

    @Test
    func `a window holds both directions and no moment too far to subtract`() {
        #expect(Signature.Timestamped.isWithin(300, 1_000, of: 1_300))
        #expect(Signature.Timestamped.isWithin(300, 1_000, of: 700))
        #expect(!Signature.Timestamped.isWithin(300, 1_000, of: 1_301))
        #expect(!Signature.Timestamped.isWithin(300, .min, of: 1_000))
        #expect(!Signature.Timestamped.isWithin(-1, 0, of: 0))
    }

    @Test
    func `a code given as bytes is stated in lowercase hexadecimal`() {
        let code = Signature.Timestamped.code(of: Self.message, moment: "1", secret: "k")

        #expect(code == Signature.Timestamped.bytes(Self.code))
        #expect(Signature.Timestamped(moment: "1", code: code).codes == [Self.code])
    }
}
