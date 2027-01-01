- Checker: a generic function is checked again with the types each call gives it (#2766). A wrong
  type, such as another `distinct type`, passed through a generic function used to be accepted. Bodies
  that use a generic struct or enum over the parameter are not covered.
