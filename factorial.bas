10 PRINT "Factorial Calculator"
20 PRINT "Enter a number (stored in A):"
30 LET A = 5
40 LET B = 1
50 LET C = A
60 IF C <= 1 THEN GOTO 100
70 LET B = B * C
80 LET C = C - 1
90 GOTO 60
100 PRINT "Factorial of", A, "is", B
110 END
