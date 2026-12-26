#if RSA
    import Byte
    import IETF_RFC_8017
    import Signature
    import Signature_Test_Support
    import Testing

    @Suite
    struct `Signature Tests` {
        static let invented = Result {
            var generator = SystemRandomNumberGenerator()
            return try Signature.RSA.Invented(using: &generator)
        }

        static func armoured(_ label: String, _ body: String) -> String {
            "-----BEGIN \(label)-----\n\(body)\n-----END \(label)-----\n"
        }
    }

    extension `Signature Tests` {
        @Test
        func `a message is signed so that the key's public half verifies it, and no other message`() throws {
            let key = try Self.invented.get().key
            let signature = try Signature.RS256.sign(message: [Byte](utf8: "header.claims"), key: key).map(\.bitPattern)
            let scheme = IETF.RFC.`8017`.RSASSA.PKCS1(.sha256)

            #expect(scheme.verify(signature, for: Array("header.claims".utf8), key: key.verifier))
            #expect(!scheme.verify(signature, for: Array("header.other".utf8), key: key.verifier))
        }

        @Test
        func `both armours of one key are the same key, also with other line breaks`() throws {
            let invented = try Self.invented.get()

            #expect(try Signature.RSA.Key(pem: invented.pkcs1) == invented.key)
            #expect(try Signature.RSA.Key(pem: invented.pkcs8) == invented.key)
            #expect(try Signature.RSA.Key(pem: invented.pkcs8.split(separator: "\n").joined(separator: "\r\n") + "\r\n") == invented.key)
        }

        @Test(arguments: [
            "", "not a key", armoured("RSA PRIVATE KEY", ""), armoured("RSA PRIVATE KEY", "MAMCAQA="), armoured("PRIVATE KEY", "MAMCAQA="),
            armoured("CERTIFICATE", "MAMCAQA="),
        ])
        func `text that is not one RSA private key is refused`(text: String) {
            #expect(throws: Signature.RSA.Key.Error.malformed) { try Signature.RSA.Key(pem: text) }
        }

        @Test
        func `no printed form of a key holds the key`() throws {
            let key = try Self.invented.get().key
            var shown = String(describing: key) + String(reflecting: key)
            dump(key, to: &shown)

            #expect(shown.contains("redacted"))
            #expect(!shown.contains("modulus") && !shown.contains("exponent"))
        }

        @Test
        func `each error says what failed`() {
            #expect(Signature.RSA.Key.Error.malformed.description == "the text is not one RSA private key in PEM armour")
            #expect(Signature.RS256.Error.unsigned.description == "the key gave no signature that its own public half verifies")
        }
    }
#endif
