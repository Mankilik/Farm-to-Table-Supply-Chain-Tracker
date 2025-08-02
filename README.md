🌾 Farm-to-Table Supply Chain Tracker

A Clarity smart contract that brings transparency to agricultural supply chains by tracking products from farm to table.

## 🎯 Overview

Track your agricultural products through every stage of the supply chain - from harvest to market - while rewarding organic producers with token incentives.

## ✨ Features

- 🌱 **Complete Supply Chain Tracking**: Monitor products through harvest → transport → market
- 🏆 **Organic Certification**: Verify and reward organic produce
- 🎁 **Token Rewards**: Earn FARM tokens for organic verification
- 👥 **Participant Management**: Register farmers, transporters, and retailers
- 📊 **Reputation System**: Build trust through reputation scores
- 🔍 **Product Tracing**: Full transparency from origin to destination
- ⭐ **Consumer Quality Rating**: Rate products and reward high-quality producers

## 🚀 Quick Start

### Prerequisites
- Clarinet installed
- Stacks wallet

### Installation
```bash
clarinet new farm-tracker
cd farm-tracker
# Copy the contract to contracts/Farm-to-Table-Supply-Chain-Tracker.clar
clarinet check
```

## 📋 Usage

### 1. Register as a Participant
```clarity
(contract-call? .Farm-to-Table-Supply-Chain-Tracker register-participant "farmer")
```

### 2. Create a Product
```clarity
(contract-call? .Farm-to-Table-Supply-Chain-Tracker create-product "Organic Tomatoes" "Valley Farm" true)
```

### 3. Update Transport
```clarity
(contract-call? .Farm-to-Table-Supply-Chain-Tracker update-transport u1 'ST2TRANSPORTER "City Warehouse")
```

### 4. Update Market
```clarity
(contract-call? .Farm-to-Table-Supply-Chain-Tracker update-market u1 'ST2RETAILER "Local Market")
```

### 5. Certify Organic
```clarity
(contract-call? .Farm-to-Table-Supply-Chain-Tracker certify-organic u1 "USDA Organic" u52560)
```

### 6. Rate Product Quality
```clarity
(contract-call? .Farm-to-Table-Supply-Chain-Tracker rate-product u1 u5 "Excellent quality tomatoes!")
```

## 🔧 Contract Functions

### Public Functions

| Function | Description | Parameters |
|----------|-------------|------------|
| `register-participant` | Register in the supply chain | `role` |
| `create-product` | Create new product | `name`, `origin-location`, `is-organic` |
| `update-transport` | Move to transport stage | `product-id`, `transporter`, `destination` |
| `update-market` | Move to market stage | `product-id`, `retailer`, `market-location` |
| `certify-organic` | Certify organic produce | `product-id`, `certification-body`, `expires-date` |
| `rate-product` | Rate product quality | `product-id`, `rating`, `review` |
| `transfer-tokens` | Transfer FARM tokens | `amount`, `recipient` |

### Read-Only Functions

| Function | Description |
|----------|-------------|
| `get-product` | Get product details |
| `get-participant` | Get participant info |
| `get-product-history` | Get stage history |
| `get-organic-certification` | Get certification details |
| `get-quality-rating` | Get consumer rating |
| `get-quality-metrics` | Get product quality analytics |
| `get-producer-quality-score` | Get producer's average quality |
| `trace-product` | Full product trace |
| `get-token-balance` | Check token balance |

## 🏅 Token Rewards

- 🌱 **Organic Reward**: 100 FARM tokens for verified organic products
- ✅ **Verification Reward**: 50 FARM tokens for certifiers
- ⭐ **Quality Reward**: 25 FARM tokens for products rated 4+ stars

## 🌟 Supply Chain Stages

1. **🌾 Harvest**: Product created by farmer
2. **🚚 Transport**: Product moved by transporter
3. **🏪 Market**: Product available at retailer

## 📊 Data Structures

### Product
- Name and producer
- Current stage and handler
- Timestamps for each stage
- Organic status and verification
- Location tracking

### Participant
- Role (farmer, transporter, retailer)
- Verification status
- Reputation score

### History
- Stage-specific tracking
- Timestamps and handlers
- Location and notes

## 🔐 Security Features

- Participant verification required
- Stage progression validation
- Handler authorization checks
- Organic certification validation

## 🎨 Error Codes

- `u100`: Unauthorized access
- `u101`: Product not found
- `u102`: Invalid stage transition
- `u103`: Already verified
- `u104`: Not organic product
- `u105`: Invalid participant
- `u106`: Already rated by consumer
- `u107`: Invalid rating (must be 1-5)
- `u108`: Product not available for rating

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Add tests
4. Submit pull request

## 📄 License

MIT License - see LICENSE file for details

## 🌐 Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language](https://clarity-lang.org/)
- [Clarinet](https://github.com/hirosystems/clarinet)

---

Built with ❤️ for transparent agriculture 🌾