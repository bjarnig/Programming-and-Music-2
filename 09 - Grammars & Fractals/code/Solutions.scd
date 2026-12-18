////////////////////////////////////////////////////////////////
//
//               Grammars & Fractals, Solutions
//
////////////////////////////////////////////////////////////////

One possible solution for each exercise. Run the two setup blocks
first. 9, 10 and 18 need the NatureToolkit quark.

s.boot;

( // the instruments of the examples, from Grammars, LSystemsExtended, LSystems, Fractals and 1FNoise

SynthDef(\sine, { arg out=0, freq=440, sus=0.05;
	var env = EnvGen.kr(Env.perc(0.01, sus, 0.2), doneAction:2);
	Out.ar(out, SinOsc.ar(freq, 0, env) ! 2)
}).add;

SynthDef(\lsysTone, {
	|out=0, freq=440, amp=0.2, atk=0.01, rel=0.3, pan=0|
	var sig, env;
	env = EnvGen.ar(Env.perc(atk, rel), doneAction: 2);
	sig = SinOsc.ar(freq) + SinOsc.ar(freq * 2.01, mul: 0.2);
	sig = sig * env * amp;
	Out.ar(out, Pan2.ar(sig, pan));
}).add;

SynthDef(\lsysPercussion, {
	|out=0, freq=500, amp=0.2, rel=0.1|
	var sig, env;
	env = EnvGen.ar(Env.perc(0.001, rel), doneAction: 2);
	sig = SinOsc.ar(freq) * SinOsc.ar(freq * 1.5);
	sig = sig * env * amp;
	Out.ar(out, sig ! 2);
}).add;

SynthDef(\pulse, {
	|out=0,pan=0,note=60,amp=1.0,res=0.5,atk=0.1,sus=0.1,rel=0.1|
	var sig, env;
	env = EnvGen.ar(Env.linen(atk, sus, rel), doneAction:2);
	sig = Impulse.ar(note.midicps * 0.25);
	Out.ar(out, Pan2.ar(sig, pan, amp) * env);
}).add;

SynthDef(\fractalTone, {
	|out=0, freq=440, amp=0.2, atk=0.01, rel=0.2, pan=0|
	var sig, env;
	env = EnvGen.ar(Env.perc(atk, rel), doneAction: 2);
	sig = SinOsc.ar(freq) + SinOsc.ar(freq * 2, mul: 0.3) + SinOsc.ar(freq * 3, mul: 0.1);
	sig = sig * env * amp;
	Out.ar(out, Pan2.ar(sig, pan));
}).add;

)

( // the functions and lists of the examples that the exercises change

a = ["the", "a", "an"];
n = ["software", "computer", "music", "musician", "piece"];
v = ["composes", "makes", "hears", "performs"];
~ns = { a[a.size.rand] + n[n.size.rand] };
~vs = { v[v.size.rand] + ~ns.value };
~s = { ~ns.value + ~vs.value };

l = {|i| Pbrown(40, 50, 0.5).asStream.nextN(i) };
m = {|i| Pbeta(60, 70, 1).asStream.nextN(i) };
h = {|i| Pwhite(80, 90).asStream.nextN(i) };
~lm = { l.value(rrand(2, 3)) ++ m.value(4) };
~hl = { h.value(4) ++ l.value(rrand(5, 7)) };
~mh = { m.value(rrand(1, 3)) ++ h.value(6) };

~lsystem = { |axiom, rules, iterations|
	var current = axiom;
	iterations.do {
		current = current.as(Array).collect { |char| rules[char] ?? char.asString }.join;
	};
	current
};

~fractalMelody = { |baseNote, intervals, duration, amp, depth, synth = \fractalTone|
	Routine {
		intervals.do { |interval|
			var note = baseNote + interval;
			Synth(synth, [\freq, note.midicps, \amp, amp, \rel, duration * 0.8]);
			if(depth > 1) {
				~fractalMelody.(note + 12, intervals, duration / intervals.size,
					amp * 0.7, depth - 1, synth);
			};
			duration.wait;
		};
	}.play;
};

~thueMorse = { |iterations|
	var sequence = [0];
	iterations.do {
		sequence = sequence.collect { |bit| if(bit == 0) { [0, 1] } { [1, 0] } }.flat;
	};
	sequence
};

~sierpinskiPitches = { |basePitches, depth|
	var result = basePitches.copy;
	depth.do {
		var newPitches = [];
		(result.size - 1).do { |i|
			newPitches = newPitches.add(result[i]);
			newPitches = newPitches.add((result[i] + result[i + 1]) / 2);
		};
		result = newPitches.add(result.last);
	};
	result
};

)


