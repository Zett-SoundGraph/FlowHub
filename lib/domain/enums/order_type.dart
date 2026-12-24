// /// Whether the customer eats in the store or takes the order away.
// ///
// /// A dine-in order is handed over by staff: it never goes to the pickup
// /// table (no ORDER_READY) and is moved to DONE by hand on FlowHub. Takeout
// /// is the default, which is how every order behaved before this existed.
/// Whether the customer eats in the store or takes the order away. Only a
/// hint for preparing the cup (cup, lid): Smaregi has no such field, so
/// Flow Manager reads it from the tax rate staff chose (8 % takeout, 10 %
/// dine-in), which can be wrong. Every order goes to the pickup table,
/// dine-in included. Takeout is the default, which is how every order
/// behaved before this existed.
enum OrderType {
  takeout,
  dineIn,
  // Order level only: the order has both takeout and dine-in cups (each
  // cup has its own, see SubItem.orderType).
  mixed,
}
