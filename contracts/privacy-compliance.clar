
(define-map customers
  { id: uint }
  { principal: principal, consent-given: bool, data-classification: (string-ascii 32) }
)

(define-map compliance-records
  { record-id: uint }
  { policy-version: uint, assessment-date: uint, compliance-status: (string-ascii 16) }
)

(define-map consent-logs
  { customer-id: uint, consent-id: uint }
  { consent-type: (string-ascii 64), timestamp: uint, status: (string-ascii 16) }
)

(define-map breach-incidents
  { incident-id: uint }
  { severity-level: uint, affected-customers: uint, response-status: (string-ascii 32) }
)

(define-data-var customer-count uint u0)
(define-data-var compliance-count uint u0)
(define-data-var incident-count uint u0)
(define-data-var contract-owner principal tx-sender)

(define-public (register-customer (principal-addr principal) (data-class (string-ascii 32)))
  (let
    (
      (customer-id (+ (var-get customer-count) u1))
    )
    (map-set customers
      { id: customer-id }
      {
        principal: principal-addr,
        consent-given: false,
        data-classification: data-class
      }
    )
    (var-set customer-count customer-id)
    (ok customer-id)
  )
)

(define-public (grant-consent (customer-id uint) (consent-type (string-ascii 64)))
  (let
    (
      (consent-id (+ (var-get customer-count) u1))
      (customer-data (map-get? customers { id: customer-id }))
    )
    (match customer-data
      cust (begin
        (map-set customers
          { id: customer-id }
          (merge cust { consent-given: true })
        )
        (map-set consent-logs
          { customer-id: customer-id, consent-id: consent-id }
          {
            consent-type: consent-type,
            timestamp: u0,
            status: "active"
          }
        )
        (ok true)
      )
      (err u1)
    )
  )
)

(define-public (record-compliance-assessment (policy-version uint) (status (string-ascii 16)))
  (let
    (
      (record-id (+ (var-get compliance-count) u1))
    )
    (map-set compliance-records
      { record-id: record-id }
      {
        policy-version: policy-version,
        assessment-date: u0,
        compliance-status: status
      }
    )
    (var-set compliance-count record-id)
    (ok record-id)
  )
)

(define-public (report-breach-incident (severity uint) (affected-count uint))
  (if (<= severity u10)
    (let
      (
        (incident-id (+ (var-get incident-count) u1))
      )
      (map-set breach-incidents
        { incident-id: incident-id }
        {
          severity-level: severity,
          affected-customers: affected-count,
          response-status: "reported"
        }
      )
      (var-set incident-count incident-id)
      (ok incident-id)
    )
    (err u1)
  )
)

(define-read-only (get-customer (id uint))
  (map-get? customers { id: id })
)

(define-read-only (get-compliance-record (record-id uint))
  (map-get? compliance-records { record-id: record-id })
)

(define-read-only (get-breach-incident (incident-id uint))
  (map-get? breach-incidents { incident-id: incident-id })
)

(define-read-only (get-customer-count)
  (ok (var-get customer-count))
)

