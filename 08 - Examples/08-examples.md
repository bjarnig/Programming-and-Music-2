---
theme: seriph
addons:
  - ./shared
title: 'Programming and Music 2: 08 Examples'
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

<div class="deck-title">Examples</div>

<div class="sub">
  Programming and Music 2
  <a href="https://www.bjarni-gunnarsson.net">https://www.bjarni-gunnarsson.net</a>
</div>

---

# Examples

This class returns to the techniques of the first block: granular synthesis, sound transformation and non-standard synthesis.

Each example takes something from an earlier class and changes one part of it. Most of them are short enough to be rewritten from memory.

The code is in nine files. *Examples.scd* is typed together in class; the other eight are read, played and changed.

---

# The Files

- *Examples.scd*: the code-along, in class order
- *01 DemandEnvGen*: curves, repeats and breakpoints as streams
- *02 GranularSynthesis*: grain clouds steered by the sound itself
- *03 PulsarSynthesis*: pulsarets from clicks and tables, sieves and masks
- *04 BufferGranulation*: readers in reverse, freezing, wandering delays
- *05 BinaryOperations*: `min`, `max`, `atan2`, `excess` and the ring family
- *06 Wavesets*: playback, repetition, transposition, substitution
- *07 PerGrain*: a process for every grain: ring modulation, filters, glissandi, morphing
- *08 WavesetDistortions*: CDP's `distort` programs driven by breakpoints

---

# Dswitch1

`Dswitch1` and `Dswitch` both choose between demand-rate inputs by an index.

`Dswitch1` takes **one value** from the chosen input and then reads the index again. `Dswitch` plays the chosen input **to its end** before it reads the index again.

With infinite inputs, such as the random walks of a GENDY waveform, `Dswitch` never comes back from the first input. `Dswitch1` keeps every input in play.

---

# Dswitch1

```supercollider
(
{
	var inputs = [
		Dseq([-0.8, 0.8], inf),
		Dseq([Dseries(-0.8, 0.1, 17)], inf),
		Dbrown(-0.8, 0.8, 0.1)
	];
	DemandEnvGen.ar(Dswitch1(inputs, Dseq([0, 1, 2], inf)), SampleDur.ir * 20) * 0.3 ! 2
}.play
)
```

Replace `Dswitch1` with `Dswitch` and only the square is heard.

---

# Waveset Distortions

CDP's `distort` programs work on **wavecycles**, its name for wavesets: repetition, omission, reversal, enveloping, pitch warping, telescoping and replacement.

Most of their parameters may vary over time. A **breakpoint file** of time and value pairs takes the place of the number, and SuperCollider writes it from an envelope, a pattern or a chaotic map.

---

# Waveset Distortions

```supercollider
(
var brk = ~brk.("grow", [[0, 2], [11, 8]]);
var out = ~cdp.("distort repeat", ~seq, ~out ++ "grow.wav", brk);
~play.(out);
)
```

Each wavecycle is repeated twice at the start of the file and eight times at the end. The runner `~cdp`, the breakpoint writer `~brk` and `~play` are defined at the top of *08 WavesetDistortions*.

---
layout: center
class: divider
---

Exercises

---

# Exercises

Twenty-two short ones first, each a change to one example, then three longer ones. Write them in *Exercises.scd*; every exercise names its file, so run that file's setup block first.

*Solutions.scd* has one setup block for all of them.

---

# Exercises

1. In *Shapes in a Cycle*, add a fifth shape to the `Drand` list: a staircase, `Ddup(10, Dseq([-0.8, -0.3, 0.3, 0.8]))`.
2. In the first *Dswitch1* block, add a fourth input, `Dwhite(-0.8, 0.8)`, and put its index in the sequence.
3. In *Grains that Choose a Source*, make the `Demand` block play clicks 0, 10, 20 and 30 in order, with a `Dseq`.
4. In Example 1, replace the sequence of curves with `Dwhite(-24, 24)`.

---

# Exercises

5. In Example 3, set the count to a fixed 20, then to 3. What happens to pitch and timbre?
6. In Example 2, make the chord minor, `[1, 6/5, 3/2, 9/5]`, and move it every 8 seconds.
7. In Example 3, make the grains four times longer and an octave lower.
8. In Example 4, change the ratios to 2:3:5:8.

---

# Exercises

9. In Example 5, make the left mask multiples of 4 and the right one multiples of 3 or 7.
10. In Example 1, add a fourth reader at rate -0.25, delay 0.9 and pan 0.
11. With Exercise 10 playing, freeze the writer by hand, then release it.
12. In Example 2, replace the second saw with `LFTri.ar(150)`.

---

# Exercises

13. In Example 7, step through the four ring operators every half second, with `b` at 171 Hz.
14. Play Example 1 with the cat, `~b`, instead of the sequence.
15. With Example 1 playing, play every waveset at half speed. What happens to pitch and length?
16. Combine Examples 2 and 4: scrambled wavesets, each repeated eight times.

---

# Exercises

17. In Example 2, let the ring frequencies come from a set of five, `Pxrand([200, 300, 400, 500, 600], inf)`.
18. In Example 7, make every glissando fall: `from` between 1 and 4, `to` between 0.25 and 1.
19. In Example 9, swap the two files and make the morph go there and back in 6 seconds.
20. In Example 1, let the repetition rise from 2 to 8 and fall back to 2 by the end.

---

# Exercises

21. In Example 3, write the omitted counts with `Pbrown(1, 7, 1)` instead of an envelope.
22. Add a fourth stage to the chain of Example 11: `distort telescope` with a group of 3.

---

# Exercises

23. Write a **waveset study** of about 30 seconds: a `Tdef` that starts Example 1 of *06 Wavesets* and then changes one key at a time, as Examples 2 to 4 do.

24. Make a **breakpoint family**: run `distort reverse` on one sound four times, with breakpoint files written by an envelope, a `Pbrown` walk, a logistic map and a sine. Play the four results one after another.

25. Practise in-class problem 2 of Assignment 1: a **single SynthDef** whose waveform is built from demand-rate UGens and keeps changing for a minute. Combine the `Dswitch1` breakpoints with the stream of curves from *01 DemandEnvGen*.

<span class="workshop">- workshop -</span>
