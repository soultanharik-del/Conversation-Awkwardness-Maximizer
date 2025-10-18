;; title: text-message-misinterpretation-generator
;; version: 1.0.0
;; summary: Finds hidden passive-aggression in every 'ok' and emergency situations in delayed responses
;; description: A smart contract that generates multiple anxiety-inducing interpretations for simple text messages

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-INVALID-INPUT (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-MESSAGE-TOO-LONG (err u103))
(define-constant ERR-INVALID-DELAY (err u104))

;; Message tone levels
(define-constant TONE-NEUTRAL u1)
(define-constant TONE-PASSIVE-AGGRESSIVE u2)
(define-constant TONE-HOSTILE u3)
(define-constant TONE-EMERGENCY u4)

;; Response delay categories
(define-constant DELAY-INSTANT u1) ;; 0-5 minutes
(define-constant DELAY-QUICK u2)   ;; 5-30 minutes
(define-constant DELAY-NORMAL u3)  ;; 30 minutes - 2 hours
(define-constant DELAY-SLOW u4)    ;; 2-12 hours
(define-constant DELAY-CRISIS u5)  ;; 12+ hours

;; Message interpretation types
(define-constant INTERPRETATION-LITERAL u1)
(define-constant INTERPRETATION-HIDDEN-MEANING u2)
(define-constant INTERPRETATION-EMERGENCY u3)
(define-constant INTERPRETATION-RELATIONSHIP-ENDING u4)

;; data vars
(define-data-var total-messages-analyzed uint u0)
(define-data-var total-misinterpretations uint u0)
(define-data-var global-anxiety-score uint u0)
(define-data-var crisis-scenarios-generated uint u0)

;; data maps
(define-map message-analyses
    { message-id: uint }
    {
        original-message: (string-ascii 280),
        tone-level: uint,
        anxiety-score: uint,
        delay-minutes: uint,
        delay-category: uint,
        interpretation-type: uint,
        generated-crisis: (string-ascii 500),
        analyzer: principal,
        timestamp: uint
    }
)

(define-map user-anxiety-stats
    { user: principal }
    {
        total-analyses: uint,
        average-anxiety: uint,
        crisis-scenarios-created: uint,
        highest-anxiety-message: uint,
        last-analysis-id: uint
    }
)

(define-map simple-response-interpretations
    { response-text: (string-ascii 20) }
    {
        literal-meaning: (string-ascii 100),
        passive-aggressive-meaning: (string-ascii 200),
        crisis-interpretation: (string-ascii 300),
        relationship-ending-meaning: (string-ascii 250)
    }
)

(define-map delay-anxiety-multipliers
    { delay-category: uint }
    {
        base-multiplier: uint,
        crisis-threshold: uint,
        emergency-scenarios: (list 3 (string-ascii 200))
    }
)

