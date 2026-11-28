;; Nyxt — programmable web browser.
;; Copyright © 2026 kunqa <kunqa@disroot.org>

;; This file is part of mpupgg.
;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (mpupgg packages nyxt)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix build-system gnu)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages)
  #:use-module (gnu packages base)
  #:use-module (gnu packages commencement)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages gtk)
  #:use-module (gnu packages glib)
  #:use-module (gnu packages webkit)
  #:use-module (gnu packages lisp)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages tls)
  #:use-module (gnu packages enchant)
  #:use-module (gnu packages sqlite))

(define nyxt-source
  (origin
    (method url-fetch)
    (uri "https://github.com/atlas-engineer/nyxt/archive/refs/tags/5.1.0.tar.gz")
    (sha256
     (base32
      "19hkkig8yx71j5k128h6y5vr5crqkkc3w76d3cjifcf3w8pkcln4"))))

(define nyxt-ocicl
  (origin
    (method url-fetch)
    (uri "https://github.com/atlas-engineer/nyxt/releases/download/5.1.0/nyxt-5.1.0-ocicl.tar.gz")
    (sha256
     (base32
      "1avvxy8d5r5vy4wzwicgwphdzpi4720cx3l8vqdi6ib25gjy935g"))))

(define ocicl-runtime-source
  (origin
    (method url-fetch)
    (uri "https://github.com/ocicl/ocicl/archive/refs/tags/v2.20.0.tar.gz")
    (sha256
     (base32
      "1c5bnlrpvc1xji41clb1l1zcci5y1gb99czpylm94wlpxgd42d69"))))

(define nyxt-combined-source
  (computed-file
   "nyxt-5.1.0-source"
   (with-imported-modules '((guix build utils))
     #~(begin
         (use-modules (guix build utils))

         (setenv "PATH"
                 (string-append
                  #$(file-append tar "/bin") ":"
                  #$(file-append gzip "/bin")))

         (mkdir-p #$output)

         (invoke "tar" "-xzf" #$nyxt-source
                 "--strip-components=1"
                 "-C" #$output)

         (invoke "tar" "-xzf" #$nyxt-ocicl
                 "-C" #$output)

         (mkdir-p (string-append #$output "/ocicl-runtime"))

         (invoke "tar" "-xzf" #$ocicl-runtime-source
                 "--strip-components=2"
                 "-C" (string-append #$output "/ocicl-runtime")
                 "ocicl-2.20.0/runtime/asdf.lisp"
                 "ocicl-2.20.0/runtime/ocicl-runtime.lisp")))))

(define-public nyxt
  (package
    (name "nyxt")
    (version "5.1.0")
    (source nyxt-combined-source)
    (build-system gnu-build-system)

    (native-inputs
     (list sbcl
           gnu-make
           gcc-toolchain
           pkg-config))

    (inputs
     (list gtk+
           glib
           gdk-pixbuf
           (specification->package "cairo")
           pango
           gobject-introspection
           webkitgtk-for-gtk3
           openssl
           enchant
           (specification->package "libfixposix")
           sqlite))

    (arguments
     (list
      #:tests? #f

      #:phases
      #~(modify-phases %standard-phases
          (delete 'configure)

          (add-before 'build 'prepare-build-environment
            (lambda* (#:key inputs #:allow-other-keys)
              (let ((workdir (getcwd))
                    (input-directories (map cdr inputs)))
                (setenv "HOME" workdir)

                (setenv "XDG_CACHE_HOME"
                        (string-append workdir "/.cache"))

                (mkdir-p (string-append workdir "/.cache"))

                (setenv "OCICL_RUNTIME"
                        (string-append
                         workdir
                         "/ocicl-runtime/ocicl-runtime.lisp"))

                (set-path-environment-variable
                 "LD_LIBRARY_PATH"
                 '("lib")
                 input-directories)

                (set-path-environment-variable
                 "PKG_CONFIG_PATH"
                 '("lib/pkgconfig")
                 input-directories)

                (setenv "NYXT_RENDERER" "gtk")
                (setenv "NASDF_USE_LOGICAL_PATHS" "true"))))

          (replace 'build
            (lambda _
              (invoke "make"
                      "-o" "ocicl-install"
                      "all")))

          (replace 'install
            (lambda* (#:key outputs #:allow-other-keys)
              (let ((out (assoc-ref outputs "out")))
                (setenv "DESTDIR" out)
                (setenv "PREFIX" "/usr")

                (invoke "make"
                        "-o" "ocicl-install"
                        "install")

                (mkdir-p (string-append out "/bin"))

                (symlink
                 (string-append out "/usr/bin/nyxt")
                 (string-append out "/bin/nyxt")))))

          (add-after 'install 'wrap-nyxt
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (nyxt-bin (string-append out "/bin/nyxt"))
                     (library-directories
                      (map (lambda (input)
                             (string-append (cdr input) "/lib"))
                           inputs)))
                (wrap-program
                 nyxt-bin
                 `("LD_LIBRARY_PATH" ":" prefix
                   ,library-directories))))))))

    (home-page "https://nyxt.atlas.engineer/")
    (synopsis "Keyboard-driven, programmable web browser")
    (description
     "Nyxt is a keyboard-driven web browser designed for
hackability and extensibility.  It is written in Common Lisp
and supports user customization through Lisp.")
    (license license:bsd-3)))
