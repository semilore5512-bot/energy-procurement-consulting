(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-contract-exists (err u104))

(define-map supplier-contracts
  { contract-id: uint }
  {
    client: principal,
    supplier: principal,
    energy-type: (string-ascii 30),
    rate-per-unit: uint,
    total-units: uint,
    negotiated-at: uint,
    verified: bool,
    active: bool
  }
)

(define-map market-analysis
  { analysis-id: uint }
  {
    analyst: principal,
    energy-type: (string-ascii 30),
    avg-market-rate: uint,
    timestamp: uint,
    recommendation: (string-ascii 200)
  }
)

(define-map savings-verification
  { contract-id: uint }
  {
    baseline-cost: uint,
    actual-cost: uint,
    savings-amount: uint,
    verified-by: principal,
    verified-at: uint
  }
)

(define-data-var next-contract-id uint u1)
(define-data-var next-analysis-id uint u1)
(define-data-var total-savings uint u0)

(define-public (create-contract (supplier principal) (energy-type (string-ascii 30)) (rate-per-unit uint) (total-units uint))
  (let
    (
      (contract-id (var-get next-contract-id))
    )
    (asserts! (> rate-per-unit u0) err-invalid-amount)
    (asserts! (> total-units u0) err-invalid-amount)
    (map-set supplier-contracts
      { contract-id: contract-id }
      {
        client: tx-sender,
        supplier: supplier,
        energy-type: energy-type,
        rate-per-unit: rate-per-unit,
        total-units: total-units,
        negotiated-at: stacks-block-height,
        verified: false,
        active: true
      }
    )
    (var-set next-contract-id (+ contract-id u1))
    (ok contract-id)
  )
)

(define-public (submit-market-analysis (energy-type (string-ascii 30)) (avg-market-rate uint) (recommendation (string-ascii 200)))
  (let
    (
      (analysis-id (var-get next-analysis-id))
    )
    (asserts! (> avg-market-rate u0) err-invalid-amount)
    (map-set market-analysis
      { analysis-id: analysis-id }
      {
        analyst: tx-sender,
        energy-type: energy-type,
        avg-market-rate: avg-market-rate,
        timestamp: stacks-block-height,
        recommendation: recommendation
      }
    )
    (var-set next-analysis-id (+ analysis-id u1))
    (ok analysis-id)
  )
)

(define-public (verify-savings (contract-id uint) (baseline-cost uint) (actual-cost uint))
  (let
    (
      (contract (unwrap! (map-get? supplier-contracts { contract-id: contract-id }) err-not-found))
      (savings (- baseline-cost actual-cost))
    )
    (asserts! (is-eq tx-sender (get client contract)) err-unauthorized)
    (asserts! (get active contract) err-not-found)
    (asserts! (> baseline-cost actual-cost) err-invalid-amount)
    (map-set savings-verification
      { contract-id: contract-id }
      {
        baseline-cost: baseline-cost,
        actual-cost: actual-cost,
        savings-amount: savings,
        verified-by: tx-sender,
        verified-at: stacks-block-height
      }
    )
    (var-set total-savings (+ (var-get total-savings) savings))
    (ok savings)
  )
)

(define-public (verify-contract (contract-id uint))
  (let
    (
      (contract (unwrap! (map-get? supplier-contracts { contract-id: contract-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set supplier-contracts
      { contract-id: contract-id }
      (merge contract { verified: true })
    ))
  )
)

(define-read-only (get-contract (contract-id uint))
  (ok (map-get? supplier-contracts { contract-id: contract-id }))
)

(define-read-only (get-market-analysis (analysis-id uint))
  (ok (map-get? market-analysis { analysis-id: analysis-id }))
)

(define-read-only (get-savings-verification (contract-id uint))
  (ok (map-get? savings-verification { contract-id: contract-id }))
)

(define-read-only (get-total-savings)
  (ok (var-get total-savings))
)

