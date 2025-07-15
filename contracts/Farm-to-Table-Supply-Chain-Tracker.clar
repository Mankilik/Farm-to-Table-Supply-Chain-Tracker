(define-fungible-token farm-token)

(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PRODUCT_NOT_FOUND (err u101))
(define-constant ERR_INVALID_STAGE (err u102))
(define-constant ERR_ALREADY_VERIFIED (err u103))
(define-constant ERR_NOT_ORGANIC (err u104))
(define-constant ERR_INVALID_PARTICIPANT (err u105))

(define-constant STAGE_HARVEST u0)
(define-constant STAGE_TRANSPORT u1)
(define-constant STAGE_MARKET u2)

(define-constant ORGANIC_REWARD u100)
(define-constant VERIFICATION_REWARD u50)

(define-data-var next-product-id uint u1)
(define-data-var contract-owner principal tx-sender)
(define-data-var total-supply uint u0)

(define-map products
  { product-id: uint }
  {
    name: (string-ascii 100),
    producer: principal,
    current-stage: uint,
    harvest-date: uint,
    transport-date: (optional uint),
    market-date: (optional uint),
    is-organic: bool,
    organic-verified: bool,
    current-handler: principal,
    origin-location: (string-ascii 100),
    destination-location: (optional (string-ascii 100))
  }
)

(define-map participants
  { participant: principal }
  {
    role: (string-ascii 50),
    verified: bool,
    reputation-score: uint
  }
)

(define-map product-history
  { product-id: uint, stage: uint }
  {
    timestamp: uint,
    handler: principal,
    location: (string-ascii 100),
    notes: (string-ascii 200)
  }
)

(define-map organic-certifications
  { product-id: uint }
  {
    certifier: principal,
    certification-date: uint,
    expires-date: uint,
    certification-body: (string-ascii 100)
  }
)

(define-public (register-participant (role (string-ascii 50)))
  (begin
    (map-set participants
      { participant: tx-sender }
      {
        role: role,
        verified: false,
        reputation-score: u0
      }
    )
    (ok true)
  )
)

