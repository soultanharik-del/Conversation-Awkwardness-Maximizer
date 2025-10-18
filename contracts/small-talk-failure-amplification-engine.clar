;; title: small-talk-failure-amplification-engine
;; version: 1.0.0
;; summary: Transforms weather comments into profound social failures through overthinking algorithms
;; description: A smart contract that analyzes small talk patterns and amplifies their awkwardness potential

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-INVALID-INPUT (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))

;; Amplification levels
(define-constant AMPLIFICATION-MINIMAL u1)
(define-constant AMPLIFICATION-MODERATE u2)
(define-constant AMPLIFICATION-SEVERE u3)
(define-constant AMPLIFICATION-CATASTROPHIC u4)

;; Weather comment types
(define-constant WEATHER-BASIC u1)
(define-constant WEATHER-DETAILED u2)
(define-constant WEATHER-COMPARATIVE u3)
(define-constant WEATHER-PHILOSOPHICAL u4)

;; data vars
(define-data-var total-amplifications uint u0)
(define-data-var total-weather-comments uint u0)
(define-data-var global-awkwardness-score uint u0)

;; data maps
(define-map weather-comments
    { comment-id: uint }
    {
        original-comment: (string-ascii 500),
        amplified-version: (string-ascii 1000),
        awkwardness-score: uint,
        amplification-level: uint,
        weather-type: uint,
        creator: principal,
        timestamp: uint
    }
)

(define-map user-stats
    { user: principal }
    {
        total-comments: uint,
        average-awkwardness: uint,
        highest-amplification: uint,
        last-comment-id: uint
    }
)

(define-map failure-patterns
    { pattern-id: uint }
    {
        pattern-name: (string-ascii 100),
        description: (string-ascii 500),
        frequency: uint,
        effectiveness-score: uint
    }
)

(define-map overthinking-factors
    { factor-id: uint }
    {
        factor-name: (string-ascii 100),
        multiplier: uint,
        description: (string-ascii 300)
    }
)

;; Initialize default failure patterns
(define-private (initialize-patterns)
    (begin
        (map-set failure-patterns { pattern-id: u1 } {
            pattern-name: "Weather-Obsession-Loop",
            description: "Continuously returning to weather topics despite social cues",
            frequency: u0,
            effectiveness-score: u85
        })
        (map-set failure-patterns { pattern-id: u2 } {
            pattern-name: "Meteorological-Oversharing",
            description: "Providing excessive weather-related personal information",
            frequency: u0,
            effectiveness-score: u92
        })
        (map-set failure-patterns { pattern-id: u3 } {
            pattern-name: "Climate-Anxiety-Projection",
            description: "Transforming casual weather chat into existential crisis",
            frequency: u0,
            effectiveness-score: u98
        })
        (map-set overthinking-factors { factor-id: u1 } {
            factor-name: "Pause-Duration-Analysis",
            multiplier: u3,
            description: "Analyzing the length of pauses in weather conversations"
        })
        (map-set overthinking-factors { factor-id: u2 } {
            factor-name: "Facial-Expression-Speculation",
            multiplier: u4,
            description: "Overinterpreting micro-expressions during small talk"
        })
        (map-set overthinking-factors { factor-id: u3 } {
            factor-name: "Historical-Weather-Correlation",
            multiplier: u5,
            description: "Connecting current weather to past social interactions"
        })
        (ok true)
    )
)

;; public functions

;; Amplify a weather comment into social failure
(define-public (amplify-weather-comment (original-comment (string-ascii 500)) (weather-type uint))
    (let (
        (comment-id (+ (var-get total-weather-comments) u1))
        (base-awkwardness (calculate-base-awkwardness original-comment weather-type))
        (amplification-level (determine-amplification-level base-awkwardness))
        (amplified-version (generate-amplified-comment original-comment amplification-level))
        (final-awkwardness (* base-awkwardness amplification-level))
    )
    (asserts! (> (len original-comment) u0) ERR-INVALID-INPUT)
    (asserts! (and (>= weather-type u1) (<= weather-type u4)) ERR-INVALID-INPUT)
    
    (map-set weather-comments { comment-id: comment-id } {
        original-comment: original-comment,
        amplified-version: amplified-version,
        awkwardness-score: final-awkwardness,
        amplification-level: amplification-level,
        weather-type: weather-type,
        creator: tx-sender,
        timestamp: stacks-block-height
    })
    
    (update-user-stats tx-sender comment-id final-awkwardness amplification-level)
    (var-set total-weather-comments comment-id)
    (var-set total-amplifications (+ (var-get total-amplifications) u1))
    (var-set global-awkwardness-score (+ (var-get global-awkwardness-score) final-awkwardness))
    
    (ok { 
        comment-id: comment-id,
        amplified-version: amplified-version,
        awkwardness-score: final-awkwardness,
        amplification-level: amplification-level
    })
    )
)

