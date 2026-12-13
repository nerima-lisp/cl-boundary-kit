;;;; t/helpers-api-markdown.lisp

(in-package #:cl-boundary-kit/test)

(defun split-lines (string)
  (let ((lines '())
        (start 0))
    (labels ((emit (end)
               (push (subseq string start end) lines)))
      (loop for end = (position #\Newline string :start start)
            do (if end
                   (progn
                     (emit end)
                     (setf start (1+ end)))
                   (progn
                     (emit (length string))
                     (return (nreverse lines))))))))

(defun trimmed-markdown-line (line)
  (string-trim '(#\Space #\Tab #\Return) line))

(defun markdown-heading-position (document heading &key (start 0))
  (loop for position = (search heading document :start2 start)
        while position
        do (let ((before-ok (or (zerop position)
                                (char= #\Newline (char document (1- position)))))
                 (after-position (+ position (length heading))))
             (when (and before-ok
                        (or (= after-position (length document))
                            (char= #\Newline (char document after-position))))
               (return position))
             (setf start (1+ position)))))

(defun markdown-section (document start-heading end-heading)
  (let* ((start (markdown-heading-position document start-heading))
         (content-start (and start (+ start (length start-heading))))
         (level (position-if-not (lambda (char) (char= char #\*)) start-heading))
         (end (and content-start end-heading
                   (markdown-heading-position document end-heading :start content-start))))
    (unless content-start (error "Missing Org heading ~S" start-heading))
    (when (and end-heading (not end)) (error "Missing Org heading ~S" end-heading))
    (unless end
      (when (and level (plusp level))
        (loop for line-start = (position #\Newline document :start content-start)
                then (position #\Newline document :start (1+ line-start))
              while line-start
              for pos = (1+ line-start)
              for stars = (loop for i from pos below (length document)
                                while (char= #\* (char document i)) count i)
              when (and (plusp stars) (<= stars level)
                        (< (+ pos stars) (length document))
                        (char= #\Space (char document (+ pos stars))))
                do (setf end pos) (return))))
    (subseq document content-start (or end (length document)))))

(defun line-code-item (line)
  (let* ((trimmed (trimmed-markdown-line line))
         (first-marker (and (string= "- " trimmed :end2 (min 2 (length trimmed)))
                            (position-if (lambda (char) (find char "=~")) trimmed)))
         (second-marker (and first-marker
                             (position (char trimmed first-marker) trimmed :start (1+ first-marker)))))
    (and first-marker second-marker
         (subseq trimmed (1+ first-marker) second-marker))))

(defun markdown-code-items (section)
  (let ((items '()))
    (dolist (line (split-lines section) (nreverse items))
      (let ((item (line-code-item line)))
        (when item
          (push item items))))))

(defparameter *docs-guide-pages*
  '("docs/src/guide/composition.org"
    "docs/src/guide/filesystem-and-environment.org"
    "docs/src/guide/time-and-randomness.org"
    "docs/src/guide/process-network-and-dns.org"
    "docs/src/guide/observability.org"
    "docs/src/guide/state-and-storage.org"
    "docs/src/guide/concurrency-control.org"
    "docs/src/guide/messaging.org"
    "docs/src/guide/system-and-host.org"
    "docs/src/guide/testing-helpers.org"))

(defun readme-api-overview-symbol-names ()
  (mapcan (lambda (page)
            (markdown-code-items (repository-file-string page)))
          *docs-guide-pages*))

(defun markdown-fenced-code-blocks (section language)
  (let ((fence (concatenate 'string "#+begin_src " language))
        (lines (split-lines section))
        (blocks '())
        (current-lines '())
        (collecting nil))
    (dolist (line lines)
      (cond
        ((and (not collecting) (string-equal fence (trimmed-markdown-line line)))
         (setf collecting t current-lines '()))
        ((and collecting (string-equal "#+end_src" (trimmed-markdown-line line)))
         (push (format nil "~{~A~^~%~}" (nreverse current-lines)) blocks)
         (setf collecting nil current-lines '()))
        (collecting (push line current-lines))))
    (when collecting (error "Unclosed Org source block for language ~S" language))
    (nreverse blocks)))

(defun markdown-example-paths (section)
  (let ((items '()))
    (dolist (line (split-lines section) (nreverse items))
      (let* ((trimmed (trimmed-markdown-line line))
             (open (search "][=" trimmed))
             (close (and open (search "=]]" trimmed :start2 (+ open 3))))
             (link-start (and open (search "[[" trimmed :end2 open))))
        (when (and open close link-start)
          (let ((path (subseq trimmed (+ open 3) close))
                (target (subseq trimmed (+ link-start 2) open)))
            (when (and (>= (length path) (length "examples/a.lisp"))
                       (string= "examples/" path :end2 (length "examples/"))
                       (string= ".lisp" path :start2 (- (length path) (length ".lisp"))))
              (unless (and (>= (length target) (length path))
                           (string= path target :start2 (- (length target) (length path))))
                (error "Example link target ~S does not match ~S" target path))
              (push path items))))))))

(defun document-fenced-code-blocks (pathname start-heading end-heading language)
  (fenced-code-blocks-from-file pathname start-heading end-heading language))

