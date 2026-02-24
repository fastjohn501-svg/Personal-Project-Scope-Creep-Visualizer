;; Technology Stack Overengineering Index Contract
;; Tracks technology choices and calculates overengineering scores

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-stack-not-found (err u201))
(define-constant err-stack-exists (err u202))
(define-constant err-tech-not-found (err u203))
(define-constant err-tech-exists (err u204))
(define-constant err-invalid-input (err u205))
(define-constant err-unauthorized (err u206))

;; Buzzword multiplier
(define-constant buzzword-weight u2)
(define-constant tech-weight u1)

;; Data Variables
(define-data-var stack-counter uint u0)

;; Data Maps
(define-map stacks
  { stack-id: uint }
  {
    owner: principal,
    project-name: (string-ascii 100),
    total-technologies: uint,
    buzzword-count: uint,
    essential-count: uint,
    overengineering-score: uint,
    created-at: uint,
    last-updated: uint
  }
)

(define-map technologies
  { stack-id: uint, tech-id: uint }
  {
    name: (string-ascii 100),
    category: (string-ascii 50),
    is-buzzword: bool,
    is-essential: bool,
    justification: (string-ascii 300),
    added-at: uint
  }
)

(define-map stack-tech-counter
  { stack-id: uint }
  { count: uint }
)

(define-map user-stacks
  { owner: principal, index: uint }
  { stack-id: uint }
)

(define-map user-stack-count
  { owner: principal }
  { count: uint }
)

;; List of known buzzwords
(define-map buzzword-list
  { name: (string-ascii 100) }
  { is-buzzword: bool }
)

;; Private Functions
(define-private (calculate-overengineering-score 
  (buzzword-count uint) 
  (total-tech uint) 
  (essential-count uint)
)
  (let
    (
      (buzzword-score (* buzzword-count buzzword-weight))
      (tech-score (* total-tech tech-weight))
      (essential-penalty (/ essential-count u2))
    )
    (if (>= (+ buzzword-score tech-score) essential-penalty)
      (- (+ buzzword-score tech-score) essential-penalty)
      u0
    )
  )
)

(define-private (is-stack-owner (stack-id uint) (caller principal))
  (match (map-get? stacks { stack-id: stack-id })
    stack (is-eq (get owner stack) caller)
    false
  )
)

(define-private (increment-stack-counter)
  (let ((current (var-get stack-counter)))
    (var-set stack-counter (+ current u1))
    current
  )
)

(define-private (get-user-stack-count-internal (owner principal))
  (default-to 
    u0
    (get count (map-get? user-stack-count { owner: owner }))
  )
)

(define-private (get-stack-tech-count-internal (stack-id uint))
  (default-to 
    u0
    (get count (map-get? stack-tech-counter { stack-id: stack-id }))
  )
)

(define-private (check-if-buzzword (name (string-ascii 100)))
  (default-to
    false
    (get is-buzzword (map-get? buzzword-list { name: name }))
  )
)

;; Initialize buzzwords
(define-private (init-buzzwords)
  (begin
    (map-set buzzword-list { name: "GraphQL" } { is-buzzword: true })
    (map-set buzzword-list { name: "Redis" } { is-buzzword: true })
    (map-set buzzword-list { name: "Kafka" } { is-buzzword: true })
    (map-set buzzword-list { name: "Kubernetes" } { is-buzzword: true })
    (map-set buzzword-list { name: "Docker" } { is-buzzword: true })
    (map-set buzzword-list { name: "Microservices" } { is-buzzword: true })
    (map-set buzzword-list { name: "Blockchain" } { is-buzzword: true })
    (map-set buzzword-list { name: "AI" } { is-buzzword: true })
    (map-set buzzword-list { name: "ML" } { is-buzzword: true })
    (map-set buzzword-list { name: "EdgeComputing" } { is-buzzword: true })
    (map-set buzzword-list { name: "Serverless" } { is-buzzword: true })
    (map-set buzzword-list { name: "WebAssembly" } { is-buzzword: true })
    (map-set buzzword-list { name: "Elasticsearch" } { is-buzzword: true })
    (map-set buzzword-list { name: "MongoDB" } { is-buzzword: true })
    (map-set buzzword-list { name: "WebRTC" } { is-buzzword: true })
    true
  )
)

;; Public Functions

;; Register a new technology stack
(define-public (register-stack (project-name (string-ascii 100)))
  (let
    (
      (stack-id (increment-stack-counter))
      (caller tx-sender)
      (user-count (get-user-stack-count-internal caller))
    )
    (if (> (len project-name) u0)
      (begin
        (map-set stacks
          { stack-id: stack-id }
          {
            owner: caller,
            project-name: project-name,
            total-technologies: u0,
            buzzword-count: u0,
            essential-count: u0,
            overengineering-score: u0,
            created-at: stacks-block-height,
            last-updated: stacks-block-height
          }
        )
        (map-set stack-tech-counter
          { stack-id: stack-id }
          { count: u0 }
        )
        (map-set user-stacks
          { owner: caller, index: user-count }
          { stack-id: stack-id }
        )
        (map-set user-stack-count
          { owner: caller }
          { count: (+ user-count u1) }
        )
        (ok stack-id)
      )
      err-invalid-input
    )
  )
)

