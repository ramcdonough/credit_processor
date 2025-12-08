# Credit Processor

A Ruby on Rails application for processing credit card transactions via webhooks and managing account statements.

## Overview

This system handles real-time transaction processing with concurrency controls and idempotency checks. It also includes a scheduled task system for generating monthly billing statements.

## Getting Started

### Prerequisites

*   Ruby (see `.ruby-version`)
*   Bundler
*   SQLite3

### Setup

To set up the project, install dependencies, and seed the database with test data, run:

```bash
bin/setup
```

This script is idempotent and can be run at any time to reset your development environment and reload fresh seed data.

#### Manual Setup

If you prefer to run the setup steps manually:

```bash
bundle install
bin/rails db:migrate
bin/rails db:seed
```

### Running the Application

Start the development server:

```bash
bin/dev
```
Or
```bash
bin/rails server
```

The server will start on `http://localhost:3000`. The main endpoint is `POST /webhooks/transactions`.

## API Endpoints

### Transaction Webhook

**POST** `/webhooks/transactions`

Processes a new credit card transaction.

*   **Idempotency**: Requests with the same `id` are safe to retry; they will return the original approval status.
*   **Concurrency**: Uses database locking to prevent race conditions and over-limit spending.
*   **Validation**: Checks card status (active/inactive) and available credit limit.

**Example Payload:**
```json
{
  "id": "transaction_123456",
  "card_id": "card_001",
  "amount": 5000,
  "currency": "USD",
  "merchant_data": {
    "category": 5411,
    "address": {
      "line_1": "123 Main St",
      "line_2": "Unit 1",
      "city": "San Francisco",
      "state": "CA",
      "country": "US"
    }
  }
}
```

**Response:**
```json
{
  "approved": true
}
```

## Features

### Data Models
*   **Account**: The central entity managing credit limits and current balance.
*   **Card**: Associated with an account; multiple cards can link to one account.
*   **Transaction**: An immutable record of an approved or declined charge.
*   **Statement**: A snapshot of the account balance for a specific billing cycle.

### Statement Generation

The application includes a service to generate statements based on 30-day billing cycles.

To run the statement generator manually:

```bash
bin/rails statements:generate
```

This task iterates through all accounts and generates a statement if the current billing cycle has ended.

## Testing

Run the test suite with:

```bash
bin/rails test
```

## Database Reset

To reset the database and reload the seed data (defined in `db/seeds.rb`):

```bash
bin/setup
```
Or manually:
```bash
bin/rails db:migrate:reset db:seed
```

## License
[MIT](https://choosealicense.com/licenses/mit/)
