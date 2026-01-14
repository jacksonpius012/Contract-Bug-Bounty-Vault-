(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INSUFFICIENT_FUNDS (err u101))
(define-constant ERR_INVALID_AMOUNT (err u102))
(define-constant ERR_REPORT_NOT_FOUND (err u103))
(define-constant ERR_REPORT_ALREADY_PROCESSED (err u104))
(define-constant ERR_INVALID_SEVERITY (err u105))
(define-constant ERR_VAULT_EMPTY (err u106))
(define-constant ERR_INVALID_TIER (err u107))
(define-constant ERR_INVALID_MULTIPLIER (err u108))
(define-constant ERR_INSUFFICIENT_STAKE (err u109))
(define-constant ERR_NO_STAKE_FOUND (err u110))
(define-constant ERR_UNSTAKE_LOCKED (err u111))
(define-constant ERR_REWARD_POOL_EMPTY (err u112))

(define-constant SEVERITY_LOW u1)
(define-constant SEVERITY_MEDIUM u2)
(define-constant SEVERITY_HIGH u3)
(define-constant SEVERITY_CRITICAL u4)

(define-constant TIER_ROOKIE u1)
(define-constant TIER_EXPERIENCED u2)
(define-constant TIER_EXPERT u3)
(define-constant TIER_ELITE u4)

(define-constant REPUTATION_PER_LOW u10)
(define-constant REPUTATION_PER_MEDIUM u25)
(define-constant REPUTATION_PER_HIGH u50)
(define-constant REPUTATION_PER_CRITICAL u100)

(define-constant TIER_ROOKIE_THRESHOLD u0)
(define-constant TIER_EXPERIENCED_THRESHOLD u100)
(define-constant TIER_EXPERT_THRESHOLD u500)
(define-constant TIER_ELITE_THRESHOLD u1500)

(define-constant VAULT_LOW_THRESHOLD u10000000)
(define-constant VAULT_MEDIUM_THRESHOLD u50000000)
(define-constant VAULT_HIGH_THRESHOLD u100000000)

(define-constant MULTIPLIER_LOW u50)
(define-constant MULTIPLIER_MEDIUM u100)
(define-constant MULTIPLIER_HIGH u150)
(define-constant MULTIPLIER_ABUNDANCE u200)

(define-constant ACTIVITY_WINDOW u144)
(define-constant ACTIVITY_LOW_THRESHOLD u2)
(define-constant ACTIVITY_MEDIUM_THRESHOLD u5)
(define-constant ACTIVITY_HIGH_THRESHOLD u10)

(define-constant MIN_STAKE_AMOUNT u1000000)
(define-constant LOCK_PERIOD u144)
(define-constant REWARD_RATE_DENOMINATOR u10000)

(define-map bounty-rates uint uint)
(define-map bug-reports uint {
    reporter: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    severity: uint,
    status: uint,
    reward-amount: uint,
    submitted-at: uint
})

(define-map report-hashes uint (buff 32))

(define-map researcher-stats principal {
    total-reports: uint,
    successful-reports: uint,
    total-earned: uint,
    reputation-points: uint,
    current-tier: uint
})

(define-map tier-multipliers uint uint)

(define-map staker-info principal {
    staked-amount: uint,
    stake-block: uint,
    last-claim-block: uint,
    total-rewards-claimed: uint
})

(define-data-var next-report-id uint u1)
(define-data-var vault-balance uint u0)
(define-data-var total-paid-out uint u0)
(define-data-var vault-active bool true)
(define-data-var dynamic-pricing-enabled bool true)
(define-data-var recent-activity-count uint u0)
(define-data-var last-activity-reset uint u0)
(define-data-var total-staked uint u0)
(define-data-var reward-pool uint u0)
(define-data-var reward-rate uint u100)

(define-constant STATUS_PENDING u1)
(define-constant STATUS_APPROVED u2)
(define-constant STATUS_REJECTED u3)
(define-constant STATUS_PAID u4)

(map-set bounty-rates SEVERITY_LOW u1000000)
(map-set bounty-rates SEVERITY_MEDIUM u5000000)
(map-set bounty-rates SEVERITY_HIGH u15000000)
(map-set bounty-rates SEVERITY_CRITICAL u50000000)

(map-set tier-multipliers TIER_ROOKIE u100)
(map-set tier-multipliers TIER_EXPERIENCED u110)
(map-set tier-multipliers TIER_EXPERT u125)
(map-set tier-multipliers TIER_ELITE u150)

(define-read-only (get-contract-owner)
    CONTRACT_OWNER
)

