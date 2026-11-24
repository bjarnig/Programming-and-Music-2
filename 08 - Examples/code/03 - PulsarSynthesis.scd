////////////////////////////////////////////////////////////////
//
//          03 - Pulsar Synthesis
//
////////////////////////////////////////////////////////////////


// Be careful with volume. SafetyNet can prevent harmful signals.


/*

Pulsar synthesis: particles of sound with a pulsaret waveform + silent period
A pulsar = pulsaret waveform (duty cycle d) + silent time (s)
Pulsar period p = d + s
Repetitions create a pulsar train

*/


(

{
	~path = PathName(thisProcess.nowExecutingPath).pathOnly ++ "sounds/";

	// Clicks and tables, each set in consecutive buffers
	~clickFiles = SoundFile.collect(~path ++ "clicks/*");
	~clicks = Buffer.allocConsecutive(~clickFiles.size, s, 1);
	~clicks.do { |b, i| b.allocRead(~clickFiles[i].path) };

	~tableFiles = SoundFile.collect(~path ++ "tables/*");
	~tables = Buffer.allocConsecutive(~tableFiles.size, s, 1);
	~tables.do { |b, i| b.allocRead(~tableFiles[i].path) };

	~pulsarbuf = Buffer.sendCollection(s, Signal.sineFill(1024, { 1.0.rand } ! 10), 1);
	~envbuf = Buffer.sendCollection(s, Env.perc.discretize, 1);
	~hann = Buffer.sendCollection(s, Signal.hanningWindow(1024), 1);

	s.sync;

	SynthDef(\pulsar, { |fund=10, form=100, amp=0.5, pan=0, wavebuf, envbuf|
		var sig = GrainBuf.ar(2, Impulse.ar(fund), form.reciprocal, wavebuf, form * BufDur.kr(wavebuf), 0, 4, pan, envbuf);
		Out.ar(0, LeakDC.ar(sig) * amp);
	}).add;

	SynthDef(\pulse, { |form=100, amp=0.5, pan=0, wavebuf, envbuf|
		var sig = GrainBuf.ar(2, Impulse.ar(0), form.reciprocal, wavebuf, form * BufDur.kr(wavebuf), 0, 4, pan, envbuf);
		Line.kr(0, 0, form.reciprocal + 0.05, doneAction: 2);
		OffsetOut.ar(0, sig * amp);
	}).add;

	"Pulsar synthesis ready!".postln;
}.fork;

)


// Example 1: Clicks as Pulsarets
// The same train, with a new recorded click as its waveform every quarter second

(

Pdef(\clicks, Pmono(\pulsar,
	\wavebuf, Pseq(~clicks, inf),
	\envbuf, ~hann,
	\fund, Pseq([30, 30, 45, 20], inf),
	\form, Pwhite(60, 250),
	\dur, 0.25,
	\amp, 1
)).play;

)


// Example 2: A Different Table for Every Pulse
// Twelve tables in turn: slow, a rhythm of timbres; fast, one long composite waveform

(

{
	var trig = Impulse.ar(MouseX.kr(8, 200, 1));
	var buf = ~tables[0].bufnum + Demand.ar(trig, 0, Dseq((0..11), inf));
	var form = 300;
	GrainBuf.ar(2, trig, form.reciprocal, buf, form * BufDur.kr(~tables[0]), 0, 4, 0, ~hann) * 0.4
}.play

)


// Example 3: Formant Crossing the Fundamental
// Below the fundamental the pulsarets overlap; above it they leave silence between them

(

{
	var fund = 80;
	var form = fund * LFTri.kr(0.05, 3).exprange(0.25, 8);
	var sig = GrainBuf.ar(2, Impulse.ar(fund), form.reciprocal, ~pulsarbuf, form * BufDur.kr(~pulsarbuf), 0, 4, 0, ~envbuf, 512);
	LeakDC.ar(sig) * (form / fund).min(1) * 0.4
}.play

)


// Example 4: Trains in Ratio
// Four trains at 3:4:5:7 of one base rate; the mouse moves them from polyrhythm into a chord

(

{
	var base = MouseX.kr(1, 60, 1);
	Splay.ar([3, 4, 5, 7].collect { |r, i|
		var form = [400, 650, 900, 1500][i];
		GrainBuf.ar(1, Impulse.ar(base * r), form.reciprocal, ~pulsarbuf, form * BufDur.kr(~pulsarbuf), 0, 4, 0, ~envbuf)
	}) * 0.4
}.play

)


