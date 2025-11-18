# Payment API Documentation

## Overview

The Payment API allows residents to pay their monthly syndic fees through the mobile application. The API provides endpoints for creating payment requests, viewing payment details, and managing payment statuses with proper role-based access control.

## Table of Contents

1. [Authentication](#authentication)
2. [API Endpoints](#api-endpoints)
3. [Request/Response Examples](#requestresponse-examples)
4. [Error Handling](#error-handling)
5. [Business Rules](#business-rules)
6. [Use Cases](#use-cases)

## Authentication

All payment endpoints require authentication using Laravel Sanctum. Include the Bearer token in the Authorization header:

```
Authorization: Bearer {your-token}
```

### Role-Based Access Control

- **Residents**: Can create payments, view their own payments, and check payment eligibility
- **Syndics**: Can view all payments for their residence and update payment statuses
- **Admins**: Can view all payments and update any payment status

## API Endpoints

### 1. Create Payment Request

**POST** `/api/payments`

Creates a new payment request for a specific month.

#### Request Body

```json
{
  "amount": 150.00,
  "month": "2025-09",
  "payment_method": "card"
}
```

#### Parameters

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| amount | decimal | Yes | Payment amount (minimum 0.01) |
| month | string | Yes | Month in YYYY-MM format |
| payment_method | string | No | Payment method (card, paypal, etc.) |

#### Response

**Success (201)**
```json
{
  "success": true,
  "message": "Payment request created successfully",
  "data": {
    "id": 1,
    "user_id": 5,
    "residence_id": 2,
    "amount": 150.00,
    "formatted_amount": "150,00 TND",
    "month": "2025-09",
    "formatted_month": "September 2025",
    "status": "pending",
    "payment_method": "card",
    "transaction_id": null,
    "notes": null,
    "created_at": "2025-09-21T12:20:07.000000Z",
    "updated_at": "2025-09-21T12:20:07.000000Z",
    "user": {
      "id": 5,
      "name": "John Doe",
      "email": "john@example.com",
      "phone_number": "+21612345678"
    },
    "residence": {
      "id": 2,
      "nom": "Residence Example",
      "code_residence": "RES-ABC123",
      "adress": "123 Main Street, Tunis"
    }
  }
}
```

**Error (422)**
```json
{
  "success": false,
  "message": "Validation failed",
  "errors": {
    "amount": ["The amount field is required."],
    "month": ["The month field is required."]
  }
}
```

### 2. Get Payment Details

**GET** `/api/payments/{id}`

Retrieves details of a specific payment.

#### Response

**Success (200)**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "user_id": 5,
    "residence_id": 2,
    "amount": 150.00,
    "formatted_amount": "150,00 TND",
    "month": "2025-09",
    "formatted_month": "September 2025",
    "status": "paid",
    "payment_method": "card",
    "transaction_id": "txn_123456789",
    "notes": null,
    "created_at": "2025-09-21T12:20:07.000000Z",
    "updated_at": "2025-09-21T12:25:30.000000Z",
    "user": {
      "id": 5,
      "name": "John Doe",
      "email": "john@example.com",
      "phone_number": "+21612345678"
    },
    "residence": {
      "id": 2,
      "nom": "Residence Example",
      "code_residence": "RES-ABC123",
      "adress": "123 Main Street, Tunis"
    }
  }
}
```

### 3. Get User Payments

**GET** `/api/payments/user/{user_id}`

Retrieves all payments made by a specific user.

#### Response

**Success (200)**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "user_id": 5,
      "residence_id": 2,
      "amount": 150.00,
      "formatted_amount": "150,00 TND",
      "month": "2025-09",
      "formatted_month": "September 2025",
      "status": "paid",
      "payment_method": "card",
      "transaction_id": "txn_123456789",
      "notes": null,
      "created_at": "2025-09-21T12:20:07.000000Z",
      "updated_at": "2025-09-21T12:25:30.000000Z",
      "user": {
        "id": 5,
        "name": "John Doe",
        "email": "john@example.com",
        "phone_number": "+21612345678"
      },
      "residence": {
        "id": 2,
        "nom": "Residence Example",
        "code_residence": "RES-ABC123",
        "adress": "123 Main Street, Tunis"
      }
    }
  ]
}
```

### 4. Get Residence Payments

**GET** `/api/payments/residence/{residence_id}`

Retrieves all payments for a specific residence (for syndics).

#### Response

**Success (200)**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "user_id": 5,
      "residence_id": 2,
      "amount": 150.00,
      "formatted_amount": "150,00 TND",
      "month": "2025-09",
      "formatted_month": "September 2025",
      "status": "paid",
      "payment_method": "card",
      "transaction_id": "txn_123456789",
      "notes": null,
      "created_at": "2025-09-21T12:20:07.000000Z",
      "updated_at": "2025-09-21T12:25:30.000000Z",
      "user": {
        "id": 5,
        "name": "John Doe",
        "email": "john@example.com",
        "phone_number": "+21612345678"
      },
      "residence": {
        "id": 2,
        "nom": "Residence Example",
        "code_residence": "RES-ABC123",
        "adress": "123 Main Street, Tunis"
      }
    }
  ],
  "statistics": {
    "total_payments": 15,
    "paid_payments": 12,
    "pending_payments": 2,
    "failed_payments": 1,
    "total_amount": 1800.00,
    "formatted_total_amount": "1 800,00 TND"
  }
}
```

### 5. Update Payment Status

**PUT** `/api/payments/{id}/status`

Updates the status of a payment (paid or failed).

#### Request Body

**Mark as Paid:**
```json
{
  "status": "paid",
  "transaction_id": "txn_123456789",
  "payment_method": "card"
}
```

**Mark as Failed:**
```json
{
  "status": "failed",
  "notes": "Insufficient funds"
}
```

#### Parameters

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| status | string | Yes | New status: "paid" or "failed" |
| transaction_id | string | No | Transaction ID from payment gateway |
| payment_method | string | No | Payment method used |
| notes | string | No | Failure reason or additional notes |

#### Response

**Success (200)**
```json
{
  "success": true,
  "message": "Payment status updated successfully",
  "data": {
    "id": 1,
    "user_id": 5,
    "residence_id": 2,
    "amount": 150.00,
    "formatted_amount": "150,00 TND",
    "month": "2025-09",
    "formatted_month": "September 2025",
    "status": "paid",
    "payment_method": "card",
    "transaction_id": "txn_123456789",
    "notes": null,
    "created_at": "2025-09-21T12:20:07.000000Z",
    "updated_at": "2025-09-21T12:25:30.000000Z",
    "user": {
      "id": 5,
      "name": "John Doe",
      "email": "john@example.com",
      "phone_number": "+21612345678"
    },
    "residence": {
      "id": 2,
      "nom": "Residence Example",
      "code_residence": "RES-ABC123",
      "adress": "123 Main Street, Tunis"
    }
  }
}
```

### 6. Get Payment Statistics

**GET** `/api/payments/statistics`

Retrieves payment statistics for the current user's residence.

#### Response

**Success (200)**
```json
{
  "success": true,
  "data": {
    "total_payments": 15,
    "paid_payments": 12,
    "pending_payments": 2,
    "failed_payments": 1,
    "total_amount": 1800.00,
    "formatted_total_amount": "1 800,00 TND"
  }
}
```

### 7. Check Payment Eligibility

**GET** `/api/payments/eligibility/{month}`

Checks if a user can create a payment for a specific month.

#### Parameters

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| month | string | Yes | Month in YYYY-MM format |

#### Response

**Success (200)**
```json
{
  "success": true,
  "data": {
    "can_pay": true,
    "month": "2025-09",
    "user_id": 5
  }
}
```

## Error Handling

### Common Error Responses

**401 Unauthorized**
```json
{
  "success": false,
  "message": "Unauthenticated."
}
```

**403 Forbidden**
```json
{
  "success": false,
  "message": "Unauthorized to view this payment"
}
```

**404 Not Found**
```json
{
  "success": false,
  "message": "Payment not found"
}
```

**422 Validation Error**
```json
{
  "success": false,
  "message": "Validation failed",
  "errors": {
    "amount": ["The amount field is required."],
    "month": ["The month field is required."]
  }
}
```

**500 Internal Server Error**
```json
{
  "success": false,
  "message": "Failed to create payment request",
  "error": "Database connection failed"
}
```

## Business Rules

### Payment Creation Rules

1. **One Payment Per Month**: Each resident can only create one payment per month
2. **No Future Payments**: Payments cannot be created for future months beyond the current month
3. **Residence Association**: Users must be associated with a residence to create payments
4. **Amount Validation**: Payment amount must be greater than 0.01

### Payment Status Rules

1. **Status Updates**: Only syndics and admins can update payment status
2. **Paid Status**: When marked as paid, transaction_id and payment_method should be provided
3. **Failed Status**: When marked as failed, a reason should be provided in notes
4. **Status Transitions**: Payments can only transition from pending to paid or failed

### Access Control Rules

1. **Residents**: Can only view and manage their own payments
2. **Syndics**: Can view all payments for their residence and update payment statuses
3. **Admins**: Have full access to all payments and can update any payment status

## Use Cases

### Use Case 1: Resident Pays September 2025 Fee

**Scenario**: A resident wants to pay their monthly syndic fee for September 2025.

**Steps**:
1. **Check Eligibility**: `GET /api/payments/eligibility/2025-09`
2. **Create Payment**: `POST /api/payments` with amount and month
3. **Process Payment**: Integrate with payment gateway
4. **Update Status**: `PUT /api/payments/{id}/status` to mark as paid

**Example Flow**:

1. **Check if payment is possible**:
```bash
curl -X GET "https://api.example.com/api/payments/eligibility/2025-09" \
  -H "Authorization: Bearer {token}"
```

2. **Create payment request**:
```bash
curl -X POST "https://api.example.com/api/payments" \
  -H "Authorization: Bearer {token}" \
  -H "Content-Type: application/json" \
  -d '{
    "amount": 150.00,
    "month": "2025-09",
    "payment_method": "card"
  }'
