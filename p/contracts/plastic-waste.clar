;; Plastic Waste Bounty System
;; A decentralized system to incentivize plastic waste collection

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-funds (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-already-claimed (err u105))
(define-constant err-not-verified (err u106))
(define-constant err-unauthorized (err u107))

;; Data Variables
(define-data-var bounty-per-kg uint u1000000) ;; 1 STX per kg (in microSTX)
(define-data-var total-collected uint u0)
(define-data-var submission-counter uint u0)
(define-data-var verifier-count uint u0)

;; Data Maps
(define-map submissions
  uint
  {
    collector: principal,
    weight: uint,
    location: (string-ascii 100),
    timestamp: uint,
    verified: bool,
    claimed: bool,
    verifier: (optional principal)
  }
)

(define-map collector-stats
  principal
  {
    total-weight: uint,
    total-earned: uint,
    submission-count: uint
  }
)

(define-map verifiers principal bool)

(define-map pending-verifications uint principal)

;; Read-only functions
(define-read-only (get-bounty-rate)
  (ok (var-get bounty-per-kg))
)

(define-read-only (get-total-collected)
  (ok (var-get total-collected))
)

(define-read-only (get-submission (submission-id uint))
  (ok (map-get? submissions submission-id))
)

(define-read-only (get-collector-stats (collector principal))
  (ok (map-get? collector-stats collector))
)

(define-read-only (is-verifier (user principal))
  (ok (default-to false (map-get? verifiers user)))
)

(define-read-only (calculate-reward (weight uint))
  (ok (* weight (var-get bounty-per-kg)))
)

(define-read-only (get-contract-balance)
  (ok (stx-get-balance (as-contract tx-sender)))
)

;; Public functions
(define-public (submit-collection (weight uint) (location (string-ascii 100)))
  (let
    (
      (submission-id (+ (var-get submission-counter) u1))
      (collector tx-sender)
    )
    (asserts! (> weight u0) err-invalid-amount)
    (map-set submissions submission-id
      {
        collector: collector,
        weight: weight,
        location: location,
        timestamp: block-height,
        verified: false,
        claimed: false,
        verifier: none
      }
    )
    (var-set submission-counter submission-id)
    (ok submission-id)
  )
)

(define-public (verify-submission (submission-id uint))
  (let
    (
      (submission (unwrap! (map-get? submissions submission-id) err-not-found))
      (verifier tx-sender)
    )
    (asserts! (default-to false (map-get? verifiers verifier)) err-unauthorized)
    (asserts! (not (get verified submission)) err-already-claimed)
    (map-set submissions submission-id
      (merge submission {
        verified: true,
        verifier: (some verifier)
      })
    )
    (ok true)
  )
)

(define-public (claim-reward (submission-id uint))
  (let
    (
      (submission (unwrap! (map-get? submissions submission-id) err-not-found))
      (collector (get collector submission))
      (weight (get weight submission))
      (reward (* weight (var-get bounty-per-kg)))
      (current-stats (default-to
        {total-weight: u0, total-earned: u0, submission-count: u0}
        (map-get? collector-stats collector)
      ))
    )
    (asserts! (is-eq tx-sender collector) err-unauthorized)
    (asserts! (get verified submission) err-not-verified)
    (asserts! (not (get claimed submission)) err-already-claimed)
    (try! (as-contract (stx-transfer? reward tx-sender collector)))
    (map-set submissions submission-id (merge submission {claimed: true}))
    (map-set collector-stats collector
      {
        total-weight: (+ (get total-weight current-stats) weight),
        total-earned: (+ (get total-earned current-stats) reward),
        submission-count: (+ (get submission-count current-stats) u1)
      }
    )
    (var-set total-collected (+ (var-get total-collected) weight))
    (ok reward)
  )
)

(define-public (add-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? verifiers verifier)) err-already-exists)
    (map-set verifiers verifier true)
    (var-set verifier-count (+ (var-get verifier-count) u1))
    (ok true)
  )
)

(define-public (remove-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? verifiers verifier)) err-not-found)
    (map-delete verifiers verifier)
    (var-set verifier-count (- (var-get verifier-count) u1))
    (ok true)
  )
)

(define-public (update-bounty-rate (new-rate uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-rate u0) err-invalid-amount)
    (var-set bounty-per-kg new-rate)
    (ok true)
  )
)

(define-public (fund-contract (amount uint))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (ok true)
  )
)

(define-public (withdraw-funds (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (as-contract (stx-transfer? amount tx-sender contract-owner)))
    (ok true)
  )
)

;; Initialize contract with owner as first verifier
(map-set verifiers contract-owner true)
(var-set verifier-count u1)