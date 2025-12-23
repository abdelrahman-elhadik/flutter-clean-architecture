import express from 'express';
import bodyParser from 'body-parser';
import cors from 'cors';

const app = express();
app.use(cors());
app.use(bodyParser.json());

// --- AUTH ---
app.post('/api/auth/register', (req, res) => {
  res.status(201).json({ userId: 1, email: req.body.email });
});

app.post('/api/auth/login', (req, res) => {
  res.json({ token: 'demo-token', userId: 1 });
});

app.post('/api/auth/forgot-password', (req, res) => {
  res.json({ message: 'Reset link sent' });
});

app.post('/api/auth/verify-otp', (req, res) => {
  res.json({ message: 'Verified' });
});

// --- USER PROFILE ---
app.get('/api/user/profile', (req, res) => {
  res.json({
    userId: 1,
    email: 'user@example.com',
    firstName: 'John',
    lastName: 'Doe',
    phone: '1234567890',
    address: '123 Main St'
  });
});

app.put('/api/user/profile', (req, res) => {
  res.json({ success: true });
});

// --- PRODUCTS ---
app.get('/api/products', (req, res) => {
  res.json([
    {
      id: 1,
      title: 'Wireless Controller for PS4',
      description: 'Demo product',
      images: ['img1.png'],
      colors: ['#FFF'],
      price: 64.99,
      rating: 4.5,
      isFavourite: true,
      isPopular: true
    }
  ]);
});

app.get('/api/products/:id', (req, res) => {
  res.json({
    id: req.params.id,
    title: 'Wireless Controller for PS4',
    description: 'Demo product',
    images: ['img1.png'],
    colors: ['#FFF'],
    price: 64.99,
    rating: 4.5,
    isFavourite: true,
    isPopular: true
  });
});

// --- CART ---
app.get('/api/cart', (req, res) => {
  res.json([
    { productId: 1, quantity: 2 }
  ]);
});

app.post('/api/cart', (req, res) => {
  res.json({ success: true });
});

app.delete('/api/cart/:productId', (req, res) => {
  res.json({ success: true });
});

// --- ORDERS ---
app.post('/api/orders', (req, res) => {
  res.json({ orderId: 1, total: 100.0, status: 'pending' });
});

app.get('/api/orders', (req, res) => {
  res.json([
    { orderId: 1, total: 100.0, status: 'pending', createdAt: '2025-12-22' }
  ]);
});

// --- HOME BANNERS ---
app.get('/api/home/banners', (req, res) => {
  res.json([
    { id: 1, image: 'banner1.png', title: 'Cashback 20%', description: 'A Summer Surprise' }
  ]);
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`API server running on port ${PORT}`);
});
