10 PRINT "Array Example - Fibonacci Sequence"
20 DIM A[10]
30 LET A[0] = 0
40 LET A[1] = 1
50 LET I = 2
60 IF I >= 10 THEN GOTO 100
70 LET A[I] = A[I-1] + A[I-2]
80 LET I = I + 1
90 GOTO 60
100 PRINT "First 10 Fibonacci numbers:"
110 LET I = 0
120 IF I >= 10 THEN GOTO 160
130 PRINT A[I]
140 LET I = I + 1
150 GOTO 120
160 END