(define-public (verify-participant (participant principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (match (map-get? participants { participant: participant })
      participant-data
      (begin
        (map-set participants
          { participant: participant }
          (merge participant-data { verified: true })
        )
        (ok true)
      )
      ERR_INVALID_PARTICIPANT
    )
  )
)

(define-public (create-product (name (string-ascii 100)) (origin-location (string-ascii 100)) (is-organic bool))
  (let ((product-id (var-get next-product-id)))
    (begin
      (asserts! (is-some (map-get? participants { participant: tx-sender })) ERR_UNAUTHORIZED)
      (map-set products
        { product-id: product-id }
        {
          name: name,
          producer: tx-sender,
          current-stage: STAGE_HARVEST,
          harvest-date: burn-block-height,
          transport-date: none,
          market-date: none,
          is-organic: is-organic,
          organic-verified: false,
          current-handler: tx-sender,
          origin-location: origin-location,
          destination-location: none
        }
      )
      (map-set product-history
        { product-id: product-id, stage: STAGE_HARVEST }
        {
          timestamp: burn-block-height,
          handler: tx-sender,
          location: origin-location,
          notes: "Product harvested"
        }
      )
      (var-set next-product-id (+ product-id u1))
      (ok product-id)
    )
  )
)

(define-public (update-transport (product-id uint) (transporter principal) (destination (string-ascii 100)))
  (match (map-get? products { product-id: product-id })
    product-data
    (begin
      (asserts! (is-eq (get current-handler product-data) tx-sender) ERR_UNAUTHORIZED)
      (asserts! (is-eq (get current-stage product-data) STAGE_HARVEST) ERR_INVALID_STAGE)
      (asserts! (is-some (map-get? participants { participant: transporter })) ERR_INVALID_PARTICIPANT)
      (map-set products
        { product-id: product-id }
        (merge product-data {
          current-stage: STAGE_TRANSPORT,
          transport-date: (some burn-block-height),
          current-handler: transporter,
          destination-location: (some destination)
        })
      )
      (map-set product-history
        { product-id: product-id, stage: STAGE_TRANSPORT }
        {
          timestamp: burn-block-height,
          handler: transporter,
          location: destination,
          notes: "Product in transport"
        }
      )
      (ok true)
    )
    ERR_PRODUCT_NOT_FOUND
  )
)

(define-public (update-market (product-id uint) (retailer principal) (market-location (string-ascii 100)))
  (match (map-get? products { product-id: product-id })
    product-data
    (begin
      (asserts! (is-eq (get current-handler product-data) tx-sender) ERR_UNAUTHORIZED)
      (asserts! (is-eq (get current-stage product-data) STAGE_TRANSPORT) ERR_INVALID_STAGE)
      (asserts! (is-some (map-get? participants { participant: retailer })) ERR_INVALID_PARTICIPANT)
      (map-set products
        { product-id: product-id }
        (merge product-data {
          current-stage: STAGE_MARKET,
          market-date: (some burn-block-height),
          current-handler: retailer
        })
      )
      (map-set product-history
        { product-id: product-id, stage: STAGE_MARKET }
        {
          timestamp: burn-block-height,
          handler: retailer,
          location: market-location,
          notes: "Product at market"
        }
      )
      (ok true)
    )
    ERR_PRODUCT_NOT_FOUND
  )
)

(define-public (certify-organic (product-id uint) (certification-body (string-ascii 100)) (expires-date uint))
  (match (map-get? products { product-id: product-id })
    product-data
    (begin
      (asserts! (get is-organic product-data) ERR_NOT_ORGANIC)
      (asserts! (not (get organic-verified product-data)) ERR_ALREADY_VERIFIED)
      (map-set products
        { product-id: product-id }
        (merge product-data { organic-verified: true })
      )
      (map-set organic-certifications
        { product-id: product-id }
        {
          certifier: tx-sender,
          certification-date: burn-block-height,
          expires-date: expires-date,
          certification-body: certification-body
        }
      )
      (try! (ft-mint? farm-token ORGANIC_REWARD (get producer product-data)))
      (try! (ft-mint? farm-token VERIFICATION_REWARD tx-sender))
      (var-set total-supply (+ (var-get total-supply) (+ ORGANIC_REWARD VERIFICATION_REWARD)))
      (ok true)
    )
    ERR_PRODUCT_NOT_FOUND
  )
)

(define-public (transfer-tokens (amount uint) (recipient principal))
  (ft-transfer? farm-token amount tx-sender recipient)
)

(define-read-only (get-product (product-id uint))
  (map-get? products { product-id: product-id })
)

(define-read-only (get-participant (participant principal))
  (map-get? participants { participant: participant })
)

(define-read-only (get-product-history (product-id uint) (stage uint))
  (map-get? product-history { product-id: product-id, stage: stage })
)

(define-read-only (get-organic-certification (product-id uint))
  (map-get? organic-certifications { product-id: product-id })
)

(define-read-only (get-token-balance (account principal))
  (ft-get-balance farm-token account)
)

(define-read-only (get-total-supply)
  (var-get total-supply)
)

(define-read-only (get-next-product-id)
  (var-get next-product-id)
)

(define-read-only (get-contract-owner)
  (var-get contract-owner)
)

(define-read-only (trace-product (product-id uint))
  (match (map-get? products { product-id: product-id })
    product-data
    (let (
      (harvest-history (map-get? product-history { product-id: product-id, stage: STAGE_HARVEST }))
      (transport-history (map-get? product-history { product-id: product-id, stage: STAGE_TRANSPORT }))
      (market-history (map-get? product-history { product-id: product-id, stage: STAGE_MARKET }))
    )
      (ok {
        product: product-data,
        harvest: harvest-history,
        transport: transport-history,
        market: market-history
      })
    )
    ERR_PRODUCT_NOT_FOUND
  )
)

(define-public (increase-reputation (participant principal) (points uint))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (match (map-get? participants { participant: participant })
      participant-data
      (begin
        (map-set participants
          { participant: participant }
          (merge participant-data { reputation-score: (+ (get reputation-score participant-data) points) })
        )
        (ok true)
      )
      ERR_INVALID_PARTICIPANT
    )
  )
)