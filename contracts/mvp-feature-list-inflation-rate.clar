;; MVP Feature List Inflation Rate Contract
;; Tracks how "minimum" viable products grow before the first line of code

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-project-not-found (err u101))
(define-constant err-project-exists (err u102))
(define-constant err-feature-not-found (err u103))
(define-constant err-feature-exists (err u104))
(define-constant err-invalid-input (err u105))
(define-constant err-unauthorized (err u106))
(define-constant err-no-features (err u107))

;; Data Variables
(define-data-var project-counter uint u0)

;; Data Maps
(define-map projects
  { project-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    initial-feature-count: uint,
    current-feature-count: uint,
    created-at: uint,
    last-updated: uint
  }
)

(define-map features
  { project-id: uint, feature-id: uint }
  {
    name: (string-ascii 200),
    description: (string-ascii 500),
    priority: (string-ascii 20),
    added-at: uint,
    is-original: bool
  }
)

(define-map project-features-counter
  { project-id: uint }
  { count: uint }
)

(define-map user-projects
  { owner: principal, index: uint }
  { project-id: uint }
)

(define-map user-project-count
  { owner: principal }
  { count: uint }
)

;; Private Functions
(define-private (calculate-inflation-rate (initial uint) (current uint))
  (if (is-eq initial u0)
    u0
    (/ (* (- current initial) u100) initial)
  )
)

(define-private (is-project-owner (project-id uint) (caller principal))
  (match (map-get? projects { project-id: project-id })
    project (is-eq (get owner project) caller)
    false
  )
)

(define-private (increment-project-counter)
  (let ((current (var-get project-counter)))
    (var-set project-counter (+ current u1))
    current
  )
)

(define-private (get-user-project-count-internal (owner principal))
  (default-to 
    u0
    (get count (map-get? user-project-count { owner: owner }))
  )
)

(define-private (get-project-feature-count-internal (project-id uint))
  (default-to 
    u0
    (get count (map-get? project-features-counter { project-id: project-id }))
  )
)

;; Public Functions

;; Register a new project
(define-public (register-project (name (string-ascii 100)) (description (string-ascii 500)))
  (let
    (
      (project-id (increment-project-counter))
      (caller tx-sender)
      (user-count (get-user-project-count-internal caller))
    )
    (if (> (len name) u0)
      (begin
        (map-set projects
          { project-id: project-id }
          {
            owner: caller,
            name: name,
            initial-feature-count: u0,
            current-feature-count: u0,
            created-at: stacks-block-height,
            last-updated: stacks-block-height
          }
        )
        (map-set project-features-counter
          { project-id: project-id }
          { count: u0 }
        )
        (map-set user-projects
          { owner: caller, index: user-count }
          { project-id: project-id }
        )
        (map-set user-project-count
          { owner: caller }
          { count: (+ user-count u1) }
        )
        (ok project-id)
      )
      err-invalid-input
    )
  )
)

;; Add a feature to a project
(define-public (add-feature 
  (project-id uint) 
  (name (string-ascii 200)) 
  (description (string-ascii 500))
  (priority (string-ascii 20))
  (is-original bool)
)
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
      (feature-count (get-project-feature-count-internal project-id))
    )
    (if (and 
          (is-project-owner project-id tx-sender)
          (> (len name) u0)
        )
      (begin
        (map-set features
          { project-id: project-id, feature-id: feature-count }
          {
            name: name,
            description: description,
            priority: priority,
            added-at: stacks-block-height,
            is-original: is-original
          }
        )
        (map-set project-features-counter
          { project-id: project-id }
          { count: (+ feature-count u1) }
        )
        (map-set projects
          { project-id: project-id }
          (merge project {
            current-feature-count: (+ (get current-feature-count project) u1),
            initial-feature-count: (if is-original 
              (+ (get initial-feature-count project) u1)
              (get initial-feature-count project)
            ),
            last-updated: stacks-block-height
          })
        )
        (ok feature-count)
      )
      err-unauthorized
    )
  )
)

;; Remove a feature from a project
(define-public (remove-feature (project-id uint) (feature-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
      (feature (unwrap! (map-get? features { project-id: project-id, feature-id: feature-id }) err-feature-not-found))
    )
    (if (is-project-owner project-id tx-sender)
      (begin
        (map-delete features { project-id: project-id, feature-id: feature-id })
        (map-set projects
          { project-id: project-id }
          (merge project {
            current-feature-count: (- (get current-feature-count project) u1),
            initial-feature-count: (if (get is-original feature)
              (- (get initial-feature-count project) u1)
              (get initial-feature-count project)
            ),
            last-updated: stacks-block-height
          })
        )
        (ok true)
      )
      err-unauthorized
    )
  )
)

;; Calculate inflation rate for a project
(define-read-only (calculate-inflation (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    (ok {
      inflation-rate: (calculate-inflation-rate 
        (get initial-feature-count project)
        (get current-feature-count project)
      ),
      initial: (get initial-feature-count project),
      current: (get current-feature-count project)
    })
  )
)

;; Get project details
(define-read-only (get-project (project-id uint))
  (ok (map-get? projects { project-id: project-id }))
)

;; Get feature details
(define-read-only (get-feature (project-id uint) (feature-id uint))
  (ok (map-get? features { project-id: project-id, feature-id: feature-id }))
)

;; Get project statistics
(define-read-only (get-project-stats (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
      (feature-count (get-project-feature-count-internal project-id))
    )
    (ok {
      owner: (get owner project),
      name: (get name project),
      total-features: feature-count,
      initial-features: (get initial-feature-count project),
      current-features: (get current-feature-count project),
      inflation-rate: (calculate-inflation-rate 
        (get initial-feature-count project)
        (get current-feature-count project)
      ),
      created-at: (get created-at project),
      last-updated: (get last-updated project)
    })
  )
)

;; Get user's projects
(define-read-only (get-user-projects (owner principal))
  (ok (get-user-project-count-internal owner))
)

;; Get specific user project
(define-read-only (get-user-project-by-index (owner principal) (index uint))
  (ok (map-get? user-projects { owner: owner, index: index }))
)

;; Get total project count
(define-read-only (get-total-projects)
  (ok (var-get project-counter))
)

;; title: mvp-feature-list-inflation-rate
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

