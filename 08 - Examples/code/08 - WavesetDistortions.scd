////////////////////////////////////////////////////////////////
//
//          08 - Waveset Distortions
//
////////////////////////////////////////////////////////////////


// CDP's distort programs work on wavecycles, its name for wavesets.
// Every parameter here changes over time, written as a breakpoint file.


(

~path = PathName(thisProcess.nowExecutingPath).pathOnly;
~bin  = "~/cdpr8/_cdp/_cdprogs/".standardizePath;
~seq  = ~path ++ "sounds/sequencem.wav";
~cat  = ~path ++ "sounds/bikecatm.wav";
~out  = ~path ++ "output/";
File.mkdir(~out);

~q = { |p| "\"" ++ p ++ "\"" };

~cdp = { |program, input, output, params = ""|
	var cmd = ~q.(~bin ++ program.split($ )[0]) + program.split($ )[1..].join(" ")
	         + ~q.(input) + ~q.(output) + params;
	var code;
	if(File.exists(output)) { File.delete(output) };
	code = cmd.unixCmdGetStdOut;
	if(File.exists(output).not) { "FAILED: %".format(cmd).postln };
	output
};

~brk = { |name, pairs|
	var path = ~out ++ name ++ ".brk";
	File.use(path, "w", { |f| pairs.do { |p| f.write("% %\n".format(p[0], p[1])) } });
	~q.(path)
};

~dur = { |path| SoundFile.use(path, { |f| f.duration }) };

~play = { |path, amp = 0.5|
	Buffer.read(s, path, action: { |b| { PlayBuf.ar(1, b, doneAction: 2) * amp ! 2 }.play })
};

)


// Example 1: Repetition that Grows
// Each wavecycle repeated twice at the start and eight times at the end: the sound slows into a buzz

(

var brk = ~brk.("grow", [[0, 2], [11, 8]]);
var out = ~cdp.("distort repeat", ~seq, ~out ++ "grow.wav", brk);
"% s in, % s out".format(~dur.(~seq).round(0.01), ~dur.(out).round(0.01)).postln;
~play.(out);

)


// Example 2: Group Size on a Walk
// Always two repeats, but the size of the repeated group wanders between 1 and 40 cycles

(

var times = (0..22) * 0.5;
var walk  = Pbrown(1, 40, 8, inf).asStream.nextN(23).round;
var out   = ~cdp.("distort repeat", ~seq, ~out ++ "walk.wav", "2 -c" ++ ~brk.("walk", [times, walk].flop));
~play.(out);

)


// Example 3: Dissolving
// Omit a out of every 8 cycles, a drawn by an envelope: the sound thins to dust and returns

(

var env   = Env([1, 7, 7, 1, 6], [4, 1, 3, 3], [3, 0, -3, 2]);
var times = (0..44) * 0.25;
var brk   = ~brk.("omit", times.collect { |t| [t, env.at(t).round] });
var out   = ~cdp.("distort omit", ~seq, ~out ++ "omit.wav", brk + "8");
~play.(out);

)


// Example 4: Reversal on a Sine
// Groups reversed in place, the group size swinging between 1 and 60 cycles

(

var times = (0..44) * 0.25;
var sizes = times.collect { |t| (sin(t * 2pi / 4) * 0.5 + 0.5 * 59 + 1).round };
var out   = ~cdp.("distort reverse", ~cat, ~out ++ "reverse.wav", ~brk.("reverse", [times, sizes].flop));
~play.(out);

)


// Example 5: Falling Envelopes from a Logistic Map
// Each group of cycles gets a falling envelope; group size and depth follow a chaotic map

(

var x = 0.4, r = 3.9;
var times = (0..31) * 0.25;
var map   = times.collect { x = r * x * (1 - x) };
var sizes = ~brk.("envsize", [times, (map * 30 + 2).round].flop);
var depth = ~brk.("envtrough", [times, map.reverse].flop);
var out   = ~cdp.("distort envel 2", ~cat, ~out ++ "envel.wav", sizes + "-t" ++ depth + "-e3");
~play.(out);

)


// Example 6: Pitch Warp Opening Up
// Each run of cycles is transposed at random; the range grows from nothing to two octaves

