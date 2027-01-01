- Split build: `FLOW_SPLIT_BUILD=1` links with ThinLTO where the LLVM tools can, so calls between
  groups are inlined and the program runs close to a whole build (#2593). `FLOW_SPLIT_LTO=0` turns it
  off.
