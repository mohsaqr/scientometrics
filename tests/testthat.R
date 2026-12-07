# No more than two threads on the check machines.
Sys.setenv(OMP_THREAD_LIMIT = 2)

library(testthat)
library(scientometrics)

test_check("scientometrics")
