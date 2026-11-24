////////////////////////////////////////////////////////////////
//
//                    Examples: Solutions
//
////////////////////////////////////////////////////////////////

s.boot

( // everything the solutions use, from the setup blocks of the nine files; wait for "ready"
{
	var dir = PathName(thisProcess.nowExecutingPath).pathOnly;
	~path = dir ++ "sounds/";
	~sequence = Buffer.read(s, ~path ++ "sequencem.wav");
	~bikecat = Buffer.read(s, ~path ++ "bikecatm.wav");
	~files = SoundFile.collect(~path ++ "clicks/*");
	~clicks = Buffer.allocConsecutive(~files.size, s, 1);
	~clicks.do { |b, i| b.allocRead(~files[i].path) };
	~pulsarbuf = Buffer.sendCollection(s, Signal.sineFill(1024, { 1.0.rand } ! 10), 1);
	~envbuf = Buffer.sendCollection(s, Env.perc.discretize, 1);

	~a = Wavesets.from(~path ++ "sequencem.wav");
	~b = Wavesets.from(~path ++ "bikecatm.wav");
	~frames = Pfunc({ |ev|
		var start, length, wsDur;
		#start, length, wsDur = ev[\set].frameFor(ev[\startWs], ev[\numWs]);
		[ev[\set].buffer, start, length, wsDur * ev[\repeats] / ev[\playRate].abs]
	});
	SynthDef(\waveset, { |out=0, buf=0, start=0, length=441, playRate=1, sustain=1, amp=0.2, pan=0|
		var phasor = Phasor.ar(0, BufRateScale.ir(buf) * playRate, 0, length) + start;
		var env = EnvGen.ar(Env([amp, amp, 0], [sustain, 0]), doneAction: 2);
		OffsetOut.ar(out, Pan2.ar(BufRd.ar(1, buf, phasor) * env, pan));
	}).add;

	~amp = Pfunc { |e| 0.6 * sqrt((e[\delta] / e[\dur]).min(1)) };
	SynthDef(\gring, { |buf=0, rate=1, start=0, amp=0.5, dur=0.3, pan=0, ring=200|
		var env = EnvGen.ar(Env([0, amp, 0], [dur*0.5, dur*0.5], \sine), doneAction: 2);
		var sig = PlayBuf.ar(1, buf, rate * BufRateScale.ir(buf), 1, start * BufFrames.ir(buf));
		OffsetOut.ar(0, Pan2.ar(sig * SinOsc.ar(ring) * env, pan));
	}).add;
	SynthDef(\ggliss, { |buf=0, start=0, amp=0.5, dur=0.3, pan=0, from=1, to=2|
		var env = EnvGen.ar(Env([0, amp, 0], [dur*0.5, dur*0.5], \sine), doneAction: 2);
		var sig = PlayBuf.ar(1, buf, XLine.kr(from, to, dur) * BufRateScale.ir(buf), 1, start * BufFrames.ir(buf));
		OffsetOut.ar(0, Pan2.ar(sig * env, pan));
	}).add;
	SynthDef(\gmorph, { |a=0, b=0, rate=1, start=0, amp=0.5, dur=0.3, pan=0, mix=0|
		var env = EnvGen.ar(Env([0, amp, 0], [dur*0.5, dur*0.5], \sine), doneAction: 2);
		var sa = PlayBuf.ar(1, a, rate * BufRateScale.ir(a), 1, start * BufFrames.ir(a));
		var sb = PlayBuf.ar(1, b, rate * BufRateScale.ir(b), 1, start * BufFrames.ir(b));
		OffsetOut.ar(0, Pan2.ar(XFade2.ar(sa, sb, mix * 2 - 1) * env, pan));
	}).add;

	SynthDef(\source, { |out=0, buf=0| Out.ar(out, PlayBuf.ar(1, buf, loop: 1)) }).add;
	SynthDef(\writer, { |in=0, out=0, buf=0, freeze=0, fb=0, fbIn=0|
		var pos = Phasor.ar(0, 1 - freeze, 0, BufFrames.kr(buf));
		var sig = In.ar(in, 1) + (InFeedback.ar(fbIn, 1) * fb);
		BufWr.ar(Select.ar(freeze, [sig.tanh, BufRd.ar(1, buf, pos)]), buf, pos);
		Out.ar(out, pos);
	}).add;
	SynthDef(\reader, { |out=0, fbOut=0, buf, in, rate=1, dur=0.1, delay=0.1, wander=0, density=20, pan=0, amp=0.3|
		var pos = In.ar(in) / BufFrames.kr(buf);
		var sig;
		pos = (pos - delay - LFNoise1.kr(0.1).range(0, wander)).wrap(0, 1);
		sig = GrainBuf.ar(1, Impulse.ar(density), dur, buf, rate, pos);
		Out.ar(fbOut, sig);
		Out.ar(out, Pan2.ar(sig, pan) * amp);
	}).add;
	s.sync;
	~sourceBus = Bus.audio(s);
	~writerBus = Bus.audio(s);
	~fbBus = Bus.audio(s);

	~bin = "~/cdpr8/_cdp/_cdprogs/".standardizePath;
	~seq = ~path ++ "sequencem.wav";
	~cat = ~path ++ "bikecatm.wav";
	~out = dir ++ "output/";
	File.mkdir(~out);
	~q = { |p| "\"" ++ p ++ "\"" };
	~cdp = { |program, input, output, params = ""|
		var cmd = ~q.(~bin ++ program.split($ )[0]) + program.split($ )[1..].join(" ")
		         + ~q.(input) + ~q.(output) + params;
		if(File.exists(output)) { File.delete(output) };
		cmd.unixCmdGetStdOut;
		if(File.exists(output).not) { "FAILED: %".format(cmd).postln };
		output
	};
	~brk = { |name, pairs|
		var path = ~out ++ name ++ ".brk";
		File.use(path, "w", { |f| pairs.do { |p| f.write("% %\n".format(p[0], p[1])) } });
		~q.(path)
	};
	~dur = { |path| SoundFile.use(path, { |f| f.duration }) };
	~play = { |path, amp = 0.5|
		Buffer.read(s, path, action: { |b| { PlayBuf.ar(1, b, doneAction: 2) * amp ! 2 }.play })
	};
	s.sync;
	"ready".postln;
}.fork
)


