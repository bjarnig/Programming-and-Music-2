////////////////////////////////////////////////////////////////
//
//          06 - Wavesets
//
////////////////////////////////////////////////////////////////


Be careful with volume. SafetyNet can prevent harmful signals.


// Wavesets divide audio into segments at zero-crossings
// Each segment can be manipulated independently for microsound synthesis

(

{
	if(Quarks.installed.collect(_.name).includes("Wavesets").not) {
		Quarks.install("Wavesets");
		thisProcess.recompile;
	};
}

)

(

{
	~path = (PathName(thisProcess.nowExecutingPath)).pathOnly;
	~path = ~path ++ "sounds/";

	~a = Wavesets.from(~path ++ "sequencem.wav");
	~b = Wavesets.from(~path ++ "bikecatm.wav");

	s.sync;

	SynthDef(\waveset, { |out=0, buf=0, start=0, length=441, playRate=1, sustain=1, amp=0.2, pan=0|
		var phasor = Phasor.ar(0, BufRateScale.ir(buf) * playRate, 0, length) + start;
		var env = EnvGen.ar(Env([amp, amp, 0], [sustain, 0]), doneAction: 2);
		OffsetOut.ar(out, Pan2.ar(BufRd.ar(1, buf, phasor) * env, pan));
	}).add;

	SynthDef(\wavesine, { |out=0, freq=440, sustain=1, amp=0.2, pan=0|
		var env = EnvGen.ar(Env([amp, amp, 0], [sustain, 0]), doneAction: 2);
		OffsetOut.ar(out, Pan2.ar(SinOsc.ar(freq, 0) * env, pan));
	}).add;

	SynthDef(\waveharm, { |out=0, buf=0, start=0, length=441, sustain=1, amp=0.2, pan=0, h2=0.5, h3=0.3|
		var rate = BufRateScale.ir(buf);
		var read = { |r| BufRd.ar(1, buf, Phasor.ar(0, rate * r, 0, length) + start) };
		var env = EnvGen.ar(Env([amp, amp, 0], [sustain, 0]), doneAction: 2);
		var snd = read.(1) + (read.(2) * h2) + (read.(3) * h3);
		OffsetOut.ar(out, Pan2.ar(snd / (1 + h2 + h3) * env, pan));
	}).add;

	// Turns \set, \startWs, \numWs, \repeats and \playRate into frames and a duration
	~frames = Pfunc({ |ev|
		var start, length, wsDur;
		#start, length, wsDur = ev[\set].frameFor(ev[\startWs], ev[\numWs]);
		[ev[\set].buffer, start, length, wsDur * ev[\repeats] / ev[\playRate].abs]
	});

	s.sync;

	"Wavesets ready. % and % wavesets".format(~a.numXings, ~b.numXings).postln;
}.fork;

)


// Example 1: Pure Playback
// Every waveset once, in order: the original sound, rebuilt from its pieces

(

Pbindef(\ws).clear;
Pbindef(\ws,
	\instrument, \waveset,
	\set, ~a,
	\startWs, Pseries(0, 1, ~a.numXings - 1).repeat,
	\numWs, 1,
	\playRate, 1,
	\repeats, 1,
	\amp, 0.5,
	[\buf, \start, \length, \sustain], ~frames,
	\dur, Pkey(\sustain)
).play;

)


// Example 2: Repetition
// Each waveset three times: three times longer, and the pitch breaks into a buzz

(

Pbindef(\ws, \repeats, 10);

)


// Example 3: Transposition
// Twice the speed, twice the repeats: an octave up, at the original length

(

Pbindef(\ws, \playRate, 2, \repeats, 2);

)


// Example 4: Scrambling
// Wavesets picked at random from the whole file

(

Pbindef(\ws, \startWs, Pwhite(0, ~a.numXings - 1), \playRate, 1, \repeats, 4);

)


// Example 5: Breathing Omission
// The share of wavesets left out rises and falls

(

Pbindef(\ws).clear;
Pbindef(\ws,
	\instrument, \waveset,
	\set, ~a,
	\startWs, Pseries(0, 1, ~a.numXings - 1).repeat,
	\numWs, 2,
	\playRate, 1,
	\repeats, 1,
	\keep, Pseg(Pseq([1, 0.05, 1, 0.3], inf), Pseq([4, 3, 2, 5], inf)),
	\amp, Pfunc({ |ev| if(ev[\keep].coin, 0.5, 0) }),
	[\buf, \start, \length, \sustain], ~frames,
	\dur, Pkey(\sustain)
).play;

)


