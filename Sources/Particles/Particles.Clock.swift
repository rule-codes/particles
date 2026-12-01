public import Rate

extension Particles {
    public struct Clock: Sendable, Hashable {
        public var instant: Rational
        public var position: Double
        public var opened: Double
        public var seconds: Double

        public init(_ instant: Rational, opened first: Rational? = nil, rate: Rate) {
            self.instant = instant
            self.position = rate.position(at: instant).approximation(as: Double.self)
            self.opened = rate.position(at: first ?? instant).approximation(as: Double.self)
            self.seconds = instant.seconds
        }
    }
}
