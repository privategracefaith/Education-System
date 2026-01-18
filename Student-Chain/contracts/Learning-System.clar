;; Educational Credentials Blockchain Platform Smart Contract
;; A comprehensive decentralized system for managing academic courses, tracking learner progress,
;; issuing blockchain-verified certificates, and maintaining immutable educational achievement records

;; Error codes for operation validation and access control
(define-constant ERR-UNAUTHORIZED-ACCESS (err u1000))
(define-constant ERR-RESOURCE-NOT-FOUND (err u1001))
(define-constant ERR-DUPLICATE-ENTRY-EXISTS (err u1002))
(define-constant ERR-INVALID-INPUT-DATA (err u1003))
(define-constant ERR-INSUFFICIENT-BALANCE (err u1004))
(define-constant ERR-COURSE-INACTIVE (err u1005))
(define-constant ERR-PREREQUISITES-NOT-MET (err u1006))
(define-constant ERR-ACHIEVEMENT-DISABLED (err u1007))
(define-constant ERR-SCORE-OUT-OF-RANGE (err u1008))
(define-constant ERR-ENROLLMENT-CAPACITY-REACHED (err u1009))

;; System configuration constants
(define-constant contract-owner tx-sender)
(define-constant max-title-length u100)
(define-constant max-description-length u500)
(define-constant passing-grade-threshold u60)
(define-constant max-score-value u100)

;; Global state variables for tracking system-wide identifiers
(define-data-var course-id-counter uint u0)
(define-data-var achievement-id-counter uint u0)
(define-data-var certificate-id-counter uint u0)
(define-data-var system-maintenance-enabled bool false)
(define-data-var enrollment-fee-amount uint u1000000)

;; Data map for storing comprehensive course information
(define-map educational-courses
  { course-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    instructor: principal,
    credits: uint,
    difficulty-level: (string-ascii 20),
    prerequisites: (list 10 uint),
    max-students: uint,
    enrolled-count: uint,
    is-active: bool,
    created-at: uint,
    updated-at: uint
  }
)

;; Data map for tracking student enrollment and progress in courses
(define-map learner-enrollments
  { student: principal, course-id: uint }
  {
    enrolled-at: uint,
    progress-percent: uint,
    status: (string-ascii 20),
    final-score: (optional uint),
    completed-at: (optional uint)
  }
)

;; Data map for defining achievement types and criteria
(define-map achievement-definitions
  { achievement-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    category: (string-ascii 50),
    points: uint,
    requirements: (string-ascii 300),
    is-active: bool,
    creator: principal,
    created-at: uint
  }
)

;; Data map for tracking individual student achievements
(define-map student-achievements
  { student: principal, achievement-id: uint }
  {
    earned-at: uint,
    verified-by: principal,
    score: uint,
    notes: (optional (string-ascii 200))
  }
)

;; Data map for storing issued digital certificates
(define-map digital-certificates
  { certificate-id: uint }
  {
    recipient: principal,
    course-id: uint,
    achievement-id: (optional uint),
    issuer: principal,
    issued-at: uint,
    grade: (string-ascii 10),
    score: uint,
    verification-hash: (string-ascii 64),
    is-revoked: bool
  }
)

;; Data map for comprehensive student profile and statistics
(define-map student-profiles
  { student: principal }
  {
    total-credits: uint,
    achievement-count: uint,
    experience-points: uint,
    level: uint,
    joined-at: uint,
    last-active: uint,
    reputation: uint
  }
)

;; Data map for instructor credentials and performance metrics
(define-map instructor-profiles
  { instructor: principal }
  {
    courses-created: uint,
    students-taught: uint,
    average-rating: uint,
    joined-at: uint,
    is-verified: bool,
    specializations: (list 5 (string-ascii 50))
  }
)

;; Data map for storing student course reviews and ratings
(define-map course-reviews
  { student: principal, course-id: uint }
  {
    rating: uint,
    feedback: (optional (string-ascii 300)),
    submitted-at: uint
  }
)

