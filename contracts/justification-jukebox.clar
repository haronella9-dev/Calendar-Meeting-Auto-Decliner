;; Justification Jukebox Contract
;; Selects credible reasons aligned to organizational OKRs
;; Manages a catalog of meeting declination justifications with credibility tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-score (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-category (err u105))

;; Data Variables
(define-data-var justification-nonce uint u0)
(define-data-var total-justifications uint u0)
(define-data-var global-usage-count uint u0)

;; Data Maps

;; Store justification details
(define-map justifications
  { justification-id: uint }
  {
    text: (string-ascii 500),
    credibility-score: uint,
    okr-category: (string-ascii 100),
    usage-count: uint,
    creator: principal,
    active: bool,
    created-at: uint
  }
)

;; Track user's justification usage to avoid repetition
(define-map user-justification-history
  { user: principal, justification-id: uint }
  { used-count: uint, last-used: uint }
)

;; Category tracking for OKR alignment
(define-map category-stats
  { category: (string-ascii 100) }
  { total-justifications: uint, total-usage: uint }
)

;; User preferences for justification selection
(define-map user-preferences
  { user: principal }
  { preferred-category: (string-ascii 100), min-credibility: uint }
)

;; Read-only functions

(define-read-only (get-justification (justification-id uint))
  (map-get? justifications { justification-id: justification-id })
)

(define-read-only (get-total-justifications)
  (var-get total-justifications)
)

(define-read-only (get-global-usage-count)
  (var-get global-usage-count)
)

(define-read-only (get-user-history (user principal) (justification-id uint))
  (map-get? user-justification-history { user: user, justification-id: justification-id })
)

(define-read-only (get-category-stats (category (string-ascii 100)))
  (map-get? category-stats { category: category })
)

(define-read-only (get-user-preferences (user principal))
  (map-get? user-preferences { user: user })
)

(define-read-only (calculate-recommendation-score (justification-id uint) (user principal))
  (let
    (
      (justification (unwrap! (get-justification justification-id) (err err-not-found)))
      (history (get-user-history user justification-id))
      (base-score (get credibility-score justification))
      (usage-penalty (match history
        hist (get used-count hist)
        u0))
    )
    (ok (if (> usage-penalty u0)
      (/ (* base-score u90) u100) ;; 10% penalty for reuse
      base-score
    ))
  )
)

;; Public functions

(define-public (register-justification 
  (text (string-ascii 500))
  (credibility-score uint)
  (okr-category (string-ascii 100)))
  (let
    (
      (justification-id (var-get justification-nonce))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (>= credibility-score u1) (<= credibility-score u100)) err-invalid-score)
    
    ;; Store justification
    (map-set justifications
      { justification-id: justification-id }
      {
        text: text,
        credibility-score: credibility-score,
        okr-category: okr-category,
        usage-count: u0,
        creator: tx-sender,
        active: true,
        created-at: stacks-block-height
      }
    )
    
    ;; Update category stats
    (match (get-category-stats okr-category)
      stats (map-set category-stats
        { category: okr-category }
        {
          total-justifications: (+ (get total-justifications stats) u1),
          total-usage: (get total-usage stats)
        }
      )
      (map-set category-stats
        { category: okr-category }
        { total-justifications: u1, total-usage: u0 }
      )
    )
    
    ;; Increment counters
    (var-set justification-nonce (+ justification-id u1))
    (var-set total-justifications (+ (var-get total-justifications) u1))
    
    (ok justification-id)
  )
)

(define-public (use-justification (justification-id uint))
  (let
    (
      (justification (unwrap! (get-justification justification-id) err-not-found))
      (user tx-sender)
    )
    (asserts! (get active justification) err-not-found)
    
    ;; Update justification usage count
    (map-set justifications
      { justification-id: justification-id }
      (merge justification { usage-count: (+ (get usage-count justification) u1) })
    )
    
    ;; Update user history
    (match (get-user-history user justification-id)
      history (map-set user-justification-history
        { user: user, justification-id: justification-id }
        {
          used-count: (+ (get used-count history) u1),
          last-used: stacks-block-height
        }
      )
      (map-set user-justification-history
        { user: user, justification-id: justification-id }
        { used-count: u1, last-used: stacks-block-height }
      )
    )
    
    ;; Update category stats
    (let
      ((category (get okr-category justification)))
      (match (get-category-stats category)
        stats (map-set category-stats
          { category: category }
          (merge stats { total-usage: (+ (get total-usage stats) u1) })
        )
        (map-set category-stats
          { category: category }
          { total-justifications: u0, total-usage: u1 }
        )
      )
    )
    
    ;; Increment global usage counter
    (var-set global-usage-count (+ (var-get global-usage-count) u1))
    
    (ok (get text justification))
  )
)

(define-public (set-user-preferences
  (preferred-category (string-ascii 100))
  (min-credibility uint))
  (begin
    (asserts! (and (>= min-credibility u1) (<= min-credibility u100)) err-invalid-score)
    (map-set user-preferences
      { user: tx-sender }
      { preferred-category: preferred-category, min-credibility: min-credibility }
    )
    (ok true)
  )
)

(define-public (deactivate-justification (justification-id uint))
  (let
    ((justification (unwrap! (get-justification justification-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set justifications
      { justification-id: justification-id }
      (merge justification { active: false })
    )
    (ok true)
  )
)

(define-public (reactivate-justification (justification-id uint))
  (let
    ((justification (unwrap! (get-justification justification-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set justifications
      { justification-id: justification-id }
      (merge justification { active: true })
    )
    (ok true)
  )
)

;; title: justification-jukebox
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

