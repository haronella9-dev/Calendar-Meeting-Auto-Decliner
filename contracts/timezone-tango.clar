;; Timezone Tango Contract
;; Blames UTC offsets in a scientifically plausible way
;; Manages timezone conflicts and scheduling confusion scenarios

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-offset (err u202))
(define-constant err-invalid-timestamp (err u203))
(define-constant err-conflict-exists (err u204))
(define-constant err-invalid-timezone (err u205))

;; Max offset in minutes: -12 hours to +14 hours
(define-constant min-offset -720)
(define-constant max-offset 840)

;; Data Variables
(define-data-var conflict-nonce uint u0)
(define-data-var total-conflicts uint u0)
(define-data-var total-zones-registered uint u0)

;; Data Maps

;; Timezone registry with UTC offsets
(define-map timezones
  { zone-name: (string-ascii 100) }
  {
    utc-offset-minutes: int,
    observes-dst: bool,
    dst-offset-minutes: int,
    region: (string-ascii 50),
    active: bool
  }
)

;; Scheduling conflicts generated
(define-map conflicts
  { conflict-id: uint }
  {
    source-zone: (string-ascii 100),
    target-zone: (string-ascii 100),
    proposed-time: uint,
    conflict-type: (string-ascii 50),
    explanation: (string-ascii 500),
    creator: principal,
    created-at: uint
  }
)

;; User availability windows
(define-map availability-windows
  { user: principal, day-of-week: uint }
  {
    start-hour: uint,
    end-hour: uint,
    timezone: (string-ascii 100)
  }
)

;; DST transition tracking
(define-map dst-transitions
  { zone-name: (string-ascii 100), year: uint }
  {
    spring-forward: uint,
    fall-back: uint,
    transition-recorded: bool
  }
)

;; Read-only functions

(define-read-only (get-timezone (zone-name (string-ascii 100)))
  (map-get? timezones { zone-name: zone-name })
)

(define-read-only (get-conflict (conflict-id uint))
  (map-get? conflicts { conflict-id: conflict-id })
)

(define-read-only (get-total-conflicts)
  (var-get total-conflicts)
)

(define-read-only (get-total-zones)
  (var-get total-zones-registered)
)

(define-read-only (get-availability-window (user principal) (day-of-week uint))
  (map-get? availability-windows { user: user, day-of-week: day-of-week })
)

(define-read-only (get-dst-transition (zone-name (string-ascii 100)) (year uint))
  (map-get? dst-transitions { zone-name: zone-name, year: year })
)

(define-read-only (calculate-time-difference
  (zone1 (string-ascii 100))
  (zone2 (string-ascii 100)))
  (let
    (
      (tz1 (unwrap! (get-timezone zone1) (err err-not-found)))
      (tz2 (unwrap! (get-timezone zone2) (err err-not-found)))
      (offset1 (get utc-offset-minutes tz1))
      (offset2 (get utc-offset-minutes tz2))
    )
    (ok (- offset1 offset2))
  )
)

;; Check if time falls outside availability window
(define-read-only (is-outside-availability
  (user principal)
  (hour uint)
  (day-of-week uint))
  (match (get-availability-window user day-of-week)
    window (ok (or
      (< hour (get start-hour window))
      (> hour (get end-hour window))
    ))
    (ok false)
  )
)

;; Public functions

(define-public (register-timezone
  (zone-name (string-ascii 100))
  (utc-offset-minutes int)
  (observes-dst bool)
  (dst-offset-minutes int)
  (region (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (>= utc-offset-minutes min-offset) (<= utc-offset-minutes max-offset)) err-invalid-offset)
    (asserts! (is-none (get-timezone zone-name)) err-conflict-exists)
    
    (map-set timezones
      { zone-name: zone-name }
      {
        utc-offset-minutes: utc-offset-minutes,
        observes-dst: observes-dst,
        dst-offset-minutes: dst-offset-minutes,
        region: region,
        active: true
      }
    )
    
    (var-set total-zones-registered (+ (var-get total-zones-registered) u1))
    (ok true)
  )
)

(define-public (create-conflict
  (source-zone (string-ascii 100))
  (target-zone (string-ascii 100))
  (proposed-time uint)
  (conflict-type (string-ascii 50))
  (explanation (string-ascii 500)))
  (let
    (
      (conflict-id (var-get conflict-nonce))
    )
    ;; Verify both timezones exist
    (asserts! (is-some (get-timezone source-zone)) err-not-found)
    (asserts! (is-some (get-timezone target-zone)) err-not-found)
    (asserts! (> proposed-time u0) err-invalid-timestamp)
    
    (map-set conflicts
      { conflict-id: conflict-id }
      {
        source-zone: source-zone,
        target-zone: target-zone,
        proposed-time: proposed-time,
        conflict-type: conflict-type,
        explanation: explanation,
        creator: tx-sender,
        created-at: stacks-block-height
      }
    )
    
    (var-set conflict-nonce (+ conflict-id u1))
    (var-set total-conflicts (+ (var-get total-conflicts) u1))
    
    (ok conflict-id)
  )
)

(define-public (set-availability-window
  (day-of-week uint)
  (start-hour uint)
  (end-hour uint)
  (timezone (string-ascii 100)))
  (begin
    (asserts! (<= day-of-week u6) err-invalid-timestamp) ;; 0=Sunday to 6=Saturday
    (asserts! (< start-hour u24) err-invalid-timestamp)
    (asserts! (<= end-hour u24) err-invalid-timestamp)
    (asserts! (< start-hour end-hour) err-invalid-timestamp)
    (asserts! (is-some (get-timezone timezone)) err-not-found)
    
    (map-set availability-windows
      { user: tx-sender, day-of-week: day-of-week }
      {
        start-hour: start-hour,
        end-hour: end-hour,
        timezone: timezone
      }
    )
    (ok true)
  )
)

(define-public (record-dst-transition
  (zone-name (string-ascii 100))
  (year uint)
  (spring-forward uint)
  (fall-back uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (get-timezone zone-name)) err-not-found)
    (asserts! (> year u2020) err-invalid-timestamp)
    (asserts! (< spring-forward fall-back) err-invalid-timestamp)
    
    (map-set dst-transitions
      { zone-name: zone-name, year: year }
      {
        spring-forward: spring-forward,
        fall-back: fall-back,
        transition-recorded: true
      }
    )
    (ok true)
  )
)

(define-public (generate-timezone-excuse
  (source-zone (string-ascii 100))
  (target-zone (string-ascii 100))
  (meeting-timestamp uint))
  (let
    (
      (time-diff-result (unwrap! (calculate-time-difference source-zone target-zone) err-not-found))
      (abs-diff (if (< time-diff-result 0) (* time-diff-result -1) time-diff-result))
      (conflict-id (var-get conflict-nonce))
    )
    (asserts! (> meeting-timestamp u0) err-invalid-timestamp)
    
    ;; Create conflict with auto-generated explanation
    (try! (create-conflict
      source-zone
      target-zone
      meeting-timestamp
      "timezone-confusion"
      "Meeting time conflicts with timezone conversion calculations"
    ))
    
    (ok {
      conflict-id: conflict-id,
      time-difference-minutes: abs-diff,
      plausible: (> abs-diff 180) ;; More plausible if >3 hours difference
    })
  )
)

(define-public (deactivate-timezone (zone-name (string-ascii 100)))
  (let
    ((timezone (unwrap! (get-timezone zone-name) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set timezones
      { zone-name: zone-name }
      (merge timezone { active: false })
    )
    (ok true)
  )
)

;; title: timezone-tango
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

