;; LearnHub - Decentralized Learning Community Platform
;; A blockchain-based platform for study groups, learning logs,
;; and student achievement rewards

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; Token constants
(define-constant token-name "LearnHub Knowledge Token")
(define-constant token-symbol "LKT")
(define-constant token-decimals u6)
(define-constant token-max-supply u41000000000) ;; 41k tokens with 6 decimals

;; Reward amounts (in micro-tokens)
(define-constant reward-session u1900000) ;; 1.9 LKT
(define-constant reward-group u2400000) ;; 2.4 LKT
(define-constant reward-achievement u8800000) ;; 8.8 LKT

;; Data variables
(define-data-var total-supply uint u0)
(define-data-var next-group-id uint u1)
(define-data-var next-session-id uint u1)

;; Token balances
(define-map token-balances principal uint)

;; Student profiles
(define-map student-profiles
  principal
  {
    username: (string-ascii 24),
    study-focus: (string-ascii 12), ;; "math", "science", "language", "arts", "mixed"
    sessions-logged: uint,
    groups-created: uint,
    topics-mastered: uint,
    student-level: uint, ;; 1-5
    join-date: uint
  }
)

;; Study groups
(define-map study-groups
  uint
  {
    group-name: (string-ascii 36),
    location: (string-ascii 26),
    group-type: (string-ascii 12), ;; "online", "library", "campus", "hybrid"
    max-members: uint, ;; maximum participants
    difficulty: (string-ascii 10), ;; "beginner", "medium", "advanced", "expert"
    schedule: (string-ascii 8), ;; "daily", "weekly", "monthly", "flexible"
    organizer: principal,
    session-count: uint,
    average-rating: uint
  }
)

;; Learning sessions
(define-map learning-sessions
  uint
  {
    group-id: uint,
    student: principal,
    subject-area: (string-ascii 20),
    duration-minutes: uint, ;; session length
    learning-method: (string-ascii 12), ;; "lecture", "practice", "discussion"
    period: (string-ascii 8), ;; "morning", "afternoon", "evening", "night"
    session-notes: (string-ascii 110),
    session-date: uint,
    productive: bool
  }
)

;; Group feedback
(define-map group-feedback
  { group-id: uint, reviewer: principal }
  {
    rating: uint, ;; 1-10
    feedback-text: (string-ascii 130),
    effectiveness: (string-ascii 8), ;; "high", "medium", "low"
    feedback-date: uint,
    helpful-votes: uint
  }
)

;; Student achievements
(define-map student-achievements
  { student: principal, achievement: (string-ascii 12) }
  {
    earned-date: uint,
    session-count: uint
  }
)

;; Helper function to get or create profile
(define-private (get-or-create-profile (student principal))
  (match (map-get? student-profiles student)
    profile profile
    {
      username: "",
      study-focus: "math",
      sessions-logged: u0,
      groups-created: u0,
      topics-mastered: u0,
      student-level: u1,
      join-date: stacks-block-height
    }
  )
)

;; Token functions
(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (user principal))
  (ok (default-to u0 (map-get? token-balances user)))
)

(define-private (mint-tokens (recipient principal) (amount uint))
  (let (
    (current-balance (default-to u0 (map-get? token-balances recipient)))
    (new-balance (+ current-balance amount))
    (new-total-supply (+ (var-get total-supply) amount))
  )
    (asserts! (<= new-total-supply token-max-supply) err-invalid-input)
    (map-set token-balances recipient new-balance)
    (var-set total-supply new-total-supply)
    (ok amount)
  )
)

;; Create study group
(define-public (create-study-group (group-name (string-ascii 36)) (location (string-ascii 26)) (group-type (string-ascii 12)) (max-members uint) (difficulty (string-ascii 10)) (schedule (string-ascii 8)))
  (let (
    (group-id (var-get next-group-id))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len group-name) u0) err-invalid-input)
    (asserts! (> (len location) u0) err-invalid-input)
    (asserts! (> max-members u0) err-invalid-input)
    
    (map-set study-groups group-id {
      group-name: group-name,
      location: location,
      group-type: group-type,
      max-members: max-members,
      difficulty: difficulty,
      schedule: schedule,
      organizer: tx-sender,
      session-count: u0,
      average-rating: u0
    })
    
    ;; Update profile
    (map-set student-profiles tx-sender
      (merge profile {groups-created: (+ (get groups-created profile) u1)})
    )
    
    ;; Award group creation tokens
    (try! (mint-tokens tx-sender reward-group))
    
    (var-set next-group-id (+ group-id u1))
    (print {action: "study-group-created", group-id: group-id, organizer: tx-sender})
    (ok group-id)
  )
)

