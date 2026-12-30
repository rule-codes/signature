#if RSA
    public import Byte
    internal import IETF_RFC_8017

    extension Signature {

        public enum PS256 {}
    }

    extension Signature.PS256 {

        public static func sign(message: [Byte], key: Signature.RSA.Key) throws(Error) -> [Byte] {
            var generator = SystemRandomNumberGenerator()
            return try sign(message: message, key: key, using: &generator)
        }

        public static func sign(
            message: [Byte],
            key: Signature.RSA.Key,
            using generator: inout some RandomNumberGenerator
        ) throws(Error) -> [Byte] {
            let scheme = IETF.RFC.`8017`.RSASSA.PSS(.sha256)
            guard let signature = scheme.sign(message.map({ $0.bitPattern }), key: key.secret, using: &generator) else { throw .unsigned }
            return signature.map(Byte.init(bitPattern:))
        }
    }
#endif
