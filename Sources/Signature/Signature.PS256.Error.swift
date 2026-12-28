#if RSA
    extension Signature.PS256 {

        public enum Error: Swift.Error, Hashable, CustomStringConvertible {

            case unsigned
        }
    }

    extension Signature.PS256.Error {
        public var description: Swift.String {
            switch self {
            case .unsigned: "the key gave no signature that its own public half verifies"
            }
        }
    }
#endif
