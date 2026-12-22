public import Byte
internal import IETF_RFC_4648

extension Signature.RSA {

    public struct Key {
        public let der: [Byte]

        public init(der: [Byte]) {
            self.der = der
        }
    }
}

extension Signature.RSA.Key {

    public init(pem: Swift.String) throws(Error) {
        var body = ""
        var inside = false
        var pkcs8 = false
        var rest = Swift.Substring(pem)
        while !rest.isEmpty {
            let end = rest.firstIndex(of: "\n") ?? rest.endIndex
            let line = rest[..<end]
            rest = end == rest.endIndex ? rest[end...] : rest[rest.index(after: end)...]
            if line.isEmpty { continue }
            let trimmed = Self.trimmed(line)
            if trimmed.hasPrefix("-----BEGIN") {
                inside = true
                pkcs8 = !trimmed.hasPrefix("-----BEGIN RSA PRIVATE KEY")
                continue
            }
            if trimmed.hasPrefix("-----END") { break }
            if inside { body += trimmed }
        }
        guard inside, !body.isEmpty, let decoded = [Byte](base64Encoded: body) else {
            throw .malformed
        }
        self.der = pkcs8 ? try Self.unwrap(decoded) : decoded
    }

    public static func unwrap(_ der: [Byte]) throws(Error) -> [Byte] {
        var cursor = 0

        func length() throws(Error) -> Swift.Int {
            guard cursor < der.count else { throw .malformed }
            let first = UInt8(bitPattern: der[cursor])
            cursor += 1
            guard first & 0x80 != 0 else { return Swift.Int(first) }
            let count = Swift.Int(first & 0x7F)
            guard count > 0, count <= 4, cursor + count <= der.count else { throw .malformed }
            var value = 0
            for _ in 0..<count {
                value = value << 8 | Swift.Int(UInt8(bitPattern: der[cursor]))
                cursor += 1
            }
            return value
        }

        func expect(_ tag: Byte) throws(Error) -> Swift.Int {
            guard cursor < der.count, der[cursor] == tag else { throw .malformed }
            cursor += 1
            return try length()
        }

        _ = try expect(Byte(bitPattern: 0x30))
        let versionLength = try expect(Byte(bitPattern: 0x02))
        cursor += versionLength
        let algorithmLength = try expect(Byte(bitPattern: 0x30))
        cursor += algorithmLength
        let keyLength = try expect(Byte(bitPattern: 0x04))
        guard cursor >= 0, cursor + keyLength <= der.count else { throw .malformed }
        return Array(der[cursor..<(cursor + keyLength)])
    }

    private static func trimmed(_ line: Swift.Substring) -> Swift.Substring {
        var slice = line
        while let first = slice.first,
            first == " " || first == "\n" || first == "\r" || first == "\t"
        {
            slice = slice.dropFirst()
        }
        while let last = slice.last,
            last == " " || last == "\n" || last == "\r" || last == "\t"
        {
            slice = slice.dropLast()
        }
        return slice
    }
}

extension Signature.RSA.Key: Swift.Sendable {}
extension Signature.RSA.Key: Swift.Equatable {}
extension Signature.RSA.Key: Swift.Hashable {}
