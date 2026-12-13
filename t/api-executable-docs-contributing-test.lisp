;;;; t/api-executable-docs-contributing-test.lisp

(in-package #:cl-boundary-kit/test)

(define-documentation-fresh-sbcl-tests
  (contributing-local-setup-install-snippet-loads-system-from-a-checkout
   "contributing-installation"
   :forbidden ("@@CASE-FAIL contributing-installation@@")))

(it "contributing-local-setup-install-snippet-matches-readme-installation-snippet"
  (expect (string=
       (single-document-fenced-code-block "docs/src/getting-started.org" "#+TITLE: Getting Started" "* Nix" "lisp")
       (nth-document-fenced-code-block "docs/src/project/contributing.org"
                                       "* Local Setup"
                                       "* Change Guidelines"
                                       "lisp"
                                       0)) :to-be-truthy))

(it "contributing-local-setup-repl-snippet-matches-readme-testing-snippet"
  (expect (string=
       (single-document-fenced-code-block "docs/src/project/development.org" "* Running the Test Suite" nil "lisp")
       (nth-document-fenced-code-block "docs/src/project/contributing.org"
                                       "* Local Setup"
                                       "* Change Guidelines"
                                       "lisp"
                                       1)) :to-be-truthy))

(define-document-search-tests (contributing-local-setup-documents-documented-test-runner-expectation :file "docs/src/project/contributing.org" :contains ("documented REPL runner" "=(asdf:load-system :cl-boundary-kit/test)=" "=(cl-boundary-kit/test:run-tests)=" "=0 failures=" "stable verification path")) (contributing-documents-the-code-of-conduct :file "docs/src/project/contributing.org" :contains ("code-of-conduct.org" "* Communication Expectations")) (contributing-documents-governance-expectations :file "docs/src/project/contributing.org" :contains ("governance.org" "decision criteria")) (contributing-documents-architecture-expectations :file "docs/src/project/contributing.org" :contains ("architecture.org" "layering model")) (contributing-documents-support-routing :file "docs/src/project/contributing.org" :contains ("support.org" "security")) (contributing-documents-faq-and-release-expectations :file "docs/src/project/contributing.org" :contains ("faq.org" "release-process.org")) (contributing-documents-documentation-contract-maintenance :file "docs/src/project/contributing.org" :contains ("compatibility.org" "cookbook.org" "supported usage pattern changes" "checked workflow" "release evidence" "verification, release, cookbook, and other documentation stays" "aligned with executable verification")))
