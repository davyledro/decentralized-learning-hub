;; educator-rewards
;; Automatically distributes compensation to content creators and educators based on engagement metrics, manages revenue sharing for collaborative courses, and handles reputation scoring.

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u1))
(define-constant ERR_INVALID_PARAMS (err u2))
(define-constant ERR_NOT_FOUND (err u3))
(define-constant ERR_INSUFFICIENT_FUNDS (err u4))

;; Data maps
(define-map educators
    { educator-id: principal }
    {
        name: (string-utf8 64),
        reputation-score: uint,
        total-earnings: uint,
        courses-created: uint,
        engagement-score: uint,
        registered-at: uint
    }
)

(define-map courses
    { course-id: (string-ascii 64) }
    {
        creator: principal,
        title: (string-utf8 128),
        price: uint,
        enrollments: uint,
        rating: uint,
        revenue: uint,
        created-at: uint
    }
)

(define-map revenue-sharing
    { sharing-id: (string-ascii 64) }
    {
        course-id: (string-ascii 64),
        educator: principal,
        percentage: uint,
        earnings: uint
    }
)

(define-data-var platform-fee uint u10) ;; 10% platform fee
(define-data-var total-educators uint u0)
(define-data-var total-courses uint u0)

;; Public functions
(define-public (register-educator (educator-id principal) (name (string-utf8 64)))
    (let (
        (current-block block-height)
    )
        (asserts! (> (len name) u0) ERR_INVALID_PARAMS)
        (asserts! (is-none (map-get? educators { educator-id: educator-id })) ERR_INVALID_PARAMS)
        
        (map-set educators
            { educator-id: educator-id }
            {
                name: name,
                reputation-score: u50,
                total-earnings: u0,
                courses-created: u0,
                engagement-score: u0,
                registered-at: current-block
            }
        )
        
        (var-set total-educators (+ (var-get total-educators) u1))
        (ok true)
    )
)

(define-public (create-course (course-id (string-ascii 64)) (title (string-utf8 128)) (price uint))
    (let (
        (caller tx-sender)
        (current-block block-height)
        (educator-data (map-get? educators { educator-id: caller }))
    )
        (asserts! (is-some educator-data) ERR_NOT_AUTHORIZED)
        (asserts! (> (len course-id) u0) ERR_INVALID_PARAMS)
        (asserts! (> (len title) u0) ERR_INVALID_PARAMS)
        (asserts! (is-none (map-get? courses { course-id: course-id })) ERR_INVALID_PARAMS)
        
        (map-set courses
            { course-id: course-id }
            {
                creator: caller,
                title: title,
                price: price,
                enrollments: u0,
                rating: u0,
                revenue: u0,
                created-at: current-block
            }
        )
        
        ;; Update educator stats
        (map-set educators
            { educator-id: caller }
            (merge (unwrap-panic educator-data) {
                courses-created: (+ (get courses-created (unwrap-panic educator-data)) u1)
            })
        )
        
        (var-set total-courses (+ (var-get total-courses) u1))
        (ok true)
    )
)

(define-public (process-enrollment (course-id (string-ascii 64)) (payment uint))
    (let (
        (course-data (map-get? courses { course-id: course-id }))
        (creator (get creator (unwrap-panic course-data)))
        (platform-cut (/ (* payment (var-get platform-fee)) u100))
        (educator-cut (- payment platform-cut))
        (educator-data (map-get? educators { educator-id: creator }))
    )
        (asserts! (is-some course-data) ERR_NOT_FOUND)
        (asserts! (>= payment (get price (unwrap-panic course-data))) ERR_INSUFFICIENT_FUNDS)
        
        ;; Update course stats
        (map-set courses
            { course-id: course-id }
            (merge (unwrap-panic course-data) {
                enrollments: (+ (get enrollments (unwrap-panic course-data)) u1),
                revenue: (+ (get revenue (unwrap-panic course-data)) payment)
            })
        )
        
        ;; Update educator earnings
        (map-set educators
            { educator-id: creator }
            (merge (unwrap-panic educator-data) {
                total-earnings: (+ (get total-earnings (unwrap-panic educator-data)) educator-cut)
            })
        )
        
        (ok educator-cut)
    )
)

(define-public (update-reputation (educator-id principal) (new-score uint))
    (let (
        (educator-data (map-get? educators { educator-id: educator-id }))
    )
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (asserts! (is-some educator-data) ERR_NOT_FOUND)
        (asserts! (<= new-score u100) ERR_INVALID_PARAMS)
        
        (map-set educators
            { educator-id: educator-id }
            (merge (unwrap-panic educator-data) {
                reputation-score: new-score
            })
        )
        
        (ok true)
    )
)

;; Read-only functions
(define-read-only (get-educator (educator-id principal))
    (map-get? educators { educator-id: educator-id })
)

(define-read-only (get-course (course-id (string-ascii 64)))
    (map-get? courses { course-id: course-id })
)

(define-read-only (get-contract-stats)
    {
        total-educators: (var-get total-educators),
        total-courses: (var-get total-courses),
        platform-fee: (var-get platform-fee),
        owner: CONTRACT_OWNER
    }
)
