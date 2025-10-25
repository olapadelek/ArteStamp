;; ArteStamp - Decentralized Digital Art Provenance Registry on Stacks
;; A smart contract for establishing immutable art ownership and authenticity

;; Constants
(define-constant GALLERY_KEEPER tx-sender)
(define-constant ERR_RESTRICTED (err u400))
(define-constant ERR_ARTWORK_REGISTERED (err u401))
(define-constant ERR_ARTWORK_UNKNOWN (err u402))
(define-constant ERR_INVALID_FINGERPRINT (err u403))
(define-constant ERR_STAMP_PRICE_ERROR (err u404))
(define-constant ERR_PAYMENT_ERROR (err u405))

;; Data Variables
(define-data-var stamping-price uint u3000000) ;; 3 STX in microSTX
(define-data-var registered-artworks uint u0)
(define-data-var gallery-open bool true)

;; Data Maps
(define-map artwork-registry 
  { art-fingerprint: (buff 32) }
  {
    creator: principal,
    registration-moment: uint,
    ledger-height: uint,
    artwork-description: (string-ascii 256),
    stamp-cost: uint
  }
)

(define-map creator-portfolio
  { creator: principal }
  { pieces: uint }
)

(define-map provenance-record
  { art-fingerprint: (buff 32) }
  { original-creator: principal }
)

;; Public Functions

;; Register artwork with fingerprint and description
(define-public (register-artwork (art-fingerprint (buff 32)) (artwork-description (string-ascii 256)))
  (let
    (
      (stamp-fee (var-get stamping-price))
      (ledger-position block-height)
      (registration-time (unwrap! (get-block-info? time ledger-position) ERR_INVALID_FINGERPRINT))
    )
    (asserts! (var-get gallery-open) ERR_RESTRICTED)
    (asserts! (> (len art-fingerprint) u0) ERR_INVALID_FINGERPRINT)
    (asserts! (is-none (map-get? artwork-registry { art-fingerprint: art-fingerprint })) ERR_ARTWORK_REGISTERED)
    
    ;; Collect registration fee
    (try! (stx-transfer? stamp-fee tx-sender (as-contract tx-sender)))
    
    ;; Record artwork
    (map-set artwork-registry
      { art-fingerprint: art-fingerprint }
      {
        creator: tx-sender,
        registration-moment: registration-time,
        ledger-height: ledger-position,
        artwork-description: artwork-description,
        stamp-cost: stamp-fee
      }
    )
    
    ;; Establish provenance
    (map-set provenance-record
      { art-fingerprint: art-fingerprint }
      { original-creator: tx-sender }
    )
    
    ;; Update creator portfolio
    (map-set creator-portfolio
      { creator: tx-sender }
      { pieces: (+ (get-creator-pieces tx-sender) u1) }
    )
    
    ;; Increment registry counter
    (var-set registered-artworks (+ (var-get registered-artworks) u1))
    
    (ok { 
      art-fingerprint: art-fingerprint,
      creator: tx-sender,
      registration-moment: registration-time,
      ledger-height: ledger-position
    })
  )
)

;; Authenticate artwork provenance
(define-public (authenticate-artwork (art-fingerprint (buff 32)))
  (match (map-get? artwork-registry { art-fingerprint: art-fingerprint })
    artwork-data (ok artwork-data)
    ERR_ARTWORK_UNKNOWN
  )
)

;; Modify artwork description
(define-public (modify-description (art-fingerprint (buff 32)) (updated-description (string-ascii 256)))
  (let
    (
      (current-record (unwrap! (map-get? artwork-registry { art-fingerprint: art-fingerprint }) ERR_ARTWORK_UNKNOWN))
      (creator-info (unwrap! (map-get? provenance-record { art-fingerprint: art-fingerprint }) ERR_ARTWORK_UNKNOWN))
    )
    (asserts! (is-eq tx-sender (get original-creator creator-info)) ERR_RESTRICTED)
    
    (map-set artwork-registry
      { art-fingerprint: art-fingerprint }
      (merge current-record { artwork-description: updated-description })
    )
    
    (ok true)
  )
)

