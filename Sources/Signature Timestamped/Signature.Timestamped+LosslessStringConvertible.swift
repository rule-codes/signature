public import Signature

extension Signature.Timestamped: LosslessStringConvertible {
    public init?(_ description: String) {
        var moment: String?
        var codes: [String] = []
        var rest: Substring? = Substring(description)
        while let text = rest {
            let part: Substring
            if let comma = text.firstIndex(of: ",") {
                part = text[..<comma]
                rest = text[text.index(after: comma)...]
            } else {
                part = text
                rest = nil
            }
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
        text.reserveCapacity(codes.reduce(2 &+ moment.utf8.count) { $0 &+ 4 &+ $1.utf8.count })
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
