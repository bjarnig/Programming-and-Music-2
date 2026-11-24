////////////////////////////////////////////////////////////////
//
//          02 - Granular Synthesis
//
////////////////////////////////////////////////////////////////


// Load buffers first

(

~path = (PathName(thisProcess.nowExecutingPath)).pathOnly;
~path = ~path ++ "sounds/";

~sequence = Buffer.read(s, ~path ++ "sequencem.wav");
~bikecat = Buffer.read(s, ~path ++ "bikecatm.wav");

~files = SoundFile.collect(~path ++ "clicks/*");
~clicks = Buffer.allocConsecutive(~files.size, s, 1);
~clicks.do { |b, i| b.allocRead(~files[i].path) };

~envs = Buffer.allocConsecutive(4, s, 1024);
[Env.perc(0.01, 0.99), Env.perc(0.99, 0.01), Env.sine, Env([0, 1, 0.2, 1, 0], [0.1, 0.4, 0.4, 0.1])].do { |e, i|
	~envs[i].loadCollection(e.discretize(1024))
};

)


// Example 1: The Sound Granulates Itself
// Its own loudness sets how dense and how long the grains are

(

{
	var buf = ~bikecat.bufnum;
	var follow = Amplitude.kr(PlayBuf.ar(1, buf, loop: 1), 0.01, 0.5).lag(0.1);
	var trig = Impulse.kr(follow.linexp(0, 0.5, 1, 120));
	var dur = follow.linlin(0, 0.5, 0.4, 0.01);
	var pos = Phasor.kr(0, 1 / (BufDur.kr(buf) * ControlRate.ir), 0, 1);

	GrainBuf.ar(2, trig, dur, buf, 1, pos, pan: TRand.kr(-0.6, 0.6, trig)) * 0.35;
}.play

)


// Example 2: A Granular Chord
// Every grain is transposed to one of five ratios

(

{
	var buf = ~sequence.bufnum;
	var trig = Dust.kr(60);
	var ratios = [1, 5/4, 3/2, 7/4, 9/4] * 0.5;
	var rate = TChoose.kr(trig, ratios) * TChoose.kr(Impulse.kr(0.25), [1, 2/3, 4/3, 9/8]).lag(0.5);
	var pos = LFNoise1.kr(0.05).range(0.1, 0.9) + TRand.kr(0, 0.01, trig);

	GrainBuf.ar(2, trig, 0.25, buf, rate, pos, pan: TRand.kr(-1, 1, trig)) * 0.4;
}.play

)


// Example 3: Accelerando into Pitch
// A Dgeom shortens the gap between grains until the rhythm becomes a tone

(

{
	var buf = ~bikecat.bufnum;
	var trig = TDuty.ar(Dseq([Dgeom(0.25, 0.93, 70), Dgeom(0.0015, 1.07, 70)], inf));
	var pos = Demand.ar(trig, 0, Dseq([Dseries(0.2, 0.002, 140)], inf));

	GrainBuf.ar(2, trig, 0.04, buf, 1, pos) * 0.5;
}.play

)


// Example 4: Frozen Clusters
// Four frozen points, four transpositions, and new points on every Dust

(

{
	var buf = ~bikecat.bufnum;
	var change = Dust.kr(0.4);
	var sig = [0.5, 0.75, 1, 1.5].collect { |rate, i|
		var pos = TRand.kr(0, 1, change).lag(0.05);
		var trig = Impulse.kr(25 + (i * 3));
		GrainBuf.ar(1, trig, 0.3, buf, rate * LFNoise1.kr(0.2).range(0.99, 1.01), pos + LFNoise1.kr(3).range(0, 0.002));
	};

	Splay.ar(sig) * 0.35;
}.play

)


// Example 5: Four Grain Shapes
// The envelope buffer is chosen per grain: struck, reversed, smooth or double

(

{
	var buf = ~sequence.bufnum;
	var trig = Impulse.kr(12);
	var env = Demand.kr(trig, 0, Dseq([0, 0, 1, 3, 2, 1], inf));
	var pos = LFNoise1.kr(0.1).range(0, 1);

	GrainBuf.ar(2, trig, 0.18, buf, 1, pos, 2, TRand.kr(-0.5, 0.5, trig), ~envs[0].bufnum + env) * 0.5;
}.play

)


// Example 6: Clicks in Order of Length
// The clicks sorted shortest to longest and played in that order

(

{
	var sorted = ~files.collect(_.numFrames).order.collect { |i| ~clicks[i].bufnum };
	var trig = Impulse.kr(LFNoise1.kr(0.2).range(8, 40));
	var index = LFTri.kr(0.05, 3).range(0, sorted.size - 1);
	var rate = index.linexp(0, sorted.size - 1, 2.5, 0.5);

	GrainBuf.ar(2, trig, 0.15, Select.kr(index, sorted), rate, 0, pan: TRand.kr(-0.8, 0.8, trig));
}.play

)


// Example 7: Density on a Gendy Walk
// A slow Gendy decides a modulation
(

{
	var buf = ~bikecat.bufnum;
	var walk = Gendy1.kr(1, 1, 1, 1, 0.1, 0.5).range(0, 1);
	var trig = Dust.kr(walk.linexp(0, 1, 2, 200));
	var dur = walk.linexp(0, 1, 0.5, 0.01);

	GrainBuf.ar(2, trig, dur, buf, TExpRand.kr(0.7, 1.4, trig), TRand.kr(0, 1, trig), pan: TRand.kr(-1, 1, trig)) * 0.4;
}.play

)
