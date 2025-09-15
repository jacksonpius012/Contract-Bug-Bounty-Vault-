# 🛡️ Contract Bug Bounty Vault

> 🔍 **Incentivizing Security Through Smart Contracts**

A decentralized bug bounty vault built on Stacks that rewards security researchers for finding vulnerabilities in smart contracts. This MVP demonstrates how blockchain can revolutionize security incentivization! 

## 🚀 Features

- 💰 **Deposit Funds**: Organizations can deposit STX tokens to fund bug bounties
- 🐛 **Submit Bug Reports**: Researchers can submit detailed vulnerability reports
- 📊 **Severity-Based Rewards**: Different payout rates based on bug severity levels
- ✅ **Admin Review Process**: Contract owners can approve/reject bug reports
- 💸 **Automated Payouts**: Instant STX payments to researchers
- 📈 **Researcher Stats**: Track performance and earnings of security researchers
- ⚡ **Emergency Controls**: Pause/resume functionality for security
- 🏆 **Reputation & Tier System**: Gamified progression with tier-based bonus multipliers
- 📈 **Dynamic Bounty Pricing**: AI-powered rate adjustments based on vault health and activity

## 🎯 Severity Levels & Rewards

| Severity | 💰 Default Reward | 📝 Description |
|----------|-------------------|----------------|
| 🟢 Low | 1 STX | Minor issues, optimizations |
| 🟡 Medium | 5 STX | Moderate vulnerabilities |
| 🟠 High | 15 STX | Serious security flaws |
| 🔴 Critical | 50 STX | Critical vulnerabilities |

## 🏆 Reputation & Tier System

Researchers earn reputation points and unlock progressive tiers with exclusive benefits:

| Tier | 🏅 Name | 📊 Reputation Required | 🎉 Bonus Multiplier | 💰 Example (5 STX base) |
|------|---------|----------------------|-------------------|-------------------------|
| 🥉 1 | Rookie | 0 points | 100% (no bonus) | 5 STX |
| 🥈 2 | Experienced | 100 points | 110% (+10%) | 5.5 STX |
| 🥇 3 | Expert | 500 points | 125% (+25%) | 6.25 STX |
| 💎 4 | Elite | 1500 points | 150% (+50%) | 7.5 STX |

### 📈 Reputation Points Earned:
- 🟢 Low Severity: 10 points
- 🟡 Medium Severity: 25 points  
- 🟠 High Severity: 50 points
- 🔴 Critical Severity: 100 points

## 📈 Dynamic Bounty Pricing

Smart contract automatically adjusts bounty rates based on real-time market conditions:

### 🏦 Vault Health Multipliers:
| Vault Balance | 📊 Health Status | 🎯 Rate Multiplier | 💰 Example (5 STX base) |
|---------------|------------------|-------------------|-------------------------|
| < 10 STX | 🔴 Critical | 50% (-50%) | 2.5 STX |
| 10-50 STX | 🟡 Stable | 100% (base) | 5 STX |
| 50-100 STX | 🟢 Healthy | 150% (+50%) | 7.5 STX |
| > 100 STX | 💎 Abundant | 200% (+100%) | 10 STX |

### 📊 Activity-Based Adjustments:
- **🔥 High Activity** (10+ reports): +50% bonus to attract quality over quantity  
- **⚡ Medium Activity** (5-9 reports): Standard rates maintained
- **📉 Low Activity** (2-4 reports): -20% to preserve funds
- **💤 Minimal Activity** (<2 reports): -40% conservation mode

### 🧮 Smart Rate Calculation:
`Final Rate = Base Rate × ((Vault Multiplier + Activity Multiplier) ÷ 2)`

## 🔧 Contract Functions

### 💼 Admin Functions
- `deposit-funds(amount)` - Add STX to the bounty vault
- `approve-bug-report(report-id)` - Approve a submitted bug report
- `reject-bug-report(report-id)` - Reject a bug report
- `pay-bounty(report-id)` - Pay approved bounty to researcher
- `update-bounty-rate(severity, new-rate)` - Modify reward amounts
- `update-tier-multiplier(tier, new-multiplier)` - Adjust tier bonus percentages
- `toggle-dynamic-pricing()` - Enable/disable dynamic pricing system
- `withdraw-funds(amount)` - Withdraw unused funds
- `emergency-pause()` - Pause all submissions
- `resume-vault()` - Resume normal operations

