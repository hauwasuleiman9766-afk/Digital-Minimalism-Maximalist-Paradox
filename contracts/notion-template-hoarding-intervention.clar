;; title: notion-template-hoarding-intervention
;; version: 1.0.0
;; summary: Intervention system for template hoarding behavior
;; description: Alerts you when your 'productivity templates' folder exceeds your actual completed projects

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-template (err u201))
(define-constant err-invalid-project (err u202))
(define-constant err-user-not-found (err u203))
(define-constant err-invalid-category (err u204))
(define-constant err-already-exists (err u205))

;; Hoarding thresholds
(define-constant warning-ratio u200)  ;; 2:1 template to project ratio
(define-constant danger-ratio u500)   ;; 5:1 ratio
(define-constant critical-ratio u1000) ;; 10:1 ratio

;; Intervention levels
(define-constant intervention-none u0)
(define-constant intervention-gentle u1)
(define-constant intervention-firm u2)
(define-constant intervention-aggressive u3)
(define-constant intervention-crisis u4)

;; Data Variables
(define-data-var total-templates uint u0)
(define-data-var total-projects uint u0)
(define-data-var total-interventions uint u0)
(define-data-var community-avg-ratio uint u0)

;; Data Maps

;; User template and project tracking
(define-map user-stats
  principal
  {
    total-templates: uint,
    total-projects: uint,
    templates-this-month: uint,
    projects-this-month: uint,
    last-template-block: uint,
    last-project-block: uint,
    intervention-level: uint,
    total-interventions-received: uint
  }
)

;; Individual template records
(define-map templates
  { user: principal, template-id: uint }
  {
    name: (string-ascii 100),
    category: (string-ascii 50),
    acquired-block: uint,
    times-used: uint,
    is-duplicate: bool
  }
)

;; Project completion records
(define-map projects
  { user: principal, project-id: uint }
  {
    name: (string-ascii 100),
    completed-block: uint,
    used-template: bool,
    template-id: uint
  }
)

;; Category statistics
(define-map category-stats
  (string-ascii 50)
  {
    template-count: uint,
    user-count: uint,
    avg-usage: uint
  }
)

;; Intervention history
(define-map intervention-log
  { user: principal, intervention-id: uint }
  {
    intervention-level: uint,
    template-count: uint,
    project-count: uint,
    ratio: uint,
    timestamp: uint,
    message: (string-ascii 200)
  }
)

;; Alert settings per user
(define-map alert-settings
  principal
  {
    enabled: bool,
    threshold: uint,
    last-alert-block: uint
  }
)

;; Private Functions

(define-private (calculate-hoarding-ratio (template-count uint) (project-count uint))
  (if (is-eq project-count u0)
    (if (> template-count u0) u999999 u0)
    (/ (* template-count u100) project-count)
  )
)

(define-private (determine-intervention-level (ratio uint))
  (if (>= ratio critical-ratio)
    intervention-crisis
    (if (>= ratio danger-ratio)
      intervention-aggressive
      (if (>= ratio warning-ratio)
        intervention-firm
        (if (> ratio u100)
          intervention-gentle
          intervention-none
        )
      )
    )
  )
)

(define-private (get-intervention-message (level uint) (ratio uint))
  (if (is-eq level intervention-crisis)
    "CRITICAL: Template collection exceeds projects by 10x. Intervention required!"
    (if (is-eq level intervention-aggressive)
      "DANGER: You have 5x more templates than completed projects. Time to act!"
      (if (is-eq level intervention-firm)
        "WARNING: Template-to-project ratio is 2:1. Consider completing projects."
        (if (is-eq level intervention-gentle)
          "NOTICE: You're collecting more templates than finishing projects."
          "All clear: Healthy template usage detected."
        )
      )
    )
  )
)

(define-private (update-category-stats (category (string-ascii 50)))
  (let
    (
      (current-stats (default-to
        { template-count: u0, user-count: u0, avg-usage: u0 }
        (map-get? category-stats category)
      ))
    )
    (map-set category-stats category
      {
        template-count: (+ (get template-count current-stats) u1),
        user-count: (get user-count current-stats),
        avg-usage: (get avg-usage current-stats)
      }
    )
  )
)

;; Public Functions

(define-public (add-template (template-name (string-ascii 100)) (category (string-ascii 50)))
  (let
    (
      (user tx-sender)
      (current-stats (default-to
        {
          total-templates: u0,
          total-projects: u0,
          templates-this-month: u0,
          projects-this-month: u0,
          last-template-block: u0,
          last-project-block: u0,
          intervention-level: u0,
          total-interventions-received: u0
        }
        (map-get? user-stats user)
      ))
      (template-id (+ (get total-templates current-stats) u1))
      (new-template-count (+ (get total-templates current-stats) u1))
      (project-count (get total-projects current-stats))
      (new-ratio (calculate-hoarding-ratio new-template-count project-count))
      (new-intervention-level (determine-intervention-level new-ratio))
    )
    (asserts! (> (len template-name) u0) err-invalid-template)
    (asserts! (> (len category) u0) err-invalid-category)
    
    ;; Store template
    (map-set templates { user: user, template-id: template-id }
      {
        name: template-name,
        category: category,
        acquired-block: stacks-block-height,
        times-used: u0,
        is-duplicate: false
      }
    )
    
    ;; Update user stats
    (map-set user-stats user
      {
        total-templates: new-template-count,
        total-projects: project-count,
        templates-this-month: (+ (get templates-this-month current-stats) u1),
        projects-this-month: (get projects-this-month current-stats),
        last-template-block: stacks-block-height,
        last-project-block: (get last-project-block current-stats),
        intervention-level: new-intervention-level,
        total-interventions-received: (get total-interventions-received current-stats)
      }
    )
    
    ;; Update global stats
    (var-set total-templates (+ (var-get total-templates) u1))
    
    ;; Update category stats
    (update-category-stats category)
    
    ;; Check if intervention needed
    (if (> new-intervention-level intervention-none)
      (begin
        (try! (trigger-intervention user new-intervention-level new-ratio))
        (ok { template-id: template-id, intervention-triggered: true, level: new-intervention-level })
      )
      (ok { template-id: template-id, intervention-triggered: false, level: u0 })
    )
  )
)

