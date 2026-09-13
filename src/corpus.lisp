(in-package #:doc-extract-parity)

(defparameter +corpus-stem+ "quarterly-review"
  "Logical document authored as html/pdf/docx/rtf/odt under fixtures/.")

(defparameter +expected-title-count+ 3
  "Quarterly Review + Summary + Metrics.")

(defparameter +expected-table-p+ t)

(defun corpus-root ()
  (asdf:system-relative-pathname "doc-extract-parity" "fixtures/"))

(defun corpus-path (format)
  (let* ((fmt (canonicalize-format format))
         (ext (string-downcase (symbol-name fmt))))
    (merge-pathnames (make-pathname :name +corpus-stem+ :type ext)
                     (corpus-root))))

(defun corpus-formats ()
  '(:html :pdf :docx :rtf :odt))
