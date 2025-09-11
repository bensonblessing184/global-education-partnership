;; International Collaboration and Exchange Smart Contract
;; A comprehensive system for managing educational exchanges, partnership agreements,
;; and collaborative projects between international institutions.

;; Error Constants
(define-constant ERR-UNAUTHORIZED (err u200))
(define-constant ERR-NOT-FOUND (err u201))
(define-constant ERR-ALREADY-EXISTS (err u202))
(define-constant ERR-INVALID-INPUT (err u203))
(define-constant ERR-PROGRAM-FULL (err u204))
(define-constant ERR-NOT-ELIGIBLE (err u205))
(define-constant ERR-EXPIRED (err u206))
(define-constant ERR-INVALID-STATUS (err u207))
(define-constant ERR-INSUFFICIENT-FUNDS (err u208))
(define-constant ERR-INVALID-DATE (err u209))

;; Contract Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-EXCHANGE-DURATION u52) ;; Maximum 52 weeks (1 year)
(define-constant MIN-PARTNERSHIP-DURATION u12) ;; Minimum 12 weeks
(define-constant MAX-PROJECT-PARTICIPANTS u50)
(define-constant MAX-INSTITUTIONS-PER-PARTNERSHIP u10)

;; Data Structures

;; Educational Institutions
(define-map institutions
  { institution-id: uint }
  {
    name: (string-ascii 100),
    country: (string-ascii 50),
    accreditation: (string-ascii 100),
    contact-person: principal,
    established-date: uint,
    specializations: (list 10 (string-ascii 50)),
    rating: uint,
    is-active: bool,
    total-exchanges: uint,
    total-partnerships: uint
  }
)

;; Exchange Programs
(define-map exchange-programs
  { program-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    host-institution: uint,
    partner-institution: uint,
    program-type: (string-ascii 50), ;; "student", "faculty", "research"
    duration-weeks: uint,
    max-participants: uint,
    current-participants: uint,
    requirements: (string-ascii 300),
    start-date: uint,
    end-date: uint,
    application-deadline: uint,
    cost-per-participant: uint,
    scholarship-available: bool,
    is-active: bool
  }
)

;; Exchange Applications
(define-map exchange-applications
  { application-id: uint }
  {
    program-id: uint,
    applicant: principal,
    applicant-type: (string-ascii 20), ;; "student", "faculty"
    home-institution: uint,
    application-date: uint,
    status: (string-ascii 20), ;; "pending", "approved", "rejected", "completed"
    documents-submitted: (list 10 (string-ascii 100)),
    review-score: uint,
    reviewer: principal,
    approval-date: uint,
    completion-date: uint
  }
)

;; Partnership Agreements
(define-map partnership-agreements
  { partnership-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    lead-institution: uint,
    partner-institutions: (list 10 uint),
    partnership-type: (string-ascii 50), ;; "research", "exchange", "curriculum", "joint-degree"
    start-date: uint,
    end-date: uint,
    objectives: (string-ascii 500),
    deliverables: (list 10 (string-ascii 100)),
    budget: uint,
    status: (string-ascii 20), ;; "draft", "active", "completed", "terminated"
    progress-percentage: uint,
    impact-metrics: (list 5 uint),
    renewal-eligible: bool
  }
)

;; Collaborative Projects
(define-map collaborative-projects
  { project-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    lead-institution: uint,
    participating-institutions: (list 10 uint),
    project-type: (string-ascii 50), ;; "research", "curriculum", "technology", "cultural"
    principal-investigator: principal,
    co-investigators: (list 10 principal),
    start-date: uint,
    end-date: uint,
    budget: uint,
    funding-source: (string-ascii 100),
    status: (string-ascii 20), ;; "planning", "active", "completed", "cancelled"
    milestones: (list 10 (string-ascii 100)),
    publications: uint,
    participants-count: uint
  }
)

;; Resource Sharing
(define-map shared-resources
  { resource-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 300),
    resource-type: (string-ascii 50), ;; "curriculum", "research-data", "expertise", "facility"
    owner-institution: uint,
    shared-with: (list 10 uint),
    access-level: (string-ascii 20), ;; "public", "partner-only", "restricted"
    usage-cost: uint,
    availability-start: uint,
    availability-end: uint,
    terms-conditions: (string-ascii 500),
    usage-count: uint,
    is-active: bool
  }
)

