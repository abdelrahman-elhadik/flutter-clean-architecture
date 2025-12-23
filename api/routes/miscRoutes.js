import express from 'express';
import { getBanners } from '../controllers/miscController.js';
const router = express.Router();

router.get('/banners', getBanners);

export default router;