(define-public (complete-project (project-name (string-ascii 100)) (used-template bool) (template-id uint))
  (let
    (
      (user tx-sender)
      (current-stats (default-to
        {
          total-templates: u0,
          total-projects: u0,
          templates-this-month: u0,
          projects-this-month: u0,
          last-template-block: u0,
          last-project-block: u0,
          intervention-level: u0,
          total-interventions-received: u0
        }
        (map-get? user-stats user)
      ))
      (project-id (+ (get total-projects current-stats) u1))
      (new-project-count (+ (get total-projects current-stats) u1))
      (template-count (get total-templates current-stats))
      (new-ratio (calculate-hoarding-ratio template-count new-project-count))
      (new-intervention-level (determine-intervention-level new-ratio))
    )
    (asserts! (> (len project-name) u0) err-invalid-project)
    
    ;; Store project
    (map-set projects { user: user, project-id: project-id }
      {
        name: project-name,
        completed-block: stacks-block-height,
        used-template: used-template,
        template-id: template-id
      }
    )
    
    ;; Update user stats
    (map-set user-stats user
      {
        total-templates: template-count,
        total-projects: new-project-count,
        templates-this-month: (get templates-this-month current-stats),
        projects-this-month: (+ (get projects-this-month current-stats) u1),
        last-template-block: (get last-template-block current-stats),
        last-project-block: stacks-block-height,
        intervention-level: new-intervention-level,
        total-interventions-received: (get total-interventions-received current-stats)
      }
    )
    
    ;; Update global stats
    (var-set total-projects (+ (var-get total-projects) u1))
    
    (ok project-id)
  )
)

(define-public (trigger-intervention (user principal) (level uint) (ratio uint))
  (let
    (
      (current-stats (unwrap! (map-get? user-stats user) err-user-not-found))
      (intervention-id (+ (get total-interventions-received current-stats) u1))
      (message (get-intervention-message level ratio))
    )
    ;; Log intervention
    (map-set intervention-log { user: user, intervention-id: intervention-id }
      {
        intervention-level: level,
        template-count: (get total-templates current-stats),
        project-count: (get total-projects current-stats),
        ratio: ratio,
        timestamp: stacks-block-height,
        message: message
      }
    )
    
    ;; Update intervention counter
    (map-set user-stats user
      (merge current-stats
        { total-interventions-received: intervention-id }
      )
    )
    
    ;; Update global counter
    (var-set total-interventions (+ (var-get total-interventions) u1))
    
    (ok intervention-id)
  )
)

(define-public (update-alert-settings (enabled bool) (threshold uint))
  (let
    (
      (user tx-sender)
    )
    (map-set alert-settings user
      {
        enabled: enabled,
        threshold: threshold,
        last-alert-block: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-stats user))
)

(define-read-only (get-hoarding-ratio (user principal))
  (let
    (
      (stats (map-get? user-stats user))
    )
    (match stats
      user-data
        (ok (calculate-hoarding-ratio 
          (get total-templates user-data) 
          (get total-projects user-data)
        ))
      (ok u0)
    )
  )
)

(define-read-only (get-template-details (user principal) (template-id uint))
  (ok (map-get? templates { user: user, template-id: template-id }))
)

(define-read-only (get-project-details (user principal) (project-id uint))
  (ok (map-get? projects { user: user, project-id: project-id }))
)

(define-read-only (get-intervention-history (user principal) (intervention-id uint))
  (ok (map-get? intervention-log { user: user, intervention-id: intervention-id }))
)

(define-read-only (get-category-stats (category (string-ascii 50)))
  (ok (map-get? category-stats category))
)

(define-read-only (get-global-stats)
  (ok {
    total-templates: (var-get total-templates),
    total-projects: (var-get total-projects),
    total-interventions: (var-get total-interventions),
    community-avg-ratio: (var-get community-avg-ratio)
  })
)

(define-read-only (check-intervention-needed (user principal))
  (let
    (
      (stats (map-get? user-stats user))
    )
    (match stats
      user-data
        (let
          (
            (ratio (calculate-hoarding-ratio
              (get total-templates user-data)
              (get total-projects user-data)
            ))
            (level (determine-intervention-level ratio))
          )
          (ok {
            needed: (> level intervention-none),
            level: level,
            ratio: ratio,
            message: (get-intervention-message level ratio)
          })
        )
      (ok { needed: false, level: u0, ratio: u0, message: "No data available" })
    )
  )
)

(define-read-only (get-alert-settings (user principal))
  (ok (map-get? alert-settings user))
)

