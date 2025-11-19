;; title: balacoin
;; version: 1.0.0
;; summary: A fungible token representing the Balacoin utility token.
;; description: |
;;   Balacoin is a simple SIP-010 compliant fungible token implemented
;;   as a Clarity smart contract for demonstration and experimentation.

;; constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INSUFFICIENT-BALANCE (err u101))
(define-constant ERR-INSUFFICIENT-ALLOWANCE (err u102))

(define-constant contract-owner tx-sender)

;; data vars
(define-data-var total-supply uint u0)

;; data maps
(define-map balances
  { account: principal }
  { balance: uint })

(define-map allowances
  { owner: principal, spender: principal }
  { amount: uint })

;; helpers
(define-private (is-owner (sender principal))
  (is-eq sender contract-owner))

;; read only functions
(define-read-only (get-name)
  (ok "Balacoin"))

(define-read-only (get-symbol)
  (ok "BALA"))

(define-read-only (get-decimals)
  (ok u6))

(define-read-only (get-total-supply)
  (ok (var-get total-supply)))

(define-read-only (get-balance-of (owner principal))
  (ok (default-to u0 (get balance (map-get? balances { account: owner })))))

(define-read-only (get-allowance (owner principal) (spender principal))
  (ok (default-to u0 (get amount (map-get? allowances { owner: owner, spender: spender })))))

;; public functions
(define-public (mint (recipient principal) (amount uint))
  (begin
    (if (not (is-owner tx-sender))
        ERR-NOT-AUTHORIZED
        (let
          (
            (current-supply (var-get total-supply))
            (current-balance (default-to u0 (get balance (map-get? balances { account: recipient }))))
          )
          (var-set total-supply (+ current-supply amount))
          (map-set balances { account: recipient } { balance: (+ current-balance amount) })
          (ok true)))))

(define-public (transfer (recipient principal) (amount uint))
  (begin
    (transfer-from tx-sender recipient amount)))

(define-public (transfer-from (sender principal) (recipient principal) (amount uint))
  (let
    (
      (sender-balance (default-to u0 (get balance (map-get? balances { account: sender }))))
      (recipient-balance (default-to u0 (get balance (map-get? balances { account: recipient }))))
      (current-allowance (default-to u0 (get amount (map-get? allowances { owner: sender, spender: tx-sender }))))
    )
    (if (< sender-balance amount)
        ERR-INSUFFICIENT-BALANCE
        (if (and (is-eq sender tx-sender) (>= sender-balance amount))
            (begin
              (map-set balances { account: sender } { balance: (- sender-balance amount) })
              (map-set balances { account: recipient } { balance: (+ recipient-balance amount) })
              (ok true))
            (if (< current-allowance amount)
                ERR-INSUFFICIENT-ALLOWANCE
                (begin
                  (map-set allowances { owner: sender, spender: tx-sender } { amount: (- current-allowance amount) })
                  (map-set balances { account: sender } { balance: (- sender-balance amount) })
                  (map-set balances { account: recipient } { balance: (+ recipient-balance amount) })
                  (ok true)))))))

(define-public (approve (spender principal) (amount uint))
  (begin
    (map-set allowances { owner: tx-sender, spender: spender } { amount: amount })
    (ok true)))