```

3. **After successful payment processing, update status**:
```bash
curl -X PUT "https://api.example.com/api/payments/1/status" \
  -H "Authorization: Bearer {syndic-token}" \
  -H "Content-Type: application/json" \
  -d '{
    "status": "paid",
    "transaction_id": "txn_123456789",
    "payment_method": "card"
  }'
```

### Use Case 2: Syndic Views Residence Payment Summary

**Scenario**: A syndic wants to view all payments for their residence and get statistics.

**Steps**:
1. **Get Residence Payments**: `GET /api/payments/residence/{residence_id}`
2. **Review Statistics**: Check the statistics object in the response

**Example**:
```bash
curl -X GET "https://api.example.com/api/payments/residence/2" \
  -H "Authorization: Bearer {syndic-token}"
```

### Use Case 3: Admin Manages Failed Payment

**Scenario**: An admin needs to mark a failed payment and add a reason.

**Steps**:
1. **Update Payment Status**: `PUT /api/payments/{id}/status` with failed status and reason

**Example**:
```bash
curl -X PUT "https://api.example.com/api/payments/5/status" \
  -H "Authorization: Bearer {admin-token}" \
  -H "Content-Type: application/json" \
  -d '{
    "status": "failed",
    "notes": "Card declined - insufficient funds"
  }'
