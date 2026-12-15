# TILAS — won super app on GIWA
DEX swap ETH/mKRW + UP ID invoice QR + milestone escrow + send + LP + limit orders +
referral + merchant links + streak + Dojang badge placeholder. GIWA Sepolia (91342) testnet.
MockKRW is not real money. Website: cream/brown with GIWA red accent, simple elegant.
## Contracts (live, verified)
- TilasPool 0x8778afd9e3c70dc721c70c22dfc0d1705e833f22 — constant-product ETH/mKRW, 0.3% fee, LP shares, slippage+deadline, donation-proof reserves, MINIMUM_LIQUIDITY lock
- TilasHub 0x0d8a3cb1c861bee1cb60665ef7b8a46738102fb8 — limit orders, referral registry, merchant links, badge placeholder (NOT official Dojang)
- WonInvoiceEscrow 0xc1646247785544bdfe51f1295d5e27478eb23e57 — invoice #1 ₩50,000 released
- MockKRW 0x36223f0ef446f90ed2c9c1fea4100a7df5bfd440 · GiwaStreak 0x9883a6edf394801873eb88b263790417ba2dd088
## Verified live
Pool seeded 0.001 ETH + 1,400 mKRW; swaps both directions executed; reserves 0.001020 ETH / 1,373.07 mKRW.
Limit order #1 open: sell 14,000 mKRW ≥0.01 ETH. Merchant TILAS Store/sanubari.up set. Referral registered, 10 points.
Tests: forge test 25/25 PASS (escrow 8, pool 10, hub 7).
## Adversarial notes
Fee-on-transfer tokens break accounting — plain ERC20 only. UP ID is a label, address authoritative.
Badge is a self-attested placeholder, not GIWA Dojang attestation. Bridge: official GIWA bridge only.