;; Record a failure pattern occurrence
(define-public (record-failure-pattern (pattern-id uint))
    (let (
        (pattern (unwrap! (map-get? failure-patterns { pattern-id: pattern-id }) ERR-NOT-FOUND))
        (new-frequency (+ (get frequency pattern) u1))
    )
    (map-set failure-patterns { pattern-id: pattern-id } 
        (merge pattern { frequency: new-frequency })
    )
    (ok new-frequency)
    )
)

;; Calculate overthinking factor for a conversation
(define-public (calculate-overthinking-factor (pause-duration uint) (expression-changes uint) (weather-references uint))
    (let (
        (pause-factor (unwrap-panic (map-get? overthinking-factors { factor-id: u1 })))
        (expression-factor (unwrap-panic (map-get? overthinking-factors { factor-id: u2 })))
        (correlation-factor (unwrap-panic (map-get? overthinking-factors { factor-id: u3 })))
        
        (pause-score (* pause-duration (get multiplier pause-factor)))
        (expression-score (* expression-changes (get multiplier expression-factor)))
        (correlation-score (* weather-references (get multiplier correlation-factor)))
        
        (total-overthinking (+ (+ pause-score expression-score) correlation-score))
    )
    (ok total-overthinking)
    )
)

;; read only functions

;; Get weather comment details
(define-read-only (get-weather-comment (comment-id uint))
    (map-get? weather-comments { comment-id: comment-id })
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
    (map-get? user-stats { user: user })
)

;; Get failure pattern details
(define-read-only (get-failure-pattern (pattern-id uint))
    (map-get? failure-patterns { pattern-id: pattern-id })
)

;; Get overthinking factor details
(define-read-only (get-overthinking-factor (factor-id uint))
    (map-get? overthinking-factors { factor-id: factor-id })
)

;; Get amplification strategy based on awkwardness level
(define-read-only (get-amplification-strategy (awkwardness-level uint))
    (if (<= awkwardness-level u25)
        "Minimal amplification: Add unnecessary weather details"
        (if (<= awkwardness-level u50)
            "Moderate amplification: Include personal weather preferences"
            (if (<= awkwardness-level u75)
                "Severe amplification: Connect weather to life philosophy"
                "Catastrophic amplification: Transform into existential weather crisis"
            )
        )
    )
)

;; Get global statistics
(define-read-only (get-global-stats)
    {
        total-amplifications: (var-get total-amplifications),
        total-weather-comments: (var-get total-weather-comments),
        global-awkwardness-score: (var-get global-awkwardness-score),
        average-awkwardness: (if (> (var-get total-amplifications) u0)
                                (/ (var-get global-awkwardness-score) (var-get total-amplifications))
                                u0)
    }
)

;; private functions

;; Calculate base awkwardness score
(define-private (calculate-base-awkwardness (comment (string-ascii 500)) (weather-type uint))
    (let (
        (raw-length-factor (/ (len comment) u10))
        (length-factor (if (< raw-length-factor u10) raw-length-factor u10))
        (type-multiplier (if (is-eq weather-type WEATHER-PHILOSOPHICAL) u4
                        (if (is-eq weather-type WEATHER-COMPARATIVE) u3
                        (if (is-eq weather-type WEATHER-DETAILED) u2 u1))))
    )
    (* (+ length-factor u5) type-multiplier)
    )
)

;; Determine amplification level based on base awkwardness
(define-private (determine-amplification-level (base-awkwardness uint))
    (if (<= base-awkwardness u15)
        AMPLIFICATION-MINIMAL
        (if (<= base-awkwardness u30)
            AMPLIFICATION-MODERATE
            (if (<= base-awkwardness u45)
                AMPLIFICATION-SEVERE
                AMPLIFICATION-CATASTROPHIC
            )
        )
    )
)

;; Generate amplified version of comment
(define-private (generate-amplified-comment (original (string-ascii 500)) (level uint))
    (if (is-eq level AMPLIFICATION-MINIMAL)
        "Actually, the barometric pressure suggests emotional instability ahead"
        (if (is-eq level AMPLIFICATION-MODERATE)
            "This weather reminds me of my childhood trauma and unfulfilled dreams"
            (if (is-eq level AMPLIFICATION-SEVERE)
                "The meteorological conditions mirror the chaos of human existence itself"
                "Weather is just nature's way of showing us how meaningless we truly are"
            )
        )
    )
)

;; Update user statistics
(define-private (update-user-stats (user principal) (comment-id uint) (awkwardness uint) (amplification uint))
    (let (
        (current-stats (default-to 
            { total-comments: u0, average-awkwardness: u0, highest-amplification: u0, last-comment-id: u0 }
            (map-get? user-stats { user: user })
        ))
        (new-total (+ (get total-comments current-stats) u1))
        (new-average (/ (+ (* (get average-awkwardness current-stats) (get total-comments current-stats)) awkwardness) new-total))
        (current-highest (get highest-amplification current-stats))
        (new-highest (if (> amplification current-highest) amplification current-highest))
    )
    (map-set user-stats { user: user } {
        total-comments: new-total,
        average-awkwardness: new-average,
        highest-amplification: new-highest,
        last-comment-id: comment-id
    })
    )
)

;; Initialize contract
(initialize-patterns)