;; Validates that the transaction sender is the contract owner
(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

;; Validates that the transaction sender owns the specified course
(define-private (is-course-instructor (course-id uint))
  (match (map-get? educational-courses { course-id: course-id })
    course-info (is-eq tx-sender (get instructor course-info))
    false
  )
)

;; Checks if the system is currently operational
(define-private (is-system-operational)
  (not (var-get system-maintenance-enabled))
)

;; Validates description string length
(define-private (is-valid-description (text (string-ascii 500)))
  (and (> (len text) u0) (<= (len text) u500))
)

;; Validates title string length
(define-private (is-valid-title (text (string-ascii 100)))
  (and (> (len text) u0) (<= (len text) u100))
)

;; Validates category string length
(define-private (is-valid-category (text (string-ascii 50)))
  (and (> (len text) u0) (<= (len text) u50))
)

;; Validates difficulty level string length
(define-private (is-valid-difficulty (text (string-ascii 20)))
  (and (> (len text) u0) (<= (len text) u20))
)

;; Validates requirements string length
(define-private (is-valid-requirements (text (string-ascii 300)))
  (and (> (len text) u0) (<= (len text) u300))
)

;; Validates grade string length
(define-private (is-valid-grade (text (string-ascii 10)))
  (and (> (len text) u0) (<= (len text) u10))
)

;; Validates course identifier is within valid range
(define-private (is-valid-course-id (id uint))
  (and (> id u0) (<= id (var-get course-id-counter)))
)

;; Validates achievement identifier is within valid range
(define-private (is-valid-achievement-id (id uint))
  (and (> id u0) (<= id (var-get achievement-id-counter)))
)

;; Validates certificate identifier is within valid range
(define-private (is-valid-certificate-id (id uint))
  (and (> id u0) (<= id (var-get certificate-id-counter)))
)

;; Validates rating value is between 1 and 5
(define-private (is-valid-rating (value uint))
  (and (>= value u1) (<= value u5))
)

;; Validates progress percentage is between 0 and 100
(define-private (is-valid-progress (value uint))
  (<= value u100)
)

;; Validates fee amount is non-negative
(define-private (is-valid-fee (amount uint))
  (>= amount u0)
)

;; Validates principal address is not the burn address
(define-private (is-valid-principal (user principal))
  (not (is-eq user 'ST000000000000000000002AMW42H))
)

;; Validates prerequisite list length
(define-private (is-valid-prerequisite-list (prereqs (list 10 uint)))
  (<= (len prereqs) u10)
)

;; Validates optional feedback string
(define-private (is-valid-optional-feedback (text (optional (string-ascii 300))))
  (match text
    content (and (> (len content) u0) (<= (len content) u300))
    true
  )
)

;; Validates optional notes string
(define-private (is-valid-optional-notes (text (optional (string-ascii 200))))
  (match text
    content (and (> (len content) u0) (<= (len content) u200))
    true
  )
)

;; Returns the current blockchain height as timestamp
(define-private (get-current-timestamp)
  block-height
)

;; Calculates academic level based on total experience points
(define-private (calculate-level (points uint))
  (if (>= points u10000)
    u5
    (if (>= points u5000)
      u4
      (if (>= points u2000)
        u3
        (if (>= points u500)
          u2
          u1
        )
      )
    )
  )
)

;; Generates a unique verification hash for certificates
(define-private (generate-verification-hash (student principal) (course-id uint) (score uint))
  (int-to-ascii (+ (+ course-id score) (get-current-timestamp)))
)

;; Validates that a score is within acceptable range
(define-private (is-score-valid (score uint))
  (and (>= score u0) (<= score max-score-value))
)

;; Checks if all prerequisite courses have been completed by student
(define-private (has-completed-prerequisites (student principal) (prereq-list (list 10 uint)))
  (fold check-single-prerequisite prereq-list true)
)

;; Helper function to verify completion of a single prerequisite course
(define-private (check-single-prerequisite (course-id uint) (result bool))
  (and result
    (match (map-get? learner-enrollments { student: tx-sender, course-id: course-id })
      enrollment (is-eq (get status enrollment) "completed")
      false
    )
  )
)

;; Creates a new course in the educational platform
(define-public (create-course 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (credits uint)
  (difficulty (string-ascii 20))
  (prereqs (list 10 uint))
  (capacity uint)
)
  (let
    (
      (new-id (+ (var-get course-id-counter) u1))
      (timestamp (get-current-timestamp))
    )
    (asserts! (is-system-operational) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-title title) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-description description) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-difficulty difficulty) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-prerequisite-list prereqs) ERR-INVALID-INPUT-DATA)
    (asserts! (> credits u0) ERR-INVALID-INPUT-DATA)
    (asserts! (> capacity u0) ERR-INVALID-INPUT-DATA)

    (map-set educational-courses
      { course-id: new-id }
      {
        title: title,
        description: description,
        instructor: tx-sender,
        credits: credits,
        difficulty-level: difficulty,
        prerequisites: prereqs,
        max-students: capacity,
        enrolled-count: u0,
        is-active: true,
        created-at: timestamp,
        updated-at: timestamp
      }
    )

    (map-set instructor-profiles
      { instructor: tx-sender }
      (merge
        (default-to 
          {
            courses-created: u0,
            students-taught: u0,
            average-rating: u0,
            joined-at: timestamp,
            is-verified: false,
            specializations: (list)
          }
          (map-get? instructor-profiles { instructor: tx-sender })
        )
        { 
          courses-created: (+ (default-to u0 (get courses-created (map-get? instructor-profiles { instructor: tx-sender }))) u1)
        }
      )
    )

    (var-set course-id-counter new-id)
    (ok new-id)
  )
)

