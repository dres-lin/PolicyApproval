
;; title: PolicyApproval
;; version: 1.0.0
;; summary: Educational governance platform for institutional rule-making and administrative decisions
;; description: A smart contract that enables creating, voting on, and managing policy proposals in an institutional setting

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-UNAUTHORIZED (err u102))
(define-constant ERR-INVALID-PROPOSAL (err u103))
(define-constant ERR-VOTING-ENDED (err u104))
(define-constant ERR-VOTING-NOT-STARTED (err u105))
(define-constant ERR-ALREADY-VOTED (err u106))
(define-constant ERR-INVALID-STATUS (err u107))

;; data vars
(define-data-var proposal-counter uint u0)
(define-data-var voting-period uint u1008) ;; blocks (~1 week)

;; data maps
;; Administrator roles
(define-map administrators principal bool)

;; Proposal structure
(define-map proposals
  { proposal-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposer: principal,
    start-block: uint,
    end-block: uint,
    votes-for: uint,
    votes-against: uint,
    status: (string-ascii 20) ;; "pending", "active", "approved", "rejected"
  }
)

;; Track votes by user for each proposal
(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool } ;; true = for, false = against
)

;; Eligible voters
(define-map eligible-voters principal bool)

;; public functions

;; Initialize contract - set contract deployer as first admin
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (map-set administrators CONTRACT-OWNER true)
    (ok true)
  )
)

;; Add administrator (only owner can do this)
(define-public (add-administrator (admin principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (map-set administrators admin true)
    (ok true)
  )
)

;; Remove administrator (only owner can do this)
(define-public (remove-administrator (admin principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (asserts! (not (is-eq admin CONTRACT-OWNER)) ERR-UNAUTHORIZED)
    (map-set administrators admin false)
    (ok true)
  )
)

;; Add eligible voter (only admins can do this)
(define-public (add-voter (voter principal))
  (begin
    (asserts! (default-to false (map-get? administrators tx-sender)) ERR-UNAUTHORIZED)
    (map-set eligible-voters voter true)
    (ok true)
  )
)

;; Remove eligible voter (only admins can do this)
(define-public (remove-voter (voter principal))
  (begin
    (asserts! (default-to false (map-get? administrators tx-sender)) ERR-UNAUTHORIZED)
    (map-set eligible-voters voter false)
    (ok true)
  )
)

;; Create a new policy proposal (only admins can do this)
(define-public (create-proposal (title (string-ascii 100)) (description (string-ascii 500)))
  (let
    (
      (proposal-id (+ (var-get proposal-counter) u1))
      (start-block (+ block-height u10)) ;; voting starts in 10 blocks
      (end-block (+ block-height (var-get voting-period)))
    )
    (asserts! (default-to false (map-get? administrators tx-sender)) ERR-UNAUTHORIZED)
    (asserts! (> (len title) u0) ERR-INVALID-PROPOSAL)
    (asserts! (> (len description) u0) ERR-INVALID-PROPOSAL)

    (map-set proposals
      { proposal-id: proposal-id }
      {
        title: title,
        description: description,
        proposer: tx-sender,
        start-block: start-block,
        end-block: end-block,
        votes-for: u0,
        votes-against: u0,
        status: "pending"
      }
    )
    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

;; Activate a proposal for voting (only admins can do this)
(define-public (activate-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-NOT-FOUND))
    )
    (asserts! (default-to false (map-get? administrators tx-sender)) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status proposal) "pending") ERR-INVALID-STATUS)

    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal { status: "active" })
    )
    (ok true)
  )
)

;; Vote on a proposal
(define-public (vote (proposal-id uint) (vote-for bool))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-NOT-FOUND))
      (current-votes-for (get votes-for proposal))
      (current-votes-against (get votes-against proposal))
    )
    (asserts! (default-to false (map-get? eligible-voters tx-sender)) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status proposal) "active") ERR-INVALID-STATUS)
    (asserts! (>= block-height (get start-block proposal)) ERR-VOTING-NOT-STARTED)
    (asserts! (<= block-height (get end-block proposal)) ERR-VOTING-ENDED)
    (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: tx-sender })) ERR-ALREADY-VOTED)

    ;; Record the vote
    (map-set votes
      { proposal-id: proposal-id, voter: tx-sender }
      { vote: vote-for }
    )

    ;; Update vote counts
    (if vote-for
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-for: (+ current-votes-for u1) })
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-against: (+ current-votes-against u1) })
      )
    )
    (ok true)
  )
)

;; Finalize a proposal (only admins can do this)
(define-public (finalize-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-NOT-FOUND))
      (votes-for (get votes-for proposal))
      (votes-against (get votes-against proposal))
      (final-status (if (> votes-for votes-against) "approved" "rejected"))
    )
    (asserts! (default-to false (map-get? administrators tx-sender)) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status proposal) "active") ERR-INVALID-STATUS)
    (asserts! (> block-height (get end-block proposal)) ERR-VOTING-NOT-STARTED)

    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal { status: final-status })
    )
    (ok final-status)
  )
)

;; Update voting period (only owner can do this)
(define-public (set-voting-period (new-period uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (asserts! (> new-period u0) ERR-INVALID-PROPOSAL)
    (var-set voting-period new-period)
    (ok true)
  )
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

;; Get vote for a specific voter and proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Check if user is administrator
(define-read-only (is-administrator (user principal))
  (default-to false (map-get? administrators user))
)

;; Check if user is eligible voter
(define-read-only (is-eligible-voter (user principal))
  (default-to false (map-get? eligible-voters user))
)

;; Get current proposal counter
(define-read-only (get-proposal-counter)
  (var-get proposal-counter)
)

;; Get current voting period
(define-read-only (get-voting-period)
  (var-get voting-period)
)

;; Check if proposal voting is active
(define-read-only (is-voting-active (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal (and
      (is-eq (get status proposal) "active")
      (>= block-height (get start-block proposal))
      (<= block-height (get end-block proposal))
    )
    false
  )
)

;; Get proposal status
(define-read-only (get-proposal-status (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal (some (get status proposal))
    none
  )
)
