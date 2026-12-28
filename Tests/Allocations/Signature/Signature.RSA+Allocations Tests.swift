#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Signature
    import Signature_Test_Support
    import Testing

    extension Allocations {
        @Test
        func `An RSA key and its signature`() throws {
            var generator = SystemRandomNumberGenerator()
            let key = try Signature.RSA.Invented(using: &generator).key
            let message = [Byte](utf8: "header.claims")
            Self.record("Signature.RSA.Key.init(pem:)", expected: 36) {
                do throws(Signature.RSA.Key.Error) {
                    Benchmark.consume(try Signature.RSA.Key(pem: "not a key"))
                } catch {}
            }
            Self.record("Signature.RSA.Key.description", expected: 0) { Benchmark.consume(key.description) }
            Self.record("Signature.RSA.Key.debugDescription", expected: 0) { Benchmark.consume(key.debugDescription) }
            Self.record("Signature.RSA.Key.verifier", expected: 0) { Benchmark.consume(key.verifier) }
            Self.record("Signature.RS256.sign(message:key:)", expected: 75) {
                do throws(Signature.RS256.Error) {
                    Benchmark.consume(try Signature.RS256.sign(message: message, key: key))
                } catch {}
            }
            Self.record("Signature.PS256.sign(message:key:)", expected: 84) {
                do throws(Signature.PS256.Error) {
                    Benchmark.consume(try Signature.PS256.sign(message: message, key: key))
                } catch {}
            }
            Self.record("Signature.PS256.sign(message:key:using:)", expected: 84) {
                do throws(Signature.PS256.Error) {
                    Benchmark.consume(try Signature.PS256.sign(message: message, key: key, using: &generator))
                } catch {}
            }
            Self.record("Signature.PS256.Error.description", expected: 0) { Benchmark.consume(Signature.PS256.Error.unsigned.description) }
        }
    }
#endif