;; Impact Metrics
(define-map program-impact
  { metric-id: uint }
  {
    program-id: uint,
    metric-type: (string-ascii 50), ;; "student-satisfaction", "academic-improvement", "cultural-integration"
    measurement-date: uint,
    score: uint,
    sample-size: uint,
    methodology: (string-ascii 200),
    feedback-summary: (string-ascii 500),
    recommendations: (string-ascii 300),
    measurer: principal
  }
)

;; Exchange Outcomes
(define-map exchange-outcomes
  { outcome-id: uint }
  {
    application-id: uint,
    participant: principal,
    program-id: uint,
    completion-status: (string-ascii 20), ;; "completed", "early-termination", "extended"
    academic-performance: uint,
    cultural-adaptation: uint,
    language-improvement: uint,
    network-connections: uint,
    career-impact: uint,
    satisfaction-rating: uint,
    testimonial: (string-ascii 500),
    would-recommend: bool
  }
)

;; Counter Variables
(define-data-var next-institution-id uint u1)
(define-data-var next-program-id uint u1)
(define-data-var next-application-id uint u1)
(define-data-var next-partnership-id uint u1)
(define-data-var next-project-id uint u1)
(define-data-var next-resource-id uint u1)
(define-data-var next-metric-id uint u1)
(define-data-var next-outcome-id uint u1)

;; Read-Only Functions

;; Get institution details
(define-read-only (get-institution (institution-id uint))
  (map-get? institutions { institution-id: institution-id })
)

;; Get exchange program details
(define-read-only (get-exchange-program (program-id uint))
  (map-get? exchange-programs { program-id: program-id })
)

;; Get application details
(define-read-only (get-application (application-id uint))
  (map-get? exchange-applications { application-id: application-id })
)

;; Get partnership details
(define-read-only (get-partnership (partnership-id uint))
  (map-get? partnership-agreements { partnership-id: partnership-id })
)

;; Get collaborative project details
(define-read-only (get-project (project-id uint))
  (map-get? collaborative-projects { project-id: project-id })
)

;; Get shared resource details
(define-read-only (get-resource (resource-id uint))
  (map-get? shared-resources { resource-id: resource-id })
)

;; Get impact metrics
(define-read-only (get-impact-metrics (metric-id uint))
  (map-get? program-impact { metric-id: metric-id })
)

;; Get exchange outcome
(define-read-only (get-exchange-outcome (outcome-id uint))
  (map-get? exchange-outcomes { outcome-id: outcome-id })
)

;; Check if institution is eligible for program
(define-read-only (check-program-eligibility (program-id uint) (institution-id uint))
  (match (map-get? exchange-programs { program-id: program-id })
    program (or (is-eq (get host-institution program) institution-id)
                (is-eq (get partner-institution program) institution-id))
    false
  )
)

;; Calculate partnership success score
(define-read-only (calculate-partnership-score (partnership-id uint))
  (match (map-get? partnership-agreements { partnership-id: partnership-id })
    partnership 
      (let (
        (progress (get progress-percentage partnership))
        (metrics (get impact-metrics partnership))
      )
        (if (> (len metrics) u0)
          (/ (fold + metrics u0) (len metrics))
          progress
        )
      )
    u0
  )
)

;; Public Functions

;; Register educational institution
(define-public (register-institution 
  (name (string-ascii 100))
  (country (string-ascii 50))
  (accreditation (string-ascii 100))
  (specializations (list 10 (string-ascii 50)))
)
  (let (
    (institution-id (var-get next-institution-id))
  )
    (map-set institutions { institution-id: institution-id }
      {
        name: name,
        country: country,
        accreditation: accreditation,
        contact-person: tx-sender,
        established-date: block-height,
        specializations: specializations,
        rating: u0,
        is-active: true,
        total-exchanges: u0,
        total-partnerships: u0
      }
    )
    (var-set next-institution-id (+ institution-id u1))
    (ok institution-id)
  )
)

