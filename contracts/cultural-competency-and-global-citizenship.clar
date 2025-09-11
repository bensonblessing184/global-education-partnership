;; Cultural Competency and Global Citizenship Smart Contract
;; A comprehensive system for managing cultural competency assessments, global citizenship certifications,
;; and cross-cultural learning programs in educational settings.

;; Error Constants
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-INSUFFICIENT-SCORE (err u104))
(define-constant ERR-INVALID-COMPETENCY-LEVEL (err u105))
(define-constant ERR-PROGRAM-FULL (err u106))
(define-constant ERR-NOT-ENROLLED (err u107))
(define-constant ERR-INVALID-MILESTONE (err u108))

;; Contract Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-COMPETENCY-LEVEL u5)
(define-constant MIN-CERTIFICATION-SCORE u75)
(define-constant MAX-PROGRAM-CAPACITY u100)

;; Data Structures

;; Cultural Competency Profile
(define-map cultural-profiles
  { user-id: principal }
  {
    overall-score: uint,
    cultural-awareness-level: uint,
    language-proficiency: uint,
    cross-cultural-communication: uint,
    global-perspective: uint,
    empathy-index: uint,
    adaptation-skills: uint,
    last-assessment: uint,
    total-assessments: uint,
    created-at: uint
  }
)

;; Global Citizenship Certificates
(define-map citizenship-certificates
  { certificate-id: uint }
  {
    holder: principal,
    issue-date: uint,
    competency-score: uint,
    certification-level: uint,
    valid-until: uint,
    issuing-institution: (string-ascii 100),
    verification-hash: (string-ascii 64),
    is-active: bool
  }
)

;; Learning Programs
(define-map learning-programs
  { program-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    target-competency: uint,
    duration-weeks: uint,
    max-participants: uint,
    current-participants: uint,
    instructor: principal,
    start-date: uint,
    end-date: uint,
    is-active: bool,
    completion-reward: uint
  }
)

;; Program Enrollments
(define-map program-enrollments
  { program-id: uint, participant: principal }
  {
    enrollment-date: uint,
    progress-percentage: uint,
    milestones-completed: uint,
    current-module: uint,
    is-completed: bool,
    final-score: uint
  }
)

;; Cultural Milestones
(define-map cultural-milestones
  { milestone-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 300),
    required-score: uint,
    competency-category: (string-ascii 50),
    reward-points: uint,
    is-active: bool
  }
)

;; User Achievements
(define-map user-achievements
  { user-id: principal, milestone-id: uint }
  {
    achieved-date: uint,
    score-achieved: uint,
    verification-status: bool,
    reward-claimed: bool
  }
)

;; Assessment Records
(define-map assessment-records
  { assessment-id: uint }
  {
    user-id: principal,
    assessment-type: (string-ascii 50),
    score: uint,
    max-score: uint,
    competency-areas: (list 10 uint),
    feedback: (string-ascii 500),
    assessor: principal,
    date: uint,
    is-verified: bool
  }
)

;; Counter Variables
(define-data-var next-certificate-id uint u1)
(define-data-var next-program-id uint u1)
(define-data-var next-milestone-id uint u1)
(define-data-var next-assessment-id uint u1)

;; Read-Only Functions

;; Get user's cultural competency profile
(define-read-only (get-cultural-profile (user-id principal))
  (map-get? cultural-profiles { user-id: user-id })
)

;; Get certificate details
(define-read-only (get-certificate (certificate-id uint))
  (map-get? citizenship-certificates { certificate-id: certificate-id })
)

;; Get learning program details
(define-read-only (get-learning-program (program-id uint))
  (map-get? learning-programs { program-id: program-id })
)

;; Check user enrollment in program
(define-read-only (get-enrollment-status (program-id uint) (participant principal))
  (map-get? program-enrollments { program-id: program-id, participant: participant })
)

;; Get cultural milestone details
(define-read-only (get-milestone (milestone-id uint))
  (map-get? cultural-milestones { milestone-id: milestone-id })
)

;; Check user achievement
(define-read-only (get-user-achievement (user-id principal) (milestone-id uint))
  (map-get? user-achievements { user-id: user-id, milestone-id: milestone-id })
)

;; Get assessment record
(define-read-only (get-assessment-record (assessment-id uint))
  (map-get? assessment-records { assessment-id: assessment-id })
)

;; Check if user qualifies for certification
(define-read-only (check-certification-eligibility (user-id principal))
  (match (map-get? cultural-profiles { user-id: user-id })
    profile (>= (get overall-score profile) MIN-CERTIFICATION-SCORE)
    false
  )
)

