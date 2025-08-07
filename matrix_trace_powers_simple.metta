; === Simplified Matrix Trace Powers ===
; Compute the trace (sum of diagonal elements) of a matrix raised to the k-th power

; ==========================================
; NON-PARALLEL COMPONENTS
; ==========================================

; Helper functions for matrix operations
(= (matrix-size $matrix)
   (size-atom $matrix))

; Simple trace calculation
(= (matrix-trace $matrix)
   (matrix-trace-helper $matrix 0))

(= (matrix-trace-helper $matrix $row-index)
   (if (== $row-index (matrix-size $matrix))
     0
     (let*( ($row (index-atom $matrix $row-index))
            ($diagonal-element (index-atom $row $row-index))
            ($rest-trace (matrix-trace-helper $matrix (+ $row-index 1))))
       (+ $diagonal-element $rest-trace))))

; Matrix multiplication helpers
(= (dot-product $row1 $row2)
   (dot-product-helper $row1 $row2))

(= (dot-product-helper $row1 $row2)
   (if (== () $row1)
     0
     (let*( ($val1 (car-atom $row1))
            ($val2 (car-atom $row2))
            ($product (* $val1 $val2))
            ($rest (dot-product-helper (cdr-atom $row1) (cdr-atom $row2))))
       (+ $product $rest))))

(= (get-column $matrix $col-index)
   (get-column-helper $matrix $col-index))

(= (get-column-helper $matrix $col-index)
   (if (== () $matrix)
     ()
     (let*( ($row (car-atom $matrix))
            ($element (index-atom $row $col-index))
            ($rest (get-column-helper (cdr-atom $matrix) $col-index)))
       (cons-atom $element $rest))))

(= (multiply-row-by-matrix $row $matrix)
   (multiply-row-by-matrix-helper $row $matrix 0 (matrix-size $matrix)))

(= (multiply-row-by-matrix-helper $row $matrix $col-index $num-cols)
   (if (== $col-index $num-cols)
     ()
     (let*( ($col (get-column $matrix $col-index))
            ($product (dot-product $row $col))
            ($rest (multiply-row-by-matrix-helper $row $matrix (+ $col-index 1) $num-cols)))
       (cons-atom $product $rest))))


(= (matrix-multiply $matrix1 $matrix2)
   (if (== () $matrix1)
     ()
     (let*( ($row (car-atom $matrix1))
            ($multiplied-row (multiply-row-by-matrix $row $matrix2))
            ($rest (matrix-multiply (cdr-atom $matrix1) $matrix2)))
       (cons-atom $multiplied-row $rest))))

; Matrix power calculation
(= (matrix-power $matrix 0)
   (identity-matrix $matrix))

(= (matrix-power $matrix 1)
   $matrix)

(= (matrix-power $matrix $k)
   (if (== $k 1)
     $matrix
     (matrix-multiply $matrix (matrix-power $matrix (- $k 1)))))

; Identity matrix
(= (identity-matrix $matrix)
   (identity-matrix-helper (matrix-size $matrix) 0))

(= (identity-matrix-helper $size $row-index)
   (if (== $row-index $size)
     ()
     (let*( ($row (identity-row $size $row-index 0))
            ($rest (identity-matrix-helper $size (+ $row-index 1))))
       (cons-atom $row $rest))))

(= (identity-row $size $row-index $col-index)
   (if (== $col-index $size)
     ()
     (let*( ($element (if (== $row-index $col-index) 1 0))
            ($rest (identity-row $size $row-index (+ $col-index 1))))
       (cons-atom $element $rest))))

; Parallel trace calculation for different powers
(= (parallel-trace-powers $matrix $max-power)
   (collapse (superpose (trace-powers-helper $matrix $max-power 1))))

(= (trace-powers-helper $matrix $max-power $current-power)
   (if (> $current-power $max-power)
     ()
     (let*( ($power-trace (matrix-trace (matrix-power $matrix $current-power)))
            ($rest (trace-powers-helper $matrix $max-power (+ $current-power 1))))
       (cons-atom $power-trace $rest))))

; ==========================================
; PARALLEL COMPONENTS
; ==========================================

; Flexible input functions
(= (trace-powers-up-to $matrix $max-power)
   (parallel-trace-powers $matrix $max-power))

; Test with 2x2 matrix
(= (test-matrix)
   ((1 2)
    (3 4)))

; Test basic trace calculation first
(= (basic-trace) (matrix-trace ((1 2) (3 4))))
(= (power-1-trace) (matrix-trace (matrix-power ((1 2 3 4 5) (6 7 8 9 10) (11 12 13 14 15) (16 17 18 19 20) (21 22 23 24 25)) 3)))
(= (power-2-trace) (matrix-trace (matrix-power ((1 2) (3 4)) 2)))

; Test parallel calculation
(= (parallel-traces) (trace-powers-up-to ((1 2) (3 4)) 3))

;! (basic-trace)
! (power-1-trace)
; ! (power-2-trace)
;! (parallel-traces) 