import { initDB } from '../config/db.js';
import User from '../models/User.js';

export async function findUserByEmail(email) {
  const db = await initDB();
  const row = await db.get('SELECT * FROM users WHERE email = ?', [email]);
  return row ? new User(row) : null;
}

export async function createUser(userData) {
  const db = await initDB();
  const { email, password, firstName, lastName, phone, address, profilePicture } = userData;
  const result = await db.run(
    'INSERT INTO users (email, password, firstName, lastName, phone, address, profilePicture) VALUES (?, ?, ?, ?, ?, ?, ?)',
    [email, password, firstName, lastName, phone, address, profilePicture]
  );
  return new User({ id: result.lastID, ...userData });
}

export async function getUserById(id) {
  const db = await initDB();
  const row = await db.get('SELECT * FROM users WHERE id = ?', [id]);
  return row ? new User(row) : null;
}

export async function updateUser(id, userData) {
  const db = await initDB();
  const { email, password, firstName, lastName, phone, address } = userData;

  let query = 'UPDATE users SET ';
  const params = [];
  const fields = [];

  if (email) { fields.push('email = ?'); params.push(email); }
  if (password) { fields.push('password = ?'); params.push(password); }
  if (firstName) { fields.push('firstName = ?'); params.push(firstName); }
  if (lastName) { fields.push('lastName = ?'); params.push(lastName); }
  if (phone) { fields.push('phone = ?'); params.push(phone); }
  if (address) { fields.push('address = ?'); params.push(address); }
  if (userData.profilePicture !== undefined) {
    fields.push('profilePicture = ?');
    params.push(userData.profilePicture);
  }

  if (fields.length === 0) return getUserById(id);

  query += fields.join(', ') + ' WHERE id = ?';
  params.push(id);

  await db.run(query, params);
  return getUserById(id);
}
