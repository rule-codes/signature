#if RSA
    public import Byte
    internal import IETF_RFC_8017

    extension Signature {

        public enum RS256 {}
    }

    extension Signature.RS256 {

        public static func sign(message: [Byte], key: Signature.RSA.Key) throws(Error) -> [Byte] {
            guard let signature = IETF.RFC.`8017`.RSASSA.PKCS1(.sha256).sign(message.map({ $0.bitPattern }), key: key.secret) else { throw .unsigned }
            return signature.map(Byte.init(bitPattern:))
        }
    }
#endif
