;; title: container-store-regret-coefficient
;; version: 1.0.0
;; summary: Calculates money spent on organizers never used
;; description: Tracks organizational product purchases, monitors usage patterns,
;;              and computes regret coefficients based on unused items and their costs

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PURCHASE-NOT-FOUND (err u101))
(define-constant ERR-INVALID-AMOUNT (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-INVALID-USAGE (err u104))

;; Maximum usage count before item is considered "well used"
(define-constant MAX-USAGE-THRESHOLD u10)

;; data vars
(define-data-var purchase-counter uint u0)
(define-data-var total-spent uint u0)

;; data maps
;; Stores purchase information
(define-map purchases
  { purchase-id: uint }
  {
    buyer: principal,
    item-name: (string-ascii 100),
    cost: uint,
    intended-use: (string-ascii 200),
    purchase-block: uint,
    usage-count: uint,
    is-active: bool
  }
)

;; Tracks user's total spending
(define-map user-spending
  { user: principal }
  { total-spent: uint, total-purchases: uint, unused-items: uint }
)

;; Tracks usage logs for each purchase
(define-map usage-logs
  { purchase-id: uint, log-index: uint }
  { usage-block: uint, usage-note: (string-ascii 100) }
)

;; Maps user to their purchase IDs
(define-map user-purchases
  { user: principal, index: uint }
  { purchase-id: uint }
)

;; public functions

;; Register a new organizational product purchase
(define-public (register-purchase (item-name (string-ascii 100)) (cost uint) (intended-use (string-ascii 200)))
  (let
    (
      (purchase-id (+ (var-get purchase-counter) u1))
      (buyer tx-sender)
      (current-spending (default-to { total-spent: u0, total-purchases: u0, unused-items: u0 } 
                         (map-get? user-spending { user: buyer })))
    )
    ;; Validate cost
    (asserts! (> cost u0) ERR-INVALID-AMOUNT)
    
    ;; Create purchase record
    (map-set purchases
      { purchase-id: purchase-id }
      {
        buyer: buyer,
        item-name: item-name,
        cost: cost,
        intended-use: intended-use,
        purchase-block: stacks-block-height,
        usage-count: u0,
        is-active: true
      }
    )
    
    ;; Update user spending tracking
    (map-set user-spending
      { user: buyer }
      {
        total-spent: (+ (get total-spent current-spending) cost),
        total-purchases: (+ (get total-purchases current-spending) u1),
        unused-items: (+ (get unused-items current-spending) u1)
      }
    )
    
    ;; Map purchase ID to user
    (map-set user-purchases
      { user: buyer, index: (get total-purchases current-spending) }
      { purchase-id: purchase-id }
    )
    
    ;; Update global counters
    (var-set purchase-counter purchase-id)
    (var-set total-spent (+ (var-get total-spent) cost))
    
    (ok purchase-id)
  )
)

;; Log usage of a purchased item
(define-public (log-usage (purchase-id uint) (usage-note (string-ascii 100)))
  (let
    (
      (purchase (unwrap! (map-get? purchases { purchase-id: purchase-id }) ERR-PURCHASE-NOT-FOUND))
      (buyer (get buyer purchase))
      (current-usage (get usage-count purchase))
      (user-stats (unwrap! (map-get? user-spending { user: buyer }) ERR-NOT-AUTHORIZED))
    )
    ;; Verify caller is the buyer
    (asserts! (is-eq tx-sender buyer) ERR-NOT-AUTHORIZED)
    
    ;; Verify purchase is active
    (asserts! (get is-active purchase) ERR-INVALID-USAGE)
    
    ;; Update purchase usage count
    (map-set purchases
      { purchase-id: purchase-id }
      (merge purchase { usage-count: (+ current-usage u1) })
    )
    
    ;; Create usage log entry
    (map-set usage-logs
      { purchase-id: purchase-id, log-index: current-usage }
      { usage-block: stacks-block-height, usage-note: usage-note }
    )
    
    ;; If this is the first usage, decrement unused items count
    (if (is-eq current-usage u0)
      (map-set user-spending
        { user: buyer }
        (merge user-stats { unused-items: (- (get unused-items user-stats) u1) })
      )
      true
    )
    
    (ok (+ current-usage u1))
  )
)

;; Mark a purchase as inactive (donated, discarded, etc.)
(define-public (deactivate-purchase (purchase-id uint))
  (let
    (
      (purchase (unwrap! (map-get? purchases { purchase-id: purchase-id }) ERR-PURCHASE-NOT-FOUND))
    )
    ;; Verify caller is the buyer
    (asserts! (is-eq tx-sender (get buyer purchase)) ERR-NOT-AUTHORIZED)
    
    ;; Update purchase status
    (map-set purchases
      { purchase-id: purchase-id }
      (merge purchase { is-active: false })
    )
    
    (ok true)
  )
)

;; read only functions

;; Get purchase details
(define-read-only (get-purchase (purchase-id uint))
  (map-get? purchases { purchase-id: purchase-id })
)

;; Get user spending statistics
(define-read-only (get-user-stats (user principal))
  (map-get? user-spending { user: user })
)

;; Calculate regret score for a user (percentage of money spent on unused items)
(define-read-only (calculate-regret-score (user principal))
  (let
    (
      (stats (unwrap! (map-get? user-spending { user: user }) (ok u0)))
      (total (get total-spent stats))
      (unused (get unused-items stats))
      (total-items (get total-purchases stats))
    )
    ;; Return percentage of unused items
    (if (> total-items u0)
      (ok (/ (* unused u100) total-items))
      (ok u0)
    )
  )
)

;; Calculate total wasted money (cost of unused items)
(define-read-only (calculate-wasted-money (user principal) (max-purchases uint))
  (let
    (
      (stats (default-to { total-spent: u0, total-purchases: u0, unused-items: u0 } 
                         (map-get? user-spending { user: user })))
    )
    (ok (fold calculate-purchase-waste 
              (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9) 
              { user: user, wasted: u0, index: u0, max: max-purchases }))
  )
)

;; Get usage log entry
(define-read-only (get-usage-log (purchase-id uint) (log-index uint))
  (map-get? usage-logs { purchase-id: purchase-id, log-index: log-index })
)

;; Get user's purchase ID by index
(define-read-only (get-user-purchase-id (user principal) (index uint))
  (map-get? user-purchases { user: user, index: index })
)

;; Get total purchases made across all users
(define-read-only (get-total-purchases)
  (ok (var-get purchase-counter))
)

;; Get total money spent across all users
(define-read-only (get-global-spending)
  (ok (var-get total-spent))
)

;; Check if item is well-used (usage count above threshold)
(define-read-only (is-well-used (purchase-id uint))
  (match (map-get? purchases { purchase-id: purchase-id })
    purchase (ok (>= (get usage-count purchase) MAX-USAGE-THRESHOLD))
    (err ERR-PURCHASE-NOT-FOUND)
  )
)

;; private functions

;; Helper function to calculate wasted money for fold operation
(define-private (calculate-purchase-waste 
  (idx uint) 
  (data { user: principal, wasted: uint, index: uint, max: uint }))
  (if (< (get index data) (get max data))
    (match (map-get? user-purchases { user: (get user data), index: (get index data) })
      user-purchase
        (match (map-get? purchases { purchase-id: (get purchase-id user-purchase) })
          purchase
            (if (is-eq (get usage-count purchase) u0)
              { 
                user: (get user data), 
                wasted: (+ (get wasted data) (get cost purchase)),
                index: (+ (get index data) u1),
                max: (get max data)
              }
              { 
                user: (get user data), 
                wasted: (get wasted data),
                index: (+ (get index data) u1),
                max: (get max data)
              }
            )
          data
        )
      data
    )
    data
  )
)

