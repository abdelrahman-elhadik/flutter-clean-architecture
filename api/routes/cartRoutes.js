import express from 'express';
import { getCart, addToCart, removeFromCart } from '../controllers/cartController.js';
import { authenticateToken } from '../middleware/auth.js';

const router = express.Router();

router.use(authenticateToken);

router.get('/', getCart);
router.post('/', addToCart);
router.delete('/:productId', removeFromCart);

export default router;
