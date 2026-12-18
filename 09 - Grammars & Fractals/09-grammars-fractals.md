---
theme: seriph
addons:
  - ./shared
title: Programming and Music 2 — 09 Grammars & Fractals
titleTemplate: '%s'
layout: default
class: title
transition: slide-left
colorSchema: dark
favicon: /favicon.ico
mdc: true
---

<div class="logos">
  <img src="/figures/logo-001.png" alt="Institute of Sonology" />
  <img src="/figures/logo-002.png" alt="Royal Conservatoire The Hague" />
</div>

<div class="deck-title">Grammars & Fractals</div>

<div class="sub">
  Programming and Music 2
  <a href="https://www.bjarni-gunnarsson.net">https://www.bjarni-gunnarsson.net</a>
</div>

---

# Grammars

*Syntax*, (syntaxis in Greek) a term for an **arrangement**. The syntax dictates how words are arranged. It brings forth the relationship of **meaning within sentences**. Syntax deals with **combination** of words and their **structure**.

**Grammar**, (Grammatika in Greek) refers to the *the art of writing*.

*"the study or use of the rules about how words change their form and combine with other words to express meaning".* (Cambridge Dictionary)

**Grammar** refers to the set of rules in a given language (including syntax).

---

# Grammars

**Expressions** in a given language are made up of a combination of units.

The **syntax** of the language allows for checking whether the given expression conforms to its rules (whether it is syntactically correct).

Sequences are correct if they conform to **syntactic rules** but this still does not guarantee that the phrases are meaningful.

---

# Generative Grammars

Generative Grammars are a grammar type where **formal rules** are used to **generate** possible sentences in a language. Instead of analysing, the rules both generate and define the valid outcomes.

The generation of new sequences in a generative grammar occurs by means of **rewriting rules**. Here, symbols on the left-hand side of an expression are rewritten by symbols on the right-hand side.

An important difference exists between symbols that can be rewritten (**non-terminal symbols**) and symbols that cannot (**terminal symbols**).

---

# Generative Grammars

*"Concepts that allow a hierarchical division of the musical material and work with the substitution of symbols can naturally be best formulated by a generative grammar."* (Nierhaus)

The analysis form of **transformational generative grammar** is a generative grammar, usually of a natural language, that uses defined operations or transformations to generate new sentences from existing ones.

---
class: light
---

# Generative Grammars

<div class="fig tall"><img src="/figures/grammar-000.png" /></div>

<div class="caption">A possible phrase maker.</div>

---
class: light
---

# Generative Grammars

<div style="display: grid; grid-template-columns: repeat(3, auto); gap: 0 2.5rem; font-size: 0.8em; margin-top: 0.6rem">
<div>S (sentence)<br>NP (nominal phrase)<br>VP (verbal phrase)<br>V (verb)</div>
<div>V (verb)<br>PP (prepositional phrase)<br>AP (adjective phrase)<br>Adv (adverb)</div>
<div>Adv (adverb)<br>A (adjective)<br>P (preposition)<br>DET (article/determiner)<br>N (noun)</div>
</div>

<div style="display: flex; flex-direction: column; gap: 0.8rem; margin-top: 1rem; align-items: flex-start">
<img src="/figures/nierhaus-000.png" style="width: 28.5rem; max-width: none; max-height: none" />
<img src="/figures/nierhaus-001.png" style="width: 24rem; max-width: none; max-height: none" />
</div>

<div class="src">(Nierhaus, Algorithmic Composition)</div>

---
class: light
---

# Generative Grammars

<div class="fig tall"><img src="/figures/nierhaus-002.png" /></div>

<div class="src">(Nierhaus, Algorithmic Composition)</div>

---

# Generative Grammars

```supercollider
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
```

---

# Generative Grammars

```supercollider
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
```

---

# Deep Structure

**Deep** and **surface** structure.

The deep structure of a linguistic expression is a theoretical construct that seeks to unify several related structures.

The difference between: *'Richard composed the music'* and *'The music was composed by Richard'* (active and passive form).

Some theories (Chomsky) suggest that these are the same surface structure of a common **deep structure**. Different approaches to convey the same meaning.

*Could this apply for generative music algorithms?*

---
layout: center
class: divider
---

L-Systems

---
class: light
---

# Lindenmayer Systems

<div class="fig tall"><img src="/figures/lsystems-000.png" /></div>

---

# Lindenmayer Systems

**Self-similarity** is a term used for structures where each of its parts is a *"reduced-size copy of the whole."*

Self-similar structures can be modeled by **Lindenmayer systems** (LS). These were originally developed as a formal language for the description of the growth process of plants and present a powerful tool for the generation of musical structure in the field of algorithmic composition.

An L-system is a **string rewriting** system that can be used to generate **fractals** and self-similar structures.

---

# Lindenmayer Systems

Main elements of an L-System:

