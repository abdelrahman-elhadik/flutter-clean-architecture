import express from 'express';
import { register, login, forgotPassword, verifyOtp, getProfile, updateProfile, verifyPhoneUpdate, resetPassword, uploadProfilePicture } from '../controllers/userController.js';
import { authenticateToken } from '../middleware/auth.js';
import { upload } from '../middleware/upload.js';

const router = express.Router();

router.post('/register', register);
router.post('/login', login);
router.post('/forgot-password', forgotPassword);
router.post('/reset-password', resetPassword);
router.post('/verify-otp', verifyOtp);

// Protected routes
router.get('/profile', authenticateToken, getProfile);
router.put('/profile', authenticateToken, updateProfile);
router.post('/verify-phone-update', authenticateToken, verifyPhoneUpdate);
router.post('/profile-picture', authenticateToken, upload.single('image'), uploadProfilePicture);

export default router;
