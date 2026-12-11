public import Picture

extension Picture {
    public init(_ shockwave: Particles.Shockwave, at moment: Particles.Shockwave.Moment) {
        let rings = shockwave.rings(at: moment).filter { $0.radius >= 0 && $0.pen > 0 }
        guard !rings.isEmpty else {
            self = .empty
            return
        }
        let strokes: Picture = Picture(
            rings.reversed().map { ring in
                let hard: Picture.Element =
                    ring.radius > 0
                    ? .stroke(
                        Picture.Plane.Path.circle(center: shockwave.place, radius: ring.radius),
                        .solid(ring.color),
                        width: ring.pen,
                        join: .round,
                        cap: .round
                    )
                    : .fill(Picture.Plane.Path.circle(center: shockwave.place, radius: ring.pen / 2), .solid(ring.color))
                guard ring.softness > 0 else { return hard }
                return .layer(Picture.Layer([hard], effects: [.blur(Picture.Effect.Blur(deviation: ring.softness))]))
            }
        )
        guard let glow = shockwave.style.glow else {
            self = [.layer(Picture.Layer(strokes, operator: .lighter))]
            return
        }
        self = [.layer(Picture.Layer(glow.applied(to: strokes), operator: .lighter))]
    }
}
