# Shop App – API Endpoints Specification

## 1. Authentication

### 1.1 Register
- **POST** `/api/auth/register`
- **Body:**  
  ```json
  {
    "email": "string",
    "password": "string"
  }
  ```
- **Response:**  
  `201 Created`  
  ```json
  {
    "userId": 0,
    "email": "string"
  }
  ```

### 1.2 Login
- **POST** `/api/auth/login`
- **Body:**  
  ```json
  {
    "email": "string",
    "password": "string"
  }
  ```
- **Response:**  
  `200 OK`  
  ```json
  {
    "token": "string",
    "userId": 0
  }
  ```

### 1.3 Forgot Password
- **POST** `/api/auth/forgot-password`
- **Body:**  
  ```json
  {
    "email": "string"
  }
  ```
- **Response:**  
  `200 OK`  
  ```json
  {
    "message": "Reset link sent"
  }
  ```

### 1.4 OTP Verification
- **POST** `/api/auth/verify-otp`
- **Body:**  
  ```json
  {
    "email": "string",
    "otp": "string"
  }
  ```
- **Response:**  
  `200 OK`  
  ```json
  {
    "message": "Verified"
  }
  ```

---

## 2. User Profile

### 2.1 Get Profile
- **GET** `/api/user/profile`
- **Headers:** `Authorization: Bearer <token>`
- **Response:**  
  ```json
  {
    "userId": 0,
    "email": "string",
    "firstName": "string",
    "lastName": "string",
    "phone": "string",
    "address": "string"
  }
  ```

### 2.2 Update Profile
- **PUT** `/api/user/profile`
- **Headers:** `Authorization: Bearer <token>`
- **Body:**  
  ```json
  {
    "firstName": "string",
    "lastName": "string",
    "phone": "string",
    "address": "string"
  }
  ```
- **Response:**  
  ```json
  {
    "success": true
  }
  ```

---

## 3. Products

### 3.1 List Products
- **GET** `/api/products`
- **Query:** `?popular=true` (optional)
- **Response:**  
  ```json
  [
    {
      "id": 0,
      "title": "string",
      "description": "string",
      "images": ["string"],
      "colors": ["string"],
      "price": 0.0,
      "rating": 0.0,
      "isFavourite": false,
      "isPopular": false
    }
  ]
  ```

### 3.2 Product Details
- **GET** `/api/products/{id}`
- **Response:**  
  ```json
  {
    "id": 0,
    "title": "string",
    "description": "string",
    "images": ["string"],
    "colors": ["string"],
    "price": 0.0,
    "rating": 0.0,
    "isFavourite": false,
    "isPopular": false
  }
  ```

---

## 4. Cart

### 4.1 Get Cart
- **GET** `/api/cart`
- **Headers:** `Authorization: Bearer <token>`
- **Response:**  
  ```json
  [
    {
      "productId": 0,
      "quantity": 0
    }
  ]
  ```

### 4.2 Add to Cart
- **POST** `/api/cart`
- **Headers:** `Authorization: Bearer <token>`
- **Body:**  
  ```json
  {
    "productId": 0,
    "quantity": 0
  }
  ```
- **Response:**  
  ```json
  {
    "success": true
  }
  ```

### 4.3 Remove from Cart
- **DELETE** `/api/cart/{productId}`
- **Headers:** `Authorization: Bearer <token>`
- **Response:**  
  ```json
  {
    "success": true
  }
  ```

---

## 5. Orders (Checkout)

### 5.1 Checkout
- **POST** `/api/orders`
- **Headers:** `Authorization: Bearer <token>`
- **Body:**  
  ```json
  {
    "cart": [
      {
        "productId": 0,
        "quantity": 0
      }
    ],
    "voucher": "string"
  }
  ```
- **Response:**  
  ```json
  {
    "orderId": 0,
    "total": 0.0,
    "status": "pending"
  }
  ```

### 5.2 List Orders
- **GET** `/api/orders`
- **Headers:** `Authorization: Bearer <token>`
- **Response:**  
  ```json
  [
    {
      "orderId": 0,
      "total": 0.0,
      "status": "string",
      "createdAt": "string"
    }
  ]
  ```

---

## 6. Miscellaneous

### 6.1 Get Home Banners/Offers
- **GET** `/api/home/banners`
- **Response:**  
  ```json
  [
    {
      "id": 0,
      "image": "string",
      "title": "string",
      "description": "string"
    }
  ]
  ```

---