(define-read-only (get-vault-balance)
    (var-get vault-balance)
)

(define-read-only (get-total-paid-out)
    (var-get total-paid-out)
)

(define-read-only (get-vault-status)
    (var-get vault-active)
)

(define-read-only (get-dynamic-pricing-status)
    (var-get dynamic-pricing-enabled)
)

(define-read-only (get-recent-activity-count)
    (var-get recent-activity-count)
)

(define-read-only (get-total-staked)
    (var-get total-staked)
)

(define-read-only (get-reward-pool)
    (var-get reward-pool)
)

(define-read-only (get-reward-rate)
    (var-get reward-rate)
)

(define-read-only (get-staker-info (staker principal))
    (default-to
        {staked-amount: u0, stake-block: u0, last-claim-block: u0, total-rewards-claimed: u0}
        (map-get? staker-info staker)
    )
)

(define-read-only (get-bounty-rate (severity uint))
    (default-to u0 (map-get? bounty-rates severity))
)

(define-read-only (get-bug-report (report-id uint))
    (map-get? bug-reports report-id)
)

(define-read-only (get-researcher-stats (researcher principal))
    (default-to 
        {total-reports: u0, successful-reports: u0, total-earned: u0, reputation-points: u0, current-tier: TIER_ROOKIE}
        (map-get? researcher-stats researcher)
    )
)

(define-read-only (get-next-report-id)
    (var-get next-report-id)
)

(define-read-only (calculate-reward (severity uint))
    (get-bounty-rate severity)
)

(define-read-only (get-reputation-points-for-severity (severity uint))
    (if (is-eq severity SEVERITY_LOW)
        REPUTATION_PER_LOW
        (if (is-eq severity SEVERITY_MEDIUM)
            REPUTATION_PER_MEDIUM
            (if (is-eq severity SEVERITY_HIGH)
                REPUTATION_PER_HIGH
                (if (is-eq severity SEVERITY_CRITICAL)
                    REPUTATION_PER_CRITICAL
                    u0
                )
            )
        )
    )
)

(define-read-only (calculate-tier-from-reputation (reputation uint))
    (if (>= reputation TIER_ELITE_THRESHOLD)
        TIER_ELITE
        (if (>= reputation TIER_EXPERT_THRESHOLD)
            TIER_EXPERT
            (if (>= reputation TIER_EXPERIENCED_THRESHOLD)
                TIER_EXPERIENCED
                TIER_ROOKIE
            )
        )
    )
)

(define-read-only (get-tier-multiplier (tier uint))
    (default-to u100 (map-get? tier-multipliers tier))
)

(define-read-only (calculate-final-reward (base-reward uint) (tier uint))
    (let 
        (
            (multiplier (get-tier-multiplier tier))
        )
        (/ (* base-reward multiplier) u100)
    )
)

(define-private (update-activity-counter)
    (let 
        (
            (current-block stacks-block-height)
            (last-reset (var-get last-activity-reset))
            (blocks-passed (if (> current-block last-reset) (- current-block last-reset) u0))
        )
        (if (>= blocks-passed ACTIVITY_WINDOW)
            (begin
                (var-set recent-activity-count u1)
                (var-set last-activity-reset current-block)
            )
            (var-set recent-activity-count (+ (var-get recent-activity-count) u1))
        )
    )
)

(define-read-only (get-vault-health-multiplier)
    (let 
        (
            (balance (var-get vault-balance))
        )
        (if (>= balance VAULT_HIGH_THRESHOLD)
            MULTIPLIER_ABUNDANCE
            (if (>= balance VAULT_MEDIUM_THRESHOLD)
                MULTIPLIER_HIGH
                (if (>= balance VAULT_LOW_THRESHOLD)
                    MULTIPLIER_MEDIUM
                    MULTIPLIER_LOW
                )
            )
        )
    )
)

(define-read-only (get-activity-multiplier)
    (let 
        (
            (activity-count (var-get recent-activity-count))
        )
        (if (>= activity-count ACTIVITY_HIGH_THRESHOLD)
            MULTIPLIER_HIGH
            (if (>= activity-count ACTIVITY_MEDIUM_THRESHOLD)
                MULTIPLIER_MEDIUM
                (if (>= activity-count ACTIVITY_LOW_THRESHOLD)
                    u80
                    u60
                )
            )
        )
    )
)

(define-read-only (calculate-dynamic-bounty (severity uint))
    (let 
        (
            (base-rate (get-bounty-rate severity))
            (vault-multiplier (get-vault-health-multiplier))
            (activity-multiplier (get-activity-multiplier))
            (combined-multiplier (/ (+ vault-multiplier activity-multiplier) u2))
        )
        (if (var-get dynamic-pricing-enabled)
            (/ (* base-rate combined-multiplier) u100)
            base-rate
        )
    )
)

