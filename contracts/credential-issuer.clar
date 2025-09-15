;; credential-issuer
;; Issues tamper-proof digital certificates and micro-credentials, manages academic achievement records, and provides instant verification services for employers and institutions.

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u1))
(define-constant ERR_INVALID_PARAMS (err u2))
(define-constant ERR_NOT_FOUND (err u3))
(define-constant ERR_ALREADY_EXISTS (err u4))

;; Data maps
(define-map credentials
    { credential-id: (string-ascii 64) }
    {
        student: principal,
        institution: principal,
        course-title: (string-utf8 128),
        completion-date: uint,
        grade: (string-ascii 8),
        verified: bool,
        issued-at: uint
    }
)

(define-map institutions
    { institution-id: principal }
    {
        name: (string-utf8 64),
        accredited: bool,
        credentials-issued: uint,
        registered-at: uint
    }
)

(define-data-var total-credentials uint u0)
(define-data-var total-institutions uint u0)

;; Public functions
(define-public (register-institution (institution-id principal) (name (string-utf8 64)))
    (let (
        (current-block block-height)
    )
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (asserts! (> (len name) u0) ERR_INVALID_PARAMS)
        (asserts! (is-none (map-get? institutions { institution-id: institution-id })) ERR_ALREADY_EXISTS)
        
        (map-set institutions
            { institution-id: institution-id }
            {
                name: name,
                accredited: true,
                credentials-issued: u0,
                registered-at: current-block
            }
        )
        
        (var-set total-institutions (+ (var-get total-institutions) u1))
        (ok true)
    )
)

(define-public (issue-credential (credential-id (string-ascii 64)) (student principal) (course-title (string-utf8 128)) (grade (string-ascii 8)))
    (let (
        (caller tx-sender)
        (current-block block-height)
        (institution-data (map-get? institutions { institution-id: caller }))
    )
        (asserts! (is-some institution-data) ERR_NOT_AUTHORIZED)
        (asserts! (> (len credential-id) u0) ERR_INVALID_PARAMS)
        (asserts! (> (len course-title) u0) ERR_INVALID_PARAMS)
        (asserts! (is-none (map-get? credentials { credential-id: credential-id })) ERR_ALREADY_EXISTS)
        
        (map-set credentials
            { credential-id: credential-id }
            {
                student: student,
                institution: caller,
                course-title: course-title,
                completion-date: current-block,
                grade: grade,
                verified: true,
                issued-at: current-block
            }
        )
        
        ;; Update institution stats
        (map-set institutions
            { institution-id: caller }
            (merge (unwrap-panic institution-data) {
                credentials-issued: (+ (get credentials-issued (unwrap-panic institution-data)) u1)
            })
        )
        
        (var-set total-credentials (+ (var-get total-credentials) u1))
        (ok true)
    )
)

(define-public (verify-credential (credential-id (string-ascii 64)))
    (let (
        (credential-data (map-get? credentials { credential-id: credential-id }))
    )
        (asserts! (is-some credential-data) ERR_NOT_FOUND)
        (ok (get verified (unwrap-panic credential-data)))
    )
)

;; Read-only functions
(define-read-only (get-credential (credential-id (string-ascii 64)))
    (map-get? credentials { credential-id: credential-id })
)

(define-read-only (get-institution (institution-id principal))
    (map-get? institutions { institution-id: institution-id })
)

(define-read-only (get-contract-stats)
    {
        total-credentials: (var-get total-credentials),
        total-institutions: (var-get total-institutions),
        owner: CONTRACT_OWNER
    }
)
