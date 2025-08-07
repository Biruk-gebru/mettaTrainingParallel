; === Upper/Lower Triangular Matrix Extraction (Simplified) ===

; Extracts a row's upper or lower triangle based on a comparison function
(= (triangular-row $row $row-index $col-index $cmp)
   (if (== () $row)
     ()
     (let* (($val (car-atom $row))
            ($element (if ($cmp $col-index $row-index) $val 0))
            ($rest (triangular-row (cdr-atom $row) $row-index (+ $col-index 1) $cmp)))
       (cons-atom $element $rest))))

; Process all rows for upper or lower triangle
(= (triangular-matrix $matrix $row-index $cmp)
   (if (== () $matrix)
     ()
     (let* (($row (car-atom $matrix))
            ($tri-row (triangular-row $row $row-index 0 $cmp))
            ($rest (triangular-matrix (cdr-atom $matrix) (+ $row-index 1) $cmp)))
       (cons-atom $tri-row $rest))))

; Comparison functions
(= (ge $a $b) (>= $a $b))
(= (le $a $b) (<= $a $b))

; Main extraction functions
(= (extract-upper-triangular $matrix)
   (collapse (superpose (triangular-matrix $matrix 0 ge))))

(= (extract-lower-triangular $matrix)
   (collapse (superpose (triangular-matrix $matrix 0 le))))

; Test data and tests
(= (test-matrix) ((1 2 3 4 5) (4 5 6 8 9) (7 8 9 10 12) (1 2 3 4 5) (1 2 3 4 5)))
! (extract-upper-triangular (test-matrix))
! (extract-lower-triangular (test-matrix))