(define-read-only (get-current-bounty-rate (severity uint))
    (if (var-get dynamic-pricing-enabled)
        (calculate-dynamic-bounty severity)
        (get-bounty-rate severity)
    )
)

(define-public (deposit-funds (amount uint))
    (begin
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (var-set vault-balance (+ (var-get vault-balance) amount))
        (ok amount)
    )
)

(define-public (submit-bug-report (title (string-ascii 100)) (description (string-ascii 500)) (severity uint))
    (let 
        (
            (report-id (var-get next-report-id))
            (reward-amount (get-current-bounty-rate severity))
        )
        (asserts! (var-get vault-active) ERR_UNAUTHORIZED)
        (asserts! (and (>= severity SEVERITY_LOW) (<= severity SEVERITY_CRITICAL)) ERR_INVALID_SEVERITY)
        (asserts! (> reward-amount u0) ERR_INVALID_SEVERITY)
        
        (update-activity-counter)
        
        (map-set bug-reports report-id {
            reporter: tx-sender,
            title: title,
            description: description,
            severity: severity,
            status: STATUS_PENDING,
            reward-amount: reward-amount,
            submitted-at: stacks-block-height
        })
        
        (let ((current-stats (get-researcher-stats tx-sender)))
            (map-set researcher-stats tx-sender {
                total-reports: (+ (get total-reports current-stats) u1),
                successful-reports: (get successful-reports current-stats),
                total-earned: (get total-earned current-stats),
                reputation-points: (get reputation-points current-stats),
                current-tier: (get current-tier current-stats)
            })
        )
        
        (var-set next-report-id (+ report-id u1))
        (ok report-id)
    )
)

(define-public (approve-bug-report (report-id uint))
    (let 
        (
            (report (unwrap! (map-get? bug-reports report-id) ERR_REPORT_NOT_FOUND))
            (reward-amount (get reward-amount report))
        )
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get status report) STATUS_PENDING) ERR_REPORT_ALREADY_PROCESSED)
        (asserts! (>= (var-get vault-balance) reward-amount) ERR_INSUFFICIENT_FUNDS)
        
        (map-set bug-reports report-id (merge report {status: STATUS_APPROVED}))
        (ok true)
    )
)

(define-public (reject-bug-report (report-id uint))
    (let 
        (
            (report (unwrap! (map-get? bug-reports report-id) ERR_REPORT_NOT_FOUND))
        )
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get status report) STATUS_PENDING) ERR_REPORT_ALREADY_PROCESSED)
        
        (map-set bug-reports report-id (merge report {status: STATUS_REJECTED}))
        (ok true)
    )
)

(define-public (pay-bounty (report-id uint))
    (let 
        (
            (report (unwrap! (map-get? bug-reports report-id) ERR_REPORT_NOT_FOUND))
            (base-reward (get reward-amount report))
            (reporter (get reporter report))
            (current-stats (get-researcher-stats reporter))
            (severity (get severity report))
            (reputation-points (get reputation-points current-stats))
            (new-reputation (+ reputation-points (get-reputation-points-for-severity severity)))
            (new-tier (calculate-tier-from-reputation new-reputation))
            (final-reward (calculate-final-reward base-reward (get current-tier current-stats)))
        )
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get status report) STATUS_APPROVED) ERR_REPORT_ALREADY_PROCESSED)
        (asserts! (>= (var-get vault-balance) final-reward) ERR_INSUFFICIENT_FUNDS)
        
        (try! (as-contract (stx-transfer? final-reward tx-sender reporter)))
        
        (var-set vault-balance (- (var-get vault-balance) final-reward))
        (var-set total-paid-out (+ (var-get total-paid-out) final-reward))
        
        (map-set bug-reports report-id (merge report {status: STATUS_PAID}))
        
        (map-set researcher-stats reporter {
            total-reports: (get total-reports current-stats),
            successful-reports: (+ (get successful-reports current-stats) u1),
            total-earned: (+ (get total-earned current-stats) final-reward),
            reputation-points: new-reputation,
            current-tier: new-tier
        })
        
        (ok final-reward)
    )
)

(define-public (toggle-dynamic-pricing)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set dynamic-pricing-enabled (not (var-get dynamic-pricing-enabled)))
        (ok (var-get dynamic-pricing-enabled))
    )
)