;; Updates existing course details and status
(define-public (update-course
  (course-id uint)
  (new-title (string-ascii 100))
  (new-description (string-ascii 500))
  (active-status bool)
)
  (let
    (
      (course-info (unwrap! (map-get? educational-courses { course-id: course-id }) ERR-RESOURCE-NOT-FOUND))
    )
    (asserts! (is-valid-course-id course-id) ERR-INVALID-INPUT-DATA)
    (asserts! (is-course-instructor course-id) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-title new-title) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-description new-description) ERR-INVALID-INPUT-DATA)

    (map-set educational-courses
      { course-id: course-id }
      (merge course-info {
        title: new-title,
        description: new-description,
        is-active: active-status,
        updated-at: (get-current-timestamp)
      })
    )
    (ok true)
  )
)

;; Enrolls a student in a specified course
(define-public (enroll-in-course (course-id uint))
  (let
    (
      (course-info (unwrap! (map-get? educational-courses { course-id: course-id }) ERR-RESOURCE-NOT-FOUND))
      (timestamp (get-current-timestamp))
      (balance (stx-get-balance tx-sender))
    )
    (asserts! (is-valid-course-id course-id) ERR-INVALID-INPUT-DATA)
    (asserts! (is-system-operational) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (get is-active course-info) ERR-COURSE-INACTIVE)
    (asserts! (< (get enrolled-count course-info) (get max-students course-info)) ERR-ENROLLMENT-CAPACITY-REACHED)
    (asserts! (>= balance (var-get enrollment-fee-amount)) ERR-INSUFFICIENT-BALANCE)
    (asserts! (is-none (map-get? learner-enrollments { student: tx-sender, course-id: course-id })) ERR-DUPLICATE-ENTRY-EXISTS)
    (asserts! (has-completed-prerequisites tx-sender (get prerequisites course-info)) ERR-PREREQUISITES-NOT-MET)

    (try! (stx-transfer? (var-get enrollment-fee-amount) tx-sender contract-owner))

    (map-set learner-enrollments
      { student: tx-sender, course-id: course-id }
      {
        enrolled-at: timestamp,
        progress-percent: u0,
        status: "enrolled",
        final-score: none,
        completed-at: none
      }
    )

    (map-set educational-courses
      { course-id: course-id }
      (merge course-info {
        enrolled-count: (+ (get enrolled-count course-info) u1)
      })
    )

    (map-set student-profiles
      { student: tx-sender }
      (merge
        (default-to 
          {
            total-credits: u0,
            achievement-count: u0,
            experience-points: u0,
            level: u1,
            joined-at: timestamp,
            last-active: timestamp,
            reputation: u100
          }
          (map-get? student-profiles { student: tx-sender })
        )
        { last-active: timestamp }
      )
    )

    (ok true)
  )
)

;; Updates the progress percentage for a student's course enrollment
(define-public (update-progress (student principal) (course-id uint) (progress uint))
  (let
    (
      (enrollment (unwrap! (map-get? learner-enrollments { student: student, course-id: course-id }) ERR-RESOURCE-NOT-FOUND))
    )
    (asserts! (is-valid-principal student) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-course-id course-id) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-progress progress) ERR-INVALID-INPUT-DATA)
    (asserts! (is-course-instructor course-id) ERR-UNAUTHORIZED-ACCESS)

    (map-set learner-enrollments
      { student: student, course-id: course-id }
      (merge enrollment {
        progress-percent: progress,
        status: (if (>= progress u100) "completed" "in-progress")
      })
    )
    (ok true)
  )
)

;; Creates a new achievement type that can be awarded to students
(define-public (create-achievement
  (title (string-ascii 100))
  (description (string-ascii 500))
  (category (string-ascii 50))
  (points uint)
  (requirements (string-ascii 300))
)
  (let
    (
      (new-id (+ (var-get achievement-id-counter) u1))
      (timestamp (get-current-timestamp))
    )
    (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-title title) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-description description) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-category category) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-requirements requirements) ERR-INVALID-INPUT-DATA)
    (asserts! (> points u0) ERR-INVALID-INPUT-DATA)

    (map-set achievement-definitions
      { achievement-id: new-id }
      {
        title: title,
        description: description,
        category: category,
        points: points,
        requirements: requirements,
        is-active: true,
        creator: tx-sender,
        created-at: timestamp
      }
    )

    (var-set achievement-id-counter new-id)
    (ok new-id)
  )
)

