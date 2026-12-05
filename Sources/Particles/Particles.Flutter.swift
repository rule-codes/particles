public import Picture

extension Particles {
    /// How a flat piece turns and sways in flight: it spins about its own normal, tumbles about its own width,
    /// and sways from side to side along x the more as drag has brought it to its terminal speed.
    public struct Flutter: Sendable, Hashable {
        /// The spin at launch.
        public var spin: Angle.Radian.Value<Double>

        /// The spin per second.
        public var spinning: Angle.Radian.Value<Double>

        /// The tumble at launch.
        public var tumble: Angle.Radian.Value<Double>

        /// The tumble per second.
        public var tumbling: Angle.Radian.Value<Double>

        /// How far it sways to either side once settled.
        public var sway: Double

        /// The sway's angular frequency per second.
        public var swaying: Angle.Radian.Value<Double>

        /// Where the sway starts in its cycle.
        public var phase: Angle.Radian.Value<Double>

        /// A flutter of a spin, a tumble and a sway.
        public init(
            spin: Angle.Radian.Value<Double> = .zero,
            spinning: Angle.Radian.Value<Double> = .zero,
            tumble: Angle.Radian.Value<Double> = .zero,
            tumbling: Angle.Radian.Value<Double> = .zero,
            sway: Double = 0,
            swaying: Angle.Radian.Value<Double> = .zero,
            phase: Angle.Radian.Value<Double> = .zero
        ) {
            self.spin = spin
            self.spinning = spinning
            self.tumble = tumble
            self.tumbling = tumbling
            self.sway = sway
            self.swaying = swaying
            self.phase = phase
        }
    }
}

extension Particles.Flutter {
    /// No turning and no sway: a piece that keeps facing +z.
    public static var still: Self { Self() }
}
