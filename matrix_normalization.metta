; L2 norm of a row
(= (row-l2-norm $row)
   (sqrt-math (foldl-atom $row 0 $acc $x (+ $acc (* $x $x)))))

; Normalize a row
(= (normalize-row $row)
   (let $norm (row-l2-norm $row)
     (map-atom $row $x (/ $x $norm))))

; Parallel normalization: superpose over all rows, normalize, then collapse
(= (normalize-matrix-l2 $matrix)
   (normalize-row (superpose $matrix)))

; Test
(= (normalized-result)
   (normalize-matrix-l2 ((1 2 3 4 5)
                         (4 5 6 8 9)
                         (7 8 9 10 12)
                        (1 2 3 4 5)
                     (1 2 3 4 5))))
! (normalized-result)