;; Awards an achievement to a student with a performance score
(define-public (award-achievement (student principal) (achievement-id uint) (score uint) (notes (optional (string-ascii 200))))
  (let
    (
      (achievement-info (unwrap! (map-get? achievement-definitions { achievement-id: achievement-id }) ERR-RESOURCE-NOT-FOUND))
      (timestamp (get-current-timestamp))
      (profile (default-to 
        {
          total-credits: u0,
          achievement-count: u0,
          experience-points: u0,
          level: u1,
          joined-at: timestamp,
          last-active: timestamp,
          reputation: u100
        }
        (map-get? student-profiles { student: student })
      ))
    )
    (asserts! (is-valid-principal student) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-achievement-id achievement-id) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-optional-notes notes) ERR-INVALID-INPUT-DATA)
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get creator achievement-info))) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (get is-active achievement-info) ERR-ACHIEVEMENT-DISABLED)
    (asserts! (is-score-valid score) ERR-SCORE-OUT-OF-RANGE)
    (asserts! (is-none (map-get? student-achievements { student: student, achievement-id: achievement-id })) ERR-DUPLICATE-ENTRY-EXISTS)

    (map-set student-achievements
      { student: student, achievement-id: achievement-id }
      {
        earned-at: timestamp,
        verified-by: tx-sender,
        score: score,
        notes: notes
      }
    )

    (let
      (
        (new-points (+ (get experience-points profile) (get points achievement-info)))
        (new-count (+ (get achievement-count profile) u1))
      )
      (map-set student-profiles
        { student: student }
        (merge profile {
          achievement-count: new-count,
          experience-points: new-points,
          level: (calculate-level new-points),
          last-active: timestamp
        })
      )
    )

    (ok true)
  )
)

;; Issues a verifiable digital certificate for course completion
(define-public (issue-certificate 
  (student principal) 
  (course-id uint) 
  (score uint)
  (grade (string-ascii 10))
)
  (let
    (
      (enrollment (unwrap! (map-get? learner-enrollments { student: student, course-id: course-id }) ERR-RESOURCE-NOT-FOUND))
      (course-info (unwrap! (map-get? educational-courses { course-id: course-id }) ERR-RESOURCE-NOT-FOUND))
      (new-id (+ (var-get certificate-id-counter) u1))
      (timestamp (get-current-timestamp))
      (hash (generate-verification-hash student course-id score))
    )
    (asserts! (is-valid-principal student) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-course-id course-id) ERR-INVALID-INPUT-DATA)
    (asserts! (is-course-instructor course-id) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-score-valid score) ERR-SCORE-OUT-OF-RANGE)
    (asserts! (>= score passing-grade-threshold) ERR-SCORE-OUT-OF-RANGE)
    (asserts! (is-valid-grade grade) ERR-INVALID-INPUT-DATA)

    (map-set digital-certificates
      { certificate-id: new-id }
      {
        recipient: student,
        course-id: course-id,
        achievement-id: none,
        issuer: tx-sender,
        issued-at: timestamp,
        grade: grade,
        score: score,
        verification-hash: hash,
        is-revoked: false
      }
    )

    (map-set learner-enrollments
      { student: student, course-id: course-id }
      (merge enrollment {
        status: "completed",
        final-score: (some score),
        completed-at: (some timestamp)
      })
    )

    (let
      (
        (profile (default-to 
          {
            total-credits: u0,
            achievement-count: u0,
            experience-points: u0,
            level: u1,
            joined-at: timestamp,
            last-active: timestamp,
            reputation: u100
          }
          (map-get? student-profiles { student: student })
        ))
      )
      (map-set student-profiles
        { student: student }
        (merge profile {
          total-credits: (+ (get total-credits profile) (get credits course-info)),
          last-active: timestamp
        })
      )
    )

    (var-set certificate-id-counter new-id)
    (ok new-id)
  )
)

;; Revokes a previously issued certificate
(define-public (revoke-certificate (certificate-id uint))
  (let
    (
      (cert-info (unwrap! (map-get? digital-certificates { certificate-id: certificate-id }) ERR-RESOURCE-NOT-FOUND))
    )
    (asserts! (is-valid-certificate-id certificate-id) ERR-INVALID-INPUT-DATA)
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get issuer cert-info))) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (not (get is-revoked cert-info)) ERR-RESOURCE-NOT-FOUND)

    (map-set digital-certificates
      { certificate-id: certificate-id }
      (merge cert-info { is-revoked: true })
    )
    (ok true)
  )
)

