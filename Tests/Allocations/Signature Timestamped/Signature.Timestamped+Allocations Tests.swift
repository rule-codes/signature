#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Signature
    import Signature_Timestamped
    import Testing

    extension Allocations {
        @Test
        func `A header holds its codes as text in an array`() {
            let message = Array("{}".utf8)
            let code = Signature.Timestamped.code(of: message, moment: "1", secret: "k")
            let signature = Signature.Timestamped(of: message, moment: "1", secret: "k")
            Self.record("Signature.Timestamped.init(moment:code:)", expected: 2) {
                Benchmark.consume(Signature.Timestamped(moment: "1", code: code))
            }
            Self.record("Signature.Timestamped.init(of:moment:secret:)", expected: 2) {
                Benchmark.consume(Signature.Timestamped(of: message, moment: "1", secret: "k"))
            }
            Self.record("Signature.Timestamped.signs(_:secret:)", expected: 0) {
                Benchmark.consume(signature.signs(message, secret: "k"))
            }
            Self.record("Signature.Timestamped.verifies(_:of:moment:secret:)", expected: 0) {
                Benchmark.consume(Signature.Timestamped.verifies(code, of: message, moment: "1", secret: "k"))
            }
        }
    }
#endif
