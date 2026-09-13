(defpackage #:doc-extract-parity
  (:use #:cl #:doc-extract-protocol)
  (:export #:+corpus-stem+
           #:+expected-title-count+
           #:+expected-table-p+
           #:corpus-root
           #:corpus-path
           #:corpus-formats
           #:document-shape
           #:sections-shape
           #:shape-title-count
           #:shape-table-p
           #:shapes-equivalent-p
           #:extract-shape
           #:backend-system-available-p
           #:try-load-backend
           #:present-backends
           #:parity-matrix
           #:print-matrix
           #:live-requested-p
           #:env-off-p))

(in-package #:doc-extract-parity)
