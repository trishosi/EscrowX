;; Define the contract
(define-constant smart-contract-admin tx-sender)

;; Data structures
(define-data-var project-counter uint u0)

(define-map project-registry
 uint ;; project-id
 {
   client: principal,
   contractor: (optional principal),
   name: (string-utf8 100),
   specification: (string-utf8 500),
   payment: uint,
   milestone-total: uint,
   finished-milestones: uint,
   is-finished: bool
 }
)

(define-map milestone-registry
 { project-id: uint, milestone-id: uint }
 {
   specification: (string-utf8 200),
   is-verified: bool,
   is-compensated: bool
 }
)

;; Errors
(define-constant error-permission-denied (err u100))
(define-constant error-project-missing (err u101))
(define-constant error-milestone-missing (err u102))
(define-constant error-invalid-contractor (err u103))
(define-constant error-milestone-already-verified (err u104))
(define-constant error-milestone-already-compensated (err u105))
(define-constant error-project-already-finished (err u106))

;; Create a new project
(define-public (create-project (name (string-utf8 100)) (specification (string-utf8 500)) (payment uint) (total-milestones uint))
 (let ((new-project-id (+ (var-get project-counter) u1)))
   (asserts! (is-eq tx-sender smart-contract-admin) error-permission-denied)
   (map-set project-registry new-project-id
     {
       client: tx-sender,
       contractor: none,
       name: name,
       specification: specification,
       payment: payment,
       milestone-total: total-milestones,
       finished-milestones: u0,
       is-finished: false
     }
   )
   (var-set project-counter new-project-id)
   (ok new-project-id)
 )
)

;; Assign a freelancer to a project
(define-public (assign-freelancer (pid uint) (contractor principal))
 (let ((project (map-get? project-registry pid)))
   (asserts! (is-some project) error-project-missing)
   (asserts! (is-eq (get client (unwrap-panic project)) tx-sender) error-permission-denied)
   (map-set project-registry pid
     (merge (unwrap-panic project)
       {
         contractor: (some contractor)
       }
     )
   )
   (ok true)
 )
)

;; Submit a milestone
(define-public (submit-milestone (pid uint) (milestone-id uint) (specification (string-utf8 200)))
 (let ((project (map-get? project-registry pid)))
   (asserts! (is-some project) error-project-missing)
   (asserts! (is-eq (get contractor (unwrap-panic project)) (some tx-sender)) error-invalid-contractor)
   (map-set milestone-registry { project-id: pid, milestone-id: milestone-id }
     {
       specification: specification,
       is-verified: false,
       is-compensated: false
     }
   )
   (ok true)
 )
)

;; Approve a milestone
(define-public (approve-milestone (pid uint) (milestone-id uint))
 (let ((project (map-get? project-registry pid))
       (milestone (map-get? milestone-registry { project-id: pid, milestone-id: milestone-id })))
   (asserts! (is-some project) error-project-missing)
   (asserts! (is-some milestone) error-milestone-missing)
   (asserts! (is-eq (get client (unwrap-panic project)) tx-sender) error-permission-denied)
   (asserts! (not (get is-verified (unwrap-panic milestone))) error-milestone-already-verified)
   (map-set milestone-registry { project-id: pid, milestone-id: milestone-id }
     (merge (unwrap-panic milestone)
       {
         is-verified: true
       }
     )
   )
   (map-set project-registry pid
     (merge (unwrap-panic project)
       {
         finished-milestones: (+ (get finished-milestones (unwrap-panic project)) u1)
       }
     )
   )
   (ok true)
 )
)

;; Release payment for a milestone
(define-public (release-payment (pid uint) (milestone-id uint))
 (let ((project (map-get? project-registry pid))
       (milestone (map-get? milestone-registry { project-id: pid, milestone-id: milestone-id })))
   (asserts! (is-some project) error-project-missing)
   (asserts! (is-some milestone) error-milestone-missing)
   (asserts! (is-eq (get client (unwrap-panic project)) tx-sender) error-permission-denied)
   (asserts! (get is-verified (unwrap-panic milestone)) error-milestone-missing)
   (asserts! (not (get is-compensated (unwrap-panic milestone))) error-milestone-already-compensated)
   (map-set milestone-registry { project-id: pid, milestone-id: milestone-id }
     (merge (unwrap-panic milestone)
       {
         is-compensated: true
       }
     )
   )
   (ok true)
 )
)

;; Mark project as completed
(define-public (complete-project (pid uint))
 (let ((project (map-get? project-registry pid)))
   (asserts! (is-some project) error-project-missing)
   (asserts! (is-eq (get client (unwrap-panic project)) tx-sender) error-permission-denied)
   (asserts! (not (get is-finished (unwrap-panic project))) error-project-already-finished)
   (asserts! (is-eq (get finished-milestones (unwrap-panic project)) (get milestone-total (unwrap-panic project))) error-permission-denied)
   (map-set project-registry pid
     (merge (unwrap-panic project)
       {
         is-finished: true
       }
     )
   )
   (ok true)
 )
)

;; Helper function to get project details
(define-read-only (get-project-details (pid uint))
 (map-get? project-registry pid)
)

;; Helper function to get milestone details
(define-read-only (get-milestone-details (pid uint) (milestone-id uint))
 (map-get? milestone-registry { project-id: pid, milestone-id: milestone-id })
)