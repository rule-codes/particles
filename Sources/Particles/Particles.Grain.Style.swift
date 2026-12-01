extension Particles.Grain {
    public struct Style: Sendable, Hashable {
        public var large: Large
        public var small: Small
        public var brightness: Brightness
        public var tone: Double

        public init(large: Large, small: Small, brightness: Brightness, tone: Double) {
            self.large = large
            self.small = small
            self.brightness = brightness
            self.tone = tone
        }
    }
}

extension Particles.Grain.Style {
    public func radius(sort: Double, size: Double) -> Double {
        sort < large.share ? large.radius + large.spread * size : small.radius + small.spread * size * size
    }
}
