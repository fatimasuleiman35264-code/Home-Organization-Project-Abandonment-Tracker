;; title: pile-relocation-vs-actual-organizing
;; version: 1.0.0
;; summary: Distinguishes moving mess from eliminating mess
;; description: Tracks organization projects, logs actions to determine if they're actual
;;              organizing or just pile shuffling, and calculates effectiveness ratios

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-PROJECT-NOT-FOUND (err u201))
(define-constant ERR-INVALID-PROJECT (err u202))
(define-constant ERR-ACTION-NOT-FOUND (err u203))
(define-constant ERR-INVALID-ACTION-TYPE (err u204))
(define-constant ERR-PROJECT-CLOSED (err u205))

;; Action type constants for categorization
(define-constant ACTION-ORGANIZE u1)  ;; Actual organizing: categorizing, labeling, systematic arrangement
(define-constant ACTION-DISCARD u2)   ;; Eliminating items: donation, trash, selling
(define-constant ACTION-RELOCATE u3)  ;; Moving items to proper places
(define-constant ACTION-SHUFFLE u4)   ;; Just moving piles around without real progress

;; Effectiveness weights for scoring
(define-constant WEIGHT-ORGANIZE u100)
(define-constant WEIGHT-DISCARD u100)
(define-constant WEIGHT-RELOCATE u50)
(define-constant WEIGHT-SHUFFLE u0)

;; data vars
(define-data-var project-counter uint u0)
(define-data-var total-actions uint u0)

;; data maps

;; Stores project information
(define-map projects
  { project-id: uint }
  {
    creator: principal,
    project-name: (string-ascii 100),
    target-area: (string-ascii 100),
    goal: (string-ascii 200),
    start-block: uint,
    deadline-block: uint,
    is-completed: bool,
    is-active: bool,
    total-actions: uint,
    organize-count: uint,
    discard-count: uint,
    relocate-count: uint,
    shuffle-count: uint
  }
)

;; Tracks individual actions for each project
(define-map project-actions
  { project-id: uint, action-index: uint }
  {
    action-type: uint,
    description: (string-ascii 200),
    action-block: uint,
    actor: principal
  }
)

;; Maps users to their project IDs
(define-map user-projects
  { user: principal, index: uint }
  { project-id: uint }
)

;; Tracks user statistics
(define-map user-stats
  { user: principal }
  {
    total-projects: uint,
    completed-projects: uint,
    total-actions: uint,
    effectiveness-score: uint
  }
)

;; public functions

;; Create a new organization project
(define-public (create-project 
  (project-name (string-ascii 100)) 
  (target-area (string-ascii 100))
  (goal (string-ascii 200))
  (deadline-blocks uint))
  (let
    (
      (project-id (+ (var-get project-counter) u1))
      (creator tx-sender)
      (stats (default-to { total-projects: u0, completed-projects: u0, total-actions: u0, effectiveness-score: u0 }
                         (map-get? user-stats { user: creator })))
    )
    ;; Validate deadline
    (asserts! (> deadline-blocks u0) ERR-INVALID-PROJECT)
    
    ;; Create project record
    (map-set projects
      { project-id: project-id }
      {
        creator: creator,
        project-name: project-name,
        target-area: target-area,
        goal: goal,
        start-block: stacks-block-height,
        deadline-block: (+ stacks-block-height deadline-blocks),
        is-completed: false,
        is-active: true,
        total-actions: u0,
        organize-count: u0,
        discard-count: u0,
        relocate-count: u0,
        shuffle-count: u0
      }
    )
    
    ;; Map project to user
    (map-set user-projects
      { user: creator, index: (get total-projects stats) }
      { project-id: project-id }
    )
    
    ;; Update user stats
    (map-set user-stats
      { user: creator }
      (merge stats { total-projects: (+ (get total-projects stats) u1) })
    )
    
    ;; Update global counter
    (var-set project-counter project-id)
    
    (ok project-id)
  )
)