;; Create exchange program
(define-public (create-exchange-program
  (title (string-ascii 100))
  (description (string-ascii 500))
  (host-institution uint)
  (partner-institution uint)
  (program-type (string-ascii 50))
  (duration-weeks uint)
  (max-participants uint)
  (requirements (string-ascii 300))
  (start-date uint)
  (application-deadline uint)
  (cost-per-participant uint)
  (scholarship-available bool)
)
  (let (
    (program-id (var-get next-program-id))
    (host-inst (unwrap! (map-get? institutions { institution-id: host-institution }) ERR-NOT-FOUND))
    (partner-inst (unwrap! (map-get? institutions { institution-id: partner-institution }) ERR-NOT-FOUND))
  )
    (asserts! (or (is-eq tx-sender (get contact-person host-inst))
                  (is-eq tx-sender (get contact-person partner-inst))
                  (is-eq tx-sender CONTRACT-OWNER)) ERR-UNAUTHORIZED)
    (asserts! (and (<= duration-weeks MAX-EXCHANGE-DURATION)
                   (> duration-weeks u0)
                   (> max-participants u0)
                   (> start-date application-deadline)) ERR-INVALID-INPUT)
    
    (map-set exchange-programs { program-id: program-id }
      {
        title: title,
        description: description,
        host-institution: host-institution,
        partner-institution: partner-institution,
        program-type: program-type,
        duration-weeks: duration-weeks,
        max-participants: max-participants,
        current-participants: u0,
        requirements: requirements,
        start-date: start-date,
        end-date: (+ start-date (* duration-weeks u1008)), ;; Assuming 1008 blocks per week
        application-deadline: application-deadline,
        cost-per-participant: cost-per-participant,
        scholarship-available: scholarship-available,
        is-active: true
      }
    )
    (var-set next-program-id (+ program-id u1))
    (ok program-id)
  )
)

;; Apply for exchange program
(define-public (apply-for-exchange
  (program-id uint)
  (applicant-type (string-ascii 20))
  (home-institution uint)
  (documents (list 10 (string-ascii 100)))
)
  (let (
    (application-id (var-get next-application-id))
    (program (unwrap! (map-get? exchange-programs { program-id: program-id }) ERR-NOT-FOUND))
    (home-inst (unwrap! (map-get? institutions { institution-id: home-institution }) ERR-NOT-FOUND))
  )
    (asserts! (get is-active program) ERR-NOT-FOUND)
    (asserts! (<= block-height (get application-deadline program)) ERR-EXPIRED)
    (asserts! (< (get current-participants program) (get max-participants program)) ERR-PROGRAM-FULL)
    (asserts! (check-program-eligibility program-id home-institution) ERR-NOT-ELIGIBLE)
    
    (map-set exchange-applications { application-id: application-id }
      {
        program-id: program-id,
        applicant: tx-sender,
        applicant-type: applicant-type,
        home-institution: home-institution,
        application-date: block-height,
        status: "pending",
        documents-submitted: documents,
        review-score: u0,
        reviewer: CONTRACT-OWNER,
        approval-date: u0,
        completion-date: u0
      }
    )
    (var-set next-application-id (+ application-id u1))
    (ok application-id)
  )
)

;; Review and approve/reject application
(define-public (review-application (application-id uint) (decision (string-ascii 20)) (score uint))
  (let (
    (application (unwrap! (map-get? exchange-applications { application-id: application-id }) ERR-NOT-FOUND))
    (program (unwrap! (map-get? exchange-programs { program-id: (get program-id application) }) ERR-NOT-FOUND))
    (host-inst (unwrap! (map-get? institutions { institution-id: (get host-institution program) }) ERR-NOT-FOUND))
  )
    (asserts! (or (is-eq tx-sender (get contact-person host-inst))
                  (is-eq tx-sender CONTRACT-OWNER)) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status application) "pending") ERR-INVALID-STATUS)
    (asserts! (<= score u100) ERR-INVALID-INPUT)
    
    ;; Update application
    (map-set exchange-applications { application-id: application-id }
      (merge application {
        status: decision,
        review-score: score,
        reviewer: tx-sender,
        approval-date: block-height
      })
    )
    
    ;; If approved, update program participant count
    (if (is-eq decision "approved")
      (map-set exchange-programs { program-id: (get program-id application) }
        (merge program { current-participants: (+ (get current-participants program) u1) })
      )
      true
    )
    (ok true)
  )
)

