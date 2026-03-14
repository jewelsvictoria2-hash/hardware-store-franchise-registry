;; title: hardware_store_franchise_registry
;; version: 1.0.0
;; summary: Smart contract for Hardware Store Franchise Registry

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u403)
(define-constant ERR-INVALID-INPUT u400)
(define-constant ERR-ALREADY-EXISTS u409)

(define-data-var franchise-counter uint u0)
(define-data-var total-revenue uint u0)

(define-map franchises
  { franchise-id: uint }
  {
    owner: principal,
    location: (string-ascii 100),
    established-at: uint,
    annual-revenue: uint,
    is-active: bool
  }
)

(define-map franchise-inventory
  { franchise-id: uint }
  {
    total-items: uint,
    categories: uint
  }
)

(define-map owner-franchises
  { owner: principal }
  { franchise-ids: (list 20 uint) }
)

(define-read-only (get-franchise-details (franchise-id uint))
  (map-get? franchises { franchise-id: franchise-id })
)

(define-read-only (get-franchise-inventory (franchise-id uint))
  (map-get? franchise-inventory { franchise-id: franchise-id })
)

(define-read-only (get-total-franchises)
  (var-get franchise-counter)
)

(define-public (register-franchise (location (string-ascii 100)) (initial-revenue uint))
  (let
    (
      (new-id (+ (var-get franchise-counter) u1))
      (caller tx-sender)
    )
    (if (> (len location) u0)
      (begin
        (map-set franchises
          { franchise-id: new-id }
          {
            owner: caller,
            location: location,
            established-at: burn-block-height,
            annual-revenue: initial-revenue,
            is-active: true
          }
        )
        (map-set franchise-inventory
          { franchise-id: new-id }
          {
            total-items: u0,
            categories: u0
          }
        )
        (var-set franchise-counter new-id)
        (var-set total-revenue (+ (var-get total-revenue) initial-revenue))
        (ok new-id)
      )
      (err ERR-INVALID-INPUT)
    )
  )
)

(define-public (update-franchise-revenue (franchise-id uint) (new-revenue uint))
  (let
    (
      (franchise (map-get? franchises { franchise-id: franchise-id }))
    )
    (match franchise
      franchise-data
      (if (is-eq (get owner franchise-data) tx-sender)
        (begin
          (map-set franchises
            { franchise-id: franchise-id }
            (merge franchise-data { annual-revenue: new-revenue })
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (deactivate-franchise (franchise-id uint))
  (let
    (
      (franchise (map-get? franchises { franchise-id: franchise-id }))
    )
    (match franchise
      franchise-data
      (if (is-eq (get owner franchise-data) tx-sender)
        (begin
          (map-set franchises
            { franchise-id: franchise-id }
            (merge franchise-data { is-active: false })
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (update-inventory (franchise-id uint) (item-count uint) (category-count uint))
  (let
    (
      (franchise (map-get? franchises { franchise-id: franchise-id }))
    )
    (match franchise
      franchise-data
      (if (is-eq (get owner franchise-data) tx-sender)
        (begin
          (map-set franchise-inventory
            { franchise-id: franchise-id }
            {
              total-items: item-count,
              categories: category-count
            }
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (query-active-franchises)
  (ok (var-get franchise-counter))
)