/* 1. In the phrase maker of Grammars.scd, add a list of adjectives
and the rule NS -> A + Adj + N. */

(
a = ["the", "a", "an"];
n = ["software", "computer", "music", "musician", "piece"];
v = ["composes", "makes", "hears", "performs"];
j = ["slow", "broken", "distant", "bright"];    // adjective

~ns = { a[a.size.rand] + j[j.size.rand] + n[n.size.rand] };
~vs = { v[v.size.rand] + ~ns.value };
~s = { ~ns.value + ~vs.value };

4.do { (~s.value ++ ".").postln }
)


/* 2. In the phrase maker, let ~vs end with a second verb sentence
half of the time. */

(
// half of the time the verb sentence rewrites itself once more
~vs = { var vs = v[v.size.rand] + ~ns.value; if(0.5.coin, { vs + "and" + ~vs.value }, { vs }) };
4.do { (~s.value ++ ".").postln }
)


/* 3. In the note grammar of Grammars.scd, add a fourth part, LoHi,
and put it at the start of the phrase. */

(
~loHi = { l.value(3) ++ h.value(3) };
~p = { ~loHi.value ++ ~lm.value ++ ~hl.value ++ ~mh.value };
Pbind(\instrument, \sine, \midinote, Pseq(~p.value, inf), \dur, 0.2).play
)


/* 4. In the note grammar, give every part its own duration, so that
the three parts can be told apart. */

(
var parts = [~lm.value, ~hl.value, ~mh.value];
var durs = [0.3, 0.1, 0.2];
Pbind(
	\instrument, \sine,
	\midinote, Pseq(parts.flat, 2),
	\dur, Pseq(parts.collect({ |part, i| durs[i] ! part.size }).flat, 2)
).play
)


/* 5. In Algae Growth of LSystemsExtended.scd, change the rules to
$A: "AB", $B: "AA" and play 6 iterations. */

(
var lstring = ~lsystem.("A", ($A: "AB", $B: "AA"), 6);
var currentNote = 60;
lstring.size.postln;    // 64
fork {
	lstring.do { |char|
		Synth(\lsysTone, [\freq, currentNote.midicps, \amp, 0.15, \rel, 0.2]);
		currentNote = switch(char, $A, { currentNote + 1 }, $B, { currentNote - 1 }, { currentNote });
		0.1.wait;
	};
};
)


/* 6. In Algae Growth, let A and B choose the duration (0.1 or 0.3)
instead of moving the pitch. */

(
var lstring = ~lsystem.("A", ($A: "AB", $B: "A"), 7);
fork {
	lstring.do { |char|
		Synth(\lsysTone, [\freq, 60.midicps, \amp, 0.15, \rel, 0.2]);
		(if(char == $A, { 0.1 }, { 0.3 })).wait;
	};
};
)


/* 7. In the rhythm L-system, add a third symbol Z of three times
the base duration, with the rule $Y: "YZ", $Z: "X". */

(
var lstring = ~lsystem.("X", ($X: "Y", $Y: "YZ", $Z: "X"), 8);
var baseDur = 0.1;
var pitches = [60, 62, 64, 65, 67];
lstring.postln;
fork {
	lstring.do { |char, i|
		var dur = switch(char, $X, { baseDur }, $Y, { baseDur * 2 }, $Z, { baseDur * 3 }, { baseDur });
		Synth(\lsysPercussion, [\freq, pitches.wrapAt(i).midicps, \amp, 0.2, \rel, dur * 0.8]);
		dur.wait;
	};
};
)


