(in-package #:cl-boundary-kit/test)

(progn
  (define-document-search-tests (:cases (document-search-shared-cases)))
  (it "org-local-file-links-and-heading-targets-exist"
    (let ((files (cons (repository-pathname "README.org")
                       (mapcan (lambda (dir)
                                 (uiop:directory-files (repository-pathname dir) "*.org"))
                               (list "docs/src/" "docs/src/guide/"
                                     "docs/src/reference/" "docs/src/project/")))))
      (expect (>= (length files) 30) :to-be-truthy)
      (dolist (source files)
        (let ((text (uiop:read-file-string source)) (start 0))
          (loop for open = (search "[[file:" text :start2 start)
                while open
                for close = (position #\] text :start (+ open 7))
                do (unless close (error "Unclosed file link in ~A" source))
                   (let* ((link (subseq text (+ open 7) close))
                          (separator (search "::*" link))
                          (file (subseq link 0 separator))
                          (target (merge-pathnames file (uiop:pathname-directory-pathname source))))
                     (unless (probe-file target)
                       (error "Missing link target ~A from ~A" link source))
                     (when separator
                       (let ((heading (subseq link (+ separator 3))))
                         (unless (some (lambda (line)
                                         (let ((level (position-if-not
                                                       (lambda (char) (char= char #\*)) line)))
                                           (and level (plusp level)
                                                (< level (length line))
                                                (char= #\Space (char line level))
                                                (string= heading (subseq line (1+ level))))))
                                       (split-lines (uiop:read-file-string target)))
                           (error "Missing link heading ~A from ~A" link source)))))
                   (setf start (1+ close))))))))
