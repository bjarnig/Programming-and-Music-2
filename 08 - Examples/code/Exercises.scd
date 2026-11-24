////////////////////////////////////////////////////////////////
//
//                    Examples: Exercises
//
////////////////////////////////////////////////////////////////

s.boot

// Open the file each exercise names and run its setup block first.


////////////////////////////////////////////////////////////////
// Examples.scd
////////////////////////////////////////////////////////////////

/*
   1. In Shapes in a Cycle, add a fifth shape to the Drand list: a
      staircase, Ddup(10, Dseq([-0.8, -0.3, 0.3, 0.8])).
*/




/*
   2. In the first Dswitch1 block, add a fourth input,
      Dwhite(-0.8, 0.8), and put its index in the sequence.
*/




/*
   3. In Grains that Choose a Source, make the Demand block play
      clicks 0, 10, 20 and 30 in order, with a Dseq.
*/





////////////////////////////////////////////////////////////////
// 01 DemandEnvGen
////////////////////////////////////////////////////////////////

/*
   4. In Example 1, replace the sequence of curves with
      Dwhite(-24, 24).
*/




/*
   5. In Example 3, set the count to a fixed 20, then to 3. What
      happens to pitch and timbre?
*/





////////////////////////////////////////////////////////////////
// 02 GranularSynthesis
////////////////////////////////////////////////////////////////

/*
   6. In Example 2, make the chord minor, [1, 6/5, 3/2, 9/5], and
      move it every 8 seconds.
*/




/*
   7. In Example 3, make the grains four times longer and an
      octave lower.
*/





////////////////////////////////////////////////////////////////
// 03 PulsarSynthesis
////////////////////////////////////////////////////////////////

/*
   8. In Example 4, change the ratios to 2:3:5:8.
*/




/*
   9. In Example 5, make the left mask multiples of 4 and the
      right one multiples of 3 or 7.
*/





////////////////////////////////////////////////////////////////
// 04 BufferGranulation
////////////////////////////////////////////////////////////////

/*
   10. In Example 1, add a fourth reader at rate -0.25, delay 0.9
      and pan 0.
*/




/*
   11. With Exercise 10 playing, freeze the writer by hand, then
      release it.
*/





////////////////////////////////////////////////////////////////
// 05 BinaryOperations
////////////////////////////////////////////////////////////////

/*
   12. In Example 2, replace the second saw with LFTri.ar(150).
*/




/*
   13. In Example 7, step through the four ring operators every
      half second, with b at 171 Hz.
*/





////////////////////////////////////////////////////////////////
// 06 Wavesets
////////////////////////////////////////////////////////////////

/*
   14. Play Example 1 with the cat, ~b, instead of the sequence.
*/




/*
   15. With Example 1 playing, play every waveset at half speed.
      What happens to pitch and length?
*/




/*
   16. Combine Examples 2 and 4: scrambled wavesets, each repeated
      eight times.
*/





////////////////////////////////////////////////////////////////
// 07 PerGrain
////////////////////////////////////////////////////////////////

/*
   17. In Example 2, let the ring frequencies come from a set of
      five, Pxrand([200, 300, 400, 500, 600], inf).
*/




/*
   18. In Example 7, make every glissando fall: from between 1 and
      4, to between 0.25 and 1.
*/




/*
   19. In Example 9, swap the two files and make the morph go there
      and back in 6 seconds.
*/





////////////////////////////////////////////////////////////////
// 08 WavesetDistortions
////////////////////////////////////////////////////////////////

/*
   20. In Example 1, let the repetition rise from 2 to 8 and fall
      back to 2 by the end.
*/




/*
   21. In Example 3, write the omitted counts with Pbrown(1, 7, 1)
      instead of an envelope.
*/




/*
   22. Add a fourth stage to the chain of Example 11: distort
      telescope with a group of 3.
*/





////////////////////////////////////////////////////////////////
// Longer
////////////////////////////////////////////////////////////////

/*
   23. Write a waveset study of about 30 seconds: a Tdef that
      starts Example 1 of 06 Wavesets and then changes one key at
      a time, as Examples 2 to 4 do.
*/




/*
   24. Make a breakpoint family: run distort reverse on one sound
      four times, with breakpoint files written by an envelope, a
      Pbrown walk, a logistic map and a sine. Play the four
      results one after another.
*/




/*
   25. Practise in-class problem 2 of Assignment 1: a single
      SynthDef whose waveform is built from demand-rate UGens and
      keeps changing for a minute. Combine the Dswitch1
      breakpoints with the stream of curves from 01 DemandEnvGen.
*/