;; Calculate competency level based on score
(define-read-only (calculate-competency-level (score uint))
  (if (<= score u20)
    u1
    (if (<= score u40)
      u2
      (if (<= score u60)
        u3
        (if (<= score u80)
          u4
          u5
        )
      )
    )
  )
)

;; Public Functions

;; Create or update cultural competency profile
(define-public (create-cultural-profile 
  (cultural-awareness uint)
  (language-proficiency uint) 
  (cross-cultural-communication uint)
  (global-perspective uint)
  (empathy-index uint)
  (adaptation-skills uint)
)
  (let (
    (overall-score (/ (+ cultural-awareness language-proficiency cross-cultural-communication 
                        global-perspective empathy-index adaptation-skills) u6))
    (existing-profile (map-get? cultural-profiles { user-id: tx-sender }))
  )
    (asserts! (and (<= cultural-awareness u100) (<= language-proficiency u100)
                   (<= cross-cultural-communication u100) (<= global-perspective u100)
                   (<= empathy-index u100) (<= adaptation-skills u100)) ERR-INVALID-INPUT)
    
    (map-set cultural-profiles { user-id: tx-sender }
      {
        overall-score: overall-score,
        cultural-awareness-level: cultural-awareness,
        language-proficiency: language-proficiency,
        cross-cultural-communication: cross-cultural-communication,
        global-perspective: global-perspective,
        empathy-index: empathy-index,
        adaptation-skills: adaptation-skills,
        last-assessment: block-height,
        total-assessments: (+ (default-to u0 (get total-assessments existing-profile)) u1),
        created-at: (default-to block-height (get created-at existing-profile))
      }
    )
    (ok overall-score)
  )
)

;; Issue global citizenship certificate
(define-public (issue-certificate (recipient principal) (institution (string-ascii 100)))
  (let (
    (certificate-id (var-get next-certificate-id))
    (profile (unwrap! (map-get? cultural-profiles { user-id: recipient }) ERR-NOT-FOUND))
  )
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (>= (get overall-score profile) MIN-CERTIFICATION-SCORE)) ERR-INSUFFICIENT-SCORE)
    
    (map-set citizenship-certificates { certificate-id: certificate-id }
      {
        holder: recipient,
        issue-date: block-height,
        competency-score: (get overall-score profile),
        certification-level: (calculate-competency-level (get overall-score profile)),
        valid-until: (+ block-height u52560), ;; Valid for ~1 year (assuming 10 min blocks)
        issuing-institution: institution,
        verification-hash: "placeholder-hash", ;; In real implementation, this would be a proper hash
        is-active: true
      }
    )
    (var-set next-certificate-id (+ certificate-id u1))
    (ok certificate-id)
  )
)

;; Create learning program
(define-public (create-learning-program 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (target-competency uint)
  (duration-weeks uint)
  (max-participants uint)
  (start-date uint)
  (completion-reward uint)
)
  (let (
    (program-id (var-get next-program-id))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (and (<= target-competency MAX-COMPETENCY-LEVEL) 
                   (<= max-participants MAX-PROGRAM-CAPACITY)
                   (> duration-weeks u0)) ERR-INVALID-INPUT)
    
    (map-set learning-programs { program-id: program-id }
      {
        title: title,
        description: description,
        target-competency: target-competency,
        duration-weeks: duration-weeks,
        max-participants: max-participants,
        current-participants: u0,
        instructor: tx-sender,
        start-date: start-date,
        end-date: (+ start-date (* duration-weeks u1008)), ;; Assuming 1008 blocks per week
        is-active: true,
        completion-reward: completion-reward
      }
    )
    (var-set next-program-id (+ program-id u1))
    (ok program-id)
  )
)

;; Enroll in learning program
(define-public (enroll-in-program (program-id uint))
  (let (
    (program (unwrap! (map-get? learning-programs { program-id: program-id }) ERR-NOT-FOUND))
    (existing-enrollment (map-get? program-enrollments { program-id: program-id, participant: tx-sender }))
  )
    (asserts! (is-none existing-enrollment) ERR-ALREADY-EXISTS)
    (asserts! (get is-active program) ERR-NOT-FOUND)
    (asserts! (< (get current-participants program) (get max-participants program)) ERR-PROGRAM-FULL)
    
    ;; Update program participant count
    (map-set learning-programs { program-id: program-id }
      (merge program { current-participants: (+ (get current-participants program) u1) })
    )
    
    ;; Create enrollment record
    (map-set program-enrollments { program-id: program-id, participant: tx-sender }
      {
        enrollment-date: block-height,
        progress-percentage: u0,
        milestones-completed: u0,
        current-module: u1,
        is-completed: false,
        final-score: u0
      }
    )
    (ok true)
  )
)

