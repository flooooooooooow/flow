- Language: an arm over a payload enum can have a guard, a nested pattern
  such as `Wrap.One(Shape.Rect(w, h))`, or a literal argument. A match arm
  can be one statement without braces. On the MLIR backend a guard now runs
  only when its pattern matched.
