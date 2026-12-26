#if RSA
    extension Signature.RSA.Key {

        public enum Error: Swift.Error, Hashable, CustomStringConvertible {

            case malformed
        }
    }

    extension Signature.RSA.Key.Error {
        public var description: Swift.String {
            switch self {
            case .malformed: "the text is not one RSA private key in PEM armour"
            }
        }
    }
#endif