(define-public (update-bounty-rate (severity uint) (new-rate uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (and (>= severity SEVERITY_LOW) (<= severity SEVERITY_CRITICAL)) ERR_INVALID_SEVERITY)
        (asserts! (> new-rate u0) ERR_INVALID_AMOUNT)
        
        (map-set bounty-rates severity new-rate)
        (ok new-rate)
    )
)

(define-public (withdraw-funds (amount uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (asserts! (>= (var-get vault-balance) amount) ERR_INSUFFICIENT_FUNDS)
        
        (try! (as-contract (stx-transfer? amount tx-sender CONTRACT_OWNER)))
        (var-set vault-balance (- (var-get vault-balance) amount))
        (ok amount)
    )
)

(define-public (emergency-pause)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set vault-active false)
        (ok true)
    )
)

(define-public (resume-vault)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set vault-active true)
        (ok true)
    )
)

(define-read-only (get-reports-by-status (status uint))
    (ok status)
)

(define-read-only (get-total-reports)
    (- (var-get next-report-id) u1)
)

(define-public (update-tier-multiplier (tier uint) (new-multiplier uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (and (>= tier TIER_ROOKIE) (<= tier TIER_ELITE)) ERR_INVALID_TIER)
        (asserts! (> new-multiplier u0) ERR_INVALID_AMOUNT)
        
        (map-set tier-multipliers tier new-multiplier)
        (ok new-multiplier)
    )
)

(define-read-only (get-tier-name (tier uint))
    (if (is-eq tier TIER_ROOKIE)
        "Rookie"
        (if (is-eq tier TIER_EXPERIENCED)
            "Experienced"
            (if (is-eq tier TIER_EXPERT)
                "Expert"
                (if (is-eq tier TIER_ELITE)
                    "Elite"
                    "Unknown"
                )
            )
        )
    )
)

(define-read-only (get-leaderboard-info (researcher principal))
    (let 
        (
            (stats (get-researcher-stats researcher))
        )
        {
            researcher: researcher,
            reputation: (get reputation-points stats),
            tier: (get current-tier stats),
            successful-reports: (get successful-reports stats),
            total-earned: (get total-earned stats)
        }
    )
)

(define-read-only (get-pricing-metrics)
    {
        vault-balance: (var-get vault-balance),
        vault-multiplier: (get-vault-health-multiplier),
        activity-count: (var-get recent-activity-count),
        activity-multiplier: (get-activity-multiplier),
        dynamic-enabled: (var-get dynamic-pricing-enabled)
    }
)

(define-read-only (preview-dynamic-rates)
    {
        low: (get-current-bounty-rate SEVERITY_LOW),
        medium: (get-current-bounty-rate SEVERITY_MEDIUM),
        high: (get-current-bounty-rate SEVERITY_HIGH),
        critical: (get-current-bounty-rate SEVERITY_CRITICAL)
    }
)

(define-read-only (preview-payout (reporter principal) (severity uint))
    (let
        (
            (stats (get-researcher-stats reporter))
            (tier (get current-tier stats))
            (base (get-current-bounty-rate severity))
            (final (calculate-final-reward base tier))
        )
        {
            reporter: reporter,
            severity: severity,
            tier: tier,
            base-reward: base,
            final-reward: final
        }
    )
)

(define-read-only (calculate-pending-rewards (staker principal))
    (let
        (
            (info (get-staker-info staker))
            (staked (get staked-amount info))
            (last-claim (get last-claim-block info))
        )
        (if (is-eq staked u0)
            u0
            (let
                (
                    (blocks-elapsed (if (> stacks-block-height last-claim) 
                                        (- stacks-block-height last-claim) 
                                        u0))
                    (total-staked-amount (var-get total-staked))
                )
                (if (is-eq total-staked-amount u0)
                    u0
                    (/ (* (* staked blocks-elapsed) (var-get reward-rate)) 
                       (* total-staked-amount REWARD_RATE_DENOMINATOR))
                )
            )
        )
    )
)

(define-read-only (get-staking-apy)
    (let
        (
            (total-staked-amount (var-get total-staked))
        )
        (if (is-eq total-staked-amount u0)
            u0
            (/ (* (var-get reward-rate) u144 u365) REWARD_RATE_DENOMINATOR)
        )
    )
)