// Example 5: Sieve Masks
// Two masks over one count: multiples of 3 on the left, multiples of 5 or 8 on the right

(

{
	var trig = Impulse.ar(MouseX.kr(4, 120, 1));
	var left = (0..119).collect { |i| (i % 3 == 0).binaryValue };
	var right = (0..119).collect { |i| ((i % 5 == 0) or: (i % 8 == 0)).binaryValue };
	var l = GrainBuf.ar(1, trig * Demand.ar(trig, 0, Dseq(left, inf)), 1/500, ~pulsarbuf, 500 * BufDur.kr(~pulsarbuf), 0, 4, 0, ~envbuf);
	var r = GrainBuf.ar(1, trig * Demand.ar(trig, 0, Dseq(right, inf)), 1/1200, ~pulsarbuf, 1200 * BufDur.kr(~pulsarbuf), 0, 4, 0, ~envbuf);
	[l, r] * 0.5
}.play

)


// Example 6: Masks Drawn by a Pattern
// Every pulse is one event; a new random mask of 16 is drawn and repeated four times

(

Pdef(\mask, Pbind(
	\instrument, \pulse,
	\wavebuf, ~pulsarbuf,
	\envbuf, ~envbuf,
	\dur, 1/24,
	\form, Pseg([200, 2000, 200], [8, 8], \exp, inf),
	\amp, Pn(Plazy { Pseq({ [0.4, Rest()].wchoose([0.6, 0.4]) } ! 16, 4) }),
	\pan, Pwhite(-0.8, 0.8)
)).play;

)


// Setup: a mask buffer and a masked pulsar synth

(

{
	~mask = Buffer.sendCollection(s, [1, 0, 0, 1, 0, 1, 1, 0, 1, 0, 0, 0, 1, 0, 1, 0], 1);

	s.sync;

	SynthDef(\pulsarMask, { |fund=40, form=400, fm=0, spread=0.5, amp=0.4, wavebuf, envbuf, maskbuf|
		var trig = Impulse.ar(fund);
		var gate = trig * Demand.ar(trig, 0, Dbufrd(maskbuf, Dseries(0, 1, inf)));
		var rate = form * (1 + (SinOsc.ar(form * 0.5) * fm)) * BufDur.kr(wavebuf);
		var pan = Demand.ar(trig, 0, Dwhite(spread.neg, spread));
		var sig = GrainBuf.ar(2, gate, form.reciprocal, wavebuf, rate, 0, 4, pan, envbuf, 512);
		Out.ar(0, LeakDC.ar(sig) * amp);
	}).add;

	"Masked pulsars ready!".postln;
}.fork;

)



// Example 7: Gendy as Flux
// Two Gendy oscillators at control rate move the fundamental and the formant

(

{
	var fund = Gendy1.kr(1, 1, 1, 1, 0.5, 4).exprange(8, 120);
	var form = Gendy1.kr(2, 3, 1, 1, 0.2, 2).exprange(150, 3000);
	var trig = Impulse.ar(fund);
	var gate = trig * Demand.ar(trig, 0, Dbufrd(~mask, Dseries(0, 1, inf)));
	var sig = GrainBuf.ar(2, gate, form.reciprocal, ~tables[7], form * BufDur.kr(~tables[7]), 0, 4, Gendy1.kr(1, 1, 1, 1, 0.1, 1), ~hann, 512);
	LeakDC.ar(sig) * 0.5
}.play

)


// Example 8: Phasing Trains
// Two trains a fraction apart, one per side, with complementary masks

(

{
	var trigs = Impulse.ar([20, 20.13]);
	var masks = [Dseq([1, 1, 0, 1, 0], inf), Dseq([0, 0, 1, 0, 1], inf)];
	var gates = trigs * [Demand.ar(trigs[0], 0, masks[0]), Demand.ar(trigs[1], 0, masks[1])];
	var forms = [700, 1100];
	gates.collect { |g, i|
		GrainBuf.ar(1, g, forms[i].reciprocal, ~tables[i * 6], forms[i] * BufDur.kr(~tables[i * 6]), 0, 4, 0, ~envbuf)
	} * 0.5
}.play

)