;; Batch register artworks
(define-public (batch-register (fingerprints (list 10 (buff 32))) (descriptions (list 10 (string-ascii 256))))
  (let
    (
      (total-stamp-fee (* (var-get stamping-price) (len fingerprints)))
    )
    (asserts! (var-get gallery-open) ERR_RESTRICTED)
    (asserts! (is-eq (len fingerprints) (len descriptions)) ERR_INVALID_FINGERPRINT)
    
    ;; Collect batch fee
    (try! (stx-transfer? total-stamp-fee tx-sender (as-contract tx-sender)))
    
    ;; Process all artworks
    (ok (map catalog-single-artwork fingerprints descriptions))
  )
)

;; Admin Functions

;; Update stamping price (gallery keeper only)
(define-public (update-stamping-price (new-price uint))
  (begin
    (asserts! (is-eq tx-sender GALLERY_KEEPER) ERR_RESTRICTED)
    (asserts! (> new-price u0) ERR_STAMP_PRICE_ERROR)
    (var-set stamping-price new-price)
    (ok new-price)
  )
)

;; Toggle gallery operations
(define-public (toggle-gallery (open bool))
  (begin
    (asserts! (is-eq tx-sender GALLERY_KEEPER) ERR_RESTRICTED)
    (var-set gallery-open open)
    (ok open)
  )
)

;; Collect accumulated fees (gallery keeper only)
(define-public (collect-fees (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender GALLERY_KEEPER) ERR_RESTRICTED)
    (try! (as-contract (stx-transfer? amount tx-sender recipient)))
    (ok amount)
  )
)

;; Read-only Functions

;; Retrieve artwork information
(define-read-only (get-artwork-info (art-fingerprint (buff 32)))
  (map-get? artwork-registry { art-fingerprint: art-fingerprint })
)

;; Get original creator
(define-read-only (get-original-creator (art-fingerprint (buff 32)))
  (map-get? provenance-record { art-fingerprint: art-fingerprint })
)

;; Check artwork registration status
(define-read-only (is-artwork-registered (art-fingerprint (buff 32)))
  (is-some (map-get? artwork-registry { art-fingerprint: art-fingerprint }))
)

;; Get creator's portfolio size
(define-read-only (get-creator-pieces (creator principal))
  (default-to u0 (get pieces (map-get? creator-portfolio { creator: creator })))
)

;; Get current stamping price
(define-read-only (get-stamping-price)
  (var-get stamping-price)
)

;; Get total registered artworks
(define-read-only (get-total-registered)
  (var-get registered-artworks)
)

;; Check gallery status
(define-read-only (is-gallery-open)
  (var-get gallery-open)
)

;; Get gallery overview
(define-read-only (get-gallery-overview)
  {
    keeper: GALLERY_KEEPER,
    total-artworks: (var-get registered-artworks),
    current-price: (var-get stamping-price),
    open: (var-get gallery-open)
  }
)

;; Private Functions

;; Helper for batch cataloging
(define-private (catalog-single-artwork (art-fingerprint (buff 32)) (artwork-description (string-ascii 256)))
  (let
    (
      (ledger-position block-height)
      (registration-time (unwrap-panic (get-block-info? time ledger-position)))
    )
    (if (is-none (map-get? artwork-registry { art-fingerprint: art-fingerprint }))
      (begin
        (map-set artwork-registry
          { art-fingerprint: art-fingerprint }
          {
            creator: tx-sender,
            registration-moment: registration-time,
            ledger-height: ledger-position,
            artwork-description: artwork-description,
            stamp-cost: (var-get stamping-price)
          }
        )
        (map-set provenance-record
          { art-fingerprint: art-fingerprint }
          { original-creator: tx-sender }
        )
        (map-set creator-portfolio
          { creator: tx-sender }
          { pieces: (+ (get-creator-pieces tx-sender) u1) }
        )
        (var-set registered-artworks (+ (var-get registered-artworks) u1))
        { cataloged: true, fingerprint: art-fingerprint }
      )
      { cataloged: false, fingerprint: art-fingerprint }
    )
  )
)

;; Validation Functions

;; Validate fingerprint format
(define-read-only (is-valid-fingerprint (art-fingerprint (buff 32)))
  (and 
    (> (len art-fingerprint) u0)
    (is-eq (len art-fingerprint) u32)
  )
)

;; Get creator statistics
(define-read-only (get-creator-stats (creator principal))
  {
    artworks-registered: (get-creator-pieces creator),
    total-investment: (* (get-creator-pieces creator) (var-get stamping-price))
  }
)