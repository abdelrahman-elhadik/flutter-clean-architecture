import express from 'express';
import { checkout, listOrders } from '../controllers/orderController.js';
import { authenticateToken } from '../middleware/auth.js';

const router = express.Router();

router.use(authenticateToken);

router.post('/', checkout);
router.get('/', listOrders);

export default router;
