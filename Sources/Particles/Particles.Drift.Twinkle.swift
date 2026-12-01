extension Particles.Drift {
    public struct Twinkle: Sendable, Hashable {
        public var least: Double
        public var depth: Double
        public var rate: Double
        public var phase: Double

        public init(least: Double, depth: Double, rate: Double, phase: Double) {
            self.least = least
            self.depth = depth
            self.rate = rate
            self.phase = phase
        }
    }
}