;; Initialize interpretation patterns
(define-private (initialize-interpretations)
    (begin
        ;; Initialize simple response interpretations
        (map-set simple-response-interpretations { response-text: "ok" } {
            literal-meaning: "Acknowledgment of information",
            passive-aggressive-meaning: "They are clearly annoyed but won't express it directly",
            crisis-interpretation: "This relationship is over and they're too polite to say it",
            relationship-ending-meaning: "They've mentally checked out and are planning their exit strategy"
        })
        (map-set simple-response-interpretations { response-text: "fine" } {
            literal-meaning: "Everything is acceptable",
            passive-aggressive-meaning: "Nothing is fine and you should know what you did wrong",
            crisis-interpretation: "They're having a breakdown and this is their cry for help",
            relationship-ending-meaning: "They're testing if you care enough to dig deeper"
        })
        (map-set simple-response-interpretations { response-text: "sure" } {
            literal-meaning: "Agreement to proceed",
            passive-aggressive-meaning: "They disagree but feel powerless to object",
            crisis-interpretation: "They've given up on having opinions in this relationship",
            relationship-ending-meaning: "Sarcastic agreement that signals complete disconnection"
        })
        (map-set simple-response-interpretations { response-text: "whatever" } {
            literal-meaning: "Indifference to the outcome",
            passive-aggressive-meaning: "Maximum dismissal disguised as casual indifference",
            crisis-interpretation: "They're emotionally shutting down to protect themselves",
            relationship-ending-meaning: "This is their way of saying the relationship means nothing"
        })
        
        ;; Initialize delay anxiety multipliers
        (map-set delay-anxiety-multipliers { delay-category: DELAY-INSTANT } {
            base-multiplier: u1,
            crisis-threshold: u10,
            emergency-scenarios: (list "They're being polite but rushed" "Auto-response while busy" "Genuine quick acknowledgment")
        })
        (map-set delay-anxiety-multipliers { delay-category: DELAY-QUICK } {
            base-multiplier: u2,
            crisis-threshold: u25,
            emergency-scenarios: (list "They saw it but needed time to craft response" "Discussing your message with others" "Debating whether to respond")
        })
        (map-set delay-anxiety-multipliers { delay-category: DELAY-NORMAL } {
            base-multiplier: u3,
            crisis-threshold: u50,
            emergency-scenarios: (list "They're avoiding confrontation" "Your message caused them distress" "They're consulting lawyers")
        })
        (map-set delay-anxiety-multipliers { delay-category: DELAY-SLOW } {
            base-multiplier: u5,
            crisis-threshold: u75,
            emergency-scenarios: (list "Emergency hospitalization occurred" "They've blocked you but app glitched" "Witness protection program activated")
        })
        (map-set delay-anxiety-multipliers { delay-category: DELAY-CRISIS } {
            base-multiplier: u8,
            crisis-threshold: u90,
            emergency-scenarios: (list "Alien abduction highly probable" "They faked their death to avoid you" "Phone thrown into ocean dramatically")
        })
        
        (ok true)
    )
)

;; public functions

;; Analyze message tone and generate interpretations
(define-public (analyze-message-tone (message (string-ascii 280)) (response-delay-minutes uint))
    (let (
        (message-id (+ (var-get total-messages-analyzed) u1))
        (tone-level (determine-message-tone message))
        (delay-category (calculate-delay-category response-delay-minutes))
        (base-anxiety (calculate-base-anxiety-score message tone-level))
        (delay-multiplier (get-delay-multiplier delay-category))
        (final-anxiety (* base-anxiety delay-multiplier))
        (interpretation-type (determine-interpretation-type final-anxiety))
        (crisis-scenario (generate-crisis-scenario message delay-category interpretation-type))
    )
    (asserts! (> (len message) u0) ERR-INVALID-INPUT)
    (asserts! (<= (len message) u280) ERR-MESSAGE-TOO-LONG)
    
    (map-set message-analyses { message-id: message-id } {
        original-message: message,
        tone-level: tone-level,
        anxiety-score: final-anxiety,
        delay-minutes: response-delay-minutes,
        delay-category: delay-category,
        interpretation-type: interpretation-type,
        generated-crisis: crisis-scenario,
        analyzer: tx-sender,
        timestamp: stacks-block-height
    })
    
    (update-user-anxiety-stats tx-sender message-id final-anxiety)
    (var-set total-messages-analyzed message-id)
    (var-set total-misinterpretations (+ (var-get total-misinterpretations) u1))
    (var-set global-anxiety-score (+ (var-get global-anxiety-score) final-anxiety))
    
    (if (>= final-anxiety u75)
        (var-set crisis-scenarios-generated (+ (var-get crisis-scenarios-generated) u1))
        true
    )
    
    (ok {
        message-id: message-id,
        tone-level: tone-level,
        anxiety-score: final-anxiety,
        interpretation-type: interpretation-type,
        crisis-scenario: crisis-scenario
    })
    )
)

