- Types: a number in a program type's arguments, as in `Stream<f32, 48000>`, is now part of the type
  (#2766). It used to be dropped, so a 44100 stream was accepted where 48000 was asked for. Programs
  that mixed the two now fail to compile.