;; Create partnership agreement
(define-public (create-partnership
  (title (string-ascii 100))
  (description (string-ascii 500))
  (lead-institution uint)
  (partner-institutions (list 10 uint))
  (partnership-type (string-ascii 50))
  (start-date uint)
  (end-date uint)
  (objectives (string-ascii 500))
  (deliverables (list 10 (string-ascii 100)))
  (budget uint)
)
  (let (
    (partnership-id (var-get next-partnership-id))
    (lead-inst (unwrap! (map-get? institutions { institution-id: lead-institution }) ERR-NOT-FOUND))
  )
    (asserts! (or (is-eq tx-sender (get contact-person lead-inst))
                  (is-eq tx-sender CONTRACT-OWNER)) ERR-UNAUTHORIZED)
    (asserts! (and (> end-date start-date)
                   (>= (- end-date start-date) (* MIN-PARTNERSHIP-DURATION u1008))
                   (<= (len partner-institutions) MAX-INSTITUTIONS-PER-PARTNERSHIP)) ERR-INVALID-INPUT)
    
    (map-set partnership-agreements { partnership-id: partnership-id }
      {
        title: title,
        description: description,
        lead-institution: lead-institution,
        partner-institutions: partner-institutions,
        partnership-type: partnership-type,
        start-date: start-date,
        end-date: end-date,
        objectives: objectives,
        deliverables: deliverables,
        budget: budget,
        status: "draft",
        progress-percentage: u0,
        impact-metrics: (list),
        renewal-eligible: false
      }
    )
    (var-set next-partnership-id (+ partnership-id u1))
    (ok partnership-id)
  )
)

;; Activate partnership
(define-public (activate-partnership (partnership-id uint))
  (let (
    (partnership (unwrap! (map-get? partnership-agreements { partnership-id: partnership-id }) ERR-NOT-FOUND))
    (lead-inst (unwrap! (map-get? institutions { institution-id: (get lead-institution partnership) }) ERR-NOT-FOUND))
  )
    (asserts! (or (is-eq tx-sender (get contact-person lead-inst))
                  (is-eq tx-sender CONTRACT-OWNER)) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status partnership) "draft") ERR-INVALID-STATUS)
    
    (map-set partnership-agreements { partnership-id: partnership-id }
      (merge partnership { status: "active" })
    )
    
    ;; Update lead institution partnership count
    (map-set institutions { institution-id: (get lead-institution partnership) }
      (merge lead-inst { total-partnerships: (+ (get total-partnerships lead-inst) u1) })
    )
    (ok true)
  )
)

;; Create collaborative project
(define-public (create-collaborative-project
  (title (string-ascii 100))
  (description (string-ascii 500))
  (lead-institution uint)
  (participating-institutions (list 10 uint))
  (project-type (string-ascii 50))
  (co-investigators (list 10 principal))
  (start-date uint)
  (end-date uint)
  (budget uint)
  (funding-source (string-ascii 100))
  (milestones (list 10 (string-ascii 100)))
)
  (let (
    (project-id (var-get next-project-id))
    (lead-inst (unwrap! (map-get? institutions { institution-id: lead-institution }) ERR-NOT-FOUND))
  )
    (asserts! (or (is-eq tx-sender (get contact-person lead-inst))
                  (is-eq tx-sender CONTRACT-OWNER)) ERR-UNAUTHORIZED)
    (asserts! (and (> end-date start-date)
                   (<= (len participating-institutions) MAX-PROJECT-PARTICIPANTS)) ERR-INVALID-INPUT)
    
    (map-set collaborative-projects { project-id: project-id }
      {
        title: title,
        description: description,
        lead-institution: lead-institution,
        participating-institutions: participating-institutions,
        project-type: project-type,
        principal-investigator: tx-sender,
        co-investigators: co-investigators,
        start-date: start-date,
        end-date: end-date,
        budget: budget,
        funding-source: funding-source,
        status: "planning",
        milestones: milestones,
        publications: u0,
        participants-count: (+ (len participating-institutions) u1)
      }
    )
    (var-set next-project-id (+ project-id u1))
    (ok project-id)
  )
)

