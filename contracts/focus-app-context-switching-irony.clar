;; title: focus-app-context-switching-irony
;; version: 1.0.0
;; summary: Tracks the ironic behavior of switching between focus apps while trying to focus
;; description: Measures time spent switching between Forest, Freedom, and Cold Turkey instead of actually working

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-app (err u101))
(define-constant err-invalid-time (err u102))
(define-constant err-user-not-found (err u103))
(define-constant err-session-not-found (err u104))
(define-constant err-invalid-switch-count (err u105))

;; Irony threshold constants
(define-constant low-irony-threshold u3)
(define-constant medium-irony-threshold u7)
(define-constant high-irony-threshold u15)

;; Data Variables
(define-data-var total-users uint u0)
(define-data-var total-switches uint u0)
(define-data-var total-wasted-seconds uint u0)
(define-data-var global-irony-score uint u0)

;; Data Maps

;; User session data
(define-map user-sessions
  principal
  {
    total-app-switches: uint,
    total-time-in-apps: uint,
    total-productive-time: uint,
    sessions-count: uint,
    last-session-block: uint,
    irony-score: uint,
    favorite-app: (string-ascii 50)
  }
)

;; Individual app usage tracking
(define-map app-usage
  { user: principal, app-name: (string-ascii 50) }
  {
    time-spent: uint,
    switch-count: uint,
    last-used-block: uint
  }
)

;; Session history
(define-map session-history
  { user: principal, session-id: uint }
  {
    app-name: (string-ascii 50),
    duration: uint,
    switches: uint,
    timestamp: uint,
    irony-level: (string-ascii 20)
  }
)

;; Leaderboard tracking
(define-map irony-leaderboard
  uint
  {
    user: principal,
    irony-score: uint,
    total-switches: uint
  }
)

;; App statistics
(define-map app-stats
  (string-ascii 50)
  {
    total-users: uint,
    total-time: uint,
    total-switches: uint
  }
)

;; Private Functions

(define-private (calculate-irony-score (switches uint) (duration uint))
  (let
    (
      (switch-rate (/ (* switches u100) (+ duration u1)))
      (base-score (+ switches switch-rate))
    )
    (if (>= switches high-irony-threshold)
      (* base-score u3)
      (if (>= switches medium-irony-threshold)
        (* base-score u2)
        base-score
      )
    )
  )
)

(define-private (get-irony-level (switches uint))
  (if (>= switches high-irony-threshold)
    "catastrophic"
    (if (>= switches medium-irony-threshold)
      "severe"
      (if (>= switches low-irony-threshold)
        "moderate"
        "mild"
      )
    )
  )
)

(define-private (update-app-stats (app-name (string-ascii 50)) (duration uint) (switches uint))
  (let
    (
      (current-stats (default-to 
        { total-users: u0, total-time: u0, total-switches: u0 }
        (map-get? app-stats app-name)
      ))
    )
    (map-set app-stats app-name
      {
        total-users: (get total-users current-stats),
        total-time: (+ (get total-time current-stats) duration),
        total-switches: (+ (get total-switches current-stats) switches)
      }
    )
  )
)

;; Public Functions

(define-public (record-app-switch (app-name (string-ascii 50)) (duration uint) (switch-count uint))
  (let
    (
      (user tx-sender)
      (current-session (default-to
        {
          total-app-switches: u0,
          total-time-in-apps: u0,
          total-productive-time: u0,
          sessions-count: u0,
          last-session-block: u0,
          irony-score: u0,
          favorite-app: ""
        }
        (map-get? user-sessions user)
      ))
      (current-app-usage (default-to
        { time-spent: u0, switch-count: u0, last-used-block: u0 }
        (map-get? app-usage { user: user, app-name: app-name })
      ))
      (new-irony-score (calculate-irony-score switch-count duration))
      (session-id (+ (get sessions-count current-session) u1))
    )
    (asserts! (> duration u0) err-invalid-time)
    (asserts! (> (len app-name) u0) err-invalid-app)
    
    ;; Update user session
    (map-set user-sessions user
      {
        total-app-switches: (+ (get total-app-switches current-session) switch-count),
        total-time-in-apps: (+ (get total-time-in-apps current-session) duration),
        total-productive-time: (get total-productive-time current-session),
        sessions-count: session-id,
        last-session-block: stacks-block-height,
        irony-score: (+ (get irony-score current-session) new-irony-score),
        favorite-app: app-name
      }
    )
    
    ;; Update app usage
    (map-set app-usage { user: user, app-name: app-name }
      {
        time-spent: (+ (get time-spent current-app-usage) duration),
        switch-count: (+ (get switch-count current-app-usage) switch-count),
        last-used-block: stacks-block-height
      }
    )
    
    ;; Store session history
    (map-set session-history { user: user, session-id: session-id }
      {
        app-name: app-name,
        duration: duration,
        switches: switch-count,
        timestamp: stacks-block-height,
        irony-level: (get-irony-level switch-count)
      }
    )
    
    ;; Update global stats
    (var-set total-switches (+ (var-get total-switches) switch-count))
    (var-set total-wasted-seconds (+ (var-get total-wasted-seconds) duration))
    (var-set global-irony-score (+ (var-get global-irony-score) new-irony-score))
    
    ;; Update app statistics
    (update-app-stats app-name duration switch-count)
    
    (ok true)
  )
)

(define-public (record-productive-time (productive-seconds uint))
  (let
    (
      (user tx-sender)
      (current-session (default-to
        {
          total-app-switches: u0,
          total-time-in-apps: u0,
          total-productive-time: u0,
          sessions-count: u0,
          last-session-block: u0,
          irony-score: u0,
          favorite-app: ""
        }
        (map-get? user-sessions user)
      ))
    )
    (asserts! (> productive-seconds u0) err-invalid-time)
    
    (map-set user-sessions user
      (merge current-session
        { total-productive-time: (+ (get total-productive-time current-session) productive-seconds) }
      )
    )
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-sessions user))
)

(define-read-only (get-app-usage (user principal) (app-name (string-ascii 50)))
  (ok (map-get? app-usage { user: user, app-name: app-name }))
)

(define-read-only (get-session-details (user principal) (session-id uint))
  (ok (map-get? session-history { user: user, session-id: session-id }))
)

(define-read-only (get-productivity-ratio (user principal))
  (let
    (
      (session (map-get? user-sessions user))
    )
    (match session
      user-data
        (let
          (
            (productive (get total-productive-time user-data))
            (wasted (get total-time-in-apps user-data))
            (total (+ productive wasted))
          )
          (ok (if (> total u0)
            (/ (* productive u100) total)
            u0
          ))
        )
      (ok u0)
    )
  )
)

(define-read-only (get-global-stats)
  (ok {
    total-users: (var-get total-users),
    total-switches: (var-get total-switches),
    total-wasted-seconds: (var-get total-wasted-seconds),
    global-irony-score: (var-get global-irony-score)
  })
)

(define-read-only (get-app-stats (app-name (string-ascii 50)))
  (ok (map-get? app-stats app-name))
)

(define-read-only (calculate-user-irony-level (user principal))
  (let
    (
      (session (map-get? user-sessions user))
    )
    (match session
      user-data
        (ok (get-irony-level (get total-app-switches user-data)))
      (ok "none")
    )
  )
)

