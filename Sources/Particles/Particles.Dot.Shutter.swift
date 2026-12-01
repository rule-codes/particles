extension Particles.Dot {
    /// How a particle's way through the shutter is drawn: smeared along it, or left undrawn.
    public enum Shutter: Sendable, Hashable {
        case smeared
        case sharp
    }
}
