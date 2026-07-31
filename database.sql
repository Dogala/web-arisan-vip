CREATE DATABASE IF NOT EXISTS `arisan_vip` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `arisan_vip`;

-- 1. TABEL USERS (KYC & Profile)
CREATE TABLE `users` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `full_name` VARCHAR(100) NOT NULL,
  `phone_number` VARCHAR(20) UNIQUE NOT NULL,
  `email` VARCHAR(100) UNIQUE NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `kyc_status` ENUM('PENDING', 'VERIFIED', 'REJECTED') DEFAULT 'PENDING',
  `role` ENUM('MEMBER', 'ADMIN') DEFAULT 'MEMBER',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. TABEL KLOTER ARISAN
CREATE TABLE `kloter` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `title` VARCHAR(100) NOT NULL,
  `monthly_fee` DECIMAL(15,2) NOT NULL,
  `total_get` DECIMAL(15,2) NOT NULL,
  `max_members` INT NOT NULL,
  `current_members` INT DEFAULT 0,
  `duration_months` INT NOT NULL,
  `status` ENUM('OPEN', 'RUNNING', 'COMPLETED') DEFAULT 'OPEN',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. TABEL ANGGOTA KLOTER (Bridge)
CREATE TABLE `kloter_members` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `kloter_id` INT NOT NULL,
  `user_id` INT NOT NULL,
  `slot_number` INT,
  `has_won` TINYINT(1) DEFAULT 0,
  `won_period` INT DEFAULT NULL,
  FOREIGN KEY (`kloter_id`) REFERENCES `kloter`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
);

-- 4. TABEL TRANSAKSI & SETORAN
CREATE TABLE `transactions` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `transaction_code` VARCHAR(50) UNIQUE NOT NULL,
  `user_id` INT NOT NULL,
  `kloter_id` INT NOT NULL,
  `amount` DECIMAL(15,2) NOT NULL,
  `payment_type` ENUM('VA_BCA', 'QRIS', 'MANUAL') NOT NULL,
  `status` ENUM('PENDING', 'PAID', 'EXPIRED') DEFAULT 'PENDING',
  `payment_date` DATETIME,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`),
  FOREIGN KEY (`kloter_id`) REFERENCES `kloter`(`id`)
);

-- 5. TABEL RIWAYAT PENGOCOKAN (LIVE DRAW)
CREATE TABLE `draw_history` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `kloter_id` INT NOT NULL,
  `period_number` INT NOT NULL,
  `winner_user_id` INT NOT NULL,
  `seed_hash` VARCHAR(255) NOT NULL,
  `drawn_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`kloter_id`) REFERENCES `kloter`(`id`),
  FOREIGN KEY (`winner_user_id`) REFERENCES `users`(`id`)
);
