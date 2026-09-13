(in-package #:doc-extract-parity)

(defparameter +optional-backends+
  '(("doc-extract-backend-docling"
     "DOC-EXTRACT-BACKEND-DOCLING:MAKE-DOCLING-BACKEND"
     (:pdf :docx :html))
    ("doc-extract-backend-unstructured"
     "DOC-EXTRACT-BACKEND-UNSTRUCTURED:MAKE-UNSTRUCTURED-BACKEND"
     (:pdf :docx :html :rtf :odt))
    ("doc-extract-backend-pdf"
     "DOC-EXTRACT-BACKEND-PDF:MAKE-PDF-DOC-EXTRACT-BACKEND"
     (:pdf))
    ("doc-extract-backend-libreoffice"
     "DOC-EXTRACT-BACKEND-LIBREOFFICE:MAKE-LIBREOFFICE-BACKEND"
     (:rtf :odt :docx)))
  "Sibling C3c backends. Soft-probed; missing systems are skipped.")

(defun env-off-p (name)
  (let ((v (uiop:getenv name)))
    (and v (member (string-downcase v)
                   '("0" "false" "no" "off")
                   :test #'string=))))

(defun live-requested-p (&optional (name "DOC_EXTRACT_PARITY"))
  (not (or (env-off-p "PARITY")
           (env-off-p name))))

(defun backend-system-available-p (system-name)
  (and (asdf:find-system system-name nil) t))

(defun try-load-backend (system-name)
  (let ((sys (asdf:find-system system-name nil)))
    (when sys
      (handler-case
          (progn (asdf:load-system sys) t)
        (error () nil)))))

(defun %make-default ()
  (make-default-doc-extract-backend))

(defun %symbol (name)
  (let* ((colon (position #\: name))
         (pkg-name (subseq name 0 colon))
         (rest (subseq name (1+ colon)))
         (sym-name (string-upcase (string-left-trim '(#\:) rest)))
         (pkg (find-package (string-upcase pkg-name))))
    (and pkg (find-symbol sym-name pkg))))

(defun %instantiate (spec)
  (destructuring-bind (system ctor formats) spec
    (declare (ignore formats))
    (unless (try-load-backend system)
      (return-from %instantiate nil))
    (let ((fn (%symbol ctor)))
      (when (and fn (fboundp fn))
        (ignore-errors (funcall fn))))))

(defun present-backends ()
  "Alist (name backend formats) for backends that loaded."
  (let ((acc (list (list "default-doc-extract-backend"
                         (%make-default)
                         '(:html :docx)))))
    (dolist (spec +optional-backends+)
      (let ((b (%instantiate spec)))
        (when b
          (push (list (first spec) b (third spec)) acc))))
    (nreverse acc)))

(defun parity-matrix ()
  "Per present backend × overlapping corpus format: shape or :skip."
  (let ((rows '()))
    (dolist (entry (present-backends))
      (destructuring-bind (name backend formats) entry
        (dolist (fmt formats)
          (let ((path (corpus-path fmt)))
            (if (not (probe-file path))
                (push (list :backend name :format fmt :status :skip
                            :reason "missing fixture")
                      rows)
                (handler-case
                    (push (list :backend name :format fmt :status :ok
                                :shape (extract-shape backend path :format fmt))
                          rows)
                  (error (c)
                    (push (list :backend name :format fmt :status :error
                                :reason (princ-to-string c))
                          rows))))))))
    (nreverse rows)))

(defun print-matrix (&optional (rows (parity-matrix)) &key (stream *standard-output*))
  (format stream "~%~20a ~8a ~8a ~a~%" "backend" "format" "status" "shape")
  (dolist (row rows)
    (format stream "~20a ~8a ~8a ~a~%"
            (getf row :backend)
            (getf row :format)
            (getf row :status)
            (or (getf row :shape) (getf row :reason)))))