////////////////////////////////////////////////////////////////
// Examples.scd
////////////////////////////////////////////////////////////////

// 1. a staircase joins the four shapes
(
{
	var shapes = [
		Dseries(-1, 0.04, 50),
		Dseries(1, -0.04, 50),
		Ddup(25, Dseq([1, -1], 2)),
		Dgeom(0.01, 1.08, 50),
		Ddup(10, Dseq([-0.8, -0.3, 0.3, 0.8]))
	];
	DemandEnvGen.ar(Drand(shapes, inf), SampleDur.ir * MouseX.kr(1, 20)).clip2(1) * 0.2 ! 2
}.play
)

// 2. four inputs, four indices
(
{
	var inputs = [
		Dseq([-0.8, 0.8], inf),
		Dseq([Dseries(-0.8, 0.1, 17)], inf),
		Dbrown(-0.8, 0.8, 0.1),
		Dwhite(-0.8, 0.8)
	];
	DemandEnvGen.ar(Dswitch1(inputs, Dseq([0, 1, 2, 3], inf)), SampleDur.ir * 20) * 0.3 ! 2
}.play
)

// 3. a fixed order of four clicks
(
{
	var trig = Impulse.kr(40);
	var index = Demand.kr(trig, 0, Dseq([0, 10, 20, 30], inf));
	var rate = Demand.kr(trig, 0, Dseq([1, 0.75, 1.5, 2], inf));
	GrainBuf.ar(2, trig, 0.2, ~clicks[0].bufnum + index, rate, TRand.kr(0, 1, trig)) * 0.5
}.play
)