### 🔍 Researcher Functions
- `submit-bug-report(title, description, severity)` - Submit a new vulnerability report

### 📊 Read-Only Functions
- `get-vault-balance()` - Check current vault balance
- `get-bug-report(report-id)` - Get details of specific bug report
- `get-researcher-stats(researcher)` - View researcher's performance stats including reputation and tier
- `get-bounty-rate(severity)` - Check current reward rate for severity level
- `get-leaderboard-info(researcher)` - Get researcher's leaderboard data
- `get-tier-name(tier)` - Get human-readable tier name
- `calculate-final-reward(base-reward, tier)` - Preview tier-adjusted reward amount
- `get-current-bounty-rate(severity)` - Get dynamic/current rate for severity level
- `get-pricing-metrics()` - View vault health and activity metrics
- `preview-dynamic-rates()` - Preview all current dynamic rates

## 🚀 Quick Start

### 1️⃣ Deploy the Contract
```bash
clarinet deploy
```

### 2️⃣ Fund the Vault
```clarity
(contract-call? .contract-bug-bounty-vault deposit-funds u100000000)
```

### 3️⃣ Submit a Bug Report
```clarity
(contract-call? .contract-bug-bounty-vault submit-bug-report 
  "SQL Injection in Login" 
  "Found potential SQL injection vulnerability in user authentication"
  u3)
```

### 4️⃣ Check Dynamic Rates
```clarity
;; View current dynamic pricing
(contract-call? .contract-bug-bounty-vault preview-dynamic-rates)

;; Check vault health metrics
(contract-call? .contract-bug-bounty-vault get-pricing-metrics)
```

### 5️⃣ Admin Review & Payment
```clarity
;; Approve the report
(contract-call? .contract-bug-bounty-vault approve-bug-report u1)

;; Pay the bounty (automatically uses dynamic rate)
(contract-call? .contract-bug-bounty-vault pay-bounty u1)
```

## 🏗️ Example Usage Workflow

1. **🏢 Organization Setup**
   - Deploy the contract
   - Deposit initial funding (e.g., 100 STX)
   - Set appropriate bounty rates

2. **🕵️ Security Researcher**
   - Review the target contract
   - Find a vulnerability
   - Submit detailed bug report with appropriate severity

3. **👨‍💼 Admin Review**
   - Review submitted reports
   - Verify vulnerability claims
   - Approve valid reports
   - Process payments to researchers

4. **📊 Tracking & Analytics**
   - Monitor vault balance
   - Track researcher performance
   - Analyze security improvement metrics

## 🔒 Security Features

- **👑 Owner-Only Admin Functions**: Critical operations restricted to contract deployer
- **⏸️ Emergency Pause**: Ability to halt operations during security incidents
- **💰 Balance Validation**: Prevents overpayment beyond vault capacity
- **📋 Status Tracking**: Prevents double-processing of reports
- **🔍 Input Validation**: Comprehensive parameter checking

## 🧪 Testing

Run the test suite to verify contract functionality:

```bash
clarinet test
```

## 🛠️ Development

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm for additional tooling

### Project Structure
```
├── contracts/
│   └── contract-bug-bounty-vault.clar    # Main contract
├── tests/
│   └── contract-bug-bounty-vault_test.ts # Test suite
├── settings/
│   └── Devnet.toml                       # Network configuration
└── Clarinet.toml                         # Project configuration
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Add comprehensive tests
4. Submit a pull request

## 📋 Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR_UNAUTHORIZED | Caller lacks required permissions |
| 101 | ERR_INSUFFICIENT_FUNDS | Vault has insufficient balance |
| 102 | ERR_INVALID_AMOUNT | Invalid amount provided |
| 103 | ERR_REPORT_NOT_FOUND | Bug report doesn't exist |
| 104 | ERR_REPORT_ALREADY_PROCESSED | Report already reviewed |
| 105 | ERR_INVALID_SEVERITY | Severity level out of range |
| 106 | ERR_VAULT_EMPTY | No funds available in vault |

## 🎓 Educational Value

This contract demonstrates:
- **💡 Security Incentivization**: How to properly reward security research
- **🎯 Access Control Patterns**: Owner-based permission systems
- **💰 Token Economics**: Managing bounty pools and payouts
- **📊 Data Management**: Efficient storage and retrieval patterns
- **🔄 State Management**: Proper status tracking and transitions

---

*🌟 Built with Clarity on Stacks blockchain for maximum security and transparency*
