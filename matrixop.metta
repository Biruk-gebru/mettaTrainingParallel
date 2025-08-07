;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; MATRIX TASKS IN METTA
;;; Tasks: Row L2 Normalization, Triangular Masking, Matrix Power
;;; Fully compliant with https://metta-stdlib.readthedocs.io/
;;; Fixed map-atom and foldl-atom syntax
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; SECTION: BASIC UTILITIES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Get nth element of an expression
(= (nth-atom $xs 0) (car-atom $xs))
(= (nth-atom $xs $i)
   (nth-atom (cdr-atom $xs) (- $i 1)))

; Get length of an expression
(= (length $xs)
   (foldl-atom $xs 0 $acc $x (+ $acc 1)))

; Zip expression with indices
(= (zip-index $xs $i)
   (if (== $xs ())
       ()
       (cons-atom 
           ($i (car-atom $xs))
           (zip-index (cdr-atom $xs) (+ $i 1)))))

(= (indexed $xs)
   (zip-index $xs 0))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; SECTION 1: ROW L2 NORMALIZATION
;;; Normalize each row in matrix to L2 unit length
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Normalize one row
(= (normalize-row $row)
   (let* (
           ; Compute L2 norm: sqrt of sum of squares
           ($sum-of-squares (foldl-atom $row 0 $acc $x (+ $acc (* $x $x))))
           ($norm (sqrt-math $sum-of-squares))
         )
     ; If norm is zero, return row unchanged; else normalize each element
     (if (== $norm 0)
         $row
         (map-atom $row $x (/ $x $norm)))
   )
)

; Normalize each row in matrix
(= (normalize-matrix $matrix)
   (map-atom $matrix $row (normalize-row $row)))





;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; SECTION 3: MATRIX MULTIPLICATION & DIAGONAL SUM
;;; Includes matrix power and dot product logic
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Zip two expressions into pairs
(= (zip-pairs $xs $ys)
   (if (or (== $xs ()) (== $ys ()))
       ()
       (cons-atom 
           ((car-atom $xs) . (car-atom $ys))
           (zip-pairs (cdr-atom $xs) (cdr-atom $ys)))))

; Dot product of two vectors
(= (dot-product $v1 $v2)
   (foldl-atom (zip-pairs $v1 $v2) 0 $acc $pair
     (+ $acc (* (car-atom $pair) (cdr-atom $pair)))))

; Get j-th column of matrix (as expression)
(= (transpose-column $matrix $j)
   (map-atom $matrix $row (nth-atom $row $j)))

; Transpose helper (recursive)
(= (transpose-helper $matrix $j $cols)
   (if (== $j $cols)
       ()
       (cons-atom 
           (transpose-column $matrix $j)
           (transpose-helper $matrix (+ $j 1) $cols))))

; Full matrix transpose
(= (transpose $matrix)
   (transpose-helper $matrix 0 (length (car-atom $matrix))))

; Multiply one row by all columns in transposed B
(= (mat-mul-row $row $B_T)
   (map-atom $B_T $col (dot-product $row $col)))

; Matrix multiplication: A x B
(= (mat-mul $A $B)
   (let ($B_T (transpose $B))
     (map-atom $A $row (mat-mul-row $row $B_T))))

; Matrix power
(= (matrix-power $A 1) $A)
(= (matrix-power $A $k)
   (mat-mul $A (matrix-power $A (- $k 1))))

; Extract diagonal
(= (get-diagonal $matrix $i)
   (if (== $matrix ())
       ()
       (cons-atom 
           (nth-atom (car-atom $matrix) $i)
           (get-diagonal (cdr-atom $matrix) (+ $i 1)))))

; Diagonal sum of A^k
(= (diagonal-sum-of-power $A $k)
   (foldl-atom (get-diagonal (matrix-power $A $k) 0) 0
     $acc $x (+ $acc $x)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; SECTION: TEST CASES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


; Normalize matrix rows
! (normalize-matrix ((1 2 3)
              (4 5 6)
              (7 8 9)))

; ; Extract upper triangle


; ; Extract lower triangle
; ! (lower-triangular my-matrix)

; ; Multiply A × A
; ! (mat-mul my-matrix my-matrix)

; ; Diagonal sum of A^2
; ! (diagonal-sum-of-power my-matrix 2)
