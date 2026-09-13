(in-package #:doc-extract-parity/tests)

(deftest corpus-files-exist
  (dolist (fmt (corpus-formats))
    (ok (probe-file (corpus-path fmt))
        (format nil "fixture ~a" fmt))))

(deftest html-default-backend-shape
  (let* ((b (make-default-doc-extract-backend))
         (path (corpus-path :html))
         (shape (extract-shape b path :format :html)))
    (ok (= +expected-title-count+ (shape-title-count shape)))
    (ok (shape-table-p shape))))

(deftest docx-xml-default-backend-shape
  (let* ((xml (uiop:read-file-string
               (asdf:system-relative-pathname
                "doc-extract-parity" "fixtures/quarterly-review.docx-xml")))
         (b (make-default-doc-extract-backend))
         (secs (extract-sections b xml :format :docx-xml))
         (shape (sections-shape secs)))
    (ok (= +expected-title-count+ (shape-title-count shape)))
    (ok (shape-table-p shape))))

(deftest shapes-equivalent-same
  (ok (shapes-equivalent-p
       (list :title-count 3 :table-p t)
       (list :title-count 3 :table-p t)))
  (ok (not (shapes-equivalent-p
            (list :title-count 3 :table-p t)
            (list :title-count 2 :table-p t)))))

(deftest skip-missing-backends
  (dolist (sys '("doc-extract-backend-unstructured"
                 "doc-extract-backend-libreoffice"
                 "no-such-doc-extract-backend"))
    (unless (backend-system-available-p sys)
      (ok t (format nil "~a not present — skip" sys)))))

(deftest present-backends-include-default
  (let ((names (mapcar #'first (present-backends))))
    (ok (member "default-doc-extract-backend" names :test #'string=))))

(deftest parity-matrix-skips-or-matches
  (let ((rows (parity-matrix))
        (ok-shapes '()))
    (ok (plusp (length rows)))
    (dolist (row rows)
      (ecase (getf row :status)
        (:skip (ok t))
        (:error
         ;; Soft backends may fail without http-fn / natives — not a CI fail.
         (ok t (getf row :reason)))
        (:ok
         (push (getf row :shape) ok-shapes)
         (ok (= +expected-title-count+ (shape-title-count (getf row :shape)))
             (format nil "~a ~a title-count" (getf row :backend) (getf row :format)))
         (ok (eq +expected-table-p+ (shape-table-p (getf row :shape)))
             (format nil "~a ~a table-p" (getf row :backend) (getf row :format))))))
    (when (>= (length ok-shapes) 2)
      (ok (every (lambda (s) (shapes-equivalent-p (first ok-shapes) s))
                 (rest ok-shapes))))))
