import { initDB } from '../config/db.js';
import Product from '../models/Product.js';

export async function getAllProducts({ popular, category, search, favourite } = {}) {
  const db = await initDB();
  let query = 'SELECT * FROM products WHERE 1=1';
  let params = [];

  if (popular === 'true' || popular === true || popular === 1) {
    query += ' AND isPopular = 1';
  }

  if (arguments[0]?.favourite === 'true' || arguments[0]?.favourite === true || arguments[0]?.favourite === 1) {
    query += ' AND isFavourite = 1';
  }

  if (category) {
    query += ' AND category = ?';
    params.push(category);
  }

  if (search) {
    query += ' AND title LIKE ?';
    params.push(`%${search}%`);
  }

  const rows = await db.all(query, params);
  return rows.map(row => new Product(row));
}

export async function getProductById(id) {
  const db = await initDB();
  const row = await db.get('SELECT * FROM products WHERE id = ?', [id]);
  return row ? new Product(row) : null;
}

export async function toggleProductFavourite(id) {
  const db = await initDB();
  const product = await getProductById(id);
  if (!product) throw new Error('Product not found');

  const newValue = product.isFavourite ? 0 : 1;
  await db.run('UPDATE products SET isFavourite = ? WHERE id = ?', [newValue, id]);
  return { ...product, isFavourite: !!newValue };
}
