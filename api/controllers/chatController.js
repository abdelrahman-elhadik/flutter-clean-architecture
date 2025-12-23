import { createNotification } from '../services/notificationService.js';

export const sendMessage = async (req, res) => {
    const { receiverId, text } = req.body;
    const senderId = req.user.id;
    const db = req.app.locals.db;

    try {
        const result = await db.run(
            'INSERT INTO messages (senderId, receiverId, text) VALUES (?, ?, ?)',
            [senderId, receiverId, text]
        );

        const newMessage = await db.get('SELECT * FROM messages WHERE id = ?', result.lastID);

        // Notify the receiver
        const notificationText = text.trim().toUpperCase().startsWith("AUDIO_URL:")
            ? "Sent a voice message 🎤"
            : text;

        await createNotification(
            receiverId,
            "New Message 💬",
            notificationText,
            "chat"
        );

        res.status(201).json(newMessage);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

export const getMessages = async (req, res) => {
    const { otherId } = req.params;
    const userId = req.user.id;
    const db = req.app.locals.db;

    try {
        const messages = await db.all(
            `SELECT * FROM messages 
       WHERE (senderId = ? AND receiverId = ?) 
          OR (senderId = ? AND receiverId = ?)
       ORDER BY createdAt ASC`,
            [userId, otherId, otherId, userId]
        );

        // Mark as read
        await db.run(
            'UPDATE messages SET isRead = 1 WHERE senderId = ? AND receiverId = ?',
            [otherId, userId]
        );

        res.json(messages);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

export const getConversations = async (req, res) => {
    const userId = req.user.id;
    const db = req.app.locals.db;

    try {
        // Simplified but effective query for SQLite
        const conversations = await db.all(
            `SELECT 
        u.id, 
        u.firstName, 
        u.lastName, 
        u.email,
        u.profilePicture,
        (SELECT text FROM messages WHERE (senderId = u.id AND receiverId = ?) OR (senderId = ? AND receiverId = u.id) ORDER BY createdAt DESC LIMIT 1) as lastMessage,
        (SELECT createdAt FROM messages WHERE (senderId = u.id AND receiverId = ?) OR (senderId = ? AND receiverId = u.id) ORDER BY createdAt DESC LIMIT 1) as time,
        (SELECT COUNT(*) FROM messages WHERE senderId = u.id AND receiverId = ? AND isRead = 0) as unreadCount
       FROM users u
       WHERE u.id IN (
         SELECT senderId FROM messages WHERE receiverId = ?
         UNION
         SELECT receiverId FROM messages WHERE senderId = ?
       ) AND u.id != ?`,
            [userId, userId, userId, userId, userId, userId, userId, userId]
        );

        res.json(conversations);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

export const uploadAudio = async (req, res) => {
    if (!req.file) {
        return res.status(400).json({ error: 'No audio file provided' });
    }

    const audioUrl = `/uploads/${req.file.filename}`;
    res.json({ url: audioUrl });
};
