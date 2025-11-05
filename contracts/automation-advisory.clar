;; Warehouse Automation Advisory Platform
;; Manages automation assessment, system design, vendor selection, and implementation management

(define-constant contract-owner tx-sender)
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-phase (err u103))

(define-data-var project-id-nonce uint u0)

(define-map automation-projects
  { project-id: uint }
  {
    client: principal,
    facility-name: (string-ascii 100),
    project-phase: (string-ascii 50),
    initiated-at: uint,
    target-completion: uint,
    budget: uint
  }
)

(define-map automation-assessments
  { project-id: uint }
  {
    current-operations-score: uint,
    automation-readiness: uint,
    roi-projection: uint,
    risk-factors: (string-utf8 400),
    recommended-automation-level: (string-ascii 50)
  }
)

(define-map system-designs
  { project-id: uint }
  {
    layout-design: (string-utf8 500),
    equipment-specifications: (string-utf8 500),
    integration-requirements: (string-utf8 400),
    scalability-plan: (string-utf8 300)
  }
)

(define-map vendor-evaluations
  { project-id: uint, vendor-id: uint }
  {
    vendor-name: (string-ascii 100),
    technology-fit: uint,
    cost-estimate: uint,
    implementation-timeline: uint,
    support-rating: uint,
    recommendation-status: (string-ascii 20)
  }
)

(define-map implementation-tracking
  { project-id: uint }
  {
    current-milestone: (string-ascii 100),
    completion-percentage: uint,
    issues-log: (string-utf8 500),
    change-orders: uint,
    go-live-date: (optional uint)
  }
)

(define-public (create-automation-project (client principal) (facility (string-ascii 100)) (completion-target uint) (budget uint))
  (let
    (
      (new-project-id (+ (var-get project-id-nonce) u1))
    )
    (map-set automation-projects
      { project-id: new-project-id }
      {
        client: client,
        facility-name: facility,
        project-phase: "assessment",
        initiated-at: burn-block-height,
        target-completion: completion-target,
        budget: budget
      }
    )
    (var-set project-id-nonce new-project-id)
    (ok new-project-id)
  )
)

(define-public (complete-assessment (project-id uint) (ops-score uint) (readiness uint) (roi uint) (risks (string-utf8 400)) (automation-level (string-ascii 50)))
  (let
    (
      (project (unwrap! (map-get? automation-projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq (get client project) tx-sender) err-unauthorized)
    (map-set automation-assessments
      { project-id: project-id }
      {
        current-operations-score: ops-score,
        automation-readiness: readiness,
        roi-projection: roi,
        risk-factors: risks,
        recommended-automation-level: automation-level
      }
    )
    (ok true)
  )
)

(define-public (define-system-design (project-id uint) (layout (string-utf8 500)) (equipment (string-utf8 500)) (integration (string-utf8 400)) (scalability (string-utf8 300)))
  (let
    (
      (project (unwrap! (map-get? automation-projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq (get client project) tx-sender) err-unauthorized)
    (map-set system-designs
      { project-id: project-id }
      {
        layout-design: layout,
        equipment-specifications: equipment,
        integration-requirements: integration,
        scalability-plan: scalability
      }
    )
    (ok true)
  )
)

(define-public (evaluate-vendor (project-id uint) (vendor-id uint) (name (string-ascii 100)) (tech-fit uint) (cost uint) (timeline uint) (support uint) (status (string-ascii 20)))
  (let
    (
      (project (unwrap! (map-get? automation-projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq (get client project) tx-sender) err-unauthorized)
    (map-set vendor-evaluations
      { project-id: project-id, vendor-id: vendor-id }
      {
        vendor-name: name,
        technology-fit: tech-fit,
        cost-estimate: cost,
        implementation-timeline: timeline,
        support-rating: support,
        recommendation-status: status
      }
    )
    (ok true)
  )
)

(define-public (update-implementation (project-id uint) (milestone (string-ascii 100)) (completion uint) (issues (string-utf8 500)) (changes uint))
  (let
    (
      (project (unwrap! (map-get? automation-projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq (get client project) tx-sender) err-unauthorized)
    (map-set implementation-tracking
      { project-id: project-id }
      {
        current-milestone: milestone,
        completion-percentage: completion,
        issues-log: issues,
        change-orders: changes,
        go-live-date: none
      }
    )
    (ok true)
  )
)

(define-public (mark-go-live (project-id uint))
  (let
    (
      (project (unwrap! (map-get? automation-projects { project-id: project-id }) err-not-found))
      (impl (unwrap! (map-get? implementation-tracking { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq (get client project) tx-sender) err-unauthorized)
    (map-set implementation-tracking
      { project-id: project-id }
      (merge impl { go-live-date: (some burn-block-height) })
    )
    (ok true)
  )
)

(define-read-only (get-project (project-id uint))
  (ok (map-get? automation-projects { project-id: project-id }))
)

(define-read-only (get-assessment (project-id uint))
  (ok (map-get? automation-assessments { project-id: project-id }))
)

(define-read-only (get-system-design (project-id uint))
  (ok (map-get? system-designs { project-id: project-id }))
)

(define-read-only (get-vendor-evaluation (project-id uint) (vendor-id uint))
  (ok (map-get? vendor-evaluations { project-id: project-id, vendor-id: vendor-id }))
)

(define-read-only (get-implementation-status (project-id uint))
  (ok (map-get? implementation-tracking { project-id: project-id }))
)

