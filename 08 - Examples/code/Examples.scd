////////////////////////////////////////////////////////////////
//
//                          Examples
//
////////////////////////////////////////////////////////////////

s.boot

( // two recordings, 31 clicks and 12 wavetables: each set in consecutive buffers
~path = PathName(thisProcess.nowExecutingPath).pathOnly ++ "sounds/";
~sequence = Buffer.read(s, ~path ++ "sequencem.wav");
~bikecat = Buffer.read(s, ~path ++ "bikecatm.wav");

~files = SoundFile.collect(~path ++ "clicks/*");
~clicks = Buffer.allocConsecutive(~files.size, s, 1);
~clicks.do { |b, i| b.allocRead(~files[i].path) };

~tables = SoundFile.collect(~path ++ "tables/*");
~wt = Buffer.allocConsecutive(~tables.size, s, 8192);
~wt.do { |b, i|
	var file = SoundFile.openRead(~tables[i].path);
	var data = FloatArray.newClear(file.numFrames);
	file.readData(data);
	file.close;
	b.loadCollection(Signal.newFrom(data).asWavetable);
};
)


////////////////////// Shapes in a cycle ////////////////////////

( // one cycle of four shapes: up, down, a square and a curve
{
	var levels = Dseq([
		Dseries(-1, 0.04, 50),
		Dseries(1, -0.04, 50),
		Ddup(25, Dseq([1, -1], 6)),
		Dgeom(0.01, 1.08, 50)
	], inf);
	DemandEnvGen.ar(levels, SampleDur.ir * 5) * 0.2 ! 2
}.play
)

( // Drand picks the next shape each time, so no two cycles are the same
{
	var shapes = [
		Dseries(-1, 0.04, 50),
		Dseries(1, -0.04, 50),
		Ddup(25, Dseq([1, -1], 2)),
		Dgeom(0.01, 1.08, 50)
	];
	DemandEnvGen.ar(Drand(shapes, inf), SampleDur.ir * MouseX.kr(1, 20)).clip2(1) * 0.2 ! 2
}.play
)


/////////////////////// GENDY in any order ///////////////////////

( // ten breakpoints, each on its own random walk, visited in order
{
	var points = 10;
	var amps = { Dbrown(-0.5, 0.5, 0.01) } ! points;
	var durs = { Dbrown(1, 50, 0.2) } ! points;
	DemandEnvGen.ar(
		Dswitch1(amps, Dseq((0..points - 1), inf)),
		Dswitch1(durs, Dseq((0..points - 1), inf)) * SampleDur.ir
	) * 0.3 ! 2
}.play
)

( // visited at random: the period is gone, and with it the pitch
{
	var points = 10;
	var amps = { Dbrown(-0.5, 0.5, 0.01) } ! points;
	var durs = { Dbrown(5, 15, 0.1) } ! points;
	DemandEnvGen.ar(
		Dswitch1(amps, Drand((0..points - 1), inf)),
		Dswitch1(durs, Drand((0..points - 1), inf)) * SampleDur.ir
	) * 0.3 ! 2
}.play
)

( // the order itself is a walk: the waveform rocks back and forth between neighbours
{
	var points = 16;
	var amps = { Dbrown(-0.6, 0.6, 0.02) } ! points;
	var durs = { Dbrown(2, 30, 0.5) } ! points;
	DemandEnvGen.ar(
		Dswitch1(amps, Dibrown(0, points - 1, 2)),
		Dswitch1(durs, Dibrown(0, points - 1, 2)) * SampleDur.ir
	) * 0.3 ! 2
}.play
)


////////////////////// Dswitch1 or Dswitch ///////////////////////

( // Dswitch1: one value from the chosen input, then the index is read again
{
	var inputs = [
		Dseq([-0.8, 0.8], inf),
		Dseq([Dseries(-0.8, 0.1, 17)], inf),
		Dbrown(-0.8, 0.8, 0.1)
	];
	DemandEnvGen.ar(Dswitch1(inputs, Dseq([0, 1, 2], inf)), SampleDur.ir * 20) * 0.3 ! 2
}.play
)