;; Generate emergency scenario from response delay
(define-public (generate-emergency-scenario (original-message (string-ascii 280)) (delay-hours uint))
    (let (
        (delay-minutes (* delay-hours u60))
        (delay-category (calculate-delay-category delay-minutes))
        (raw-emergency-level (/ delay-hours u2))
        (emergency-level (if (< raw-emergency-level u5) raw-emergency-level u5))
        (scenario-text (get-emergency-scenario-text delay-category emergency-level))
        (raw-percentage (* emergency-level u20))
        (likelihood-percentage (if (< raw-percentage u95) raw-percentage u95))
    )
    (asserts! (> delay-hours u0) ERR-INVALID-DELAY)
    
    (var-set crisis-scenarios-generated (+ (var-get crisis-scenarios-generated) u1))
    
    (ok {
        delay-category: delay-category,
        emergency-level: emergency-level,
        scenario: scenario-text,
        likelihood-percentage: likelihood-percentage
    })
    )
)

;; Calculate response delay anxiety score
(define-public (calculate-response-delay-anxiety (expected-response-minutes uint) (actual-delay-minutes uint))
    (let (
        (delay-difference (if (> actual-delay-minutes expected-response-minutes)
                            (- actual-delay-minutes expected-response-minutes)
                            u0))
        (base-anxiety (/ delay-difference u10))
        (exponential-factor (if (> delay-difference u120) ;; 2 hours
                              (/ delay-difference u60)
                              u1))
        (final-anxiety (* base-anxiety exponential-factor))
    )
    (ok {
        delay-difference: delay-difference,
        base-anxiety: base-anxiety,
        exponential-factor: exponential-factor,
        final-anxiety: final-anxiety
    })
    )
)

;; Interpret simple responses with multiple meanings
(define-public (interpret-simple-responses (response (string-ascii 20)))
    (let (
        (interpretation (map-get? simple-response-interpretations { response-text: response }))
    )
    (match interpretation
        interpretation-data (ok interpretation-data)
        (ok {
            literal-meaning: "Standard response with no hidden meaning",
            passive-aggressive-meaning: "Probably hiding true feelings behind brevity",
            crisis-interpretation: "Short responses indicate emotional distance",
            relationship-ending-meaning: "Minimal effort suggests relationship is over"
        })
    )
    )
)

;; read only functions

;; Get message analysis details
(define-read-only (get-message-analysis (message-id uint))
    (map-get? message-analyses { message-id: message-id })
)

;; Get user anxiety statistics
(define-read-only (get-user-anxiety-stats (user principal))
    (map-get? user-anxiety-stats { user: user })
)

;; Get simple response interpretation
(define-read-only (get-simple-response-interpretation (response (string-ascii 20)))
    (map-get? simple-response-interpretations { response-text: response })
)

;; Get delay anxiety multiplier
(define-read-only (get-delay-multiplier-info (delay-category uint))
    (map-get? delay-anxiety-multipliers { delay-category: delay-category })
)

;; Get global anxiety statistics
(define-read-only (get-global-anxiety-stats)
    {
        total-messages-analyzed: (var-get total-messages-analyzed),
        total-misinterpretations: (var-get total-misinterpretations),
        global-anxiety-score: (var-get global-anxiety-score),
        crisis-scenarios-generated: (var-get crisis-scenarios-generated),
        average-anxiety: (if (> (var-get total-messages-analyzed) u0)
                           (/ (var-get global-anxiety-score) (var-get total-messages-analyzed))
                           u0)
    }
)

;; private functions

;; Determine message tone based on content
(define-private (determine-message-tone (message (string-ascii 280)))
    (let (
        (message-length (len message))
    )
    (if (< message-length u3)
        TONE-PASSIVE-AGGRESSIVE
        (if (< message-length u10)
            TONE-NEUTRAL
            (if (< message-length u50)
                TONE-NEUTRAL
                TONE-EMERGENCY
            )
        )
    )
    )
)

