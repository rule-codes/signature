public import Signature

extension Signature.Timestamped: LosslessStringConvertible {
    public init?(_ description: String) {
        var moment: String?
        var codes: [String] = []
        var rest = Substring(description)
        while !rest.isEmpty {
            let end = rest.firstIndex(of: ",") ?? rest.endIndex
            let part = rest[..<end]
            rest = end == rest.endIndex ? rest[end...] : rest[rest.index(after: end)...]
            guard let equals = part.firstIndex(of: "=") else { continue }
            let name = Self.trimmed(part[..<equals])
            let value = Self.trimmed(part[part.index(after: equals)...])
            if name == "t" {
                guard moment == nil, !value.isEmpty else { return nil }
                moment = value
            }
            if name == "v1", !value.isEmpty { codes.append(value) }
        }
        guard let moment, !codes.isEmpty else { return nil }
        self.init(moment: moment, codes: codes)
    }

    public var description: String {
        var text = "t="
        text.reserveCapacity(2 + moment.utf8.count + codes.reduce(0) { $0 + 4 + $1.utf8.count })
        text += moment
        for code in codes {
            text += ",v1="
            text += code
        }
        return text
    }

    static func trimmed(_ text: Substring) -> String {
        let blank: (Character) -> Bool = { $0 == " " || $0 == "\t" }
        return text.contains(where: blank) ? String(text.filter { !blank($0) }) : String(text)
    }
}
