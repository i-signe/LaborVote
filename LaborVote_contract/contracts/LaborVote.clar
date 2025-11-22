;; title: LaborVote
;; version: 1.0.0
;; summary: Transparent voting contract for union officer elections and collective bargaining
;; description: This contract enables member-weighted voting for union elections and collective
;;              bargaining proposals with decentralized oracle-based tabulation.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ALREADY-VOTED (err u101))
(define-constant ERR-INVALID-ELECTION (err u102))
(define-constant ERR-ELECTION-CLOSED (err u103))
(define-constant ERR-ELECTION-ACTIVE (err u104))
(define-constant ERR-NOT-MEMBER (err u105))
(define-constant ERR-ALREADY-MEMBER (err u106))
(define-constant ERR-INVALID-WEIGHT (err u107))
(define-constant ERR-INVALID-CANDIDATE (err u108))
(define-constant ERR-NOT-ORACLE (err u109))
(define-constant ERR-ALREADY-FINALIZED (err u110))
(define-constant ERR-INSUFFICIENT-ORACLES (err u111))
(define-constant ERR-INVALID-PROPOSAL (err u112))

;; data vars
;;
(define-data-var election-nonce uint u0)
(define-data-var proposal-nonce uint u0)
(define-data-var oracle-threshold uint u3) ;; Minimum oracles needed to finalize

;; data maps
;;

;; Member registry with voting weights (based on seniority, role, etc.)
(define-map members
    principal
    {
        weight: uint,
        joined-at: uint,
        active: bool
    }
)

;; Union officer elections
(define-map elections
    uint ;; election-id
    {
        title: (string-ascii 100),
        description: (string-utf8 500),
        created-by: principal,
        start-block: uint,
        end-block: uint,
        finalized: bool,
        winner: (optional uint) ;; candidate-id
    }
)

;; Election candidates
(define-map election-candidates
    { election-id: uint, candidate-id: uint }
    {
        name: (string-ascii 50),
        platform: (string-utf8 300),
        candidate-address: principal,
        vote-weight: uint
    }
)

;; Track candidate count per election
(define-map election-candidate-count
    uint ;; election-id
    uint ;; count
)

;; Collective bargaining proposals
(define-map proposals
    uint ;; proposal-id
    {
        title: (string-ascii 100),
        description: (string-utf8 500),
        created-by: principal,
        start-block: uint,
        end-block: uint,
        finalized: bool,
        passed: bool,
        votes-for: uint,
        votes-against: uint
    }
)

;; Track votes for elections (prevent double voting)
(define-map election-votes
    { election-id: uint, voter: principal }
    {
        candidate-id: uint,
        weight: uint,
        block-height: uint
    }
)

;; Track votes for proposals (prevent double voting)
(define-map proposal-votes
    { proposal-id: uint, voter: principal }
    {
        vote-for: bool,
        weight: uint,
        block-height: uint
    }
)

;; Decentralized oracle system for result tabulation
(define-map oracles
    principal
    bool
)

;; Oracle attestations for election results
(define-map election-oracle-attestations
    { election-id: uint, oracle: principal }
    {
        attested-winner: uint,
        attestation-block: uint
    }
)

;; Oracle attestations for proposal results
(define-map proposal-oracle-attestations
    { proposal-id: uint, oracle: principal }
    {
        attested-passed: bool,
        attestation-block: uint
    }
)

;; Track oracle attestation counts
(define-map election-attestation-count
    { election-id: uint, candidate-id: uint }
    uint
)

(define-map proposal-attestation-count
    { proposal-id: uint, result: bool }
    uint
)

;; public functions
;;

;; Member management
(define-public (register-member (member principal) (weight uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (> weight u0) ERR-INVALID-WEIGHT)
        (asserts! (is-none (map-get? members member)) ERR-ALREADY-MEMBER)
        (ok (map-set members member {
            weight: weight,
            joined-at: stacks-block-height,
            active: true
        }))
    )
)

(define-public (update-member-weight (member principal) (new-weight uint))
    (let ((member-data (unwrap! (map-get? members member) ERR-NOT-MEMBER)))
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (> new-weight u0) ERR-INVALID-WEIGHT)
        (ok (map-set members member (merge member-data { weight: new-weight })))
    )
)

(define-public (deactivate-member (member principal))
    (let ((member-data (unwrap! (map-get? members member) ERR-NOT-MEMBER)))
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (ok (map-set members member (merge member-data { active: false })))
    )
)

