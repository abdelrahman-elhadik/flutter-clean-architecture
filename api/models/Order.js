export default class Order {
  constructor({ id, userId, total, status, createdAt, voucher }) {
    this.id = id;
    this.userId = userId;
    this.total = total;
    this.status = status;
    this.createdAt = createdAt;
    this.voucher = voucher;
  }
}
