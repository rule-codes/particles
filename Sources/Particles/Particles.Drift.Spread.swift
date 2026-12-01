extension Particles.Drift {
    public struct Spread: Sendable, Hashable {
        public var least: Double
        public var spread: Double

        public init(least: Double, spread: Double) {
            self.least = least
            self.spread = spread
        }
    }
}

extension Particles.Drift.Spread {
    public func value(_ draw: Double) -> Double {
        least + spread * draw
    }
}
