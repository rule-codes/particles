extension Particles.Grain.Style {
    public struct Large: Sendable, Hashable {
        public var share: Double
        public var radius: Double
        public var spread: Double

        public init(share: Double, radius: Double, spread: Double) {
            self.share = share
            self.radius = radius
            self.spread = spread
        }
    }
}
