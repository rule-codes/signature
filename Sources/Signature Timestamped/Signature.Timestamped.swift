public import Signature

extension Signature {
    public struct Timestamped: Hashable, Sendable {
        public let moment: String

        public let codes: [String]

        public init(moment: String, codes: [String]) {
            self.moment = moment
            self.codes = codes
        }
    }
}
