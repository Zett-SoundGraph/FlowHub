/// Whether the customer eats in the store or takes the order away.
///
/// A dine-in order is handed over by staff: it never goes to the pickup
/// table (no ORDER_READY) and is moved to DONE by hand on FlowHub. Takeout
/// is the default, which is how every order behaved before this existed.
enum OrderType {
  takeout,
  dineIn,
}
