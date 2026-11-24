////////////////////////////////////////////////////////////////
//
//          01 - Waveform Synthesis
//
////////////////////////////////////////////////////////////////


// Be careful with volume. SafetyNet can prevent harmful signals.

(

Quarks.fetchDirectory(true); Quarks.install("SafetyNet");
thisProcess.recompile;

)

(

~path = (PathName(thisProcess.nowExecutingPath)).pathOnly ++ "sounds/";
~bikecat = Buffer.read(s, ~path ++ "bikecatm.wav");

)


// Example 1: Curvature Stream
// Every segment gets its own curve

(

{
	var levels = Dseq([-0.8, 0.8], inf);
	var curves = Dseq([0, 1, 3, 12, -12, 24,-24], inf);
	DemandEnvGen.ar(levels, SampleDur.ir * 100, 5, curves) ! 2 * 0.3;
}.play

)


// Example 2: Repeats on Demand
// Ddup with a random count

(

{
	var levels = Ddup(Dwhite(1, 50), Dbrown(-0.7, 0.7, 0.15));
	DemandEnvGen.ar(levels, SampleDur.ir * 4) ! 2 * 0.3;
}.play

)


// Example 3: A Changing Number of Breakpoints
// Each cycle visits between 3 and 20 of the walks, so pitch and timbre move together

(

{
	var points = 20;
	var amps = { Dbrown(-0.6, 0.6, 0.03) } ! points;
	var durs = { Dbrown(2, 12, 0.5) } ! points;
	var count = Dwhite(3, points);
	DemandEnvGen.ar(
		Dswitch1(amps, Dseq([Dseries(0, 1, count)], inf)),
		Dswitch1(durs, Dseq([Dseries(0, 1, count)], inf)) * SampleDur.ir
	) * 0.3 ! 2;
}.play

)


// Example 4: A Recording as Breakpoints
// Every 37th sample of a recording, joined by lines: the sound is decimated, not resampled

(

{
	var step = 37;
	var index = Dseries(0, step, inf) % BufFrames.ir(~bikecat);
	var levels = Dbufrd(~bikecat, index);
	DemandEnvGen.ar(levels, SampleDur.ir * MouseX.kr(1, 20)) ! 2 * 0.5;
}.play

)


// Example 5: Time Scale at Audio Rate
// timeScale stretches every segment; modulated fast, it bends the waveform
(

{
	var levels = Dseq([-1, 0.3, -0.2, 1, 0], inf);
	var scale = SinOsc.ar(MouseY.kr(0.5, 300, 1)).range(0.3, 3);
	DemandEnvGen.ar(levels, SampleDur.ir * 20, timeScale: scale) ! 2 * 0.3;
}.play

)


// Example 6: One Stream, Two Channels
// Both channels pull from the same walk, so they share it out between them

(

{
	var levels = Dbrown(-0.7, 0.7, 0.1);
	[
		DemandEnvGen.ar(levels, SampleDur.ir * 7),
		DemandEnvGen.ar(levels, SampleDur.ir * 11)
	] * 0.3;
}.play

)


// Example 7: Order and Walk in Turn
// A fixed triangle for a while, then a random walk for a while, at random lengths

(

{
	var triangle = Dseq([Dseries(-0.8, 0.1, 16), Dseries(0.8, -0.1, 16)], Dwhite(4, 40));
	var walk = Dbrown(-0.8, 0.8, 0.2, Dwhite(50, 800));
	DemandEnvGen.ar(Dseq([triangle, walk], inf), SampleDur.ir * 3) ! 2 * 0.3;
}.play

)


// Example 8: Breakpoints
// Eight GENDY voices with different numbers of points, spread across the stereo field

(

{
	Splay.ar(8.collect { |i|
		var points = 3 + (i * 2);
		var amps = { Dbrown(-0.5, 0.5, 0.02) } ! points;
		var durs = { Dbrown(4 + i, 10 + (i * 2), 0.3) } ! points;
		DemandEnvGen.ar(
			Dswitch1(amps, Dseq((0..points - 1), inf)),
			Dswitch1(durs, Dseq((0..points - 1), inf)) * SampleDur.ir
		)
	}) * 0.4;
}.play

)
