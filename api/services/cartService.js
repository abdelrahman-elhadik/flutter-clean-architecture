import { initDB } from '../config/db.js';
import Cart from '../models/Cart.js';

export async function getCartForUser(userId) {
  const db = await initDB();
  const rows = await db.all(`
    SELECT c.*, p.title, p.price, p.images 
    FROM cart c 
    JOIN products p ON c.productId = p.id 
    WHERE c.userId = ?
  `, [userId]);
  return rows.map(row => ({
    ...row,
    images: JSON.parse(row.images || '[]')
  }));
}

export async function addCartItem(userId, productId, quantity) {
  const db = await initDB();
  const existing = await db.get('SELECT * FROM cart WHERE userId = ? AND productId = ?', [userId, productId]);

  if (existing) {
    await db.run('UPDATE cart SET quantity = quantity + ? WHERE userId = ? AND productId = ?', [quantity, userId, productId]);
  } else {
    await db.run('INSERT INTO cart (userId, productId, quantity) VALUES (?, ?, ?)', [userId, productId, quantity]);
  }
}

export async function removeCartItem(userId, productId) {
  const db = await initDB();
  await db.run('DELETE FROM cart WHERE userId = ? AND productId = ?', [userId, productId]);
}
export async function clearCartForUser(userId) {
  const db = await initDB();
  await db.run('DELETE FROM cart WHERE userId = ?', [userId]);
}