```

## Database Schema

### Payments Table

| Column | Type | Description |
|--------|------|-------------|
| id | bigint | Primary key |
| user_id | bigint | Foreign key to users table |
| residence_id | bigint | Foreign key to residences table |
| amount | decimal(10,2) | Payment amount |
| month | varchar(7) | Month in YYYY-MM format |
| status | enum | Payment status: pending, paid, failed |
| payment_method | varchar(255) | Payment method used |
| transaction_id | varchar(255) | Transaction ID from gateway |
| notes | text | Failure reason or additional notes |
| created_at | timestamp | Creation timestamp |
| updated_at | timestamp | Last update timestamp |

### Constraints

- Unique constraint on `(user_id, month)` to prevent duplicate payments
- Foreign key constraints on `user_id` and `residence_id`
- Indexes on `(user_id, status)`, `(residence_id, status)`, and `(month, status)` for performance

## Integration Notes

### Payment Gateway Integration

The API is designed to work with external payment gateways. When integrating:

1. **Create Payment**: Use the `POST /api/payments` endpoint to create a payment request
2. **Process Payment**: Integrate with your payment gateway (Stripe, PayPal, etc.)
3. **Update Status**: Use `PUT /api/payments/{id}/status` to update the payment status based on gateway response

### Mobile App Integration

For mobile app integration:

1. **Authentication**: Implement token-based authentication
2. **Payment Flow**: Use the eligibility check before showing payment options
3. **Status Updates**: Implement real-time status updates using webhooks or polling
4. **Error Handling**: Handle all error responses appropriately

## Support

For technical support or questions about the Payment API, please contact the development team or refer to the main API documentation.