// Example 6: Interleaving
// Groups of wavesets from the two files take turns

(

Pbindef(\ws).clear;
Pbindef(\ws,
	\instrument, \waveset,
	\set, Pseq([Pn(~a, Pwhite(1, 8).asStream), Pn(~b, Pwhite(1, 8).asStream)], inf),
	\pos, Pseries(0, 0.0002, inf) % 1,
	\startWs, Pfunc({ |ev| (ev[\pos] * ev[\set].numXings).asInteger }),
	\numWs, 1,
	\playRate, 1,
	\repeats, 2,
	\amp, 0.5,
	\pan, Pfunc({ |ev| if(ev[\set] === ~a, -0.5, 0.5) }),
	[\buf, \start, \length, \sustain], ~frames,
	\dur, Pkey(\sustain)
).play;

)


// Example 7: Averaging
// Each waveset is stretched to the mean length of its neighbours, so the pitch is smoothed out

(

var width = 31;
var avg = ~a.lengths.collect { |l, i|
	~a.lengths.copyRange((i - width).max(0), i + width).mean
};

Pbindef(\ws).clear;
Pbindef(\ws,
	\instrument, \waveset,
	\set, ~a,
	\startWs, Pseries(0, 1, ~a.numXings - 1).repeat,
	\numWs, 1,
	\playRate, Pfunc({ |ev| ~a.lengths.clipAt(ev[\startWs]) / avg.clipAt(ev[\startWs]) * 0.5 }),
	\repeats, 1,
	\amp, 0.5,
	[\buf, \start, \length, \sustain], ~frames,
	\dur, Pkey(\sustain)
).play;

)


// Example 8: Reversal in Groups
// Each group of wavesets is played backwards the group size changes

(

Pbindef(\ws).clear;
Pbindef(\ws,
	\instrument, \waveset,
	\set, ~b,
	\numWs, Pbrown(1, 40, 3).asInteger,
	\startWs, Pfunc({ |ev| ~pos = ((~pos ? 0) + ev[\numWs]) % (~b.numXings - 40) }),
	\playRate, -1,
	\repeats, Pwrand([1, 2, 4], [0.7, 0.2, 0.1], inf),
	\amp, 0.5,
	[\buf, \start, \length, \sustain], ~frames,
	\dur, Pkey(\sustain)
).play;

)


// Example 9: Harmonic Distortion
// Each waveset sounds with copies of itself at two and three times the speed

(

Pbindef(\ws).clear;
Pbindef(\ws,
	\instrument, \waveharm,
	\set, ~a,
	\startWs, Pseries(0, 1, ~a.numXings - 1).repeat,
	\numWs, 1,
	\playRate, 1,
	\repeats, 3,
	\h2, Pseg(Pseq([0, 2, 0.5], inf), 3),
	\h3, Pseg(Pseq([1.5, 0, 1], inf), 5),
	\amp, 0.5,
	[\buf, \start, \length, \sustain], ~frames,
	\dur, Pkey(\sustain)
).play;

)


// Example 10: Waveset Chords
// One waveset at three rates at once, the chord changing with every group

(

Pbindef(\ws).clear;
Pbindef(\ws,
	\instrument, \waveset,
	\set, ~b,
	\startWs, Pbrown(0, ~b.numXings - 20, 50).asInteger,
	\numWs, 4,
	\playRate, Pdup(Pwhite(4, 20), Pxrand([[1, 5/4, 3/2], [1, 4/3, 16/9], [1, 9/8, 7/4], [0.5, 1, 1.5]], inf)),
	\repeats, 6,
	\amp, 0.25,
	\pan, [-0.6, 0, 0.6],
	[\buf, \start, \length, \sustain], Pfunc({ |ev|
		var start, length, wsDur;
		#start, length, wsDur = ev[\set].frameFor(ev[\startWs], ev[\numWs]);
		[ev[\set].buffer, start, length, wsDur * ev[\repeats] / ev[\playRate]]
	}),
	\dur, Pfunc({ |ev| ev[\sustain][0] })
).play;

)


// Stop

Pbindef(\ws).stop;