;; Share educational resource
(define-public (share-resource
  (title (string-ascii 100))
  (description (string-ascii 300))
  (resource-type (string-ascii 50))
  (owner-institution uint)
  (shared-with (list 10 uint))
  (access-level (string-ascii 20))
  (usage-cost uint)
  (availability-start uint)
  (availability-end uint)
  (terms-conditions (string-ascii 500))
)
  (let (
    (resource-id (var-get next-resource-id))
    (owner-inst (unwrap! (map-get? institutions { institution-id: owner-institution }) ERR-NOT-FOUND))
  )
    (asserts! (or (is-eq tx-sender (get contact-person owner-inst))
                  (is-eq tx-sender CONTRACT-OWNER)) ERR-UNAUTHORIZED)
    (asserts! (> availability-end availability-start) ERR-INVALID-DATE)
    
    (map-set shared-resources { resource-id: resource-id }
      {
        title: title,
        description: description,
        resource-type: resource-type,
        owner-institution: owner-institution,
        shared-with: shared-with,
        access-level: access-level,
        usage-cost: usage-cost,
        availability-start: availability-start,
        availability-end: availability-end,
        terms-conditions: terms-conditions,
        usage-count: u0,
        is-active: true
      }
    )
    (var-set next-resource-id (+ resource-id u1))
    (ok resource-id)
  )
)

;; Record exchange outcome
(define-public (record-exchange-outcome
  (application-id uint)
  (completion-status (string-ascii 20))
  (academic-performance uint)
  (cultural-adaptation uint)
  (language-improvement uint)
  (network-connections uint)
  (career-impact uint)
  (satisfaction-rating uint)
  (testimonial (string-ascii 500))
  (would-recommend bool)
)
  (let (
    (outcome-id (var-get next-outcome-id))
    (application (unwrap! (map-get? exchange-applications { application-id: application-id }) ERR-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get applicant application)) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status application) "approved") ERR-INVALID-STATUS)
    (asserts! (and (<= academic-performance u100) (<= cultural-adaptation u100)
                   (<= language-improvement u100) (<= network-connections u100)
                   (<= career-impact u100) (<= satisfaction-rating u100)) ERR-INVALID-INPUT)
    
    (map-set exchange-outcomes { outcome-id: outcome-id }
      {
        application-id: application-id,
        participant: tx-sender,
        program-id: (get program-id application),
        completion-status: completion-status,
        academic-performance: academic-performance,
        cultural-adaptation: cultural-adaptation,
        language-improvement: language-improvement,
        network-connections: network-connections,
        career-impact: career-impact,
        satisfaction-rating: satisfaction-rating,
        testimonial: testimonial,
        would-recommend: would-recommend
      }
    )
    
    ;; Update application status to completed
    (map-set exchange-applications { application-id: application-id }
      (merge application { 
        status: "completed",
        completion-date: block-height 
      })
    )
    (var-set next-outcome-id (+ outcome-id u1))
    (ok outcome-id)
  )
)

;; Update partnership progress
(define-public (update-partnership-progress (partnership-id uint) (progress uint) (metrics (list 5 uint)))
  (let (
    (partnership (unwrap! (map-get? partnership-agreements { partnership-id: partnership-id }) ERR-NOT-FOUND))
    (lead-inst (unwrap! (map-get? institutions { institution-id: (get lead-institution partnership) }) ERR-NOT-FOUND))
  )
    (asserts! (or (is-eq tx-sender (get contact-person lead-inst))
                  (is-eq tx-sender CONTRACT-OWNER)) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status partnership) "active") ERR-INVALID-STATUS)
    (asserts! (<= progress u100) ERR-INVALID-INPUT)
    
    (map-set partnership-agreements { partnership-id: partnership-id }
      (merge partnership {
        progress-percentage: progress,
        impact-metrics: metrics,
        status: (if (>= progress u100) "completed" "active"),
        renewal-eligible: (>= progress u75)
      })
    )
    (ok true)
  )
)

;; Initialize contract with sample data
(define-private (initialize-contract)
  (begin
    ;; Register a sample institution
    (unwrap-panic (register-institution "Global University" "International" "Accredited" (list "Technology" "Sciences")))
    (ok true)
  )
)

;; Initialize contract on deployment
(initialize-contract)