- **Alphabet**. Consists of the valid characters that can be included in the output. An example would be an alphabet of "ABC" where any valid sequence/sentence in the system can only include these three characters.
- **Axiom**. The sentence that describes the initial state of the system. With the alphabet "ABC" possible axioms are: "AA", "CBAABC" or "B".
- **Rules**. First applied to an axiom and then recursively to its output, generating new sentences. Each rule involves a "predecessor" and a "successor". With the rule "A > AB", whenever an "A" is found in a string, it is replaced with "AB".

---
class: light
---

# Lindenmayer Systems

<div class="fig tall"><img src="/figures/lsystems-001.png" /></div>

---

# Lindenmayer Systems

```supercollider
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
```

---

# Lindenmayer Systems

```supercollider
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
```

---

# Lindenmayer Systems

```supercollider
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
```

---

# Rewriting Rules

```supercollider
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
```

---

# Rewriting Rules

```supercollider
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
```

---

# Turtle Graphics

```supercollider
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
```

---
layout: center
class: divider
---

Fractals

---

# Fractals

The term comes from the latin word **fractus** (broken) and first used by **Benoit Mandelbrot** (1975).

*"a rough or fragmented geometric shape that can be split into parts, each of which is (at least approximately) a reduced-size copy of the whole."*

Examples of fractals include **coastlines**, **stock markets** and **weather forecasts**. These often look the same at any scale making it hard to know what the window of operation is.

---

# Fractals

Characterized by a **fine structure** at small scales, infinite **details** emerge the further one zooms into a fractal.

Fundamental concepts recurring in fractals are **recursion levels**, **children branches** and **complexity growth**.

Stochastic fractals are built out of **probabilities** and **randomness**. Unlike the deterministic iterative self-similarity these are **statistically** self-similar.

---

# Fractals

```supercollider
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
```

---

# Recursion

A method of problem solving where one **breaks a problem down into smaller and smaller subproblems** until you get to a small enough problem that it can be solved easily. Recursion usually involves a function **calling itself**.

A recursive function usually has one or more **base cases** where a solution is produced without recurring. It also has **recursive cases** that result in the function calling itself with modified parameters.

Neglecting to implement a base case or to proceed towards a solution in the recursive cases can cause an infinite loop.

---

# Recursion

```supercollider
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
```

---
class: light
---

# Cantor

<div class="fig tall"><img src="/figures/cantor-000.png" /></div>

---
class: light
---

# Sierpinski

<div class="fig tall"><img src="/figures/sierpinski-000.png" /></div>

---
class: light
---

# Mandelbrot

<div class="fig tall"><img src="/figures/mandelbrot-000.png" /></div>

---

# Fractals - Algorithm

```text
Start with a single horizontal line segment.
Repeat for a sufficiently large number of times {
    Repeat over each line segment in the scene {
        Find the midpoint of the line segment.
        Displace the midpoint in Y by a random amount.
        Reduce the range for random numbers.
    }
}
```

---

# Fractals - Algorithm

```supercollider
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
```

---

# Thue-Morse Sequence

```supercollider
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
```

---
class: light
---

# Thom Johnson

<div class="fig tall"><img src="/figures/johnson-000.png" /></div>

<div class="src">http://ssm.editions75.com</div>

---

# Thom Johnson

*"Self-similar melodies are melodies constructed entirely by repeated applications of a single procedure."*

*"Self-similar music simply as music that somehow contains itself within itself and does so on at least three different levels of time."*

On Cage learning from Schoenberg *"I think the most important thing I learned from him was that the microcosm and the macrocosm should be related. Schoenberg talked often about that, and started me thinking in this direction."*

---

# Gary Lee Nelson

Faculty member at the Oberlin Conservatory of Music.

Attended Utrecht University's Institute of Sonology in 1964.

Composed **Fractal Mountains** (1988-89) using fractal concepts.

*"Musical sequences can be generated by mapping the meeting points of each pair of lines onto time and pitch. Each vertex represents the attack point of a note. A second fractal function is used to translate dynamics into MIDI key velocity. The durations of notes are set by another fractal function that shapes texture by controlling the number of notes that are sounding at once. To return to our island analogy, we are determining whether the beach is covered with rocks, pebbles, or fine sand."*

---
class: light
---

# Gary Lee Nelson

<div style="display: flex; gap: 3rem; align-items: flex-end; margin-top: 0.4rem"><img src="/figures/nelson-000.png" style="height: 7.5rem" /><img src="/figures/nelson-001.png" style="height: 5.5rem" /></div>

<div style="font-size: 0.72em; margin-top: 1rem">

*"The harmonic shape in "Fractal Mountains" comes from the tendency of the fractal model to be attracted to particular numbers and thus to particular pitches and MIDI channels. The pull of these "strange attractors" is one of the most interesting features of fractals. In music they produce a sense of tension and release that is appealing physically as well as esthetically. Phrases begin with most notes in a single channel. As the phrase progresses, the notes fan out among the eight channels and the richness of the micro tonal palette is revealed. Near the end of each phrase the notes move toward a different channel and cadence in relative consonance. The center of gravity is constantly changing."*

</div>

