////////////////////////////////////////////////////////////////
//
//          05 - Binary Operations and Waveshaping
//
////////////////////////////////////////////////////////////////


Be careful with volume. SafetyNet can prevent harmful signals.


// Example 1: Folding Feedback
// The output folds the next input: a loop that finds its own waveform

(
{
	var in = LocalIn.ar(1);
	var sig = (SinOsc.ar(55) + (in * MouseX.kr(0.5, 4))).fold2(SinOsc.ar(0.13).range(0.2, 1));
	LocalOut.ar(LPF.ar(sig, 3000));
	LeakDC.ar(sig) ! 2 * 0.3;
}.play
)


// Example 2: The Lower and Upper Envelope
// min of two saws on the left, max on the right

(
{
	var a = LFSaw.ar(100);
	var b = LFSaw.ar(100.7).neg;
	LeakDC.ar([a min: b, a max: b]) * 0.3;
}.play
)


// Example 3: Quantised
// round snaps the signal to steps

(
{
	var sig = SinOsc.ar(110) + (SinOsc.ar(331) * 0.3);
	var step = LFDNoise3.kr(0.5).exprange(0.01, 0.8);
	sig.round(step).clip2(1) ! 2 * 0.25;
}.play
)



// Example 4: Angle Between Two Oscillators
// atan2 of two sines at nearby rates traces the angle between them

(
{
	var y = SinOsc.ar(200);
	var x = SinOsc.ar(MouseX.kr(199, 260));
	(y atan2: x) / pi ! 2 * 0.3;
}.play
)


// Example 5: Only What Exceeds
// excess keeps the part of a noisy band that passes a sine-driven threshold

(
{
	var sig = BPF.ar(PinkNoise.ar(4), 600, 0.3);
	var thresh = SinOsc.kr(0.2).range(0.05, 0.5);
	sig.excess(thresh) * 2 ! 2 * 0.3;
}.play
)


// Example 6: Bounds on Demand
// A fold whose bound is a stepped stream of levels

(
{
	var bound = DemandEnvGen.ar(Dseq([0.1, 0.8, 0.3, 0.05, 0.5], inf), Dseq([0.25, 0.125, 0.125], inf), 0);
	var sig = SinOsc.ar(60) * 2;
	sig.fold2(bound) / bound * 0.25 ! 2;
}.play
)


// Example 7: Ring Family
// ring1 to ring4 on the same pair, one after another every two seconds

(
{
	var a = SinOsc.ar(300);
	var b = SinOsc.ar(170);
	var all = [a ring1: b, a ring2: b, a ring3: b, a ring4: b];
	LeakDC.ar(Select.ar(Stepper.kr(Impulse.kr(0.5), 0, 0, 3), all)).clip2(1) ! 2 * 0.25;
}.play
)

