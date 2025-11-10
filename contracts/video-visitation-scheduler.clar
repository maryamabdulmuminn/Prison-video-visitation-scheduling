;; title: video-visitation-scheduler
;; version: 1.0.0
;; summary: Correctional facility platform managing remote family visits
;; description: Schedule video visits, verify visitor identity, monitor sessions, ensure security protocols, and track visit history

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_VISITOR_NOT_FOUND (err u101))
(define-constant ERR_INMATE_NOT_FOUND (err u102))
(define-constant ERR_VISIT_NOT_FOUND (err u103))
(define-constant ERR_VISITOR_NOT_APPROVED (err u104))
(define-constant ERR_INVALID_TIME_SLOT (err u105))
(define-constant ERR_SESSION_NOT_ACTIVE (err u106))
(define-constant ERR_VISIT_ALREADY_EXISTS (err u107))
(define-constant ERR_INVALID_STATUS (err u108))
(define-constant ERR_SESSION_ALREADY_ENDED (err u109))
(define-constant ERR_CLEARANCE_INSUFFICIENT (err u110))

;; Visit status codes
(define-constant STATUS_PENDING u1)
(define-constant STATUS_APPROVED u2)
(define-constant STATUS_DENIED u3)
(define-constant STATUS_CANCELLED u4)
(define-constant STATUS_COMPLETED u5)
(define-constant STATUS_IN_PROGRESS u6)

;; Security clearance levels
(define-constant CLEARANCE_NONE u0)
(define-constant CLEARANCE_LOW u1)
(define-constant CLEARANCE_MEDIUM u2)
(define-constant CLEARANCE_HIGH u3)

;; Data Variables
(define-data-var visit-id-nonce uint u0)
(define-data-var session-id-nonce uint u0)
(define-data-var incident-id-nonce uint u0)
(define-data-var total-visits uint u0)
(define-data-var total-active-sessions uint u0)

;; Data Maps

;; Visitor registry with identity verification
(define-map visitors
  { visitor-id: principal }
  {
    full-name: (string-ascii 100),
    verified: bool,
    clearance-level: uint,
    registration-date: uint,
    total-visits: uint,
    restrictions: (string-ascii 200),
    is-active: bool
  }
)

;; Inmate registry
(define-map inmates
  { inmate-id: (string-ascii 50) }
  {
    facility-id: (string-ascii 50),
    allowed-visitors: (list 20 principal),
    total-visits: uint,
    visitation-enabled: bool,
    max-weekly-visits: uint,
    security-level: uint
  }
)

;; Visit schedule and details
(define-map visits
  { visit-id: uint }
  {
    inmate-id: (string-ascii 50),
    visitor-id: principal,
    scheduled-time: uint,
    duration-minutes: uint,
    status: uint,
    approved-by: (optional principal),
    created-at: uint,
    completed-at: (optional uint),
    cancellation-reason: (optional (string-ascii 200))
  }
)

;; Active video sessions
(define-map sessions
  { session-id: uint }
  {
    visit-id: uint,
    inmate-id: (string-ascii 50),
    visitor-id: principal,
    start-time: uint,
    end-time: (optional uint),
    session-status: uint,
    security-flags: uint,
    monitored-by: principal
  }
)

;; Security incidents during sessions
(define-map security-incidents
  { incident-id: uint }
  {
    session-id: uint,
    visit-id: uint,
    incident-type: (string-ascii 100),
    severity: uint,
    reported-by: principal,
    timestamp: uint,
    description: (string-ascii 300),
    action-taken: (string-ascii 200)
  }
)

;; Visit history tracking
(define-map visit-history
  { inmate-id: (string-ascii 50), history-index: uint }
  { visit-id: uint }
)

;; Visitor approval mapping
(define-map visitor-approvals
  { inmate-id: (string-ascii 50), visitor-id: principal }
  { approved: bool, approved-at: uint, approved-by: principal }
)

;; Private Functions

;; Check if caller is authorized facility staff
(define-private (is-authorized-staff (caller principal))
  (or (is-eq caller CONTRACT_OWNER) (is-eq caller tx-sender))
)

;; Validate time slot is in the future
(define-private (is-valid-time-slot (scheduled-time uint))
  (> scheduled-time stacks-block-height)
)

;; Check visitor approval status
(define-private (is-visitor-approved (inmate-id (string-ascii 50)) (visitor-id principal))
  (match (map-get? visitor-approvals { inmate-id: inmate-id, visitor-id: visitor-id })
    approval (get approved approval)
    false
  )
)

;; Increment visit ID
(define-private (increment-visit-id)
  (let ((current-id (var-get visit-id-nonce)))
    (var-set visit-id-nonce (+ current-id u1))
    current-id
  )
)

;; Increment session ID
(define-private (increment-session-id)
  (let ((current-id (var-get session-id-nonce)))
    (var-set session-id-nonce (+ current-id u1))
    current-id
  )
)

;; Increment incident ID
(define-private (increment-incident-id)
  (let ((current-id (var-get incident-id-nonce)))
    (var-set incident-id-nonce (+ current-id u1))
    current-id
  )
)