;; Add a technology to the stack
(define-public (add-technology
  (stack-id uint)
  (name (string-ascii 100))
  (category (string-ascii 50))
  (is-essential bool)
  (justification (string-ascii 300))
)
  (let
    (
      (stack (unwrap! (map-get? stacks { stack-id: stack-id }) err-stack-not-found))
      (tech-count (get-stack-tech-count-internal stack-id))
      (is-buzz (check-if-buzzword name))
    )
    (if (and
          (is-stack-owner stack-id tx-sender)
          (> (len name) u0)
        )
      (let
        (
          (new-total (+ (get total-technologies stack) u1))
          (new-buzzword (if is-buzz (+ (get buzzword-count stack) u1) (get buzzword-count stack)))
          (new-essential (if is-essential (+ (get essential-count stack) u1) (get essential-count stack)))
        )
        (begin
          (map-set technologies
            { stack-id: stack-id, tech-id: tech-count }
            {
              name: name,
              category: category,
              is-buzzword: is-buzz,
              is-essential: is-essential,
              justification: justification,
              added-at: stacks-block-height
            }
          )
          (map-set stack-tech-counter
            { stack-id: stack-id }
            { count: (+ tech-count u1) }
          )
          (map-set stacks
            { stack-id: stack-id }
            (merge stack {
              total-technologies: new-total,
              buzzword-count: new-buzzword,
              essential-count: new-essential,
              overengineering-score: (calculate-overengineering-score new-buzzword new-total new-essential),
              last-updated: stacks-block-height
            })
          )
          (ok tech-count)
        )
      )
      err-unauthorized
    )
  )
)

;; Remove a technology from the stack
(define-public (remove-technology (stack-id uint) (tech-id uint))
  (let
    (
      (stack (unwrap! (map-get? stacks { stack-id: stack-id }) err-stack-not-found))
      (tech (unwrap! (map-get? technologies { stack-id: stack-id, tech-id: tech-id }) err-tech-not-found))
    )
    (if (is-stack-owner stack-id tx-sender)
      (let
        (
          (new-total (- (get total-technologies stack) u1))
          (new-buzzword (if (get is-buzzword tech) (- (get buzzword-count stack) u1) (get buzzword-count stack)))
          (new-essential (if (get is-essential tech) (- (get essential-count stack) u1) (get essential-count stack)))
        )
        (begin
          (map-delete technologies { stack-id: stack-id, tech-id: tech-id })
          (map-set stacks
            { stack-id: stack-id }
            (merge stack {
              total-technologies: new-total,
              buzzword-count: new-buzzword,
              essential-count: new-essential,
              overengineering-score: (calculate-overengineering-score new-buzzword new-total new-essential),
              last-updated: stacks-block-height
            })
          )
          (ok true)
        )
      )
      err-unauthorized
    )
  )
)

;; Add a custom buzzword
(define-public (add-buzzword (name (string-ascii 100)))
  (if (is-eq tx-sender contract-owner)
    (begin
      (map-set buzzword-list { name: name } { is-buzzword: true })
      (ok true)
    )
    err-owner-only
  )
)

;; Get stack details
(define-read-only (get-stack (stack-id uint))
  (ok (map-get? stacks { stack-id: stack-id }))
)

;; Get technology details
(define-read-only (get-technology (stack-id uint) (tech-id uint))
  (ok (map-get? technologies { stack-id: stack-id, tech-id: tech-id }))
)

;; Check if a technology name is a buzzword
(define-read-only (is-buzzword (name (string-ascii 100)))
  (ok (check-if-buzzword name))
)

;; Get stack statistics
(define-read-only (get-stack-stats (stack-id uint))
  (let
    (
      (stack (unwrap! (map-get? stacks { stack-id: stack-id }) err-stack-not-found))
      (tech-count (get-stack-tech-count-internal stack-id))
    )
    (ok {
      owner: (get owner stack),
      project-name: (get project-name stack),
      total-technologies: (get total-technologies stack),
      buzzword-count: (get buzzword-count stack),
      essential-count: (get essential-count stack),
      overengineering-score: (get overengineering-score stack),
      created-at: (get created-at stack),
      last-updated: (get last-updated stack)
    })
  )
)

;; Calculate overengineering score
(define-read-only (calculate-score (stack-id uint))
  (let
    (
      (stack (unwrap! (map-get? stacks { stack-id: stack-id }) err-stack-not-found))
    )
    (ok {
      score: (calculate-overengineering-score
        (get buzzword-count stack)
        (get total-technologies stack)
        (get essential-count stack)
      ),
      buzzwords: (get buzzword-count stack),
      total: (get total-technologies stack),
      essential: (get essential-count stack)
    })
  )
)

;; Get user's stacks
(define-read-only (get-user-stacks (owner principal))
  (ok (get-user-stack-count-internal owner))
)

;; Get specific user stack
(define-read-only (get-user-stack-by-index (owner principal) (index uint))
  (ok (map-get? user-stacks { owner: owner, index: index }))
)

;; Get total stack count
(define-read-only (get-total-stacks)
  (ok (var-get stack-counter))
)

;; Initialize contract
(init-buzzwords)

;; title: technology-stack-overengineering-index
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

