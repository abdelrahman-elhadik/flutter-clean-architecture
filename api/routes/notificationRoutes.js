import express from 'express';
import {
    getNotifications,
    readNotification,
    readAllNotifications,
    deleteNotifications
} from '../controllers/notificationController.js';
import { authenticateToken } from '../middleware/auth.js';

const router = express.Router();

router.use(authenticateToken);

router.get('/', getNotifications);
router.put('/:id/read', readNotification);
router.put('/read-all', readAllNotifications);
router.delete('/', deleteNotifications);

export default router;
