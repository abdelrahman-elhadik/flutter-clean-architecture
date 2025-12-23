import {
    getNotificationsForUser,
    markAsRead,
    markAllAsReadForUser,
    clearNotificationsForUser
} from '../services/notificationService.js';

export async function getNotifications(req, res) {
    try {
        const userId = req.user.id;
        const notifications = await getNotificationsForUser(userId);
        res.json(notifications);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
}

export async function readNotification(req, res) {
    try {
        const userId = req.user.id;
        await markAsRead(req.params.id, userId);
        res.json({ success: true });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
}

export async function readAllNotifications(req, res) {
    try {
        const userId = req.user.id;
        await markAllAsReadForUser(userId);
        res.json({ success: true });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
}

export async function deleteNotifications(req, res) {
    try {
        const userId = req.user.id;
        await clearNotificationsForUser(userId);
        res.json({ success: true });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
}
