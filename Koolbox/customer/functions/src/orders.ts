// orders.ts - Server-authoritative order operations
// Migrated from legacy Cloud Functions createOrder, transitionOrder, confirmCashCollected
// All client-supplied values are validated server-side.
// Never trust prices, wallet balances, delivery fees, or commissions from clients.