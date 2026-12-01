extension Particles.Drift {
    public struct Sway: Sendable, Hashable {
        public var reach: Double
        public var rate: Double

        public init(reach: Double, rate: Double) {
            self.reach = reach
            self.rate = rate
        }
    }
}