/* 8. In the Prewrite example of LSystems.scd, play the stream as
the durations of a Pbind. */

(
Pbind(
	\instrument, \sine,
	\midinote, 72,
	\dur, Prewrite(1.00, (
		1.00: [0.25, 0.50],
		0.25: [0.15],
		0.50: [1.25, 0.125]
	), 3)
).play
)


/* 9. Draw the Quadratic Snowflake with 2, 3 and 4 iterations, and
post the size of each string. */

(
[2, 3, 4].do { |i|
	k = LSys("F", ["F" -> "F+F-F-F+F"]).applyRules(i);
	[i, k.size].postln;    // [2, 49], [3, 249], [4, 1249]
	LSPlant(20@350, 90, 90, Rect(300, 300, 530, 500), { Color.rand }).drawSize_(6 - i).draw(k);
};
)


/* 10. In the Plsys pattern of LSystems.scd, make b fall by 2 and
last 0.3 seconds. */

(
var base = "aab";
var rule = ["aa" -> "ab", "a" -> "b", "bb" -> "ab", "b" -> "ba"];
var note = 60;

Pbind(
	\instrument, \pulse,
	\lsys, Plsys(Pseq(base), rule, 64),
	\note, Pfunc({|ev|
		if(ev.lsys.asString == "a", { note = note + 3 }, { note = note - 2 });
		note
	}),
	\dur, Pfunc({|ev| if(ev.lsys.asString == "a", { 0.1 }, { 0.3 }) })
).play
)


/* 11. In the fractal melody of Fractals.scd, use the intervals [0,
7] and a depth of 4. */

~fractalMelody.(40, [0, 7], 1.5, 0.25, 4);


/* 12. Change the fractal melody so that each level is an octave
lower instead of higher. */

(
~fractalMelodyDown = { |baseNote, intervals, duration, amp, depth, synth = \fractalTone|
	Routine {
		intervals.do { |interval|
			var note = baseNote + interval;
			Synth(synth, [\freq, note.midicps, \amp, amp, \rel, duration * 0.8]);
			if(depth > 1) {
				~fractalMelodyDown.(note - 12, intervals, duration / intervals.size,
					amp * 0.7, depth - 1, synth);
			};
			duration.wait;
		};
	}.play;
};

~fractalMelodyDown.(84, [0, 2, 5], 1.5, 0.25, 4);
)


/* 13. Play the Thue-Morse sequence of 6 iterations as a rhythm: 0
waits 0.1 seconds and 1 waits 0.2. */

(
var tm = ~thueMorse.(6);
fork {
	tm.do { |bit|
		Synth(\fractalTone, [\freq, 60.midicps, \amp, 0.15, \rel, 0.1]);
		(if(bit == 0) { 0.1 } { 0.2 }).wait;
	};
};
)


/* 14. Play the Sierpinski pitches from [36, 96] with a depth of 4.
*/

(
var pitches = ~sierpinskiPitches.([36, 96], 4);
pitches.postln;    // 17 pitches from 36 to 96 in steps of 3.75
fork { pitches.do { |p| Synth(\fractalTone, [\freq, p.midicps, \amp, 0.15, \rel, 0.3]); 0.1.wait } };
)


/* 15. In Recursion.scd, write a recursive function that returns the
sum of the numbers from 1 to n. */

~sumTo = { |n| if(n <= 1, { n }, { n + ~sumTo.(n - 1) }) };
~sumTo.(10)    // 55


/* 16. Write a recursive function that halves a duration until it is
below 0.05, returns all the durations, and play them. */