;; Log an organizing action
(define-public (log-action 
  (project-id uint)
  (action-type uint)
  (description (string-ascii 200)))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
      (creator (get creator project))
      (action-index (get total-actions project))
      (stats (unwrap! (map-get? user-stats { user: creator }) ERR-NOT-AUTHORIZED))
    )
    ;; Verify caller is project creator
    (asserts! (is-eq tx-sender creator) ERR-NOT-AUTHORIZED)
    
    ;; Verify project is active
    (asserts! (get is-active project) ERR-PROJECT-CLOSED)
    
    ;; Validate action type
    (asserts! (or (is-eq action-type ACTION-ORGANIZE)
                  (or (is-eq action-type ACTION-DISCARD)
                      (or (is-eq action-type ACTION-RELOCATE)
                          (is-eq action-type ACTION-SHUFFLE))))
              ERR-INVALID-ACTION-TYPE)
    
    ;; Create action record
    (map-set project-actions
      { project-id: project-id, action-index: action-index }
      {
        action-type: action-type,
        description: description,
        action-block: stacks-block-height,
        actor: creator
      }
    )
    
    ;; Update project with new action counts
    (map-set projects
      { project-id: project-id }
      (merge project {
        total-actions: (+ action-index u1),
        organize-count: (if (is-eq action-type ACTION-ORGANIZE) 
                          (+ (get organize-count project) u1) 
                          (get organize-count project)),
        discard-count: (if (is-eq action-type ACTION-DISCARD) 
                         (+ (get discard-count project) u1) 
                         (get discard-count project)),
        relocate-count: (if (is-eq action-type ACTION-RELOCATE) 
                          (+ (get relocate-count project) u1) 
                          (get relocate-count project)),
        shuffle-count: (if (is-eq action-type ACTION-SHUFFLE) 
                         (+ (get shuffle-count project) u1) 
                         (get shuffle-count project))
      })
    )
    
    ;; Update user stats
    (map-set user-stats
      { user: creator }
      (merge stats { total-actions: (+ (get total-actions stats) u1) })
    )
    
    ;; Update global counter
    (var-set total-actions (+ (var-get total-actions) u1))
    
    (ok (+ action-index u1))
  )
)

;; Mark project as completed
(define-public (complete-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
      (creator (get creator project))
      (stats (unwrap! (map-get? user-stats { user: creator }) ERR-NOT-AUTHORIZED))
    )
    ;; Verify caller is project creator
    (asserts! (is-eq tx-sender creator) ERR-NOT-AUTHORIZED)
    
    ;; Verify project is active
    (asserts! (get is-active project) ERR-PROJECT-CLOSED)
    
    ;; Update project status
    (map-set projects
      { project-id: project-id }
      (merge project { is-completed: true, is-active: false })
    )
    
    ;; Update user stats
    (map-set user-stats
      { user: creator }
      (merge stats { completed-projects: (+ (get completed-projects stats) u1) })
    )
    
    (ok true)
  )
)

;; Abandon/close project without completion
(define-public (close-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    )
    ;; Verify caller is project creator
    (asserts! (is-eq tx-sender (get creator project)) ERR-NOT-AUTHORIZED)
    
    ;; Update project status
    (map-set projects
      { project-id: project-id }
      (merge project { is-active: false })
    )
    
    (ok true)
  )
)

;; read only functions

;; Get project details
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

;; Get action details
(define-read-only (get-action (project-id uint) (action-index uint))
  (map-get? project-actions { project-id: project-id, action-index: action-index })
)

;; Get user statistics
(define-read-only (get-user-statistics (user principal))
  (map-get? user-stats { user: user })
)

;; Get user's project ID by index
(define-read-only (get-user-project-id (user principal) (index uint))
  (map-get? user-projects { user: user, index: index })
)

;; Calculate effectiveness score for a project (weighted by action quality)
(define-read-only (calculate-project-effectiveness (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project
      (let
        (
          (total (get total-actions project))
          (org-score (* (get organize-count project) WEIGHT-ORGANIZE))
          (dis-score (* (get discard-count project) WEIGHT-DISCARD))
          (rel-score (* (get relocate-count project) WEIGHT-RELOCATE))
          (shuf-score (* (get shuffle-count project) WEIGHT-SHUFFLE))
          (total-score (+ (+ org-score dis-score) (+ rel-score shuf-score)))
          (max-score (* total (max WEIGHT-ORGANIZE WEIGHT-DISCARD)))
        )
        (if (> max-score u0)
          (ok (/ (* total-score u100) max-score))
          (ok u0)
        )
      )
    (err ERR-PROJECT-NOT-FOUND)
  )
)

;; Calculate shuffle ratio (percentage of actions that were just shuffling)
(define-read-only (calculate-shuffle-ratio (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project
      (let
        (
          (total (get total-actions project))
          (shuffles (get shuffle-count project))
        )
        (if (> total u0)
          (ok (/ (* shuffles u100) total))
          (ok u0)
        )
      )
    (err ERR-PROJECT-NOT-FOUND)
  )
)

;; Check if project is overdue
(define-read-only (is-project-overdue (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project
      (ok (and (> stacks-block-height (get deadline-block project))
               (not (get is-completed project))))
    (err ERR-PROJECT-NOT-FOUND)
  )
)

;; Get total projects created
(define-read-only (get-total-projects)
  (ok (var-get project-counter))
)

;; Get total actions logged
(define-read-only (get-total-actions-logged)
  (ok (var-get total-actions))
)

;; Calculate actual organizing percentage (organize + discard actions vs total)
(define-read-only (calculate-real-organizing-percentage (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project
      (let
        (
          (total (get total-actions project))
          (real-work (+ (get organize-count project) (get discard-count project)))
        )
        (if (> total u0)
          (ok (/ (* real-work u100) total))
          (ok u0)
        )
      )
    (err ERR-PROJECT-NOT-FOUND)
  )
)

;; private functions

;; Helper to get maximum of two values
(define-private (max (a uint) (b uint))
  (if (> a b) a b)
)

