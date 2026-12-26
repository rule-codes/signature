#if RSA
    internal import IETF_RFC_5280
    internal import IETF_RFC_5958
    internal import IETF_RFC_7468
    public import IETF_RFC_8017
    internal import ISO_8824_1
    internal import ISO_8825_1

    extension Signature.RSA {

        public struct Key: Hashable, Sendable {
            let secret: IETF.RFC.`8017`.PrivateKey

            public init(_ secret: IETF.RFC.`8017`.PrivateKey) {
                self.secret = secret
            }
        }
    }

    extension Signature.RSA.Key {

        public init(pem text: some StringProtocol) throws(Error) {
            let message: IETF.RFC.`7468`.Message
            do throws(IETF.RFC.`7468`.Error) {
                message = try IETF.RFC.`7468`.Message(ascii: text)
            } catch {
                throw .malformed
            }
            do throws(ISO.`8824`.`1`.Error) {
                switch message.label.description {
                case "RSA PRIVATE KEY":
                    self.init(try IETF.RFC.`8017`.PrivateKey(derEncoded: message.contents))

                case IETF.RFC.`7468`.Label.privateKey.description:
                    let wrapped = try IETF.RFC.`5958`.OneAsymmetricKey(derEncoded: message.contents)
                    guard wrapped.privateKeyAlgorithm.algorithm == IETF.RFC.`8017`.Identifier.rsaEncryption else { throw .invalidASN1Object(reason: "another algorithm") }
                    self.init(try IETF.RFC.`8017`.PrivateKey(derEncoded: wrapped.privateKey))

                default:
                    throw .invalidASN1Object(reason: "another label")
                }
            } catch {
                throw .malformed
            }
        }

        public var verifier: IETF.RFC.`8017`.Key { secret.publicKey }
    }

    extension Signature.RSA.Key: CustomStringConvertible {
        public var description: Swift.String { "Signature.RSA.Key(redacted)" }
    }

    extension Signature.RSA.Key: CustomDebugStringConvertible {
        public var debugDescription: Swift.String { description }
    }

    extension Signature.RSA.Key: CustomReflectable {
        public var customMirror: Mirror { Mirror(self, children: [:]) }
    }
#endif
