import Numeric
public import Picture
public import Vector

extension Particles {
    /// A light far away that flat pieces catch: a piece glints when its normal, from either side, lies near the
    /// half-way direction between the light and the eye, as paper or foil turning in a beam flashes for a moment.
    /// Directions are in the eye's space, where the eye looks along −z, and the eye is taken as far away, so the
    /// direction to it is +z everywhere.
    public struct Sheen: Sendable, Hashable {
        public let direction: Vector<3, Double>.Unit

        /// How tight the glint is: the power the alignment is raised to, higher for a shorter flash.
        public var sharpness: Double

        /// The glint of a piece that faces the half-way direction squarely, 0…1.
        public var strength: Double

        /// The colour of the light.
        public var color: Picture.Color

        let halfway: Vector<3, Double>.Unit

        public init(toward direction: Vector<3, Double>.Unit, sharpness: Double = 24, strength: Double = 1, color: Picture.Color = .white) {
            self.direction = direction
            self.sharpness = sharpness
            self.strength = strength
            self.color = color
            do throws(Vector<3, Double>.Error) {
                self.halfway = try (direction.vector + Vector<3, Double>.Unit.z.vector).unit
            } catch {
                // WHY: the sum is zero only for a light straight along −z; the half-way direction is then z, as before.
                self.halfway = .z
            }
        }
    }
}

extension Particles.Sheen {
    /// How much a piece with a unit normal in the eye's space glints: `strength × |n · h|^sharpness`, h the
    /// half-way direction, from either side of the piece, held to 0…1.
    public func glint(normal: Vector<3, Double>) -> Double {
        let aligned = Swift.abs(normal.dot(halfway.vector))
        guard aligned > 0 else { return 0 }
        let glint = strength * Double.exp(Swift.max(sharpness, 0) * Double.log(Swift.min(aligned, 1)))
        return glint.isFinite ? Swift.min(Swift.max(glint, 0), 1) : 0
    }
}