<div class="src">http://www.timara.oberlin.edu/gnelson/gnelson.htm</div>

---
layout: center
class: divider
---

<Listen file="nelson-fractal-mountains.mp3">Gary Lee Nelson - Fractal Mountains (1988)</Listen>

---
layout: center
class: divider
---

1/f Noise

---

# 1/f Noise

**1/f** noise refers to the phenomenon of the spectral density of a stochastic process.

1/f **fluctuations** are widely found in nature. During 80 years since the first observation by Johnson (1925), long-memory processes with long-term correlations have been observed in physics, technology, biology, astrophysics, geophysics, economics, psychology, language and even music.

1/f noise has a **'self-similar'** characteristic where local details mirror the overall structure.

---

# 1/f Noise

Research by **Voss** and **Clarke** (1978) found that various types of music and speech reflect 1/f fluctuations in pitch and loudness.

Voss thought that intelligent behavior should show 1/f spectral density.

He is quoted saying *"the small voltages measurable across nerve membranes due to sodium and potassium flow"* are 1/f noise and *"1/f noise (perhaps that found in nerve membranes) may have an essential role in the creative process"*.

*"1/f noise source would be a natural means of adding a large scale structure which is missing from most stochastic music since it is based on a white noise source which is uncorrelated in time, therefore structureless"*

---
class: light
---

# 1/f Noise

<div class="fig tall"><img src="/figures/voss-000.png" /></div>

---
class: light
---

# 1/f Noise

<div class="fig tall"><img src="/figures/voss-001.png" /></div>

Birkhoff's (1884-1944) theory of aesthetic value: *"for a work of art to be pleasing and interesting it should neither be too regular and predictable nor pack too many surprises."*

---

# 1/f Noise - Algorithm (Voss)

In order to produce **2<sup>n</sup>** values, one needs **n** dice runs.

For 8 values, 2<sup>3</sup>, 3 dice are needed.

One die changes every time, one every second time, one every fourth time, etc. See the example below for 0-7.

<div style="font-family: var(--slidev-code-font-family, monospace); font-size: 0.8em; line-height: 1.45">
6 3 4 = 13<br>6 3 5 = 14<br>6 4 1 = 11<br>6 4 3 = 13<br>3 1 6 = 10<br>3 1 5 = 9<br>3 2 2 = 7<br>3 2 4 = 9
</div>

---

# 1/f Noise

```supercollider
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
```

---
layout: center
class: divider
---

Exercises

---

# Exercises

Sixteen short ones first, each a change to one example, then four longer ones. Write them in *Exercises.scd*; every exercise names its file, so run that file's setup block first.

*Solutions.scd* has one setup block for all of them.

---

# Exercises

1. In the phrase maker of *Grammars.scd*, add a list of adjectives and the rule `NS -> A + Adj + N`.
2. In the phrase maker, let `~vs` end with a second verb sentence half of the time.
3. In the note grammar of *Grammars.scd*, add a fourth part, `LoHi`, and put it at the start of the phrase.
4. In the note grammar, give every part its own duration, so that the three parts can be told apart.

---

# Exercises

5. In Algae Growth of *LSystemsExtended.scd*, change the rules to `$A: "AB", $B: "AA"` and play 6 iterations.
6. In Algae Growth, let A and B choose the duration (0.1 or 0.3) instead of moving the pitch.
7. In the rhythm L-system, add a third symbol `Z` of three times the base duration, with the rule `$Y: "YZ", $Z: "X"`.
8. In the `Prewrite` example of *LSystems.scd*, play the stream as the durations of a `Pbind`.

---

# Exercises

9. Draw the Quadratic Snowflake with 2, 3 and 4 iterations, and post the size of each string.
10. In the `Plsys` pattern of *LSystems.scd*, make `b` fall by 2 and last 0.3 seconds.
11. In the fractal melody of *Fractals.scd*, use the intervals `[0, 7]` and a depth of 4.
12. Change the fractal melody so that each level is an octave lower instead of higher.

---

# Exercises

13. Play the Thue-Morse sequence of 6 iterations as a rhythm: 0 waits 0.1 seconds and 1 waits 0.2.
14. Play the Sierpinski pitches from `[36, 96]` with a depth of 4.
15. In *Recursion.scd*, write a recursive function that returns the sum of the numbers from 1 to n.
16. Write a recursive function that halves a duration until it is below 0.05, returns all the durations, and play them.

---

# Exercises

17. Make a generative grammar for reading a buffer. Try to design carefully the grammar so that different parts of the buffer appear in varying ways.

18. L-Systems are known to be able to generate complex rhythmical patterns. Using the NatureToolkit patterns, implement a rhythmic development of an L-System with a simple sound source. The system should influence the duration of events but always take a previous duration into account (not simply mapping a value to duration but mapping a value to a dynamic modifier of duration).

19. Implement a fractal process for playing back patterns. The process should be recursive and self-similar.

20. Implement the 1/f noise algorithm described on the Voss algorithm slide in code.

<span class="workshop">- workshop -</span>