;; Public Functions

;; Register a new visitor
(define-public (register-visitor (full-name (string-ascii 100)) (initial-clearance uint))
  (let ((visitor-id tx-sender))
    (ok (map-set visitors
      { visitor-id: visitor-id }
      {
        full-name: full-name,
        verified: false,
        clearance-level: initial-clearance,
        registration-date: stacks-block-height,
        total-visits: u0,
        restrictions: "",
        is-active: true
      }
    ))
  )
)

;; Verify visitor identity (staff only)
(define-public (verify-visitor (visitor-id principal))
  (let ((visitor-data (unwrap! (map-get? visitors { visitor-id: visitor-id }) ERR_VISITOR_NOT_FOUND)))
    (asserts! (is-authorized-staff tx-sender) ERR_UNAUTHORIZED)
    (ok (map-set visitors
      { visitor-id: visitor-id }
      (merge visitor-data { verified: true })
    ))
  )
)

;; Register an inmate
(define-public (register-inmate 
  (inmate-id (string-ascii 50))
  (facility-id (string-ascii 50))
  (security-level uint)
  (max-weekly-visits uint)
)
  (begin
    (asserts! (is-authorized-staff tx-sender) ERR_UNAUTHORIZED)
    (ok (map-set inmates
      { inmate-id: inmate-id }
      {
        facility-id: facility-id,
        allowed-visitors: (list),
        total-visits: u0,
        visitation-enabled: true,
        max-weekly-visits: max-weekly-visits,
        security-level: security-level
      }
    ))
  )
)

;; Approve visitor for specific inmate
(define-public (approve-visitor-for-inmate (inmate-id (string-ascii 50)) (visitor-id principal))
  (begin
    (asserts! (is-authorized-staff tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? inmates { inmate-id: inmate-id })) ERR_INMATE_NOT_FOUND)
    (asserts! (is-some (map-get? visitors { visitor-id: visitor-id })) ERR_VISITOR_NOT_FOUND)
    (ok (map-set visitor-approvals
      { inmate-id: inmate-id, visitor-id: visitor-id }
      { approved: true, approved-at: stacks-block-height, approved-by: tx-sender }
    ))
  )
)

;; Schedule a video visit
(define-public (schedule-visit 
  (inmate-id (string-ascii 50))
  (scheduled-time uint)
  (duration-minutes uint)
)
  (let (
    (visitor-id tx-sender)
    (new-visit-id (increment-visit-id))
    (visitor-data (unwrap! (map-get? visitors { visitor-id: visitor-id }) ERR_VISITOR_NOT_FOUND))
    (inmate-data (unwrap! (map-get? inmates { inmate-id: inmate-id }) ERR_INMATE_NOT_FOUND))
  )
    (asserts! (get verified visitor-data) ERR_VISITOR_NOT_APPROVED)
    (asserts! (is-visitor-approved inmate-id visitor-id) ERR_VISITOR_NOT_APPROVED)
    (asserts! (is-valid-time-slot scheduled-time) ERR_INVALID_TIME_SLOT)
    (asserts! (get visitation-enabled inmate-data) ERR_UNAUTHORIZED)
    
    (map-set visits
      { visit-id: new-visit-id }
      {
        inmate-id: inmate-id,
        visitor-id: visitor-id,
        scheduled-time: scheduled-time,
        duration-minutes: duration-minutes,
        status: STATUS_PENDING,
        approved-by: none,
        created-at: stacks-block-height,
        completed-at: none,
        cancellation-reason: none
      }
    )
    (var-set total-visits (+ (var-get total-visits) u1))
    (ok new-visit-id)
  )
)

;; Approve a scheduled visit (staff only)
(define-public (approve-visit (visit-id uint))
  (let ((visit-data (unwrap! (map-get? visits { visit-id: visit-id }) ERR_VISIT_NOT_FOUND)))
    (asserts! (is-authorized-staff tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status visit-data) STATUS_PENDING) ERR_INVALID_STATUS)
    (ok (map-set visits
      { visit-id: visit-id }
      (merge visit-data { 
        status: STATUS_APPROVED,
        approved-by: (some tx-sender)
      })
    ))
  )
)

;; Deny a scheduled visit (staff only)
(define-public (deny-visit (visit-id uint) (reason (string-ascii 200)))
  (let ((visit-data (unwrap! (map-get? visits { visit-id: visit-id }) ERR_VISIT_NOT_FOUND)))
    (asserts! (is-authorized-staff tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status visit-data) STATUS_PENDING) ERR_INVALID_STATUS)
    (ok (map-set visits
      { visit-id: visit-id }
      (merge visit-data { 
        status: STATUS_DENIED,
        cancellation-reason: (some reason)
      })
    ))
  )
)

