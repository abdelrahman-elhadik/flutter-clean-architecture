# Shop App – API Documentation

> **Last Updated:** December 23, 2025  
> **Base URL:** `http://localhost:3000`  
> **Tech Stack:** Node.js, Express.js, SQLite, JWT Auth, bcrypt

---

## Tech Overview

| Component | Technology |
|-----------|------------|
| Runtime | Node.js (ES Modules) |
| Framework | Express.js |
| Database | SQLite3 + WAL Mode |
| Authentication | JWT (jsonwebtoken) |
| Password Hashing | bcrypt (10 rounds) |
| File Upload | Multer |
| Static Files | `/uploads` directory |

### Database Schema (SQLite)

```sql
users (id, email, password, firstName, lastName, phone, address, profilePicture)

products (id, title, description, images, colors, price, rating, isFavourite, isPopular)

cart (id, userId, productId, quantity, selectedColor)

orders (id, userId, total, status, createdAt, voucher)

order_items (id, orderId, productId, quantity, selectedColor)

messages (id, senderId, receiverId, text, createdAt, isRead)

notifications (id, userId, title, message, type, isRead, createdAt)
```

---

## 1. Authentication

### 1.1 Register (Step 1 - Request OTP)
- **POST** `/api/user/register`
- **Body:**
```json
{
  "email": "string",
  "password": "string",
  "firstName": "string",
  "lastName": "string",
  "phone": "string",
  "address": "string"
}
```
- **Response:** `200 OK`
```json
{ "message": "OTP sent successfully" }
```
> ⚠️ OTP is printed to server console for development

---

### 1.2 Verify OTP (Step 2 - Complete Registration)
- **POST** `/api/user/verify-otp`
- **Body:**
```json
{
  "email": "string",
  "otp": "string"
}
```
- **Response:** `200 OK`
```json
{
  "success": true,
  "message": "Registration complete",
  "userId": 1,
  "email": "user@example.com"
}
```

---

### 1.3 Login
- **POST** `/api/user/login`
- **Body:**
```json
{
  "email": "string",
  "password": "string"
}
```
- **Response:** `200 OK`
```json
{
  "token": "jwt_token_here",
  "userId": 1
}
```

---

### 1.4 Forgot Password
- **POST** `/api/user/forgot-password`
- **Body:**
```json
{ "email": "string" }
```
- **Response:** `200 OK`
```json
{ "message": "OTP sent successfully" }
```

---

### 1.5 Reset Password
- **POST** `/api/user/reset-password`
- **Body:**
```json
{
  "email": "string",
  "otp": "string",
  "newPassword": "string"
}
```
- **Response:** `200 OK`
```json
{ "success": true, "message": "Password reset successful" }
```

---

## 2. User Profile

### 2.1 Get Profile
- **GET** `/api/user/profile`
- **Headers:** `Authorization: Bearer <token>`
- **Response:**
```json
{
  "id": 1,
  "email": "string",
  "firstName": "string",
  "lastName": "string",
  "phone": "string",
  "address": "string",
  "profilePicture": "/uploads/image.jpg"
}
```

---

### 2.2 Update Profile
- **PUT** `/api/user/profile`
- **Headers:** `Authorization: Bearer <token>`
- **Body:**
```json
{
  "firstName": "string",
  "lastName": "string",
  "phone": "string",
  "address": "string",
  "email": "string",
  "password": "string",
  "currentPassword": "string"
}
```
> ⚠️ `currentPassword` required when changing email or password  
> ⚠️ Phone change triggers OTP flow (returns `status: "OTP_REQUIRED"`)

- **Response:** `200 OK` → Updated user object

---

### 2.3 Verify Phone Update
- **POST** `/api/user/verify-phone-update`
- **Headers:** `Authorization: Bearer <token>`
- **Body:**
```json
{ "otp": "string" }
```

---

### 2.4 Upload Profile Picture
- **POST** `/api/user/profile-picture`
- **Headers:** `Authorization: Bearer <token>`
- **Body:** `multipart/form-data` with field `image`
- **Response:** Updated user object with `profilePicture` URL

---

## 3. Products

### 3.1 List Products
- **GET** `/api/products`
- **Query Parameters:**
  - `popular=true` - Filter popular products
  - `category=string` - Filter by category
  - `search=string` - Search in title/description
  - `favourite=true` - Filter favourites
- **Response:**
```json
[
  {
    "id": 1,
    "title": "Product Name",
    "description": "Description text",
    "images": ["url1", "url2"],
    "colors": ["#FF5733", "#33FF57"],
    "price": 99.99,
    "rating": 4.5,
    "isFavourite": false,
    "isPopular": true,
    "category": "Electronics"
  }
]
```

---

### 3.2 Get Product by ID
- **GET** `/api/products/:id`
- **Response:** Single product object

---

### 3.3 Toggle Favourite
- **POST** `/api/products/:id/favourite`
- **Response:** Updated product object

---

## 4. Cart

### 4.1 Get Cart
- **GET** `/api/cart`
- **Headers:** `Authorization: Bearer <token>`
- **Response:**
```json
[
  {
    "id": 1,
    "userId": 1,
    "productId": 5,
    "quantity": 2,
    "selectedColor": "#FF5733",
    "title": "Product Name",
    "price": 49.99,
    "images": ["url1", "url2"],
    "colors": ["#FF5733", "#33FF57"]
  }
]
```