;; Oracle management
(define-public (add-oracle (oracle principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (ok (map-set oracles oracle true))
    )
)

(define-public (remove-oracle (oracle principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (ok (map-delete oracles oracle))
    )
)

(define-public (set-oracle-threshold (new-threshold uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (ok (var-set oracle-threshold new-threshold))
    )
)

;; Election creation and management
(define-public (create-election
    (title (string-ascii 100))
    (description (string-utf8 500))
    (start-block uint)
    (end-block uint))
    (let ((election-id (var-get election-nonce)))
        (asserts! (is-member tx-sender) ERR-NOT-MEMBER)
        (asserts! (> end-block start-block) ERR-INVALID-ELECTION)
        (map-set elections election-id {
            title: title,
            description: description,
            created-by: tx-sender,
            start-block: start-block,
            end-block: end-block,
            finalized: false,
            winner: none
        })
        (var-set election-nonce (+ election-id u1))
        (ok election-id)
    )
)

(define-public (add-candidate
    (election-id uint)
    (name (string-ascii 50))
    (platform (string-utf8 300))
    (candidate-address principal))
    (let (
        (election (unwrap! (map-get? elections election-id) ERR-INVALID-ELECTION))
        (current-count (default-to u0 (map-get? election-candidate-count election-id)))
    )
        (asserts! (is-member tx-sender) ERR-NOT-MEMBER)
        (asserts! (< stacks-block-height (get start-block election)) ERR-ELECTION-ACTIVE)
        (map-set election-candidates
            { election-id: election-id, candidate-id: current-count }
            {
                name: name,
                platform: platform,
                candidate-address: candidate-address,
                vote-weight: u0
            }
        )
        (map-set election-candidate-count election-id (+ current-count u1))
        (ok current-count)
    )
)

(define-public (vote-election (election-id uint) (candidate-id uint))
    (let (
        (election (unwrap! (map-get? elections election-id) ERR-INVALID-ELECTION))
        (member-data (unwrap! (map-get? members tx-sender) ERR-NOT-MEMBER))
        (candidate (unwrap! (map-get? election-candidates { election-id: election-id, candidate-id: candidate-id }) ERR-INVALID-CANDIDATE))
    )
        (asserts! (get active member-data) ERR-NOT-MEMBER)
        (asserts! (>= stacks-block-height (get start-block election)) ERR-ELECTION-CLOSED)
        (asserts! (<= stacks-block-height (get end-block election)) ERR-ELECTION-CLOSED)
        (asserts! (is-none (map-get? election-votes { election-id: election-id, voter: tx-sender })) ERR-ALREADY-VOTED)

        ;; Record the vote
        (map-set election-votes
            { election-id: election-id, voter: tx-sender }
            {
                candidate-id: candidate-id,
                weight: (get weight member-data),
                block-height: stacks-block-height
            }
        )

        ;; Update candidate vote weight
        (map-set election-candidates
            { election-id: election-id, candidate-id: candidate-id }
            (merge candidate { vote-weight: (+ (get vote-weight candidate) (get weight member-data)) })
        )

        (ok true)
    )
)

;; Proposal creation and voting
(define-public (create-proposal
    (title (string-ascii 100))
    (description (string-utf8 500))
    (start-block uint)
    (end-block uint))
    (let ((proposal-id (var-get proposal-nonce)))
        (asserts! (is-member tx-sender) ERR-NOT-MEMBER)
        (asserts! (> end-block start-block) ERR-INVALID-PROPOSAL)
        (map-set proposals proposal-id {
            title: title,
            description: description,
            created-by: tx-sender,
            start-block: start-block,
            end-block: end-block,
            finalized: false,
            passed: false,
            votes-for: u0,
            votes-against: u0
        })
        (var-set proposal-nonce (+ proposal-id u1))
        (ok proposal-id)
    )
)

(define-public (vote-proposal (proposal-id uint) (vote-for bool))
    (let (
        (proposal (unwrap! (map-get? proposals proposal-id) ERR-INVALID-PROPOSAL))
        (member-data (unwrap! (map-get? members tx-sender) ERR-NOT-MEMBER))
    )
        (asserts! (get active member-data) ERR-NOT-MEMBER)
        (asserts! (>= stacks-block-height (get start-block proposal)) ERR-ELECTION-CLOSED)
        (asserts! (<= stacks-block-height (get end-block proposal)) ERR-ELECTION-CLOSED)
        (asserts! (is-none (map-get? proposal-votes { proposal-id: proposal-id, voter: tx-sender })) ERR-ALREADY-VOTED)

        ;; Record the vote
        (map-set proposal-votes
            { proposal-id: proposal-id, voter: tx-sender }
            {
                vote-for: vote-for,
                weight: (get weight member-data),
                block-height: stacks-block-height
            }
        )

        ;; Update proposal vote counts
        (if vote-for
            (map-set proposals proposal-id
                (merge proposal { votes-for: (+ (get votes-for proposal) (get weight member-data)) }))
            (map-set proposals proposal-id
                (merge proposal { votes-against: (+ (get votes-against proposal) (get weight member-data)) }))
        )

        (ok true)
    )
)

;; Oracle attestation functions
(define-public (attest-election-result (election-id uint) (winner-candidate-id uint))
    (let (
        (election (unwrap! (map-get? elections election-id) ERR-INVALID-ELECTION))
        (current-count (default-to u0 (map-get? election-attestation-count { election-id: election-id, candidate-id: winner-candidate-id })))
    )
        (asserts! (is-oracle tx-sender) ERR-NOT-ORACLE)
        (asserts! (> stacks-block-height (get end-block election)) ERR-ELECTION-ACTIVE)
        (asserts! (not (get finalized election)) ERR-ALREADY-FINALIZED)

        ;; Record oracle attestation
        (map-set election-oracle-attestations
            { election-id: election-id, oracle: tx-sender }
            {
                attested-winner: winner-candidate-id,
                attestation-block: stacks-block-height
            }
        )

        ;; Increment attestation count
        (map-set election-attestation-count
            { election-id: election-id, candidate-id: winner-candidate-id }
            (+ current-count u1)
        )

        ;; Finalize if threshold met
        (if (>= (+ current-count u1) (var-get oracle-threshold))
            (begin
                (map-set elections election-id
                    (merge election { finalized: true, winner: (some winner-candidate-id) }))
                (ok { finalized: true, winner: winner-candidate-id })
            )
            (ok { finalized: false, winner: winner-candidate-id })
        )
    )
)

(define-public (attest-proposal-result (proposal-id uint) (passed bool))
    (let (
        (proposal (unwrap! (map-get? proposals proposal-id) ERR-INVALID-PROPOSAL))
        (current-count (default-to u0 (map-get? proposal-attestation-count { proposal-id: proposal-id, result: passed })))
    )
        (asserts! (is-oracle tx-sender) ERR-NOT-ORACLE)
        (asserts! (> stacks-block-height (get end-block proposal)) ERR-ELECTION-ACTIVE)
        (asserts! (not (get finalized proposal)) ERR-ALREADY-FINALIZED)

        ;; Record oracle attestation
        (map-set proposal-oracle-attestations
            { proposal-id: proposal-id, oracle: tx-sender }
            {
                attested-passed: passed,
                attestation-block: stacks-block-height
            }
        )

        ;; Increment attestation count
        (map-set proposal-attestation-count
            { proposal-id: proposal-id, result: passed }
            (+ current-count u1)
        )

        ;; Finalize if threshold met
        (if (>= (+ current-count u1) (var-get oracle-threshold))
            (begin
                (map-set proposals proposal-id
                    (merge proposal { finalized: true, passed: passed }))
                (ok { finalized: true, passed: passed })
            )
            (ok { finalized: false, passed: passed })
        )
    )
)

;; read only functions
;;

(define-read-only (get-member (member principal))
    (map-get? members member)
)

(define-read-only (is-member (member principal))
    (match (map-get? members member)
        member-data (get active member-data)
        false
    )
)

(define-read-only (is-oracle (oracle principal))
    (default-to false (map-get? oracles oracle))
)

(define-read-only (get-election (election-id uint))
    (map-get? elections election-id)
)

(define-read-only (get-candidate (election-id uint) (candidate-id uint))
    (map-get? election-candidates { election-id: election-id, candidate-id: candidate-id })
)

(define-read-only (get-candidate-count (election-id uint))
    (default-to u0 (map-get? election-candidate-count election-id))
)

(define-read-only (get-election-vote (election-id uint) (voter principal))
    (map-get? election-votes { election-id: election-id, voter: voter })
)

(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

(define-read-only (get-proposal-vote (proposal-id uint) (voter principal))
    (map-get? proposal-votes { proposal-id: proposal-id, voter: voter })
)

(define-read-only (get-election-attestation-count (election-id uint) (candidate-id uint))
    (default-to u0 (map-get? election-attestation-count { election-id: election-id, candidate-id: candidate-id }))
)

(define-read-only (get-proposal-attestation-count (proposal-id uint) (result bool))
    (default-to u0 (map-get? proposal-attestation-count { proposal-id: proposal-id, result: result }))
)

(define-read-only (get-oracle-threshold)
    (var-get oracle-threshold)
)

(define-read-only (get-election-nonce)
    (var-get election-nonce)
)

(define-read-only (get-proposal-nonce)
    (var-get proposal-nonce)
)

;; private functions
;;
