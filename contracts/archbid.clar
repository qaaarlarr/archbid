;; ArchBid - Blockchain Architecture Bidding System
;; A decentralized platform for fair contractor selection in architecture projects

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-status (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-already-awarded (err u104))
(define-constant err-project-not-open (err u105))
(define-constant err-bid-not-found (err u106))
(define-constant err-invalid-amount (err u107))
(define-constant err-self-bid (err u108))
(define-constant err-already-completed (err u109))
(define-constant err-invalid-params (err u110))

;; Project Status Constants
(define-constant status-open u1)
(define-constant status-evaluation u2)
(define-constant status-awarded u3)
(define-constant status-completed u4)
(define-constant status-cancelled u5)

;; Bid Status Constants
(define-constant bid-status-pending u1)
(define-constant bid-status-accepted u2)
(define-constant bid-status-rejected u3)

;; Data Variables
(define-data-var project-counter uint u0)
(define-data-var bid-counter uint u0)

;; Data Maps
(define-map projects
  { project-id: uint }
  {
    owner: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    budget: uint,
    timeline: uint,
    status: uint,
    created-at: uint,
    awarded-to: (optional principal),
    awarded-bid-id: (optional uint)
  }
)

(define-map bids
  { bid-id: uint }
  {
    project-id: uint,
    contractor: principal,
    amount: uint,
    proposal: (string-ascii 500),
    estimated-days: uint,
    submitted-at: uint,
    status: uint
  }
)

(define-map project-bids
  { project-id: uint, bid-id: uint }
  { active: bool }
)

(define-map owner-projects
  { owner: principal, project-id: uint }
  { exists: bool }
)

(define-map contractor-bids
  { contractor: principal, bid-id: uint }
  { exists: bool }
)

;; Private Functions

(define-private (is-project-owner (project-id uint) (caller principal))
  (match (map-get? projects { project-id: project-id })
    project (is-eq (get owner project) caller)
    false
  )
)

(define-private (is-valid-status (status uint))
  (or
    (is-eq status status-open)
    (or
      (is-eq status status-evaluation)
      (or
        (is-eq status status-awarded)
        (or
          (is-eq status status-completed)
          (is-eq status status-cancelled)
        )
      )
    )
  )
)

(define-private (can-accept-bids (status uint))
  (or (is-eq status status-open) (is-eq status status-evaluation))
)

(define-private (increment-project-counter)
  (let ((current (var-get project-counter)))
    (var-set project-counter (+ current u1))
    current
  )
)

(define-private (increment-bid-counter)
  (let ((current (var-get bid-counter)))
    (var-set bid-counter (+ current u1))
    current
  )
)

;; Public Functions - Project Management

(define-public (create-project (title (string-ascii 100)) (description (string-ascii 500)) (budget uint) (timeline uint))
  (let
    (
      (project-id (+ (var-get project-counter) u1))
      (caller tx-sender)
    )
    (asserts! (> budget u0) err-invalid-amount)
    (asserts! (> timeline u0) err-invalid-params)
    (asserts! (> (len title) u0) err-invalid-params)
    (map-set projects
      { project-id: project-id }
      {
        owner: caller,
        title: title,
        description: description,
        budget: budget,
        timeline: timeline,
        status: status-open,
        created-at: stacks-block-height,
        awarded-to: none,
        awarded-bid-id: none
      }
    )
    (map-set owner-projects
      { owner: caller, project-id: project-id }
      { exists: true }
    )
    (var-set project-counter project-id)
    (ok project-id)
  )
)

(define-public (update-project-status (project-id uint) (new-status uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (caller tx-sender)
    )
    (asserts! (is-project-owner project-id caller) err-unauthorized)
    (asserts! (is-valid-status new-status) err-invalid-status)
    (asserts! (not (is-eq (get status project) status-completed)) err-already-completed)
    (map-set projects
      { project-id: project-id }
      (merge project { status: new-status })
    )
    (ok true)
  )
)

(define-public (cancel-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (caller tx-sender)
    )
    (asserts! (is-project-owner project-id caller) err-unauthorized)
    (asserts! (not (is-eq (get status project) status-awarded)) err-already-awarded)
    (asserts! (not (is-eq (get status project) status-completed)) err-already-completed)
    (map-set projects
      { project-id: project-id }
      (merge project { status: status-cancelled })
    )
    (ok true)
  )
)

;; Public Functions - Bidding

