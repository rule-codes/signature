#if RSA
    import Byte
    import IETF_RFC_4648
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

        static func bytes(_ hexadecimal: String) throws -> [UInt8] {
            try #require(IETF.RFC.`4648`.Base16.decode(hexadecimal, prefix: .rejected)).map(\.bitPattern)
        }

        static func short() throws -> IETF.RFC.`8017`.PrivateKey {
            try #require(
                IETF.RFC.`8017`.PrivateKey(
                    modulus: try Self.bytes("8c84d652b7042099dc04eed18c1fb5a2d93451a521ce7a722dd1d982fadf187555850f42729ae07ca6fe7b3db1e9f703a8aba3909ffd1d91568d8fcc74842923"),
                    publicExponent: [1, 0, 1],
                    privateExponent: try Self.bytes("0009458fe73ee3ab1859b6cef1a286e4085c0a207d8a74bca5dde6289d1f8cbf79d0b9f64a8c2d327f88e53c8a3d20a2c008c3f78d96ab3cbb1b7f2da2041861"),
                    prime1: try Self.bytes("b32bd8832208de80bdea37b93b6e39535c5d0e1d87d9c06c32e6e510ac31877f"),
                    prime2: try Self.bytes("c8c601cd3aa5cfd3bab14e800757117724a3db39476235e0ea5ac57348f2105d"),
                    exponent1: try Self.bytes("2ad179a6ad058d971acbd49151e09f968a663aaf57fdf3fc6795c27c5f8a5ea5"),
                    exponent2: try Self.bytes("c4f01d424f7de80f3af8c314a89e8a5e410d8d737106efecb054db8b8b090e6d"),
                    coefficient: try Self.bytes("0d06b519deab76c3d5d060df6f3e30b4d396c69e86b04d8f2b0a0b0be0b26cff")
                )
            )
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

        @Test
        func `two PSS signatures over one message differ and the key's public half verifies both, and no other message`() throws {
            let key = try Self.invented.get().key
            let message = [Byte](utf8: "header.claims")
            let first = try Signature.PS256.sign(message: message, key: key).map(\.bitPattern)
            let second = try Signature.PS256.sign(message: message, key: key).map(\.bitPattern)
            let scheme = IETF.RFC.`8017`.RSASSA.PSS(.sha256)

            #expect(first != second)
            #expect(scheme.verify(first, for: Array("header.claims".utf8), key: key.verifier))
            #expect(scheme.verify(second, for: Array("header.claims".utf8), key: key.verifier))
            #expect(!scheme.verify(first, for: Array("header.other".utf8), key: key.verifier))
        }

        @Test
        func `the salt of a PSS signature is 32 bytes, and no other length verifies it`() throws {
            let key = try Self.invented.get().key
            let message = Array("header.claims".utf8)
            let signature = try Signature.PS256.sign(message: [Byte](utf8: "header.claims"), key: key).map(\.bitPattern)

            #expect(IETF.RFC.`8017`.RSASSA.PSS(.sha256, saltLength: 32).verify(signature, for: message, key: key.verifier))
            #expect(!IETF.RFC.`8017`.RSASSA.PSS(.sha256, saltLength: 20).verify(signature, for: message, key: key.verifier))
            #expect(!IETF.RFC.`8017`.RSASSA.PSS(.sha256, saltLength: 33).verify(signature, for: message, key: key.verifier))
        }

        @Test
        func `the same random numbers give the same PSS signature`() throws {
            struct Counting: RandomNumberGenerator {
                var state: UInt64 = 0

                mutating func next() -> UInt64 {
                    state &+= 0x9e37_79b9_7f4a_7c15
                    return state
                }
            }

            let key = try Self.invented.get().key
            let message = [Byte](utf8: "header.claims")
            var one = Counting()
            var other = Counting()
            let first = try Signature.PS256.sign(message: message, key: key, using: &one)
            let second = try Signature.PS256.sign(message: message, key: key, using: &other)

            #expect(first == second)
        }

        @Test(arguments: [
            "", "not a key", armoured("RSA PRIVATE KEY", ""), armoured("RSA PRIVATE KEY", "MAMCAQA="), armoured("PRIVATE KEY", "MAMCAQA="),
            armoured("CERTIFICATE", "MAMCAQA="),
        ])
        func `text that is not one RSA private key is refused`(text: String) {
            #expect(throws: Signature.RSA.Key.Error.malformed) { try Signature.RSA.Key(pem: text) }
        }

        @Test
        func `a wrapped key that states another algorithm is refused`() throws {
            let wrapped = try Self.invented.get().pkcs8
            let other = wrapped.replacing("9w0BAQEF", with: "9w0BAQIF")

            #expect(other != wrapped)
            #expect(throws: Signature.RSA.Key.Error.malformed) { try Signature.RSA.Key(pem: other) }
        }

        @Test
        func `a key whose first prime is a product of two gives an error and no wrong signature`() throws {
            let faulty = try Self.short()

            #expect(throws: Signature.RS256.Error.unsigned) {
                try Signature.RS256.sign(message: [Byte](utf8: "header.claims"), key: Signature.RSA.Key(faulty))
            }
        }

        @Test
        func `a key too short for a hash and a salt of 32 bytes gives an error and no PSS signature`() throws {
            let key = Signature.RSA.Key(try Self.short())

            #expect(throws: Signature.PS256.Error.unsigned) {
                try Signature.PS256.sign(message: [Byte](utf8: "header.claims"), key: key)
            }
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
            #expect(Signature.PS256.Error.unsigned.description == "the key gave no signature that its own public half verifies")
        }
    }
#endif
