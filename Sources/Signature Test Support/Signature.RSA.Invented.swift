#if RSA
    internal import Byte_Test_Support
    internal import IETF_RFC_4648
    internal import IETF_RFC_5280
    internal import IETF_RFC_5958
    internal import IETF_RFC_8017
    internal import ISO_8824_1
    internal import ISO_8825_1
    internal import Integer
    public import Signature

    extension Signature.RSA {

        public struct Invented: Hashable, Sendable {
            public let pkcs1: Swift.String

            public let pkcs8: Swift.String

            public let key: Key
        }
    }

    extension Signature.RSA.Invented {

        public init(using generator: inout some RandomNumberGenerator) throws(Signature.RSA.Key.Error) {
            do {
                let numbers = try Self.numbers(using: &generator)
                let der = Self.der(numbers)
                let wrapped = IETF.RFC.`5958`.OneAsymmetricKey(
                    privateKeyAlgorithm: .init(algorithm: IETF.RFC.`8017`.Identifier.rsaEncryption, parameters: try .init(erasing: ISO.`8824`.`1`.Null())),
                    privateKey: der,
                    attributes: nil,
                    publicKey: nil
                )
                var serializer = ISO.`8825`.`1`.DER.Serializer()
                try serializer.serialize(wrapped)
                self.pkcs1 = Self.armoured("RSA PRIVATE KEY", der)
                self.pkcs8 = Self.armoured("PRIVATE KEY", serializer.serializedBytes)
                self.key = try Signature.RSA.Key(pem: pkcs8)
            } catch {
                throw .malformed
            }
        }

        static func armoured(_ label: Swift.String, _ der: [UInt8]) -> Swift.String {
            "-----BEGIN \(label)-----\n\([Byte](bitPatterns: der).base64.encoded())\n-----END \(label)-----\n"
        }

        static func numbers(using generator: inout some RandomNumberGenerator) throws(Integer.Error) -> [Integer] {
            let exponent = Integer(65_537)
            while true {
                let p = try prime(using: &generator)
                let q = try prime(using: &generator)
                let (before, after) = (p - 1, q - 1)
                guard p != q,
                    let inverse = try exponent.inverse(modulo: before * after),
                    let coefficient = try q.inverse(modulo: p)
                else { continue }
                let first = try inverse.quotientAndRemainder(dividingBy: before).remainder
                let second = try inverse.quotientAndRemainder(dividingBy: after).remainder
                return [0, p * q, exponent, inverse, p, q, first, second, coefficient]
            }
        }

        static func der(_ numbers: [Integer]) -> [UInt8] {
            var serializer = ISO.`8825`.`1`.DER.Serializer()
            serializer.appendConstructedNode(identifier: .sequence) { sequence in
                for number in numbers {
                    sequence.appendPrimitiveNode(identifier: .integer) { content in
                        let bytes = number.magnitude.bytes.map(\.bitPattern)
                        if (bytes.first ?? 0x80) & 0x80 != 0 { content.append(0) }
                        content.append(contentsOf: bytes)
                    }
                }
            }
            return serializer.serializedBytes
        }

        static func prime(using generator: inout some RandomNumberGenerator) throws(Integer.Error) -> Integer {
            while true {
                let start = Integer(Integer.Natural(3) << 510 + (Integer.Natural.random(length: 509, using: &generator) ?? 0) << 1 + 1)
                for step in stride(from: 0, to: 4096, by: 2) {
                    let candidate = start + Integer(step)
                    if try !Self.hasSmallDivisor(candidate), candidate.magnitude.primality != .rejected { return candidate }
                }
            }
        }

        static func hasSmallDivisor(_ candidate: Integer) throws(Integer.Error) -> Bool {
            for divisor in divisors where try candidate.quotientAndRemainder(flooredBy: divisor).remainder == 0 { return true }
            return false
        }

        static let divisors: [UInt] = (3..<2000).filter { number in !(2..<number).contains { $0 * $0 <= number && number.isMultiple(of: $0) } }
    }
#endif
