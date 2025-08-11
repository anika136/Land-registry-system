-- Create DB
CREATE DATABASE IF NOT EXISTS land_registry;
USE land_registry;

-- Users
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nid VARCHAR(20) UNIQUE NOT NULL,
  dob DATE NOT NULL,
  wallet_address VARCHAR(42) UNIQUE,
  is_verified BOOLEAN DEFAULT FALSE,
  blockchain_registered BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_nid (nid),
  INDEX idx_wallet (wallet_address)
);

-- Lands
CREATE TABLE lands (
  id INT AUTO_INCREMENT PRIMARY KEY,
  land_id INT UNIQUE,
  location TEXT NOT NULL,
  deed_number VARCHAR(50) UNIQUE NOT NULL,
  price DECIMAL(20,0),
  size INT NOT NULL,
  khatian_no VARCHAR(50) UNIQUE NOT NULL,
  owner_nid VARCHAR(20) NOT NULL,
  is_registered BOOLEAN DEFAULT TRUE,
  is_for_sale BOOLEAN DEFAULT FALSE,
  blockchain_tx_hash VARCHAR(66),
  ipfs_hash VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (owner_nid) REFERENCES users(nid) ON UPDATE CASCADE,
  INDEX idx_owner (owner_nid),
  INDEX idx_deed (deed_number),
  INDEX idx_khatian (khatian_no),
  INDEX idx_for_sale (is_for_sale)
);

-- Transactions
CREATE TABLE transactions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  transaction_id INT,
  land_id INT NOT NULL,
  buyer_nid VARCHAR(20),
  seller_nid VARCHAR(20) NOT NULL,
  amount DECIMAL(20,0),
  tx_hash VARCHAR(66),
  status ENUM('pending','completed','cancelled','disputed') DEFAULT 'pending',
  escrow_release_time TIMESTAMP NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (land_id) REFERENCES lands(land_id) ON DELETE CASCADE,
  FOREIGN KEY (buyer_nid) REFERENCES users(nid) ON UPDATE CASCADE,
  FOREIGN KEY (seller_nid) REFERENCES users(nid) ON UPDATE CASCADE,
  INDEX idx_buyer (buyer_nid),
  INDEX idx_seller (seller_nid),
  INDEX idx_status (status)
);

-- Contract addresses (optional)
CREATE TABLE contract_addresses (
  id INT AUTO_INCREMENT PRIMARY KEY,
  contract_name VARCHAR(50) NOT NULL,
  address VARCHAR(42) NOT NULL,
  network VARCHAR(20) NOT NULL,
  deployed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  is_active BOOLEAN DEFAULT TRUE,
  UNIQUE KEY unique_contract_network (contract_name, network, is_active)
);

-- Sample data
INSERT INTO users (nid, dob, wallet_address, is_verified) VALUES
('1234567890123', '1990-01-15', '0x742d35Cc7aB56A2C1e1b9Ae9eC6C7A3fF2C4B3E1', TRUE),
('9876543210987', '1985-05-20', '0x8ba1f109551bD432803012645Ac136c903C2b3F', TRUE),
('5555666677777', '1992-12-10', '0xc5421cd13a0229bdeebf496a2a536be8432f56a5', FALSE);

INSERT INTO lands (land_id, location, deed_number, price, size, khatian_no, owner_nid, is_registered, is_for_sale)
VALUES
(1, 'Dhanmondi, Dhaka', 'DEED-2024-001', '1000000000000000000', 1200, 'KH-2024-001', '1234567890123', TRUE, TRUE),
(2, 'Gulshan, Dhaka', 'DEED-2024-002', '2000000000000000000', 1500, 'KH-2024-002', '9876543210987', TRUE, FALSE),
(3, 'Uttara, Dhaka', 'DEED-2024-003', '1500000000000000000', 1000, 'KH-2024-003', '1234567890123', TRUE, TRUE);

