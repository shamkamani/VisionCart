# VisionCart

An augmented-reality shopping app for home furniture and decor. Customers browse products, preview them in their own room through the phone camera, and buy them with cash on delivery or a card payment. This is my final year project.

## Demo videos

- [Demo video 1](https://youtube.com/shorts/c4h1yT7oVzQ)
- [Demo video 2](https://youtube.com/shorts/z2MinGOMiCA)
- [Demo video 3](https://youtube.com/shorts/WDFWp8dhl4M)

## Features

- **Shopping:** categories, search, product details, reviews and a wishlist.
- **AR preview:** place a product in the room, then move, rotate and scale it.
- **Cart and checkout:** cash on delivery or card payment through Stripe (test mode).
- **Orders:** order history, order details, live tracking and cancellation of pending orders.
- **Recommendations:** rule-based product suggestions.
- **Admin panel:** dashboard, products, categories, orders, users and reviews.
- **Accounts:** registration, email OTP verification and JWT login.

## Tech stack

| Part | Technology |
|---|---|
| Mobile app | Flutter (Dart), Riverpod, go_router, Dio |
| AR | Local `ar_flutter_plugin` (Android) |
| Backend | NestJS (TypeScript), TypeORM |
| Database | MySQL |
| Payments | Stripe (PaymentIntents, PKR) |
| Testing | Flutter test, Jest |

## Screenshots

### Browse and product

| Login | Home | Categories | Search | Product detail |
|---|---|---|---|---|
| <img src="01_Login.jpeg" width="150"> | <img src="02_Home.jpeg" width="150"> | <img src="03_Categories.jpeg" width="150"> | <img src="04_Search.jpeg" width="150"> | <img src="05_Product_Detail_Recliner_Chair.jpeg" width="150"> |

### AR preview

| Wardrobe | Floor lamp | Move | Rotate |
|---|---|---|---|
| <img src="06_AR_Preview_Wardrobe.jpeg" width="190"> | <img src="07_AR_Preview_Floor_Lamp.jpeg" width="190"> | <img src="08_AR_Preview_Recliner_Move.jpeg" width="190"> | <img src="09_AR_Preview_Recliner_Rotate.jpeg" width="190"> |

### Cart and checkout

| Cart (cash on delivery) | Checkout (cash on delivery) | Cart | Checkout (card) |
|---|---|---|---|
| <img src="10_Cart_Bath_Mat_Shower_Caddy.jpeg" width="190"> | <img src="11_Checkout_Rs7195.jpeg" width="190"> | <img src="12_Cart_Laundry_Basket_Bathroom_Cabinet.jpeg" width="190"> | <img src="13_Checkout_Rs10097.jpeg" width="190"> |

### Payment and orders

| Stripe test payment | Order placed | My orders | Order details | Tracking |
|---|---|---|---|---|
| <img src="14_Card_Payment_Stripe_Rs10097.jpeg" width="150"> | <img src="15_Order_Placed_Order42.jpeg" width="150"> | <img src="16_My_Orders.jpeg" width="150"> | <img src="17_Order_Details_Order42.jpeg" width="150"> | <img src="18_Track_Order_Order42.jpeg" width="150"> |

### Admin

| Edit product | Orders |
|---|---|
| <img src="23_Admin_Edit_Product.jpeg" width="260"> | <img src="24_Admin_Orders.jpeg" width="260"> |

## Project structure

```
backend/    NestJS API (auth, products, cart, orders, payments, admin, recommendations)
frontend/   Flutter app (customer app and admin panel)
```

## Run it locally

### Backend

1. Install Node.js and MySQL.
2. Create a MySQL database (the default name is `homefit`). The schema migration is in `backend/src/migrations`.
3. In `backend/`, create a `.env` file:
   ```
   PORT=3000
   DB_HOST=localhost
   DB_PORT=3306
   DB_USERNAME=root
   DB_PASSWORD=
   DB_NAME=homefit
   STRIPE_SECRET_KEY=sk_test_xxx
   STRIPE_WEBHOOK_SECRET=whsec_xxx
   EMAIL_PASS=xxx
   ```
   The other mail settings are read in `backend/src/config/mail.config.ts`.
4. Install and start:
   ```
   cd backend
   npm install
   npm run start:dev
   ```
   The API runs on `http://localhost:3000`.

### Mobile app

1. Install Flutter.
2. Set the backend address in `frontend/lib/core/config/env.dart`. Use your computer's local network IP when you run on a phone.
3. Run:
   ```
   cd frontend
   flutter pub get
   flutter run
   ```
4. The AR preview needs an Android phone that supports ARCore.

## Testing

- Flutter unit tests: `cd frontend && flutter test`
- Backend unit tests: `cd backend && npm test`

## Roadmap

- Authentication guards on every order route.
- Performance measurements on a release build.
- Public demo deployment.

## Author

Sham Kamani