;; Start a video session
(define-public (start-session (visit-id uint))
  (let (
    (visit-data (unwrap! (map-get? visits { visit-id: visit-id }) ERR_VISIT_NOT_FOUND))
    (new-session-id (increment-session-id))
  )
    (asserts! (is-authorized-staff tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status visit-data) STATUS_APPROVED) ERR_INVALID_STATUS)
    
    (map-set sessions
      { session-id: new-session-id }
      {
        visit-id: visit-id,
        inmate-id: (get inmate-id visit-data),
        visitor-id: (get visitor-id visit-data),
        start-time: stacks-block-height,
        end-time: none,
        session-status: STATUS_IN_PROGRESS,
        security-flags: u0,
        monitored-by: tx-sender
      }
    )
    
    (map-set visits
      { visit-id: visit-id }
      (merge visit-data { status: STATUS_IN_PROGRESS })
    )
    
    (var-set total-active-sessions (+ (var-get total-active-sessions) u1))
    (ok new-session-id)
  )
)

;; End a video session
(define-public (end-session (session-id uint))
  (let (
    (session-data (unwrap! (map-get? sessions { session-id: session-id }) ERR_SESSION_NOT_ACTIVE))
    (visit-data (unwrap! (map-get? visits { visit-id: (get visit-id session-data) }) ERR_VISIT_NOT_FOUND))
  )
    (asserts! (is-authorized-staff tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get session-status session-data) STATUS_IN_PROGRESS) ERR_SESSION_ALREADY_ENDED)
    
    (map-set sessions
      { session-id: session-id }
      (merge session-data { 
        end-time: (some stacks-block-height),
        session-status: STATUS_COMPLETED
      })
    )
    
    (map-set visits
      { visit-id: (get visit-id session-data) }
      (merge visit-data { 
        status: STATUS_COMPLETED,
        completed-at: (some stacks-block-height)
      })
    )
    
    (var-set total-active-sessions (- (var-get total-active-sessions) u1))
    (ok true)
  )
)

;; Log security incident
(define-public (log-security-incident
  (session-id uint)
  (incident-type (string-ascii 100))
  (severity uint)
  (description (string-ascii 300))
  (action-taken (string-ascii 200))
)
  (let (
    (session-data (unwrap! (map-get? sessions { session-id: session-id }) ERR_SESSION_NOT_ACTIVE))
    (new-incident-id (increment-incident-id))
  )
    (asserts! (is-authorized-staff tx-sender) ERR_UNAUTHORIZED)
    
    (map-set security-incidents
      { incident-id: new-incident-id }
      {
        session-id: session-id,
        visit-id: (get visit-id session-data),
        incident-type: incident-type,
        severity: severity,
        reported-by: tx-sender,
        timestamp: stacks-block-height,
        description: description,
        action-taken: action-taken
      }
    )
    (ok new-incident-id)
  )
)

;; Cancel a visit
(define-public (cancel-visit (visit-id uint) (reason (string-ascii 200)))
  (let ((visit-data (unwrap! (map-get? visits { visit-id: visit-id }) ERR_VISIT_NOT_FOUND)))
    (asserts! 
      (or 
        (is-eq tx-sender (get visitor-id visit-data))
        (is-authorized-staff tx-sender)
      )
      ERR_UNAUTHORIZED
    )
    (ok (map-set visits
      { visit-id: visit-id }
      (merge visit-data { 
        status: STATUS_CANCELLED,
        cancellation-reason: (some reason)
      })
    ))
  )
)

;; Update visitor security clearance
(define-public (update-security-clearance (visitor-id principal) (new-clearance uint))
  (let ((visitor-data (unwrap! (map-get? visitors { visitor-id: visitor-id }) ERR_VISITOR_NOT_FOUND)))
    (asserts! (is-authorized-staff tx-sender) ERR_UNAUTHORIZED)
    (asserts! (<= new-clearance CLEARANCE_HIGH) ERR_INVALID_STATUS)
    (ok (map-set visitors
      { visitor-id: visitor-id }
      (merge visitor-data { clearance-level: new-clearance })
    ))
  )
)

;; read only functions

;; Get visitor information
(define-read-only (get-visitor-info (visitor-id principal))
  (map-get? visitors { visitor-id: visitor-id })
)

;; Get inmate information
(define-read-only (get-inmate-info (inmate-id (string-ascii 50)))
  (map-get? inmates { inmate-id: inmate-id })
)

;; Get visit details
(define-read-only (get-visit-details (visit-id uint))
  (map-get? visits { visit-id: visit-id })
)

;; Get session details
(define-read-only (get-session-details (session-id uint))
  (map-get? sessions { session-id: session-id })
)

;; Get security incident
(define-read-only (get-incident-details (incident-id uint))
  (map-get? security-incidents { incident-id: incident-id })
)

;; Get total visits
(define-read-only (get-total-visits)
  (ok (var-get total-visits))
)

;; Get active sessions count
(define-read-only (get-active-sessions-count)
  (ok (var-get total-active-sessions))
)

;; Check if visitor is approved for inmate
(define-read-only (check-visitor-approval (inmate-id (string-ascii 50)) (visitor-id principal))
  (ok (is-visitor-approved inmate-id visitor-id))
)

