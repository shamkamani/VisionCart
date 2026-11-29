# Homefit Backend API

A NestJS backend API for the Homefit application, managing users, categories, products, carts, orders, reviews, and payments.

## Quick Start

1. Clone the repo.
2. Install dependencies:
   ```
   npm install
   ```
3. Run in development:
   ```
   npm run start:dev
   ```
4. API base URL: `http://localhost:3000`

## Authentication
- Login: `POST /auth/login` (returns token?)
- Send OTP: `POST /auth/sendOtp` body: `{ \"email\": \"string\" }`
- Protected routes likely use AuthGuard.

## API Endpoints

### Auth (`/auth`)
| Method | Path | Description | Path Params | Query Params | Request Body |
|--------|------|-------------|-------------|--------------|--------------|
| POST | `/login` | User login | - | - | `{ \"email\": \"string\", \"password\": \"string\" }` (MicrosoftProfileDto) |
| POST | `/sendOtp` | Send OTP to email | - | - | `{ \"email\": \"string\" }` |

### Users (`/user`)
| Method | Path | Description | Path Params | Query Params | Request Body |
|--------|------|-------------|-------------|--------------|--------------|
| POST | `/create` | Create user | - | - | `{ \"firstName\": \"string\", \"lastName\": \"string\", \"userName\": \"string\", \"password\": \"string\", \"email\": \"string\", \"phone\": \"string\", \"accountType\": \"string\", \"address\": \"string\" }` (CreateUserDto) |
| POST | `/checkEmail` | Check email availability | - | - | `{ \"email\": \"string\" }` |
| GET | `/:id` | Get user by ID | `id: number` | - | - |
| PATCH | `/:id` | Update user | `id: number` | - | Partial CreateUserDto + `{ \"cnic\": \"string\", \"shopName\": \"string\", \"amount\": number }` (UpdateUserDto) |
| PATCH | `/resetPassword/:id` | Reset password | `id: number` | - | UpdateUserDto (password) |
| DELETE | `/:id` | Delete user | `id: number` | - | - |

### Categories (`/categories`)
| Method | Path | Description | Path Params | Query Params | Request Body | Notes |
|--------|------|-------------|-------------|--------------|--------------|-------|
| POST | `/create` | Create category | - | - | `{ \"id\": number, \"name\": \"string\", \"image\": \"string\" }` (CreateCategoryDto) | Multipart file upload (`file`) |
| GET | `/:id` | Get category | `id: number` | - | - | |
| PATCH | `/update/:id` | Update category | `id: number` | - | Partial CreateCategoryDto (UpdateCategoryDto) | Multipart file upload (`file`) |
| DELETE | `/:id` | Delete category | `id: number` | - | - | |

### Products (`/products`)
| Method | Path | Description | Path Params | Query Params | Request Body | Notes |
|--------|------|-------------|-------------|--------------|--------------|-------|
| POST | `/create` | Create product | - | - | `{ \"title\": \"string\", \"price\": number, \"description\": \"string\", \"stock\": number, \"categoryId\": number, \"Date\": \"string\", \"fileName\": \"string\" }` (CreateProductDto) | Multipart file upload (`file`) |
| GET | `/:id` | Get product | `id: number` | - | - | |
| GET | `/category/:categoryId` | Get by category | `categoryId: number` | - | - | |
| GET | `/search` | Search products | - | `search?: string`, `page?: number=1`, `limit?: number=10` | - | |
| PATCH | `/update/:id` | Update product | `id: number` | - | Partial CreateProductDto (UpdateProductDto) | Multipart file upload (`file`) |
| DELETE | `/:id` | Delete product | `id: number` | - | - | |

### Cart (`/cart`)
| Method | Path | Description | Path Params | Query Params | Request Body |
|--------|------|-------------|-------------|--------------|--------------|
| POST | `/add` | Add to cart | - | - | `{ \"id\": number, \"quantity\": number, \"user\": number, \"product\": number }` (CreateCartDto) |
| GET | `/:id` | Get cart item | `id: number` | - | - |
| GET | `/user/:id` | Get cart by user | `id: number` | - | - |
| PATCH | `/:id/increase` | Increase quantity | `id: number` | - | - |
| PATCH | `/:id/decrease` | Decrease quantity | `id: number` | - | - |
| DELETE | `/:id` | Remove item | `id: number` | - | - |
| DELETE | `/user/:id/clear` | Clear user cart | `id: number` | - | - |

### Orders (`/order`)
| Method | Path | Description | Path Params | Query Params | Request Body |
|--------|------|-------------|-------------|--------------|--------------|
| GET | `/:id` | Get order | `id: number` | - | - |
| PATCH | `/:id` | Update order | `id: number` | - | Partial OrderDetailsDto (UpdateOrderDto) |
| DELETE | `/:id` | Delete order | `id: number` | - | - |

**OrderDetailsDto schema:**
```
{
  \"id\": number,
  \"firstName\": \"string\",
  \"lastName\": \"string\",
  \"email\": \"string\",
  \"mobileNo\": \"string\",
  \"address\": \"string\",
  \"city\": \"string\",
  \"paymentType\": \"string\",
  \"userId\": number,
  \"products\": [
    {
      \"productId\": number,
      \"quantity\": number,
      \"totalPrice\": number
    }
  ]
}
```

### Reviews (`/reviews`)
| Method | Path | Description | Path Params | Query Params | Request Body |
|--------|------|-------------|-------------|--------------|--------------|
| POST | `/create` | Create review | - | - | `{ \"userId\": number, \"productId\": number, \"comment\": \"string\" }` (CreateReviewDto) |
| GET | `/product/:productId` | Get by product | `productId: number` | - | - |
| GET | `/user/:userId` | Get by user | `userId: number` | - | - |

### Payment Gateway (`/payment-gateway`)
| Method | Path | Description | Path Params | Query Params | Request Body |
|--------|------|-------------|-------------|--------------|--------------|
| POST | `/create-intent` | Create Stripe intent | - | - | `{ \"amount\": number, \"userId\": number }` |
| POST | `/webhook` | Stripe webhook | - | - | Stripe payload |

### App (root)
| Method | Path | Description |
|--------|------|-------------|
| GET | `/generateManyqr` | Generate multiple QR codes |

## Notes
- File uploads use `multipart/form-data` with `file` field for images/models.
- IDs are typically numbers (use integers).
- Error handling: Standard NestJS exceptions.
- For full DTO validation details, check `/src/*/dto/*.dto.ts`.

## Example Request
Create user:
```
curl -X POST http://localhost:3000/user/create \
  -H \"Content-Type: application/json\" \
  -d '{\"firstName\":\"John\",\"lastName\":\"Doe\",\"userName\":\"johndoe\",\"password\":\"pass123\",\"email\":\"john@example.com\",\"phone\":\"1234567890\",\"accountType\":\"user\",\"address\":\"123 Main St\"}'
```