(define-public (submit-bid (project-id uint) (amount uint) (proposal (string-ascii 500)) (estimated-days uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (bid-id (+ (var-get bid-counter) u1))
      (caller tx-sender)
    )
    (asserts! (not (is-eq caller (get owner project))) err-self-bid)
    (asserts! (can-accept-bids (get status project)) err-project-not-open)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (> estimated-days u0) err-invalid-params)
    (asserts! (> (len proposal) u0) err-invalid-params)
    (map-set bids
      { bid-id: bid-id }
      {
        project-id: project-id,
        contractor: caller,
        amount: amount,
        proposal: proposal,
        estimated-days: estimated-days,
        submitted-at: stacks-block-height,
        status: bid-status-pending
      }
    )
    (map-set project-bids
      { project-id: project-id, bid-id: bid-id }
      { active: true }
    )
    (map-set contractor-bids
      { contractor: caller, bid-id: bid-id }
      { exists: true }
    )
    (var-set bid-counter bid-id)
    (ok bid-id)
  )
)

(define-public (award-bid (project-id uint) (bid-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (bid (unwrap! (map-get? bids { bid-id: bid-id }) err-bid-not-found))
      (caller tx-sender)
    )
    (asserts! (is-project-owner project-id caller) err-unauthorized)
    (asserts! (is-eq (get project-id bid) project-id) err-bid-not-found)
    (asserts! (can-accept-bids (get status project)) err-invalid-status)
    (asserts! (is-none (get awarded-to project)) err-already-awarded)
    (map-set projects
      { project-id: project-id }
      (merge project
        {
          status: status-awarded,
          awarded-to: (some (get contractor bid)),
          awarded-bid-id: (some bid-id)
        }
      )
    )
    (map-set bids
      { bid-id: bid-id }
      (merge bid { status: bid-status-accepted })
    )
    (ok true)
  )
)

(define-public (complete-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (caller tx-sender)
    )
    (asserts! (is-project-owner project-id caller) err-unauthorized)
    (asserts! (is-eq (get status project) status-awarded) err-invalid-status)
    (map-set projects
      { project-id: project-id }
      (merge project { status: status-completed })
    )
    (ok true)
  )
)

(define-public (reject-bid (project-id uint) (bid-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (bid (unwrap! (map-get? bids { bid-id: bid-id }) err-bid-not-found))
      (caller tx-sender)
    )
    (asserts! (is-project-owner project-id caller) err-unauthorized)
    (asserts! (is-eq (get project-id bid) project-id) err-bid-not-found)
    (asserts! (is-eq (get status bid) bid-status-pending) err-invalid-status)
    (map-set bids
      { bid-id: bid-id }
      (merge bid { status: bid-status-rejected })
    )
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-project (project-id uint))
  (ok (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
)

(define-read-only (get-bid (bid-id uint))
  (ok (unwrap! (map-get? bids { bid-id: bid-id }) err-not-found))
)

(define-read-only (get-project-count)
  (ok (var-get project-counter))
)

(define-read-only (get-bid-count)
  (ok (var-get bid-counter))
)

(define-read-only (is-bid-for-project (project-id uint) (bid-id uint))
  (ok (default-to false (get active (map-get? project-bids { project-id: project-id, bid-id: bid-id }))))
)

(define-read-only (has-owner-project (owner principal) (project-id uint))
  (ok (default-to false (get exists (map-get? owner-projects { owner: owner, project-id: project-id }))))
)

(define-read-only (has-contractor-bid (contractor principal) (bid-id uint))
  (ok (default-to false (get exists (map-get? contractor-bids { contractor: contractor, bid-id: bid-id }))))
)

(define-read-only (get-project-status (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project (ok (get status project))
    err-not-found
  )
)

(define-read-only (get-bid-status (bid-id uint))
  (match (map-get? bids { bid-id: bid-id })
    bid (ok (get status bid))
    err-not-found
  )
)

(define-read-only (get-project-owner (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project (ok (get owner project))
    err-not-found
  )
)

(define-read-only (get-awarded-contractor (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project (ok (get awarded-to project))
    err-not-found
  )
)

(define-read-only (get-project-budget (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project (ok (get budget project))
    err-not-found
  )
)

(define-read-only (get-bid-amount (bid-id uint))
  (match (map-get? bids { bid-id: bid-id })
    bid (ok (get amount bid))
    err-not-found
  )
)

(define-read-only (get-bid-contractor (bid-id uint))
  (match (map-get? bids { bid-id: bid-id })
    bid (ok (get contractor bid))
    err-not-found
  )
)

(define-read-only (is-project-complete (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project (ok (is-eq (get status project) status-completed))
    err-not-found
  )
)

;; title: archbid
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