( // the same inputs with Dswitch: it plays the first input to its end, which never comes
{
	var inputs = [
		Dseq([-0.8, 0.8], inf),
		Dseq([Dseries(-0.8, 0.1, 17)], inf),
		Dbrown(-0.8, 0.8, 0.1)
	];
	DemandEnvGen.ar(Dswitch(inputs, Dseq([0, 1, 2], inf)), SampleDur.ir * 20) * 0.3 ! 2
}.play
)

( // Dswitch with inputs that end: each one plays whole, then the next
{
	var inputs = [
		Dseq([-0.8, 0.8], 200),
		Dseq([Dseries(-0.8, 0.1, 17)], 25),
		Dbrown(-0.8, 0.8, 0.1, 400)
	];
	DemandEnvGen.ar(Dswitch(inputs, Dseq([0, 1, 2], inf)), SampleDur.ir * 20) * 0.3 ! 2
}.play
)


/////////////////////// Pulsars on streams ///////////////////////

( // a pulsaret of ten random partials, a percussive envelope and the pulsar synth
{
	~pulsarbuf = Buffer.sendCollection(s, Signal.sineFill(1024, { 1.0.rand } ! 10), 1);
	~envbuf = Buffer.sendCollection(s, Env.perc.discretize, 1);
	SynthDef(\pulsar, { |fund=10, form=100, drive=1, amp=0.5, wavebuf, envbuf|
		var sig = GrainBuf.ar(2, Impulse.ar(fund), form.reciprocal, wavebuf, form * BufDur.kr(wavebuf), 0, 4, 0, envbuf);
		Out.ar(0, HPF.ar((sig * drive).fold2(1), 40) * amp);
	}).add;
}.fork
)

( // fundamental and formant as two random walks, each with its own durations
{
	var fund = DemandEnvGen.kr(Dbrown(20, 200, 20), Dwhite(0.1, 0.6));
	var form = DemandEnvGen.kr(Dbrown(100, 2000, 200), Dwhite(0.05, 0.4));
	GrainBuf.ar(2, Impulse.ar(fund), form.reciprocal, ~pulsarbuf, form * BufDur.kr(~pulsarbuf), 0, 4, 0, ~envbuf) * 0.4
}.play
)

( // the train driven into fold2 by a slow sine: partials the pulsaret never had
{
	var fund = MouseX.kr(10, 100, 1);
	var sig = GrainBuf.ar(2, Impulse.ar(fund), 1/400, ~pulsarbuf, 400 * BufDur.kr(~pulsarbuf), 0, 4, 0, ~envbuf);
	HPF.ar((sig * SinOsc.ar(fund * 0.25).range(1, 8)).fold2(1), 40) * 0.3
}.play
)

( // two layers as patterns: low and folded, high and thin
Pdef(\low, Pmono(\pulsar, \wavebuf, ~pulsarbuf, \envbuf, ~envbuf,
	\fund, Pwhite(10, 100), \form, 400, \drive, Pwhite(1, 6), \dur, 0.1, \amp, 0.3)).play;
Pdef(\high, Pmono(\pulsar, \wavebuf, ~pulsarbuf, \envbuf, ~envbuf,
	\fund, Pwhite(100, 300), \form, 2000, \dur, 0.02, \amp, 0.1)).play;
)


/////////////////////// Tables in rhythm /////////////////////////

( // Demand jumps between six of the twelve tables, five times a second
{
	var index = Demand.kr(Impulse.kr(5), 0, Dseq([0, 3, 5, 1, 2, 5], inf));
	VOsc.ar(~wt[0].bufnum + index, 40) * 0.3 ! 2
}.play
)

( // an irregular clock, the index glides instead of jumping, and the pitch follows the table
{
	var trig = Dust.kr(3);
	var index = Demand.kr(trig, 0, Dxrand((0..10), inf));
	var freq = Demand.kr(trig, 0, Dseq([40, 60, 30, 80, 45], inf));
	Splay.ar(VOsc3.ar(~wt[0].bufnum + index.lag(0.3), freq, freq * 1.005, freq * 0.497)) * 0.2
}.play
)


////////////////// Wavesets that read themselves /////////////////

