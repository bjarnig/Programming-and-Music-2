////////////////////////////////////////////////////////////////
//
//                    Grammars & Fractals
//
////////////////////////////////////////////////////////////////

The examples from the slides in order. Run the setup block first.
The Plsys, LSys and LSPlant examples need the NatureToolkit quark,
and the 1/f examples the ddwPatterns quark.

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


///////////////////// Generative Grammars //////////////////////

// S -> NS + VS   (sentence)
// NS -> A + N    (noun sentence)
// VS -> V + NS   (verb sentence)
(
a = ["the", "a", "an"];                                       // article
n = ["software", "computer", "music", "musician", "piece"];   // noun
v = ["composes", "makes", "hears", "performs"];              // verb

~ns = { a[a.size.rand] + n[n.size.rand] };
~vs = { v[v.size.rand] + ~ns.value };
~s = { ~ns.value + ~vs.value };

4.do { (~s.value ++ ".").postln }
)


// Phrase -> LoMiddle + HiLow + MiddleHi
(
l = {|i| Pbrown(40, 50, 0.5).asStream.nextN(i) };   // lo
m = {|i| Pbeta(60, 70, 1).asStream.nextN(i) };      // middle
h = {|i| Pwhite(80, 90).asStream.nextN(i) };        // hi

~lm = { l.value(rrand(2, 3)) ++ m.value(4) };
~hl = { h.value(4) ++ l.value(rrand(5, 7)) };
~mh = { m.value(rrand(1, 3)) ++ h.value(6) };
~p = { ~lm.value ++ ~hl.value ++ ~mh.value };

~p.value.postln;

Pbind(\instrument, \sine, \midinote, Pseq(~p.value, inf), \dur, 0.2).play
)


///////////////////// Lindenmayer Systems //////////////////////

// rewrite every character of the string by its rule, a number of times
(
~lsystem = { |axiom, rules, iterations|
	var current = axiom;
	iterations.do {
		current = current.as(Array).collect { |char|
			rules[char] ?? char.asString
		}.join;
	};
	current
};
)

(
var rules = ($A: "AB", $B: "A");
5.do { |i| ("Iteration %: %").format(i, ~lsystem.("A", rules, i)).postln };
)


// algae growth: A moves the pitch up, B moves it down
(
var lstring = ~lsystem.("A", ($A: "AB", $B: "A"), 7);
var currentNote = 60;

"L-string: ".post; lstring.postln;

fork {
	lstring.do { |char|
		Synth(\lsysTone, [\freq, currentNote.midicps, \amp, 0.15, \rel, 0.2]);
		currentNote = switch(char,
			$A, { currentNote + 1 },
			$B, { currentNote - 1 },
			{ currentNote });
		0.1.wait;
	};
};
)


// an L-system for rhythms: X is short, Y is twice as long
(
var lstring = ~lsystem.("X", ($X: "Y", $Y: "YX"), 8);
var baseDur = 0.1;
var pitches = [60, 62, 64, 65, 67];

"Rhythm L-string: ".post; lstring.postln;

fork {
	lstring.do { |char, i|
		var dur = switch(char, $X, { baseDur }, $Y, { baseDur * 2 }, { baseDur });
		Synth(\lsysPercussion, [\freq, pitches.wrapAt(i).midicps, \amp, 0.2, \rel, dur * 0.8]);
		dur.wait;
	};
};
)


/////////////////////// Rewriting Rules ////////////////////////

// simple rewrite rules with patterns
(
t = Prewrite(1.00, (
	1.00: [0.25, 0.50],
	0.25: [0.15],
	0.50: [1.25, 0.125]
), 2).asStream;

t.nextN(8)
)

// or using Plsys from the NatureToolkit quark
Plsys(Pseq("aab"), ["aa" -> "ab", "a" -> "b", "bb" -> "ab", "b" -> "ba"], 10).asStream.all;


// use with patterns
(
var base = "aab";
var rule = ["aa" -> "ab", "a" -> "b", "bb" -> "ab", "b" -> "ba"];
var note = 60;

Pbind(
	\instrument, \pulse,
	\lsys, Plsys(Pseq(base), rule, 64),
	\note, Pfunc({|ev|
		if(ev.lsys.asString == "a", { note = note + 3 }, { note = note - 1 });
		note
	}),
	\dur, Pfunc({|ev| if(ev.lsys.asString == "a", { 0.1 }, { 0.2 }) })
).play
)