;; Allows students to submit ratings and feedback for completed courses
(define-public (submit-review (course-id uint) (rating uint) (feedback (optional (string-ascii 300))))
  (let
    (
      (enrollment (unwrap! (map-get? learner-enrollments { student: tx-sender, course-id: course-id }) ERR-RESOURCE-NOT-FOUND))
      (timestamp (get-current-timestamp))
    )
    (asserts! (is-valid-course-id course-id) ERR-INVALID-INPUT-DATA)
    (asserts! (is-system-operational) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-rating rating) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-optional-feedback feedback) ERR-INVALID-INPUT-DATA)
    (asserts! (is-eq (get status enrollment) "completed") ERR-UNAUTHORIZED-ACCESS)

    (map-set course-reviews
      { student: tx-sender, course-id: course-id }
      {
        rating: rating,
        feedback: feedback,
        submitted-at: timestamp
      }
    )
    (ok true)
  )
)

;; Enables maintenance mode to pause platform operations
(define-public (enable-maintenance)
  (begin
    (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (var-set system-maintenance-enabled true)
    (ok true)
  )
)

;; Disables maintenance mode to resume platform operations
(define-public (disable-maintenance)
  (begin
    (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (var-set system-maintenance-enabled false)
    (ok true)
  )
)

;; Updates the enrollment fee required to join courses
(define-public (set-enrollment-fee (new-fee uint))
  (begin
    (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-fee new-fee) ERR-INVALID-INPUT-DATA)
    (var-set enrollment-fee-amount new-fee)
    (ok true)
  )
)

;; Verifies an instructor's credentials on the platform
(define-public (verify-instructor (instructor principal))
  (let
    (
      (profile (unwrap! (map-get? instructor-profiles { instructor: instructor }) ERR-RESOURCE-NOT-FOUND))
    )
    (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-principal instructor) ERR-INVALID-INPUT-DATA)
    
    (map-set instructor-profiles
      { instructor: instructor }
      (merge profile { is-verified: true })
    )
    (ok true)
  )
)

;; Retrieves detailed information about a specific course
(define-read-only (get-course (course-id uint))
  (map-get? educational-courses { course-id: course-id })
)

;; Retrieves enrollment details for a student in a specific course
(define-read-only (get-enrollment (student principal) (course-id uint))
  (map-get? learner-enrollments { student: student, course-id: course-id })
)

;; Retrieves achievement definition details
(define-read-only (get-achievement (achievement-id uint))
  (map-get? achievement-definitions { achievement-id: achievement-id })
)

;; Retrieves a student's earned achievement record
(define-read-only (get-student-achievement (student principal) (achievement-id uint))
  (map-get? student-achievements { student: student, achievement-id: achievement-id })
)

;; Retrieves certificate information by ID
(define-read-only (get-certificate (certificate-id uint))
  (map-get? digital-certificates { certificate-id: certificate-id })
)

;; Retrieves complete student profile data
(define-read-only (get-student-profile (student principal))
  (map-get? student-profiles { student: student })
)

;; Retrieves complete instructor profile data
(define-read-only (get-instructor-profile (instructor principal))
  (map-get? instructor-profiles { instructor: instructor })
)

;; Retrieves a student's review for a specific course
(define-read-only (get-review (student principal) (course-id uint))
  (map-get? course-reviews { student: student, course-id: course-id })
)

;; Retrieves platform-wide statistics and configuration
(define-read-only (get-platform-stats)
  {
    owner: contract-owner,
    maintenance-mode: (var-get system-maintenance-enabled),
    enrollment-fee: (var-get enrollment-fee-amount),
    total-courses: (var-get course-id-counter),
    total-achievements: (var-get achievement-id-counter),
    total-certificates: (var-get certificate-id-counter)
  }
)

;; Verifies the authenticity and validity of a certificate
(define-read-only (verify-certificate (certificate-id uint))
  (match (map-get? digital-certificates { certificate-id: certificate-id })
    cert-info 
      (ok {
        is-valid: (not (get is-revoked cert-info)),
        recipient: (get recipient cert-info),
        course: (get course-id cert-info),
        score: (get score cert-info),
        issued-at: (get issued-at cert-info),
        hash: (get verification-hash cert-info)
      })
    ERR-RESOURCE-NOT-FOUND
  )
)