;; Calculate delay category based on minutes
(define-private (calculate-delay-category (delay-minutes uint))
    (if (<= delay-minutes u5)
        DELAY-INSTANT
        (if (<= delay-minutes u30)
            DELAY-QUICK
            (if (<= delay-minutes u120)
                DELAY-NORMAL
                (if (<= delay-minutes u720)
                    DELAY-SLOW
                    DELAY-CRISIS
                )
            )
        )
    )
)

;; Calculate base anxiety score
(define-private (calculate-base-anxiety-score (message (string-ascii 280)) (tone-level uint))
    (let (
        (length-factor (if (< (len message) u5) u10 u5))
        (tone-multiplier (if (is-eq tone-level TONE-PASSIVE-AGGRESSIVE) u3
                        (if (is-eq tone-level TONE-HOSTILE) u4
                        (if (is-eq tone-level TONE-EMERGENCY) u5 u1))))
    )
    (* (+ length-factor u3) tone-multiplier)
    )
)

;; Get delay multiplier
(define-private (get-delay-multiplier (delay-category uint))
    (let (
        (multiplier-info (unwrap-panic (map-get? delay-anxiety-multipliers { delay-category: delay-category })))
    )
    (get base-multiplier multiplier-info)
    )
)

;; Determine interpretation type based on anxiety score
(define-private (determine-interpretation-type (anxiety-score uint))
    (if (<= anxiety-score u25)
        INTERPRETATION-LITERAL
        (if (<= anxiety-score u50)
            INTERPRETATION-HIDDEN-MEANING
            (if (<= anxiety-score u75)
                INTERPRETATION-EMERGENCY
                INTERPRETATION-RELATIONSHIP-ENDING
            )
        )
    )
)

;; Generate crisis scenario
(define-private (generate-crisis-scenario (message (string-ascii 280)) (delay-category uint) (interpretation-type uint))
    (if (is-eq interpretation-type INTERPRETATION-LITERAL)
        "No crisis detected - message taken at face value"
        (if (is-eq interpretation-type INTERPRETATION-HIDDEN-MEANING)
            "Hidden passive-aggression detected - they mean the opposite"
            (if (is-eq interpretation-type INTERPRETATION-EMERGENCY)
                "Emergency situation probable - immediate response required"
                "Relationship termination imminent - prepare for the worst"
            )
        )
    )
)

;; Get emergency scenario text
(define-private (get-emergency-scenario-text (delay-category uint) (emergency-level uint))
    (if (is-eq delay-category DELAY-CRISIS)
        "Complete communication breakdown - assume worst case scenario"
        (if (>= emergency-level u4)
            "High probability of emergency - consider sending search party"
            "Moderate concern warranted - they might be avoiding you"
        )
    )
)

;; Update user anxiety statistics
(define-private (update-user-anxiety-stats (user principal) (message-id uint) (anxiety-score uint))
    (let (
        (current-stats (default-to
            { total-analyses: u0, average-anxiety: u0, crisis-scenarios-created: u0, highest-anxiety-message: u0, last-analysis-id: u0 }
            (map-get? user-anxiety-stats { user: user })
        ))
        (new-total (+ (get total-analyses current-stats) u1))
        (new-average (/ (+ (* (get average-anxiety current-stats) (get total-analyses current-stats)) anxiety-score) new-total))
        (current-highest (get highest-anxiety-message current-stats))
        (new-highest (if (> anxiety-score current-highest) anxiety-score current-highest))
        (new-crisis-count (if (>= anxiety-score u75)
                            (+ (get crisis-scenarios-created current-stats) u1)
                            (get crisis-scenarios-created current-stats)))
    )
    (map-set user-anxiety-stats { user: user } {
        total-analyses: new-total,
        average-anxiety: new-average,
        crisis-scenarios-created: new-crisis-count,
        highest-anxiety-message: new-highest,
        last-analysis-id: message-id
    })
    )
)

;; Initialize contract
(initialize-interpretations)