/////////////////////// Turtle Graphics ////////////////////////

// F => draw line, f => draw empty line, + => rotate left, - => rotate right
LSPlant(360@350, 0, argAngle: 90).drawSize_(12).draw("F+F+F-F");

// from the NatureToolkit (Islands and Lakes)
(
a = LSys("F+F+F+F", ["F" -> "F+f-FF+F+FF+Ff+FF-f+FF-F-FF-Ff-FFF", "f" -> "ffffff"]);
k = a.applyRules(2);
LSPlant(360@350, 0, argAngle: 90).drawSize_(12).draw(k);
)

// Quadratic Snowflake from A.B.O.P. fig. 1.7b
(
a = LSys("F", ["F" -> "F+F-F-F+F"]);
k = a.applyRules(5);
LSPlant(20@350, 90, 90, Rect(300, 300, 530, 500), { Color.rand }).drawSize_(2).draw(k);
)


/////////////////////////// Fractals ///////////////////////////

// a melody that plays a smaller version of itself within each note
(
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

~fractalMelody.(40, [0, 2, 5], 1.5, 0.25, 5);
)


////////////////////////// Recursion ///////////////////////////

// factorial, the product of all integers less than or equal to n
f = { |x| if(x <= 1) { 1 } { x * f.value(x - 1) } };
f.value(4)    // 24

// sum the numbers in a list
~sum = {|list| if(list.size == 1, { list[0] }, { list[0] + ~sum.value(list.copyToEnd(1)) }) };
~sum.value([2, 4, 8])    // 14

// reverse a string
r = {|str| if(str.size < 1, { str }, { r.(str.copyToEnd(1)) ++ str[0] }) };
r.value("ram")    // mar

// the fibonacci sequence, 0, 1, 1, 2, 3, 5, 8, 13, 21 ..
b = { |x| if(x < 2) { x } { b.(x - 1) + b.(x - 2) } };
b.value(8)    // 21


///////////////////// Fractals - Algorithm /////////////////////

// insert the midpoint between every two pitches, depth times
(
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

(
var pitches = ~sierpinskiPitches.([40, 80, 50], 3);
"Sierpinski pitches: ".post; pitches.postln;
fork { pitches.do { |p| Synth(\fractalTone, [\freq, p.midicps, \amp, 0.15, \rel, 0.3]); 0.05.wait } };
)


///////////////////// Thue-Morse Sequence //////////////////////

// start: 0, then 0 -> 01 and 1 -> 10, giving 0, 01, 0110, 01101001 ...
(
~thueMorse = { |iterations|
	var sequence = [0];
	iterations.do {
		sequence = sequence.collect { |bit| if(bit == 0) { [0, 1] } { [1, 0] } }.flat;
	};
	sequence
};
)

(
var tm = ~thueMorse.(5);
"Thue-Morse: ".post; tm.postln;
fork {
	tm.do { |bit|
		var pitch = if(bit == 0) { 60 } { 72 };
		Synth(\fractalTone, [\freq, pitch.midicps, \amp, 0.15, \rel, 0.15,
			\pan, if(bit == 0) { -0.4 } { 0.4 }]);
		0.1.wait;
	};
};
)


////////////////////////// 1/f Noise ///////////////////////////

// Pvoss and Pmcvoss come from the ddwPatterns quark
Quarks.install("ddwPatterns");

a = Pvoss.new.asStream.nextN(350);
a.plot;

(
SynthDef(\simpleFm, {|amp=0.5, note=60, atk=0.01, rel=0.2, mod=0.25|
	var env = EnvGen.ar(Env.perc(atk, rel), doneAction: 2) * amp;
	var sig = PMOsc.ar(note.midicps, note.midicps * 2, mod * 10) * env;
	OffsetOut.ar(0, sig ! 2);
}).add;
)

p = Pbind(\instrument, \simpleFm, \note, Pmcvoss(20, 60, 1), \dur, 0.1).play;
p.stop;