( // the analysis and a synth that plays one stretch of wavesets
~ws = Wavesets.from(~path ++ "sequencem.wav");

SynthDef(\waveset, { |out=0, buf=0, start=0, length=441, playRate=1, sustain=1, amp=0.2, pan=0|
	var phasor = Phasor.ar(0, BufRateScale.ir(buf) * playRate, 0, length) + start;
	var env = EnvGen.ar(Env([amp, amp, 0], [sustain, 0]), doneAction: 2);
	OffsetOut.ar(out, Pan2.ar(BufRd.ar(1, buf, phasor) * env, pan));
}).add;
)

( // each waveset's own amplitude sets its playback rate: loud ones go up
Pbindef(\ws,
	\instrument, \waveset,
	\buf, ~ws.buffer,
	\startWs, Pwhite(0, ~ws.numXings - 10),
	\numWs, 10,
	\playRate, Pfunc { |ev| ~ws.amps[ev[\startWs]].linexp(0, 1, 0.5, 4) },
	\repeats, 1,
	\amp, 0.4,
	[\start, \length, \sustain], Pfunc { |ev|
		var start, length, wsDur;
		#start, length, wsDur = ~ws.frameFor(ev[\startWs], ev[\numWs]);
		[start, length, wsDur * ev[\repeats] / ev[\playRate].abs]
	},
	\dur, Pkey(\sustain)
).play
)

( // the whole file replayed from its loudest waveset to its quietest
Pbindef(\ws,
	\startWs, Pseq(~ws.amps.order.reverse, 1),
	\numWs, 4,
	\playRate, 1,
	\repeats, 2
).play
)


//////////////////// Grains that choose a source /////////////////

( // the buffer number drifts: each grain may come from a different click
{
	var index = LFNoise1.kr(4.3).range(0, ~clicks.size - 0.001);
	var rate = LFNoise1.kr(0.5).range(0.8, 1.3);
	GrainBuf.ar(2, Impulse.kr(40), 0.12, ~clicks[0].bufnum + index, rate, LFNoise1.kr(2).range(0, 0.1)) * 0.5
}.play
)

( // Demand chooses per grain: short runs on a few clicks, the rate in a cycle of four
{
	var trig = Impulse.kr(40);
	var index = Demand.kr(trig, 0, Drand([Dser([0], 4), Dser([2], 2), Dser([4], 3), Dser([30], 1)], inf));
	var rate = Demand.kr(trig, 0, Dseq([1, 0.75, 1.5, 2], inf));
	GrainBuf.ar(2, trig, 0.2, ~clicks[0].bufnum + index, rate, TRand.kr(0, 1, trig)) * 0.5
}.play
)

( // any click, any rate, any place, and three grains in ten left out
{
	var trig = Impulse.kr(35);
	var gate = CoinGate.kr(0.7, trig);
	var index = TIRand.kr(0, ~clicks.size - 1, trig);
	var rate = TExpRand.kr(0.5, 2.0, trig);
	var pos = TRand.kr(0, 1, trig);
	var sig = GrainBuf.ar(1, gate, 0.2, ~clicks[0].bufnum + index, rate, pos)
	+ GrainBuf.ar(1, gate, 0.1, ~clicks[0].bufnum + index, rate * 2, pos);
	Pan2.ar(sig, TRand.kr(-1.0, 1.0, trig)) * 0.4
}.play
)

( // six voices, each with its own clock and its own corner of the clicks
{
	var n = 6;
	Splay.ar(n.collect { |i|
		var trig = Impulse.kr(15 + (i * 5));
		var index = LFNoise0.kr(1 + (i * 0.3)).range(0, ~clicks.size / n - 0.001) + (i * ~clicks.size / n);
		GrainBuf.ar(1, trig, 0.08 + (i * 0.02), ~clicks[0].bufnum + index, LFNoise1.kr(0.5).range(0.7, 1.5), LFNoise2.kr(2 + i).range(0, 1))
	}) * 0.4
}.play
)

( // one sequence of clicks at any speed: rhythm on the left of the screen, pitch on the right
{
	var trig = Impulse.ar(MouseX.kr(2, 400, 1));
	var index = Demand.ar(trig, 0, Dseq([0, 7, 7, 15, 3, 22, 30, 11], inf));
	GrainBuf.ar(2, trig, MouseY.kr(0.005, 0.2, 1), ~clicks[0].bufnum + index, 1, 0) * 0.3
}.play
)
