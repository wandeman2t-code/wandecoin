;; WandeBit (WDB) - Simple fungible token on Stacks (non-SIP-010 for simplicity)

(define-constant ERR-NOT-AUTHORIZED u100)
(define-constant ERR-INSUFFICIENT-BALANCE u101)
(define-constant ERR-INVALID-AMOUNT u102)
(define-constant ERR-SAME-RECIPIENT u103)

(define-constant TOKEN-NAME "WandeBit")
(define-constant TOKEN-SYMBOL "WDB")
(define-constant TOKEN-DECIMALS u6)

(define-data-var owner principal tx-sender)
(define-data-var total-supply uint u0)
(define-data-var token-uri (optional (string-utf8 256)) none)
(define-map balances { account: principal } { amount: uint })

(define-read-only (get-name)
  (ok TOKEN-NAME))

(define-read-only (get-symbol)
  (ok TOKEN-SYMBOL))

(define-read-only (get-decimals)
  (ok TOKEN-DECIMALS))

(define-read-only (get-total-supply)
  (ok (var-get total-supply)))

(define-read-only (get-balance (who principal))
  (ok (default-to u0 (get amount (map-get? balances { account: who }))))
)

(define-read-only (get-token-uri)
  (var-get token-uri)
)

(define-read-only (get-contract-owner)
  (var-get owner)
)

(define-private (only-owner)
  (if (is-eq tx-sender (var-get owner))
      (ok true)
      (err ERR-NOT-AUTHORIZED)))

(define-public (transfer (recipient principal) (amount uint))
  (if (is-eq recipient tx-sender)
      (err ERR-SAME-RECIPIENT)
      (if (is-eq amount u0)
          (err ERR-INVALID-AMOUNT)
          (let ((sender-balance (default-to u0 (get amount (map-get? balances { account: tx-sender })))))
            (if (< sender-balance amount)
                (err ERR-INSUFFICIENT-BALANCE)
                (begin
                  (map-set balances { account: tx-sender } { amount: (- sender-balance amount) })
                  (let ((rb (default-to u0 (get amount (map-get? balances { account: recipient })))) )
                    (map-set balances { account: recipient } { amount: (+ rb amount) })
                    (ok true)))))))
)

(define-public (mint (recipient principal) (amount uint))
  (if (is-eq tx-sender (var-get owner))
      (if (is-eq amount u0)
          (err ERR-INVALID-AMOUNT)
          (let ((rb (default-to u0 (get amount (map-get? balances { account: recipient })))) )
            (map-set balances { account: recipient } { amount: (+ rb amount) })
            (var-set total-supply (+ (var-get total-supply) amount))
            (ok true)))
      (err ERR-NOT-AUTHORIZED))
)

(define-public (burn (amount uint))
  (if (is-eq amount u0)
      (err ERR-INVALID-AMOUNT)
      (let ((sb (default-to u0 (get amount (map-get? balances { account: tx-sender })))) )
        (if (< sb amount)
            (err ERR-INSUFFICIENT-BALANCE)
            (begin
              (map-set balances { account: tx-sender } { amount: (- sb amount) })
              (var-set total-supply (- (var-get total-supply) amount))
              (ok true)))))
)

(define-public (set-token-uri (new-uri (optional (string-utf8 256))))
  (if (is-eq tx-sender (var-get owner))
      (begin
        (var-set token-uri new-uri)
        (ok true))
      (err ERR-NOT-AUTHORIZED))
)

(define-public (transfer-ownership (new-owner principal))
  (if (is-eq tx-sender (var-get owner))
      (begin
        (var-set owner new-owner)
        (ok true))
      (err ERR-NOT-AUTHORIZED))
)
