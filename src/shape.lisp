(in-package #:doc-extract-parity)

(defun %count-sections (blocks)
  (let ((n 0))
    (labels ((walk (bs)
               (dolist (b bs)
                 (when (typep b 'section)
                   (incf n)
                   (walk (or (section-children b) nil))))))
      (walk blocks)
      n)))

(defun %has-table-block (blocks)
  (labels ((walk (bs)
             (dolist (b bs)
               (when (typep b 'table-block)
                 (return-from %has-table-block t))
               (walk (block-children b)))))
    (walk blocks)
    nil))

(defun %table-words-p (text)
  (let ((s (string-downcase (or text ""))))
    (and (search "revenue" s) (search "headcount" s))))

(defun document-shape (doc)
  "Plist (:title-count N :table-p T/NIL) for an EXTRACTED-DOCUMENT."
  (check-type doc extracted-document)
  (list :title-count (%count-sections (extracted-document-blocks doc))
        :table-p (or (%has-table-block (extracted-document-blocks doc))
                     (%table-words-p (document-text doc)))))

(defun sections-shape (sections)
  "Plist for a 0.1 EXTRACTED-SECTION list."
  (list :title-count (count-if (lambda (s)
                                 (plusp (length (string-trim
                                                 '(#\Space #\Tab #\Newline)
                                                 (or (section-title s) "")))))
                               sections)
        :table-p (or (some (lambda (s) (%table-words-p (section-text s)))
                           sections)
                     (%table-words-p
                      (format nil "~{~a~%~}"
                              (mapcar #'section-text sections))))))

(defun shape-title-count (shape)
  (getf shape :title-count))

(defun shape-table-p (shape)
  (and (getf shape :table-p) t))

(defun shapes-equivalent-p (a b)
  "Section-shape equivalence: title count + table presence, not bytes."
  (and (= (shape-title-count a) (shape-title-count b))
       (eq (shape-table-p a) (shape-table-p b))))

(defun extract-shape (backend source &key format)
  "Prefer EXTRACT-DOCUMENT; fall back to EXTRACT-SECTIONS."
  (handler-case
      (let ((doc (extract-document backend source :format format)))
        (if (extracted-document-p doc)
            (document-shape doc)
            (sections-shape (extract-sections backend source :format format))))
    (error ()
      (sections-shape (extract-sections backend source :format format)))))
