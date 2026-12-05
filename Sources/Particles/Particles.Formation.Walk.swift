public import Picture

extension Particles.Formation {
    public struct Walk: Sendable {
        public let formation: Particles.Formation<Grain, Setting, Failure>
        public let grains: [Grain]
        public let casts: [Cast]
        let passages: [Particles.Passage?]
        let orders: [[Double]]

        public init(_ formation: Particles.Formation<Grain, Setting, Failure>, _ grains: [Grain], in setting: Setting) throws(Failure) {
            var casts: [Cast] = []
            for step in formation.steps { casts.append(try step.form.cast(grains, in: setting)) }
            self.formation = formation
            self.grains = grains
            self.casts = casts
            self.passages = formation.steps.map { $0.passage?(setting) }
            self.orders = casts.map { cast in grains.map { cast.order($0) } }
        }
    }
}

extension Particles.Formation.Walk {
    public func clock(_ instant: Rational, opened first: Rational? = nil) -> Particles.Clock {
        Particles.Clock(instant, opened: first, rate: formation.rate)
    }

    public func poses(_ clock: Particles.Clock) -> [Particles.Formation<Grain, Setting, Failure>.Pose] {
        casts.map { $0.pose(clock) }
    }

    func share(_ step: Int, _ grain: Ordinal, _ clock: Particles.Clock) -> Double {
        passages[step].map { $0.share(of: orders[step][grain], after: clock.seconds) } ?? 1
    }

    public func dot(_ grain: Ordinal, _ poses: [Particles.Formation<Grain, Setting, Failure>.Pose], _ clock: Particles.Clock) -> Particles.Dot? {
        guard !poses.isEmpty else { return nil }
        let seen = grains[grain]
        var last = poses.endIndex - 1
        while last > 0, share(last, grain, clock) < 1 { last -= 1 }
        var dot = poses[last].dot(seen)
        for index in poses.indices.dropFirst(last + 1) {
            guard let passage = passages[index] else { continue }
            let share = passage.share(of: orders[index][grain], after: clock.seconds)
            guard share > 0 else { continue }
            let step = formation.steps[index]
            dot = dot.mixed(to: poses[index].dot(seen), at: share, through: passage, seen: step.solid ? poses[index].view : nil)
            dot.sharp = step.sharp
            dot.mote.strength *= step.dimming(seen, share)
        }
        return dot
    }

    public func light(
        at instant: Rational,
        shutter: Particles.Shutter,
        frame: Picture.Plane.Rectangle,
        persistence: Double,
        faintest: Double
    ) -> Particles.Light {
        let instants = shutter.instants(closing: instant)
        let clocks = instants.map { clock($0, opened: instants.first) }
        let poses = clocks.map { self.poses($0) }
        var light = Particles.Light(frame: frame)
        for grain in grains.indices.map({ Ordinal(UInt($0)) }) {
            let dots = zip(clocks, poses).compactMap { dot(grain, $1, $0) }
            light.add(dots, persistence: persistence, faintest: faintest)
        }
        return light
    }

    public func behind(_ clock: Particles.Clock) -> Picture {
        var content: Picture = []
        for cast in casts { content.elements.append(contentsOf: cast.behind(clock).elements) }
        return content
    }

    public func over(_ clock: Particles.Clock, _ content: Picture) -> Picture {
        casts.reduce(content) { $1.over(clock, $0) }
    }
}

extension Particles.Formation.Walk {
    @available(*, deprecated, message: "rewrite: dot(Ordinal(UInt(clamping: $0)), $1, $2)")
    @_disfavoredOverload
    public func dot(
        _ grain: some BinaryInteger,
        _ poses: [Particles.Formation<Grain, Setting, Failure>.Pose],
        _ clock: Particles.Clock
    ) -> Particles.Dot? {
        dot(Ordinal(UInt(clamping: grain)), poses, clock)
    }
}
