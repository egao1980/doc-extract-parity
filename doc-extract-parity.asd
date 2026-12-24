(defsystem "doc-extract-parity"
  :version "0.1.0"
  :description "Shared fixture corpus + section-shape parity for doc-extract backends"
  :author "Nikolai Matiushev"
  :license "MIT"
  :depends-on ("doc-extract-protocol")
  :serial t
  :pathname "src"
  :components ((:file "package")
               (:file "corpus")
               (:file "shape")
               (:file "probe"))
  :in-order-to ((test-op (test-op "doc-extract-parity/tests"))))

(defsystem "doc-extract-parity/tests"
  :depends-on ("doc-extract-parity" (:version "rove" "0.15.1") (:version "rove-fixtures" "0.1.2"))
  :pathname "tests"
  :serial t
  :components ((:file "package")
               (:file "shape-test"))
  :perform (test-op (o c)
             (unless (symbol-call :rove :run c)
               (error "doc-extract-parity tests failed"))))