;; Log learning session
(define-public (log-session (group-id uint) (subject-area (string-ascii 20)) (duration-minutes uint) (learning-method (string-ascii 12)) (period (string-ascii 8)) (session-notes (string-ascii 110)) (productive bool))
  (let (
    (session-id (var-get next-session-id))
    (group (unwrap! (map-get? study-groups group-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len subject-area) u0) err-invalid-input)
    (asserts! (> duration-minutes u0) err-invalid-input)
    
    (map-set learning-sessions session-id {
      group-id: group-id,
      student: tx-sender,
      subject-area: subject-area,
      duration-minutes: duration-minutes,
      learning-method: learning-method,
      period: period,
      session-notes: session-notes,
      session-date: stacks-block-height,
      productive: productive
    })
    
    ;; Update group session count
    (map-set study-groups group-id
      (merge group {session-count: (+ (get session-count group) u1)})
    )
    
    ;; Update profile if productive
    (if productive
      (begin
        (map-set student-profiles tx-sender
          (merge profile {
            sessions-logged: (+ (get sessions-logged profile) u1),
            topics-mastered: (+ (get topics-mastered profile) u1),
            student-level: (+ (get student-level profile) (/ duration-minutes u1000))
          })
        )
        (try! (mint-tokens tx-sender reward-session))
        true
      )
      (begin
        (map-set student-profiles tx-sender
          (merge profile {sessions-logged: (+ (get sessions-logged profile) u1)})
        )
        (try! (mint-tokens tx-sender (/ reward-session u3)))
        true
      )
    )
    
    (var-set next-session-id (+ session-id u1))
    (print {action: "session-logged", session-id: session-id, group-id: group-id})
    (ok session-id)
  )
)

;; Submit group feedback
(define-public (submit-feedback (group-id uint) (rating uint) (feedback-text (string-ascii 130)) (effectiveness (string-ascii 8)))
  (let (
    (group (unwrap! (map-get? study-groups group-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (and (>= rating u1) (<= rating u10)) err-invalid-input)
    (asserts! (> (len feedback-text) u0) err-invalid-input)
    (asserts! (is-none (map-get? group-feedback {group-id: group-id, reviewer: tx-sender})) err-already-exists)
    
    (map-set group-feedback {group-id: group-id, reviewer: tx-sender} {
      rating: rating,
      feedback-text: feedback-text,
      effectiveness: effectiveness,
      feedback-date: stacks-block-height,
      helpful-votes: u0
    })
    
    ;; Update group average rating (simplified calculation)
    (let (
      (current-avg (get average-rating group))
      (session-count (get session-count group))
      (new-avg (if (> session-count u0)
                 (/ (+ (* current-avg session-count) rating) (+ session-count u1))
                 rating))
    )
      (map-set study-groups group-id (merge group {average-rating: new-avg}))
    )
    
    (print {action: "feedback-submitted", group-id: group-id, reviewer: tx-sender})
    (ok true)
  )
)

;; Vote feedback helpful
(define-public (vote-helpful (group-id uint) (reviewer principal))
  (let (
    (feedback (unwrap! (map-get? group-feedback {group-id: group-id, reviewer: reviewer}) err-not-found))
  )
    (asserts! (not (is-eq tx-sender reviewer)) err-unauthorized)
    
    (map-set group-feedback {group-id: group-id, reviewer: reviewer}
      (merge feedback {helpful-votes: (+ (get helpful-votes feedback) u1)})
    )
    
    (print {action: "feedback-voted-helpful", group-id: group-id, reviewer: reviewer})
    (ok true)
  )
)

;; Update study focus
(define-public (update-study-focus (new-study-focus (string-ascii 12)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-study-focus) u0) err-invalid-input)
    
    (map-set student-profiles tx-sender (merge profile {study-focus: new-study-focus}))
    
    (print {action: "study-focus-updated", student: tx-sender, focus: new-study-focus})
    (ok true)
  )
)

;; Claim achievement
(define-public (claim-achievement (achievement (string-ascii 12)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (is-none (map-get? student-achievements {student: tx-sender, achievement: achievement})) err-already-exists)
    
    ;; Check achievement requirements
    (let (
      (achievement-met
        (if (is-eq achievement "scholar-50") (>= (get sessions-logged profile) u50)
        (if (is-eq achievement "mentor-9") (>= (get groups-created profile) u9)
        false)))
    )
      (asserts! achievement-met err-unauthorized)
      
      ;; Record achievement
      (map-set student-achievements {student: tx-sender, achievement: achievement} {
        earned-date: stacks-block-height,
        session-count: (get sessions-logged profile)
      })
      
      ;; Award achievement tokens
      (try! (mint-tokens tx-sender reward-achievement))
      
      (print {action: "achievement-claimed", student: tx-sender, achievement: achievement})
      (ok true)
    )
  )
)

;; Update username
(define-public (update-username (new-username (string-ascii 24)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-username) u0) err-invalid-input)
    (map-set student-profiles tx-sender (merge profile {username: new-username}))
    (print {action: "username-updated", student: tx-sender})
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-student-profile (student principal))
  (map-get? student-profiles student)
)

(define-read-only (get-study-group (group-id uint))
  (map-get? study-groups group-id)
)

(define-read-only (get-learning-session (session-id uint))
  (map-get? learning-sessions session-id)
)

(define-read-only (get-group-feedback (group-id uint) (reviewer principal))
  (map-get? group-feedback {group-id: group-id, reviewer: reviewer})
)

(define-read-only (get-achievement (student principal) (achievement (string-ascii 12)))
  (map-get? student-achievements {student: student, achievement: achievement})
)