---

### 4.2 Add to Cart
- **POST** `/api/cart`
- **Headers:** `Authorization: Bearer <token>`
- **Body:**
```json
{
  "productId": 5,
  "quantity": 2,
  "selectedColor": "#FF5733"
}
```
> `selectedColor` is optional - stores the chosen product variant color

- **Response:**
```json
{ "success": true }
```

---

### 4.3 Remove from Cart
- **DELETE** `/api/cart/:productId`
- **Headers:** `Authorization: Bearer <token>`
- **Response:**
```json
{ "success": true }
```

---

## 5. Orders

### 5.1 Checkout (Create Order)
- **POST** `/api/orders`
- **Headers:** `Authorization: Bearer <token>`
- **Body:**
```json
{
  "totalAmount": 199.99,
  "cartItems": [
    {
      "productId": 5,
      "quantity": 2,
      "selectedColor": "#FF5733"
    }
  ]
}
```
- **Response:**
```json
{ "success": true, "message": "Order placed successfully" }
```
> Cart is automatically cleared after checkout

---

### 5.2 List Orders
- **GET** `/api/orders`
- **Headers:** `Authorization: Bearer <token>`
- **Response:**
```json
[
  {
    "id": 1,
    "total": 199.99,
    "status": "pending",
    "createdAt": "2025-12-23T10:00:00Z",
    "voucher": null
  }
]
```

---

## 6. Notifications

### 6.1 Get Notifications
- **GET** `/api/notifications`
- **Headers:** `Authorization: Bearer <token>`
- **Response:**
```json
[
  {
    "id": 1,
    "userId": 1,
    "title": "Order Placed 🎉",
    "message": "Your order has been received.",
    "type": "order",
    "isRead": 0,
    "createdAt": "2025-12-23T10:00:00Z"
  }
]
```
> **Notification Types:** `order`, `offer`, `chat`

---

### 6.2 Mark Notification as Read
- **PUT** `/api/notifications/:id/read`
- **Headers:** `Authorization: Bearer <token>`
- **Response:** `{ "success": true }`

---

### 6.3 Mark All as Read
- **PUT** `/api/notifications/read-all`
- **Headers:** `Authorization: Bearer <token>`
- **Response:** `{ "success": true }`

---

### 6.4 Delete All Notifications
- **DELETE** `/api/notifications`
- **Headers:** `Authorization: Bearer <token>`
- **Response:** `{ "success": true }`

---

## 7. Chat

### 7.1 Send Message
- **POST** `/api/chat/send`
- **Headers:** `Authorization: Bearer <token>`
- **Body:**
```json
{
  "receiverId": 2,
  "text": "Hello!"
}
```
- **Response:** Created message object
> Voice messages: text starts with `AUDIO_URL:/uploads/audio.m4a`

---

### 7.2 Get Messages with User
- **GET** `/api/chat/messages/:otherId`
- **Headers:** `Authorization: Bearer <token>`
- **Response:**
```json
[
  {
    "id": 1,
    "senderId": 1,
    "receiverId": 2,
    "text": "Hello!",
    "createdAt": "2025-12-23T10:00:00Z",
    "isRead": 1
  }
]
```
> Messages are automatically marked as read when fetched

---

### 7.3 Get Conversations List
- **GET** `/api/chat/conversations`
- **Headers:** `Authorization: Bearer <token>`
- **Response:**
```json
[
  {
    "id": 2,
    "firstName": "John",
    "lastName": "Doe",
    "email": "john@example.com",
    "profilePicture": "/uploads/john.jpg",
    "lastMessage": "See you later!",
    "time": "2025-12-23T10:00:00Z",
    "unreadCount": 3
  }
]
```

---

### 7.4 Upload Audio (Voice Message)
- **POST** `/api/chat/upload-audio`
- **Headers:** `Authorization: Bearer <token>`
- **Body:** `multipart/form-data` with field `audio`
- **Response:**
```json
{ "url": "/uploads/audio_123456.m4a" }
```

---

## 8. Miscellaneous

### 8.1 Get Home Banners
- **GET** `/api/home/banners`
- **Response:**
```json
[
  {
    "id": 1,
    "image": "assets/images/banner.png",
    "title": "Smartphone",
    "description": "18 Brands"
  }
]
```

---

## Error Responses

All errors follow this format:
```json
{ "error": "Error message here" }
```

| Status | Meaning |
|--------|---------|
| 400 | Bad Request - Missing/invalid fields |
| 401 | Unauthorized - Invalid credentials or token |
| 404 | Not Found - Resource doesn't exist |
| 409 | Conflict - Email already exists |
| 500 | Server Error |

---

## Static Files

- **URL:** `/uploads/*`
- **Content:** Profile pictures, audio messages
- **Example:** `http://localhost:3000/uploads/profile_1.jpg`

---

## Running the API

```bash
cd api
npm install
node server.js
```

Server runs on `http://localhost:3000`

> 💡 OTP codes are printed to the terminal for development purposes
