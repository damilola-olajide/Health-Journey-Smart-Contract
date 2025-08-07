;; Health Journey Smart Contract - Exercise/Training Theme
;; Build workout routines, track progress, earn fitness medals

;; Constants
(define-constant fitness-trainer tx-sender)
(define-constant err-not-trainer (err u100))
(define-constant err-routine-not-found (err u101))
(define-constant err-routine-already-completed (err u102))
(define-constant err-not-member (err u103))
(define-constant err-invalid-routine (err u104))

;; Data Variables
(define-data-var routine-sequence uint u0)
(define-data-var fitness-medal-sequence uint u0)

;; Data Maps
;; Store workout routine tracking data
(define-map workout-routines 
    { routine-id: uint, member: principal }
    { 
        routine-name: (string-utf8 256),
        exercise-details: (string-utf8 1024),
        completed: bool,
        created-on: uint,
        completed-on: (optional uint)
    }
)

;; Track member fitness progress
(define-map member-progress
    principal
    {
        total-routines: uint,
        completed-routines: uint,
        active-routines: uint
    }
)

;; NFT Fitness Medals
(define-non-fungible-token fitness-medal uint)

;; Map to track fitness accomplishments
(define-map fitness-accomplishments
    { member: principal, medal-name: (string-ascii 50) }
    { earned: bool, earned-on: uint }
)

;; Helper Functions
(define-private (next-routine-id)
    (let ((current-seq (var-get routine-sequence)))
        (var-set routine-sequence (+ current-seq u1))
        current-seq
    )
)

(define-private (next-medal-id)
    (let ((current-seq (var-get fitness-medal-sequence)))
        (var-set fitness-medal-sequence (+ current-seq u1))
        current-seq
    )
)

;; Read-only Functions
(define-read-only (check-routine (routine-id uint) (member principal))
    (map-get? workout-routines { routine-id: routine-id, member: member })
)

(define-read-only (view-progress (member principal))
    (default-to 
        { total-routines: u0, completed-routines: u0, active-routines: u0 }
        (map-get? member-progress member)
    )
)

(define-read-only (has-fitness-medal (member principal) (medal-name (string-ascii 50)))
    (default-to 
        { earned: false, earned-on: u0 }
        (map-get? fitness-accomplishments { member: member, medal-name: medal-name })
    )
)

;; Private Functions
(define-private (update-progress-stats (member principal) (is-create bool) (is-complete bool))
    (let ((current-progress (view-progress member)))
        (if is-create
            ;; Creating a new routine
            (map-set member-progress member {
                total-routines: (+ (get total-routines current-progress) u1),
                completed-routines: (get completed-routines current-progress),
                active-routines: (+ (get active-routines current-progress) u1)
            })
            (if is-complete
                ;; Completing a routine
                (map-set member-progress member {
                    total-routines: (get total-routines current-progress),
                    completed-routines: (+ (get completed-routines current-progress) u1),
                    active-routines: (- (get active-routines current-progress) u1)
                })
                ;; Canceling a routine
                (map-set member-progress member {
                    total-routines: (get total-routines current-progress),
                    completed-routines: (get completed-routines current-progress),
                    active-routines: (- (get active-routines current-progress) u1)
                })
            )
        )
    )
)

(define-private (evaluate-fitness-milestones (member principal))
    (let (
        (progress (view-progress member))
        (completed (get completed-routines progress))
    )
        ;; Check fitness milestones
        (begin
            ;; First workout medal
            (and (is-eq completed u1) 
                 (not (get earned (has-fitness-medal member "first-workout")))
                 (is-ok (award-fitness-medal member "first-workout")))
            ;; Dedicated medal for 10 routines
            (and (>= completed u10) 
                 (not (get earned (has-fitness-medal member "dedicated-10")))
                 (is-ok (award-fitness-medal member "dedicated-10")))
            ;; Champion medal for 50 routines
            (and (>= completed u50) 
                 (not (get earned (has-fitness-medal member "champion-50")))
                 (is-ok (award-fitness-medal member "champion-50")))
            ;; Fitness legend for 100 routines
            (and (>= completed u100) 
                 (not (get earned (has-fitness-medal member "fitness-legend")))
                 (is-ok (award-fitness-medal member "fitness-legend")))
            true
        )
    )
)

(define-private (award-fitness-medal (member principal) (medal-name (string-ascii 50)))
    (let ((medal-id (next-medal-id)))
        (map-set fitness-accomplishments 
            { member: member, medal-name: medal-name }
            { earned: true, earned-on: block-height }
        )
        (nft-mint? fitness-medal medal-id member)
    )
)

;; Public Functions
(define-public (create-routine (routine-name (string-utf8 256)) (exercise-details (string-utf8 1024)))
    (let (
        (routine-id (next-routine-id))
        (member tx-sender)
    )
        (if (or (is-eq (len routine-name) u0) (> (len routine-name) u256) (> (len exercise-details) u1024))
            err-invalid-routine
            (begin
                (map-set workout-routines 
                    { routine-id: routine-id, member: member }
                    {
                        routine-name: routine-name,
                        exercise-details: exercise-details,
                        completed: false,
                        created-on: block-height,
                        completed-on: none
                    }
                )
                (update-progress-stats member true false)
                (ok routine-id)
            )
        )
    )
)

(define-public (complete-routine (routine-id uint))
    (let (
        (routine-key { routine-id: routine-id, member: tx-sender })
        (routine (map-get? workout-routines routine-key))
    )
        (match routine
            routine-data
            (if (get completed routine-data)
                err-routine-already-completed
                (begin
                    (map-set workout-routines routine-key
                        (merge routine-data {
                            completed: true,
                            completed-on: (some block-height)
                        })
                    )
                    (update-progress-stats tx-sender false true)
                    (evaluate-fitness-milestones tx-sender)
                    (ok true)
                )
            )
            err-routine-not-found
        )
    )
)

(define-public (cancel-routine (routine-id uint))
    (let (
        (routine-key { routine-id: routine-id, member: tx-sender })
        (routine (map-get? workout-routines routine-key))
    )
        (match routine
            routine-data
            (begin
                (map-delete workout-routines routine-key)
                (if (not (get completed routine-data))
                    (update-progress-stats tx-sender false false)
                    true
                )
                (ok true)
            )
            err-routine-not-found
        )
    )
)

;; Modify routine details
(define-public (modify-routine (routine-id uint) (routine-name (string-utf8 256)) (exercise-details (string-utf8 1024)))
    (let (
        (routine-key { routine-id: routine-id, member: tx-sender })
        (routine (map-get? workout-routines routine-key))
    )
        (match routine
            routine-data
            (if (get completed routine-data)
                err-routine-already-completed
                (if (or (is-eq (len routine-name) u0) (> (len routine-name) u256) (> (len exercise-details) u1024))
                    err-invalid-routine
                    (begin
                        (map-set workout-routines routine-key
                            (merge routine-data {
                                routine-name: routine-name,
                                exercise-details: exercise-details
                            })
                        )
                        (ok true)
                    )
                )
            )
            err-routine-not-found
        )
    )
)

;; Check if routine exists
(define-read-only (routine-exists (routine-id uint) (member principal))
    (is-some (map-get? workout-routines { routine-id: routine-id, member: member }))
)