(define-public (stake-tokens (amount uint))
    (let
        (
            (current-info (get-staker-info tx-sender))
            (current-staked (get staked-amount current-info))
            (current-block stacks-block-height)
        )
        (asserts! (>= amount MIN_STAKE_AMOUNT) ERR_INSUFFICIENT_STAKE)
        (asserts! (var-get vault-active) ERR_UNAUTHORIZED)
        
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        
        (if (> current-staked u0)
            (let
                (
                    (pending-rewards (calculate-pending-rewards tx-sender))
                )
                (map-set staker-info tx-sender {
                    staked-amount: (+ current-staked amount),
                    stake-block: (get stake-block current-info),
                    last-claim-block: current-block,
                    total-rewards-claimed: (+ (get total-rewards-claimed current-info) pending-rewards)
                })
                (if (> pending-rewards u0)
                    (begin
                        (asserts! (>= (var-get reward-pool) pending-rewards) ERR_REWARD_POOL_EMPTY)
                        (try! (as-contract (stx-transfer? pending-rewards tx-sender tx-sender)))
                        (var-set reward-pool (- (var-get reward-pool) pending-rewards))
                        true
                    )
                    true
                )
            )
            (map-set staker-info tx-sender {
                staked-amount: amount,
                stake-block: current-block,
                last-claim-block: current-block,
                total-rewards-claimed: u0
            })
        )
        
        (var-set total-staked (+ (var-get total-staked) amount))
        (ok amount)
    )
)

(define-public (unstake-tokens (amount uint))
    (let
        (
            (current-info (get-staker-info tx-sender))
            (current-staked (get staked-amount current-info))
            (stake-block (get stake-block current-info))
            (current-block stacks-block-height)
            (blocks-staked (if (> current-block stake-block) (- current-block stake-block) u0))
        )
        (asserts! (> current-staked u0) ERR_NO_STAKE_FOUND)
        (asserts! (>= current-staked amount) ERR_INSUFFICIENT_STAKE)
        (asserts! (>= blocks-staked LOCK_PERIOD) ERR_UNSTAKE_LOCKED)
        
        (let
            (
                (pending-rewards (calculate-pending-rewards tx-sender))
            )
            (try! (as-contract (stx-transfer? amount tx-sender tx-sender)))
            
            (map-set staker-info tx-sender {
                staked-amount: (- current-staked amount),
                stake-block: stake-block,
                last-claim-block: current-block,
                total-rewards-claimed: (+ (get total-rewards-claimed current-info) pending-rewards)
            })
            
            (if (> pending-rewards u0)
                (begin
                    (asserts! (>= (var-get reward-pool) pending-rewards) ERR_REWARD_POOL_EMPTY)
                    (try! (as-contract (stx-transfer? pending-rewards tx-sender tx-sender)))
                    (var-set reward-pool (- (var-get reward-pool) pending-rewards))
                    true
                )
                true
            )
            
            (var-set total-staked (- (var-get total-staked) amount))
            (ok amount)
        )
    )
)

(define-public (claim-staking-rewards)
    (let
        (
            (current-info (get-staker-info tx-sender))
            (current-staked (get staked-amount current-info))
            (pending-rewards (calculate-pending-rewards tx-sender))
            (current-block stacks-block-height)
        )
        (asserts! (> current-staked u0) ERR_NO_STAKE_FOUND)
        (asserts! (> pending-rewards u0) ERR_REWARD_POOL_EMPTY)
        (asserts! (>= (var-get reward-pool) pending-rewards) ERR_REWARD_POOL_EMPTY)
        
        (try! (as-contract (stx-transfer? pending-rewards tx-sender tx-sender)))
        
        (map-set staker-info tx-sender {
            staked-amount: current-staked,
            stake-block: (get stake-block current-info),
            last-claim-block: current-block,
            total-rewards-claimed: (+ (get total-rewards-claimed current-info) pending-rewards)
        })
        
        (var-set reward-pool (- (var-get reward-pool) pending-rewards))
        (ok pending-rewards)
    )
)

(define-public (fund-reward-pool (amount uint))
    (begin
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (var-set reward-pool (+ (var-get reward-pool) amount))
        (ok amount)
    )
)

(define-public (set-reward-rate (new-rate uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (> new-rate u0) ERR_INVALID_AMOUNT)
        (var-set reward-rate new-rate)
        (ok new-rate)
    )
)

(define-public (set-report-hash (report-id uint) (hash (buff 32)))
    (let
        (
            (report (unwrap! (map-get? bug-reports report-id) ERR_REPORT_NOT_FOUND))
            (owner (get reporter report))
            (status (get status report))
        )
        (asserts! (is-eq owner tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-eq status STATUS_PENDING) ERR_REPORT_ALREADY_PROCESSED)
        (map-set report-hashes report-id hash)
        (ok true)
    )
)

(define-read-only (get-report-hash (report-id uint))
    (map-get? report-hashes report-id)
)