(
~halves = { |dur| if(dur < 0.05, { [] }, { [dur] ++ ~halves.(dur / 2) }) };
~halves.(1).postln;    // [1, 0.5, 0.25, 0.125, 0.0625]

fork {
	~halves.(1).do { |dur|
		Synth(\fractalTone, [\freq, 67.midicps, \amp, 0.15, \rel, dur]);
		dur.wait;
	};
};
)


/* 17. Make a generative grammar for reading a buffer. Try to design
carefully the grammar so that different parts of the buffer appear
in varying ways. */

(
// rules choose which part of the buffer to read: A is the start, B the middle, C the end
b = Buffer.read(s, Platform.resourceDir +/+ "sounds/a11wlk01.wav");

SynthDef(\grain, { |buf, pos = 0, dur = 0.2, rate = 1, amp = 0.3|
	var env = EnvGen.ar(Env.sine(dur), doneAction: 2);
	var sig = PlayBuf.ar(1, buf, rate * BufRateScale.kr(buf), startPos: pos * BufFrames.kr(buf));
	Out.ar(0, sig * env * amp ! 2);
}).add;
)

(
var rules = ($S: "AB", $A: "ACA", $B: "BC", $C: "BA");
var string = ~lsystem.("S", rules, 4);
var positions = ($A: [0, 0.2], $B: [0.4, 0.6], $C: [0.8, 0.95]);
string.postln;
Pbind(
	\instrument, \grain,
	\buf, b,
	\pos, Pseq(string.as(Array).collect({ |c| positions[c] }), 1).collect({ |range| rrand(range[0], range[1]) }),
	\dur, Pseq(string.as(Array).collect({ |c| (A: 0.15, B: 0.3, C: 0.08)[c.asSymbol] }), 1),
	\rate, Pseq(string.as(Array).collect({ |c| (A: 1, B: 0.5, C: 2)[c.asSymbol] }), 1)
).play;
)


/* 18. L-Systems are known to be able to generate complex rhythmical
patterns. Using the NatureToolkit patterns, implement a rhythmic
development of an L-System with a simple sound source. The system
should influence the duration of events but always take a previous
duration into account (not simply mapping a value to duration but
mapping a value to a dynamic modifier of duration). */

(
// each symbol scales the previous duration instead of setting it
var lstring = LSys("a", ["a" -> "ab", "b" -> "ca", "c" -> "a"]).applyRules(7);
var dur = 0.2;
var scale = ($a: 1.1, $b: 0.8, $c: 1.25);
lstring.postln;
fork {
	lstring.do { |char|
		dur = (dur * scale[char]).clip(0.05, 0.6);
		Synth(\lsysPercussion, [\freq, 600, \amp, 0.2, \rel, dur * 0.8]);
		dur.wait;
	};
};
)


/* 19. Implement a fractal process for playing back patterns. The
process should be recursive and self-similar. */

(
// a pattern that plays itself inside every one of its events, at a third of the length
~fractalPattern = { |notes, dur, depth|
	Pspawner({ |sp|
		notes.do { |note|
			sp.par(Pbind(\instrument, \fractalTone, \midinote, note, \dur, Pn(dur, 1), \amp, 0.05 * depth, \rel, dur));
			if(depth > 1) { sp.par(~fractalPattern.(notes + 12, dur / notes.size, depth - 1)) };
			sp.wait(dur);
		};
	})
};
~fractalPattern.([48, 51, 55], 1.2, 3).play;
)


/* 20. Implement the 1/f noise algorithm described on the Voss
algorithm slide in code. */

(
// Voss: n dice, die k is thrown again every 2 ** k steps, the value is their sum
~voss = { |n = 3, count = 8|
	var dice = { 6.rand + 1 } ! n;
	count.collect { |i|
		n.do { |k| if(i % (2 ** k) == 0) { dice[k] = 6.rand + 1 } };
		dice.sum
	}
};
~voss.(3, 8).postln;

Pbind(\instrument, \sine, \midinote, Pseq(~voss.(5, 64) + 40, 1), \dur, 0.15, \sus, 0.2).play;
)
