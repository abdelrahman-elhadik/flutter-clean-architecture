import express from 'express';
import { sendMessage, getMessages, getConversations, uploadAudio } from '../controllers/chatController.js';
import { authenticateToken } from '../middleware/auth.js';
import { upload } from '../middleware/upload.js';

const router = express.Router();

router.use(authenticateToken);

router.post('/upload-audio', upload.single('audio'), uploadAudio);
router.post('/send', sendMessage);
router.get('/messages/:otherId', getMessages);
router.get('/conversations', getConversations);

export default router;
