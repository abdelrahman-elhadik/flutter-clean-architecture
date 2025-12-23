import { initDB } from '../config/db.js';
import Notification from '../models/Notification.js';

export async function getNotificationsForUser(userId) {
    const db = await initDB();
    const rows = await db.all('SELECT * FROM notifications WHERE userId = ? ORDER BY createdAt DESC', [userId]);
    return rows.map(row => new Notification(row));
}

export async function createNotification(userId, title, message, type) {
    const db = await initDB();
    const result = await db.run(
        'INSERT INTO notifications (userId, title, message, type) VALUES (?, ?, ?, ?)',
        [userId, title, message, type]
    );
    return result.lastID;
}

export async function markAsRead(notificationId, userId) {
    const db = await initDB();
    await db.run('UPDATE notifications SET isRead = 1 WHERE id = ? AND userId = ?', [notificationId, userId]);
}

export async function markAllAsReadForUser(userId) {
    const db = await initDB();
    await db.run('UPDATE notifications SET isRead = 1 WHERE userId = ?', [userId]);
}

export async function clearNotificationsForUser(userId) {
    const db = await initDB();
    await db.run('DELETE FROM notifications WHERE userId = ?', [userId]);
}
