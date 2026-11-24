////////////////////////////////////////////////////////////////
//
//          04 - Real-Time Buffer Granulation
//
////////////////////////////////////////////////////////////////


Be careful with volume. SafetyNet can prevent harmful signals.

// Architecture: Source → Writer (to buffer) → Reader (granulate buffer)

(

~path = (PathName(thisProcess.nowExecutingPath)).pathOnly;
~path = ~path ++ "sounds/";

)

(

{
	SynthDef(\source, { arg out=0, buf=0;
		var sig = PlayBuf.ar(1, buf, loop: 1);
		Out.ar(out, sig);
	}).add;

	// Writer: freeze stops writing, fb mixes the readers back into the buffer
	SynthDef(\writer, { |in=0, out=0, buf=0, freeze=0, fb=0, fbIn=0|
		var pos = Phasor.ar(0, 1 - freeze, 0, BufFrames.kr(buf));
		var sig = In.ar(in, 1) + (InFeedback.ar(fbIn, 1) * fb);
		BufWr.ar(Select.ar(freeze, [sig.tanh, BufRd.ar(1, buf, pos)]), buf, pos);
		Out.ar(out, pos);
	}).add;

	SynthDef(\reader, { |out=0, fbOut=0, buf, in, rate=1, dur=0.1, delay=0.1, wander=0, density=20, pan=0, amp=0.3|
		var pos = In.ar(in) / BufFrames.kr(buf);
		var sig;
		pos = (pos - delay - LFNoise1.kr(0.1).range(0, wander)).wrap(0, 1);
		sig = GrainBuf.ar(1, Impulse.ar(density), dur, buf, rate, pos);
		Out.ar(fbOut, sig);
		Out.ar(out, Pan2.ar(sig, pan) * amp);
	}).add;

	s.sync;
	~sourceBus = Bus.audio(s);
	~writerBus = Bus.audio(s);
	~fbBus = Bus.audio(s);
	"Common SynthDefs loaded!".postln;
}.fork;

)


// Example 1: Read Reverse
// Three readers trail the writer and play grain backwards at three speeds

(

{
	~sourceFile = Buffer.read(s, ~path ++ "sequencem.wav");
	~recBuf = Buffer.alloc(s, s.sampleRate * 2);
	s.sync;

	~readers = [[-1, 0.2, -0.7], [-0.5, 0.45, 0], [-2, 0.7, 0.7]].collect { |p|
		Synth(\reader, [\buf, ~recBuf, \in, ~writerBus, \fbOut, ~fbBus, \rate, p[0], \delay, p[1], \pan, p[2], \dur, 0.2, \density, 15, \amp, 0.3])
	};
	~writer = Synth(\writer, [\buf, ~recBuf, \in, ~sourceBus, \out, ~writerBus]);
	~source = Synth(\source, [\out, ~sourceBus, \buf, ~sourceFile]);
}.fork

)

([~writer] ++ ~readers ++ [~source]).do(_.free);


// Example 2: Freezing
// The writer stops at random moments and the readers circle a buffer that stays the sane

(

{
	~sourceFile = Buffer.read(s, ~path ++ "bikecatm.wav");
	~recBuf = Buffer.alloc(s, s.sampleRate * 0.5);
	s.sync;

	~readers = [0.5, 1, 1.5, 2].collect { |rate, i|
		Synth(\reader, [\buf, ~recBuf, \in, ~writerBus, \fbOut, ~fbBus, \rate, rate, \delay, 0.1 + (i * 0.2), \dur, 0.15, \density, 25, \pan, i / 1.5 - 1, \amp, 0.25])
	};
	~writer = Synth(\writer, [\buf, ~recBuf, \in, ~sourceBus, \out, ~writerBus]);
	~source = Synth(\source, [\out, ~sourceBus, \buf, ~sourceFile]);

	~freezer = Routine { 1.wait; loop { ~writer.set(\freeze, [0, 1].wchoose([0.3, 0.7])); rrand(0.3, 2.5).wait } }.play;
}.fork

)

(~freezer.stop; ([~writer] ++ ~readers ++ [~source]).do(_.free));


// Example 3: Wandering Delays
// Eight readers, each drifting on its own
(

{
	~sourceFile = Buffer.read(s, ~path ++ "bikecatm.wav");
	~recBuf = Buffer.alloc(s, s.sampleRate * 4);
	s.sync;

	~readers = 8.collect { |i|
		Synth(\reader, [\buf, ~recBuf, \in, ~writerBus, \fbOut, ~fbBus,
			\rate, [-1, 1].choose * [0.5, 1, 2].choose, \delay, 0.05, \wander, 0.9,
			\dur, rrand(0.05, 0.3), \density, rrand(5, 30), \pan, i / 3.5 - 1, \amp, 0.15])
	};
	~writer = Synth(\writer, [\buf, ~recBuf, \in, ~sourceBus, \out, ~writerBus]);
	~source = Synth(\source, [\out, ~sourceBus, \buf, ~sourceFile]);
}.fork

)

([~writer] ++ ~readers ++ [~source]).do(_.free);