////////////////////////////////////////////////////////////////
// 01 DemandEnvGen
////////////////////////////////////////////////////////////////

// 4. a random curve for every segment
(
{
	var levels = Dseq([-0.8, 0.8], inf);
	var curves = Dwhite(-24, 24);
	DemandEnvGen.ar(levels, SampleDur.ir * 100, 5, curves) ! 2 * 0.3
}.play
)

// 5. a fixed count: a steady pitch; 3 points give a high, simple wave, 20 a lower, richer one
(
{
	var points = 20;
	var amps = { Dbrown(-0.6, 0.6, 0.03) } ! points;
	var durs = { Dbrown(2, 12, 0.5) } ! points;
	var count = 20;
	DemandEnvGen.ar(
		Dswitch1(amps, Dseq([Dseries(0, 1, count)], inf)),
		Dswitch1(durs, Dseq([Dseries(0, 1, count)], inf)) * SampleDur.ir
	) * 0.3 ! 2
}.play
)


////////////////////////////////////////////////////////////////
// 02 GranularSynthesis
////////////////////////////////////////////////////////////////

// 6. a minor chord, moved every 8 seconds
(
{
	var buf = ~sequence.bufnum;
	var trig = Dust.kr(60);
	var ratios = [1, 6/5, 3/2, 9/5] * 0.5;
	var rate = TChoose.kr(trig, ratios) * TChoose.kr(Impulse.kr(1/8), [1, 2/3, 4/3, 9/8]).lag(0.5);
	var pos = LFNoise1.kr(0.05).range(0.1, 0.9) + TRand.kr(0, 0.01, trig);
	GrainBuf.ar(2, trig, 0.25, buf, rate, pos, pan: TRand.kr(-1, 1, trig)) * 0.25
}.play
)

// 7. grains of 0.16 s at half speed
(
{
	var buf = ~bikecat.bufnum;
	var trig = TDuty.ar(Dseq([Dgeom(0.25, 0.93, 70), Dgeom(0.0015, 1.07, 70)], inf));
	var pos = Demand.ar(trig, 0, Dseq([Dseries(0.2, 0.002, 140)], inf));
	GrainBuf.ar(2, trig, 0.16, buf, 0.5, pos) * 0.3
}.play
)


////////////////////////////////////////////////////////////////
// 03 PulsarSynthesis
////////////////////////////////////////////////////////////////

// 8. trains at 2:3:5:8
(
{
	var base = MouseX.kr(1, 60, 1);
	Splay.ar([2, 3, 5, 8].collect { |r, i|
		var form = [400, 650, 900, 1500][i];
		GrainBuf.ar(1, Impulse.ar(base * r), form.reciprocal, ~pulsarbuf, form * BufDur.kr(~pulsarbuf), 0, 4, 0, ~envbuf)
	}) * 0.4
}.play
)

// 9. new sieves on both sides
(
{
	var trig = Impulse.ar(MouseX.kr(4, 120, 1));
	var left = (0..119).collect { |i| (i % 4 == 0).binaryValue };
	var right = (0..119).collect { |i| ((i % 3 == 0) or: (i % 7 == 0)).binaryValue };
	var l = GrainBuf.ar(1, trig * Demand.ar(trig, 0, Dseq(left, inf)), 1/500, ~pulsarbuf, 500 * BufDur.kr(~pulsarbuf), 0, 4, 0, ~envbuf);
	var r = GrainBuf.ar(1, trig * Demand.ar(trig, 0, Dseq(right, inf)), 1/1200, ~pulsarbuf, 1200 * BufDur.kr(~pulsarbuf), 0, 4, 0, ~envbuf);
	[l, r] * 0.5
}.play
)


////////////////////////////////////////////////////////////////
// 04 BufferGranulation
////////////////////////////////////////////////////////////////