;; Update learning progress
(define-public (update-progress (program-id uint) (participant principal) (progress uint) (module-completed uint))
  (let (
    (program (unwrap! (map-get? learning-programs { program-id: program-id }) ERR-NOT-FOUND))
    (enrollment (unwrap! (map-get? program-enrollments { program-id: program-id, participant: participant }) ERR-NOT-ENROLLED))
  )
    (asserts! (is-eq tx-sender (get instructor program)) ERR-UNAUTHORIZED)
    (asserts! (<= progress u100) ERR-INVALID-INPUT)
    
    (map-set program-enrollments { program-id: program-id, participant: participant }
      (merge enrollment {
        progress-percentage: progress,
        current-module: module-completed,
        is-completed: (>= progress u100)
      })
    )
    (ok true)
  )
)

;; Create cultural milestone
(define-public (create-milestone 
  (title (string-ascii 100))
  (description (string-ascii 300))
  (required-score uint)
  (category (string-ascii 50))
  (reward-points uint)
)
  (let (
    (milestone-id (var-get next-milestone-id))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (<= required-score u100) ERR-INVALID-INPUT)
    
    (map-set cultural-milestones { milestone-id: milestone-id }
      {
        title: title,
        description: description,
        required-score: required-score,
        competency-category: category,
        reward-points: reward-points,
        is-active: true
      }
    )
    (var-set next-milestone-id (+ milestone-id u1))
    (ok milestone-id)
  )
)

;; Achieve milestone
(define-public (achieve-milestone (milestone-id uint) (user-score uint))
  (let (
    (milestone (unwrap! (map-get? cultural-milestones { milestone-id: milestone-id }) ERR-NOT-FOUND))
    (profile (unwrap! (map-get? cultural-profiles { user-id: tx-sender }) ERR-NOT-FOUND))
    (existing-achievement (map-get? user-achievements { user-id: tx-sender, milestone-id: milestone-id }))
  )
    (asserts! (is-none existing-achievement) ERR-ALREADY-EXISTS)
    (asserts! (get is-active milestone) ERR-INVALID-MILESTONE)
    (asserts! (>= user-score (get required-score milestone)) ERR-INSUFFICIENT-SCORE)
    (asserts! (>= (get overall-score profile) (get required-score milestone)) ERR-INSUFFICIENT-SCORE)
    
    (map-set user-achievements { user-id: tx-sender, milestone-id: milestone-id }
      {
        achieved-date: block-height,
        score-achieved: user-score,
        verification-status: true,
        reward-claimed: false
      }
    )
    (ok true)
  )
)

;; Record assessment
(define-public (record-assessment 
  (user-id principal)
  (assessment-type (string-ascii 50))
  (score uint)
  (max-score uint)
  (competency-areas (list 10 uint))
  (feedback (string-ascii 500))
)
  (let (
    (assessment-id (var-get next-assessment-id))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (<= score max-score) ERR-INVALID-INPUT)
    
    (map-set assessment-records { assessment-id: assessment-id }
      {
        user-id: user-id,
        assessment-type: assessment-type,
        score: score,
        max-score: max-score,
        competency-areas: competency-areas,
        feedback: feedback,
        assessor: tx-sender,
        date: block-height,
        is-verified: true
      }
    )
    (var-set next-assessment-id (+ assessment-id u1))
    (ok assessment-id)
  )
)

;; Deactivate certificate
(define-public (deactivate-certificate (certificate-id uint))
  (let (
    (certificate (unwrap! (map-get? citizenship-certificates { certificate-id: certificate-id }) ERR-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    
    (map-set citizenship-certificates { certificate-id: certificate-id }
      (merge certificate { is-active: false })
    )
    (ok true)
  )
)

;; Initialize contract with basic milestones
(define-private (initialize-contract)
  (begin
    ;; Create basic cultural competency milestones
    (unwrap-panic (create-milestone "Cultural Awareness Beginner" "Demonstrates basic understanding of cultural differences" u25 "awareness" u10))
    (unwrap-panic (create-milestone "Language Bridge Builder" "Shows proficiency in cross-cultural communication" u50 "communication" u20))
    (unwrap-panic (create-milestone "Global Citizen" "Exhibits comprehensive global perspective and empathy" u75 "citizenship" u50))
    (ok true)
  )
)

;; Initialize contract on deployment
(initialize-contract)
