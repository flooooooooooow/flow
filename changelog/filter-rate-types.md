- DSP: the signals of `@fir` and `@biquad` can be `distinct type` spans declared in the same file, one
  per sample rate and channel count (#2766). The checker then refuses a buffer of another rate.