// 10. four readers
(
{
	~sourceFile = Buffer.read(s, ~path ++ "sequencem.wav");
	~recBuf = Buffer.alloc(s, s.sampleRate * 2);
	s.sync;
	~readers = [[-1, 0.2, -0.7], [-0.5, 0.45, 0], [-2, 0.7, 0.7], [-0.25, 0.9, 0]].collect { |p|
		Synth(\reader, [\buf, ~recBuf, \in, ~writerBus, \fbOut, ~fbBus, \rate, p[0], \delay, p[1], \pan, p[2], \dur, 0.2, \density, 15, \amp, 0.3])
	};
	~writer = Synth(\writer, [\buf, ~recBuf, \in, ~sourceBus, \out, ~writerBus]);
	~source = Synth(\source, [\out, ~sourceBus, \buf, ~sourceFile]);
}.fork
)

// 11. freeze, then release; stop everything with the last line
(
~writer.set(\freeze, 1);
~writer.set(\freeze, 0);
([~writer] ++ ~readers ++ [~source]).do(_.free);
)


////////////////////////////////////////////////////////////////
// 05 BinaryOperations
////////////////////////////////////////////////////////////////

// 12. min and max of a saw and a triangle
(
{
	var a = LFSaw.ar(100);
	var b = LFTri.ar(150);
	LeakDC.ar([a min: b, a max: b]) * 0.3
}.play
)

// 13. faster steps, and a beating second sine
(
{
	var a = SinOsc.ar(300);
	var b = SinOsc.ar(171);
	var all = [a ring1: b, a ring2: b, a ring3: b, a ring4: b];
	LeakDC.ar(Select.ar(Stepper.kr(Impulse.kr(2), 0, 0, 3), all)).clip2(1) ! 2 * 0.25
}.play
)


////////////////////////////////////////////////////////////////
// 06 Wavesets
////////////////////////////////////////////////////////////////

// 14. pure playback of the second file
(
Pbindef(\ws).clear;
Pbindef(\ws,
	\instrument, \waveset,
	\set, ~b,
	\startWs, Pseries(0, 1, ~b.numXings - 1).repeat,
	\numWs, 1,
	\playRate, 1,
	\repeats, 1,
	\amp, 0.5,
	[\buf, \start, \length, \sustain], ~frames,
	\dur, Pkey(\sustain)
).play;
)

// 15. an octave lower and twice as long
(
Pbindef(\ws, \playRate, 0.5);
)

// 16. random wavesets, each held for eight repeats
(
Pbindef(\ws, \startWs, Pwhite(0, ~b.numXings - 1), \playRate, 1, \repeats, 8);
)


////////////////////////////////////////////////////////////////
// 07 PerGrain
////////////////////////////////////////////////////////////////

// 17. ring frequencies from a harmonic set
(
Pdef(\pg, Pbind(
	\instrument, \gring,
	\buf, ~sequence,
	\dur, 0.1,
	\delta, 0.02,
	\amp, ~amp,
	\start, Pseries(0, 0.001, 1000),
	\ring, Pxrand([200, 300, 400, 500, 600], inf),
	\pan, Pwhite(-0.7, 0.7)
)).play;
)

// 18. only falling glissandi
(
Pdef(\pg, Pbind(
	\instrument, \ggliss,
	\buf, ~sequence,
	\dur, 0.12,
	\delta, 0.015,
	\amp, ~amp,
	\start, Pseries(0, 0.0007, inf) % 1,
	\from, Pexprand(1, 4),
	\to, Pexprand(0.25, 1),
	\pan, Pwhite(-0.8, 0.8)
)).play;
)

// 19. the cat first, and a faster morph
(
Pdef(\pg, Pbind(
	\instrument, \gmorph,
	\a, ~bikecat,
	\b, ~sequence,
	\dur, 0.1,
	\delta, 0.02,
	\amp, ~amp,
	\start, Pseries(0, 0.0005, inf) % 0.7,
	\mix, Pseg([0, 1, 0], [3, 3], \sine, inf)
)).play;
)


////////////////////////////////////////////////////////////////
// 08 WavesetDistortions
////////////////////////////////////////////////////////////////

