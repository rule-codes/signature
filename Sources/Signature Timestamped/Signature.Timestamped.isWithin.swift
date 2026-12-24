public import Signature

extension Signature.Timestamped {
    public static func isWithin(_ window: Int64, _ moment: Int64, of now: Int64) -> Bool {
        let (difference, overflow) = now.subtractingReportingOverflow(moment)
        return !overflow && window >= 0 && difference.magnitude <= window.magnitude
    }
}
