# WonPay — KRW stablecoin invoice escrow on GIWA
UP ID invoice + QR payload + milestone-proof escrow, deployed on GIWA Sepolia (91342). Testnet only, MockKRW is not real money.
## Flow
1. Payer faucets MockKRW, approves escrow, `createInvoice(payee, "name.up", amount, deadline)` — funds locked.
2. QR code encodes `qrPayload(id)` = `giwa-wonpay://invoice/<id>?upid=<upId>&amount=<raw>`; scanning app reads onchain invoice before paying/approving.
3. Payee `submitProof(id, proofHash, proofURI)` (milestone evidence hash + link).
4. Payer `approveAndRelease(id)` pays payee. No proof by deadline → payer `refundAfterDeadline(id)`.
5. Either party `dispute(id)`; arbiter `resolveDispute(id, payPayee)`.
## Contracts
- `src/MockKRW.sol` testnet KRW stablecoin mock, 6 decimals, capped faucet
- `src/WonInvoiceEscrow.sol` escrow, reentrancy-guarded, CEI, status machine
- `src/GiwaStreak.sol` daily check-in streak (separate)
Tests: `forge test` 8/8 PASS (happy, refund, early-refund revert, stranger release revert, double release revert, dispute, QR, zero amount).
## Adversarial notes
- Fee-on-transfer/rebasing tokens would break amount accounting — only use plain ERC20 stablecoins.
- Arbiter is trusted for disputes only; cannot move non-disputed funds.
- UP ID string is a label; payee address is authoritative. Verify UP ID→address binding offchain before funding.
- Proof hash proves evidence existed, not that work is good — payer approval is the quality gate.
Deploy addresses/txs: DEPLOY.md. Explorer https://sepolia-explorer.giwa.io