// 20. three breakpoints: up and down again
(
var brk = ~brk.("updown", [[0, 2], [5, 8], [11, 2]]);
var out = ~cdp.("distort repeat", ~seq, ~out ++ "updown.wav", brk);
~play.(out);
)

// 21. a walk decides how many of every 8 cycles are left out
(
var times = (0..44) * 0.25;
var walk  = Pbrown(1, 7, 1, inf).asStream.nextN(times.size);
var out   = ~cdp.("distort omit", ~seq, ~out ++ "omitwalk.wav", ~brk.("omitwalk", [times, walk].flop) + "8");
~play.(out);
)

// 22. the chain shortened at the end by telescoping
(
var shape = Env([1, 6, 1], [5, 6], [4, -4]);
var times = (0..44) * 0.25;
var brk   = { |name, lo, hi| ~brk.(name, times.collect { |t| [t, shape.at(t).linlin(1, 6, lo, hi).round] }) };
var a = ~cdp.("distort repeat", ~cat, ~out ++ "chain1.wav", brk.("c1", 2, 5));
var b = ~cdp.("distort reverse", a, ~out ++ "chain2.wav", brk.("c2", 1, 30));
var c = ~cdp.("distort omit", b, ~out ++ "chain3.wav", brk.("c3", 1, 5) + "6");
var d = ~cdp.("distort telescope", c, ~out ++ "chain4.wav", "3");
"% s before, % s after".format(~dur.(c).round(0.01), ~dur.(d).round(0.01)).postln;
~play.(d);
)


////////////////////////////////////////////////////////////////
// Longer
////////////////////////////////////////////////////////////////

// 23. a Tdef moves through four states of one Pbindef
(
Tdef(\study, {
	Pbindef(\ws).clear;
	Pbindef(\ws,
		\instrument, \waveset,
		\set, ~a,
		\startWs, Pseries(0, 1, ~a.numXings - 1).repeat,
		\numWs, 1, \playRate, 1, \repeats, 1, \amp, 0.5,
		[\buf, \start, \length, \sustain], ~frames,
		\dur, Pkey(\sustain)
	).play;
	8.wait; Pbindef(\ws, \repeats, 3);
	8.wait; Pbindef(\ws, \playRate, 2, \repeats, 2);
	8.wait; Pbindef(\ws, \startWs, Pwhite(0, ~a.numXings - 1), \playRate, 1, \repeats, 4);
	6.wait; Pbindef(\ws).stop;
}).play;
)

// 24. four shapes for one parameter, played in turn
(
var times = (0..31) * 0.25;
var x = 0.4;
var shapes = [
	times.collect { |t| Env([1, 40, 1], [4, 4], [4, -4]).at(t) },
	Pbrown(1, 40, 6, inf).asStream.nextN(times.size),
	times.collect { x = 3.9 * x * (1 - x); x * 39 + 1 },
	times.collect { |t| sin(t * 2pi / 2) * 19.5 + 20.5 }
];
~family = shapes.collect { |v, i|
	~cdp.("distort reverse", ~cat, ~out ++ "rev%.wav".format(i), ~brk.("rev%".format(i), [times, v.round].flop))
};
Routine { ~family.do { |f| ~play.(f); (~dur.(f) + 0.5).wait } }.play;
)

// 25. GENDY-style breakpoints with a curve stream, in one SynthDef
(
SynthDef(\composed, { |out=0, amp=0.3|
	var points = 12;
	var amps = { Dbrown(-0.7, 0.7, 0.05) } ! points;
	var durs = { Dbrown(4, 40, 1) } ! points;
	var sig = DemandEnvGen.ar(
		Dswitch1(amps, Dseq((0..points - 1), inf)),
		Dswitch1(durs, Dseq((0..points - 1), inf)) * SampleDur.ir,
		5, Dwhite(-8, 8)
	);
	Out.ar(out, LeakDC.ar(sig) * amp ! 2);
}).add;
)

(
Synth(\composed);
)
