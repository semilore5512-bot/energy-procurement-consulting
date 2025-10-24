# Energy Procurement Consulting

Smart contract system that enables energy procurement consultants to manage supplier negotiations, market analysis, and savings verification. Clients can track contract performance and verify cost reductions achieved through strategic energy purchasing.

## What's Included

- Supplier contract creation with rate and volume tracking
- Market analysis submission with pricing recommendations  
- Savings verification comparing baseline vs actual costs
- Contract verification by platform administrators
- Aggregate savings reporting across all contracts

## Technical Approach

Three separate Clarity maps handle different aspects: supplier-contracts for negotiated agreements, market-analysis for pricing intelligence, and savings-verification for cost reduction tracking. The verify-savings function calculates savings on-chain and accumulates totals automatically.
