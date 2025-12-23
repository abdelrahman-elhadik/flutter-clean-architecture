import { initDB } from '../config/db.js';
import Order from '../models/Order.js';
import OrderItem from '../models/OrderItem.js';

export async function createOrder(userId, cart, voucher) {
  const db = await initDB();
  const total = cart.reduce((sum, item) => sum + (item.price * item.quantity), 0);
  const status = 'pending';
  const createdAt = new Date().toISOString();
  const result = await db.run('INSERT INTO orders (userId, total, status, createdAt, voucher) VALUES (?, ?, ?, ?, ?)', [userId, total, status, createdAt, voucher]);
  const orderId = result.lastID;
  for (const item of cart) {
    await db.run('INSERT INTO order_items (orderId, productId, quantity) VALUES (?, ?, ?)', [orderId, item.productId, item.quantity]);
  }
  return new Order({ id: orderId, userId, total, status, createdAt, voucher });
}

export async function getOrdersForUser(userId) {
  const db = await initDB();
  const rows = await db.all('SELECT * FROM orders WHERE userId = ?', [userId]);
  return rows.map(row => new Order(row));
}
