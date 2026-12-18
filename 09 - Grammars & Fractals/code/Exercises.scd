////////////////////////////////////////////////////////////////
//
//               Grammars & Fractals, Exercises
//
////////////////////////////////////////////////////////////////

Write each solution under its exercise. Run the setup block first,
and the block of the example an exercise changes.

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



// 1. In the phrase maker of Grammars.scd, add a list of adjectives
// and the rule NS -> A + Adj + N.




// 2. In the phrase maker, let ~vs end with a second verb sentence
// half of the time.




// 3. In the note grammar of Grammars.scd, add a fourth part, LoHi,
// and put it at the start of the phrase.




// 4. In the note grammar, give every part its own duration, so that
// the three parts can be told apart.




// 5. In Algae Growth of LSystemsExtended.scd, change the rules to
// $A: "AB", $B: "AA" and play 6 iterations.




// 6. In Algae Growth, let A and B choose the duration (0.1 or 0.3)
// instead of moving the pitch.




// 7. In the rhythm L-system, add a third symbol Z of three times
// the base duration, with the rule $Y: "YZ", $Z: "X".




// 8. In the Prewrite example of LSystems.scd, play the stream as
// the durations of a Pbind.




// 9. Draw the Quadratic Snowflake with 2, 3 and 4 iterations, and
// post the size of each string.




// 10. In the Plsys pattern of LSystems.scd, make b fall by 2 and
// last 0.3 seconds.




// 11. In the fractal melody of Fractals.scd, use the intervals [0,
// 7] and a depth of 4.




// 12. Change the fractal melody so that each level is an octave
// lower instead of higher.




// 13. Play the Thue-Morse sequence of 6 iterations as a rhythm: 0
// waits 0.1 seconds and 1 waits 0.2.




// 14. Play the Sierpinski pitches from [36, 96] with a depth of 4.




// 15. In Recursion.scd, write a recursive function that returns the
// sum of the numbers from 1 to n.




// 16. Write a recursive function that halves a duration until it is
// below 0.05, returns all the durations, and play them.




// 17. Make a generative grammar for reading a buffer. Try to design
// carefully the grammar so that different parts of the buffer
// appear in varying ways.




// 18. L-Systems are known to be able to generate complex rhythmical
// patterns. Using the NatureToolkit patterns, implement a rhythmic
// development of an L-System with a simple sound source. The system
// should influence the duration of events but always take a
// previous duration into account (not simply mapping a value to
// duration but mapping a value to a dynamic modifier of duration).




// 19. Implement a fractal process for playing back patterns. The
// process should be recursive and self-similar.




// 20. Implement the 1/f noise algorithm described on the Voss
// algorithm slide in code.
