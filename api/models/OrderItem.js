export default class OrderItem {
  constructor({ id, orderId, productId, quantity }) {
    this.id = id;
    this.orderId = orderId;
    this.productId = productId;
    this.quantity = quantity;
  }
}
