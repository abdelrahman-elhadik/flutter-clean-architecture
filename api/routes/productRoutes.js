import express from 'express';
import { listProducts, getProduct, toggleFavourite } from '../controllers/productController.js';
const router = express.Router();

router.get('/', listProducts);
router.get('/:id', getProduct);
router.post('/:id/favourite', toggleFavourite);

export default router;
