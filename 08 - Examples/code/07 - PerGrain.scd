////////////////////////////////////////////////////////////////
//
//          07 - Per Grain Processing
//
////////////////////////////////////////////////////////////////


// Every grain is a synth, so every grain can have its own process:
// a ring modulator, a filter, a glissando, a fold, a resonator.


(

~path = (PathName(thisProcess.nowExecutingPath)).pathOnly ++ "sounds/";
~seq = Buffer.read(s, ~path ++ "sequencem.wav");
~cat = Buffer.read(s, ~path ++ "bikecatm.wav");
~amp = Pfunc { |e| 0.6 * sqrt((e[\delta] / e[\dur]).min(1)) };

)


(

SynthDef(\grain, { |buf=0, rate=1, start=0, amp=0.5, dur=0.3, pan=0|
	var env = EnvGen.ar(Env([0, amp, 0], [dur*0.5, dur*0.5], \sine), doneAction: 2);
	var sig = PlayBuf.ar(1, buf, rate * BufRateScale.ir(buf), 1, start * BufFrames.ir(buf));
	OffsetOut.ar(0, Pan2.ar(sig * env, pan));
}).add;

SynthDef(\gring, { |buf=0, rate=1, start=0, amp=0.5, dur=0.3, pan=0, ring=200|
	var env = EnvGen.ar(Env([0, amp, 0], [dur*0.5, dur*0.5], \sine), doneAction: 2);
	var sig = PlayBuf.ar(1, buf, rate * BufRateScale.ir(buf), 1, start * BufFrames.ir(buf));
	OffsetOut.ar(0, Pan2.ar(sig * SinOsc.ar(ring) * env, pan));
}).add;

SynthDef(\gbpf, { |buf=0, rate=1, start=0, amp=0.5, dur=0.3, pan=0, freq=1000, rq=0.05|
	var env = EnvGen.ar(Env([0, amp, 0], [dur*0.5, dur*0.5], \sine), doneAction: 2);
	var sig = PlayBuf.ar(1, buf, rate * BufRateScale.ir(buf), 1, start * BufFrames.ir(buf));
	sig = BPF.ar(sig, freq, rq) * rq.reciprocal.sqrt;
	OffsetOut.ar(0, Pan2.ar(sig * env, pan));
}).add;

SynthDef(\gsweep, { |buf=0, rate=1, start=0, amp=0.5, dur=0.3, pan=0, from=200, to=4000, rq=0.1|
	var env = EnvGen.ar(Env([0, amp, 0], [dur*0.5, dur*0.5], \sine), doneAction: 2);
	var sig = PlayBuf.ar(1, buf, rate * BufRateScale.ir(buf), 1, start * BufFrames.ir(buf));
	sig = BPF.ar(sig, XLine.kr(from, to, dur), rq) * rq.reciprocal.sqrt;
	OffsetOut.ar(0, Pan2.ar(sig * env, pan));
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

SynthDef(\gbinary, { |buf=0, rate=1, start=0, amp=0.5, dur=0.3, pan=0, op=0, drive=4|
	var env = EnvGen.ar(Env([0, amp, 0], [dur*0.5, dur*0.5], \sine), doneAction: 2);
	var sig = PlayBuf.ar(1, buf, rate * BufRateScale.ir(buf), 1, start * BufFrames.ir(buf)) * drive;
	sig = Select.ar(op, [sig.fold2(1), sig.wrap2(1), sig.round(0.5).clip2(1), sig.clip2(1)]);
	OffsetOut.ar(0, Pan2.ar(LeakDC.ar(sig) * env * 0.5, pan));
}).add;

SynthDef(\gcomb, { |buf=0, rate=1, start=0, amp=0.5, dur=0.3, pan=0, freq=200, decay=0.5|
	var env = EnvGen.ar(Env([0, amp, 0], [dur*0.5, dur*0.5], \sine), doneAction: 2);
	var sig = PlayBuf.ar(1, buf, rate * BufRateScale.ir(buf), 1, start * BufFrames.ir(buf));
	sig = CombC.ar(sig, 0.05, freq.reciprocal, decay) * 0.3;
	OffsetOut.ar(0, Pan2.ar(sig * env, pan));
}).add;

SynthDef(\ggendy, { |amp=0.5, dur=0.1, pan=0, lo=4, hi=40, step=0.1|
	var env = EnvGen.ar(Env([0, amp, 0], [dur*0.5, dur*0.5], \sine), doneAction: 2);
	var sig = DemandEnvGen.ar(Dbrown(-0.8, 0.8, step), Dwhite(lo, hi) * SampleDur.ir);
	OffsetOut.ar(0, Pan2.ar(LeakDC.ar(sig) * env, pan));
}).add;

)


// Example 1: Plain Grains
// The reference: grains read through the file in order, nothing done to them

(

Pdef(\pg, Pbind(
	\instrument, \grain,
	\buf, ~seq,
	\dur, 0.1,
	\delta, 0.02,
	\amp, ~amp,
	\start, Pseries(0, 0.001, 1000)
)).play;

)


// Example 2: Ring Modulation per Grain
// The same grains, each multiplied by a sine of its own frequency

(

Pdef(\pg, Pbind(
	\instrument, \gring,
	\buf, ~seq,
	\dur, 0.1,
	\delta, 0.02,
	\amp, ~amp,
	\start, Pseries(0, 0.001, 1000),
	\ring, Pexprand(50, 2000),
	\pan, Pwhite(-0.7, 0.7)
)).play;

)


// Example 3: Ring Frequency from the Position
// The ring frequency rises with the position in the file, so the modulation becomes a slow glissando

(

Pdef(\pg, Pbind(
	\instrument, \gring,
	\buf, ~cat,
	\dur, 0.08,
	\delta, 0.01,
	\amp, ~amp,
	\start, Pseries(0, 0.0005, 2000),
	\ring, Pkey(\start).linexp(0, 1, 30, 3000)
)).play;

)


// Example 4: Band-Pass per Grain
// A narrow band at a random frequency for every grain: the voice becomes pitched noise

(

Pdef(\pg, Pbind(
	\instrument, \gbpf,
	\buf, ~seq,
	\dur, 0.15,
	\delta, 0.015,
	\amp, ~amp * 4,
	\start, Pseries(0, 0.0008, inf) % 1,
	\freq, Pexprand(200, 6000),
	\rq, 0.02,
	\pan, Pwhite(-0.8, 0.8)
)).play;

)


// Example 5: Band-Pass as a Melody
// The band follows a scale, held for a few grains at a time: a melody carved out of speech

(

Pdef(\pg, Pbind(
	\instrument, \gbpf,
	\buf, ~seq,
	\dur, 0.2,
	\delta, 0.02,
	\amp, ~amp * 8,
	\start, Pwhite(0.1, 0.9),
	\freq, Pdup(Pwhite(4, 12), Pxrand([60, 62, 63, 67, 70, 72, 75], inf)).midicps,
	\rq, 0.03
)).play;

)


// Example 6: A Sweep Inside Every Grain
// Each grain is filtered by a band that moves from one frequency to another while it sounds

(

Pdef(\pg, Pbind(
	\instrument, \gsweep,
	\buf, ~cat,
	\dur, Pwhite(0.1, 0.4),
	\delta, 0.03,
	\amp, ~amp,
	\start, Pwhite(0.0, 0.9),
	\from, Pexprand(100, 8000),
	\to, Pexprand(100, 8000),
	\rq, 0.05,
	\pan, Pwhite(-1.0, 1.0)
)).play;

)


// Example 7: Glissandi per Grain
// Each grain glides between two speeds of its own, up or down

(

Pdef(\pg, Pbind(
	\instrument, \ggliss,
	\buf, ~seq,
	\dur, 0.12,
	\delta, 0.015,
	\amp, ~amp,
	\start, Pseries(0, 0.0007, inf) % 1,
	\from, Pexprand(0.25, 4),
	\to, Pexprand(0.25, 4),
	\pan, Pwhite(-0.8, 0.8)
)).play;

)


// Example 8: Glissandi Closing In
// The glissandi start wide and narrow to nothing over twenty seconds

(

Pdef(\pg, Pbind(
	\instrument, \ggliss,
	\buf, ~cat,
	\dur, 0.1,
	\delta, 0.01,
	\amp, ~amp,
	\start, Pwhite(0.1, 0.8),
	\width, Pseg([3, 0], 20),
	\from, Pfunc { |e| 2 ** e[\width].rand2 },
	\to, Pfunc { |e| 2 ** e[\width].rand2 }
)).play;

)


// Example 9: Morphing by Crossfade
// Every grain mixes the two files at the same position; the mix goes from one to the other and back

(

Pdef(\pg, Pbind(
	\instrument, \gmorph,
	\a, ~seq,
	\b, ~cat,
	\dur, 0.1,
	\delta, 0.02,
	\amp, ~amp,
	\start, Pseries(0, 0.0005, inf) % 0.7,
	\mix, Pseg([0, 1, 0], [10, 10], \sine, inf)
)).play;

)


// Example 10: Morphing by Probability
// Each grain is wholly one file or the other; the chance of the second rises over twenty seconds

(

Pdef(\pg, Pbind(
	\instrument, \grain,
	\chance, Pseg([0, 1], 20),
	\buf, Pfunc { |e| if(e[\chance].coin, ~cat, ~seq) },
	\dur, 0.08,
	\delta, 0.015,
	\amp, ~amp,
	\start, Pseries(0, 0.0005, inf) % 0.8,
	\pan, Pfunc { |e| if(e[\buf] == ~cat, 0.6, -0.6) }
)).play;

)


// Example 11: Binary Operations per Grain
// Fold, wrap, round or clip, chosen per grain, each with its own drive

(

Pdef(\pg, Pbind(
	\instrument, \gbinary,
	\buf, ~seq,
	\dur, 0.1,
	\delta, 0.02,
	\amp, ~amp,
	\start, Pseries(0, 0.001, inf) % 1,
	\op, Prand([0, 1, 2, 3], inf),
	\drive, Pexprand(1, 20),
	\pan, Pfunc { |e| e[\op] / 1.5 - 1 }
)).play;

)


// Example 12: Resonant Grains
// A comb filter tuned per grain turns the voice into the notes of a chord that changes every two seconds

(

Pdef(\pg, Pbind(
	\instrument, \gcomb,
	\buf, ~seq,
	\dur, 0.25,
	\delta, 0.02,
	\amp, ~amp,
	\start, Pwhite(0.1, 0.9),
	\chord, Pdup(100, Pseq([[48, 55, 63, 70], [46, 53, 62, 69], [44, 51, 60, 67]], inf)),
	\freq, Pfunc { |e| e[\chord].choose.midicps },
	\decay, 0.4,
	\pan, Pwhite(-0.8, 0.8)
)).play;

)


// Example 13: Non-Standard Grains
// No recording at all: each grain is a short random walk drawn by DemandEnvGen

(

Pdef(\pg, Pbind(
	\instrument, \ggendy,
	\dur, Pexprand(0.02, 0.2),
	\delta, Pexprand(0.005, 0.05),
	\amp, ~amp * 0.5,
	\lo, Pwhite(2, 10),
	\hi, Pkey(\lo) * Pwhite(1.5, 6),
	\step, Pexprand(0.02, 0.3),
	\pan, Pwhite(-1.0, 1.0)
)).play;

)


// Example 14: A Different Process for Every Grain
// The instrument itself is chosen per grain; each synth ignores the keys it does not use

(

Pdef(\pg, Pbind(
	\instrument, Pwrand([\grain, \gring, \gbpf, \ggliss, \gbinary, \gcomb], [3, 1, 1, 1, 1, 1].normalizeSum, inf),
	\buf, ~cat,
	\dur, 0.12,
	\delta, 0.02,
	\amp, ~amp,
	\start, Pseries(0, 0.0005, inf) % 0.9,
	\ring, Pexprand(100, 1000),
	\freq, Pexprand(200, 4000),
	\rq, 0.05,
	\from, Pexprand(0.5, 2),
	\to, Pexprand(0.5, 2),
	\op, Prand([0, 1, 2, 3], inf),
	\drive, Pexprand(2, 10),
	\pan, Pwhite(-0.8, 0.8)
)).play;

)


// Stop

Pdef(\pg).stop;