(

var range = ~brk.("octvary", [[0, 0.01], [6, 0.5], [11, 2]]);
var len   = ~brk.("cyclelen", [[0, 64], [11, 4]]);
var out   = ~cdp.("distort pitch", ~seq, ~out ++ "pitch.wav", range + "-c" ++ len);
~play.(out);

)


// Example 7: Fractal Steps
// Miniature copies of each cycle laid over it; the scale steps through a pattern, the loudness swells

(

var steps = Pseq([2, 3, 5, 8, 13, 5, 3], inf).asStream.nextN(16);
var held  = steps.collect { |v, i| [[i * 0.5, v], [i * 0.5 + 0.49, v]] }.flatten(1);
var scale = ~brk.("fscale", held);
var loud  = ~brk.("floud", [[0, 0.2], [4, 1.5], [8, 0.2]]);
var out   = ~cdp.("distort fractal", ~cat, ~out ++ "fractal.wav", scale + loud + "-p0.5");
~play.(out, 0.3);

)


// Example 8: Overload on Three Breakpoint Files
// Clipped stretches filled by a waveform; clipping lowers the level, so the result is normalised

(

var gate  = ~brk.("gate", [[0, 0.3], [5, 0.03], [11, 0.2]]);
var depth = ~brk.("depth", [[0, 0.2], [3, 1], [11, 0.5]]);
var freq  = ~brk.("freq", [(0..11), Pexprand(40, 4000).asStream.nextN(12).round].flop);
var out   = ~cdp.("distort overload 2", ~seq, ~out ++ "overload.wav", gate + depth + freq);
var norm  = ~cdp.("modify loudness 3", out, ~out ++ "overload-norm.wav");
~play.(norm, 0.3);

)


// Example 9: Telescoping in Steps
// Groups of cycles squeezed into one; the group grows, so the sound speeds up in jumps

(

var held = [2, 3, 4, 8, 16, 4].collect { |v, i| [[i * 2, v], [i * 2 + 1.99, v]] }.flatten(1);
var out  = ~cdp.("distort telescope", ~seq, ~out ++ "telescope.wav", ~brk.("tele", held) + "-a");
"% s in, % s out".format(~dur.(~seq).round(0.01), ~dur.(out).round(0.01)).postln;
~play.(out);

)


// Example 10: The Strongest Wins
// The loudest cycle of each group replaces the others; random group sizes, held for a second each

(

var held = { rrand(2, 30) }.dup(11).collect { |v, i| [[i, v], [i + 0.99, v]] }.flatten(1);
var out  = ~cdp.("distort replace", ~seq, ~out ++ "replace.wav", ~brk.("replace", held));
~play.(out);

)


// Example 11: A Chain
// Repeat, then reverse, then omit: one breakpoint shape drives all three, so they move together

(

var shape = Env([1, 6, 1], [5, 6], [4, -4]);
var times = (0..44) * 0.25;
var brk   = { |name, lo, hi| ~brk.(name, times.collect { |t| [t, shape.at(t).linlin(1, 6, lo, hi).round] }) };
var a = ~cdp.("distort repeat", ~cat, ~out ++ "chain1.wav", brk.("c1", 2, 5));
var b = ~cdp.("distort reverse", a, ~out ++ "chain2.wav", brk.("c2", 1, 30));
var c = ~cdp.("distort omit", b, ~out ++ "chain3.wav", brk.("c3", 1, 5) + "6");
"% s in, % s out".format(~dur.(~cat).round(0.01), ~dur.(c).round(0.01)).postln;
~play.(c);

)


// Example 12: A Family
// Six versions of one process, each with its own random walk: material for a study

(

6.do { |i|
	var walk = Pbrown(2, 12, 3, inf).asStream.nextN(12).round;
	var brk  = ~brk.("family%".format(i), [(0..11), walk].flop);
	~cdp.("distort repeat", ~seq, ~out ++ "family%.wav".format(i), brk + "-c" ++ rrand(1, 8));
};
"family0 to family5 written to %".format(~out).postln;
~play.(~out ++ "family0.wav");

)
