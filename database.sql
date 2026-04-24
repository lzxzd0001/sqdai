-- 数据库结构设计

-- 付款单表
CREATE TABLE `payment` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `payment_no` VARCHAR(50) NOT NULL COMMENT '付款单号',
  `payment_unit_id` INT COMMENT '付款单位ID',
  `payment_account_id` INT COMMENT '付款账户ID',
  `payment_date` DATE NOT NULL COMMENT '付款日期',
  `payment_type` VARCHAR(20) NOT NULL COMMENT '付款类型：预付采购款、运输费用、业务费用、其他',
  `amount` DECIMAL(10,2) NOT NULL COMMENT '付款金额',
  `used_amount` DECIMAL(10,2) DEFAULT 0 COMMENT '已使用金额',
  `remaining_amount` DECIMAL(10,2) DEFAULT 0 COMMENT '剩余金额',
  `payee_id` INT COMMENT '收款单位ID',
  `remark` VARCHAR(255) COMMENT '备注',
  `attachments` TEXT COMMENT '附件信息',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`payment_unit_id`) REFERENCES `supplier`(`id`),
  FOREIGN KEY (`payee_id`) REFERENCES `supplier`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='付款单表';

-- 付款账户表
CREATE TABLE `account` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL COMMENT '账户名称',
  `type` VARCHAR(20) NOT NULL COMMENT '账户类型',
  `balance` DECIMAL(10,2) DEFAULT 0 COMMENT '账户余额',
  `remark` VARCHAR(255) COMMENT '备注',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='付款账户表';

-- 插入默认付款账户
INSERT INTO `account` (`name`, `type`, `balance`, `remark`) VALUES
('工商银行', '银行账户', 1000000, '公司基本户'),
('建设银行', '银行账户', 500000, '公司一般户'),
('农业银行', '银行账户', 300000, '公司专用户'),
('中国银行', '银行账户', 200000, '公司专用户');

-- 采购单表
CREATE TABLE `purchase` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `purchase_no` VARCHAR(50) NOT NULL COMMENT '采购单号',
  `purchase_date` DATE NOT NULL COMMENT '采购日期',
  `supplier_id` INT NOT NULL COMMENT '供应商ID',
  `total_amount` DECIMAL(10,2) NOT NULL COMMENT '采购总金额',
  `remark` VARCHAR(255) COMMENT '备注',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='采购单表';

-- 采购单与付款单勾稽表
CREATE TABLE `purchase_payment` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `purchase_id` INT NOT NULL COMMENT '采购单ID',
  `payment_id` INT NOT NULL COMMENT '付款单ID',
  `amount` DECIMAL(10,2) NOT NULL COMMENT '勾稽金额',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`purchase_id`) REFERENCES `purchase`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`payment_id`) REFERENCES `payment`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='采购单与付款单勾稽表';

-- 物流单表
CREATE TABLE `logistics` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `logistics_no` VARCHAR(50) NOT NULL COMMENT '物流单号',
  `logistics_date` DATE NOT NULL COMMENT '物流日期',
  `carrier_id` INT NOT NULL COMMENT '承运商ID',
  `total_amount` DECIMAL(10,2) NOT NULL COMMENT '物流总费用',
  `remark` VARCHAR(255) COMMENT '备注',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='物流单表';

-- 物流单与采购单勾稽表
CREATE TABLE `logistics_purchase` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `logistics_id` INT NOT NULL COMMENT '物流单ID',
  `purchase_id` INT NOT NULL COMMENT '采购单ID',
  `amount` DECIMAL(10,2) NOT NULL COMMENT '勾稽金额',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`logistics_id`) REFERENCES `logistics`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`purchase_id`) REFERENCES `purchase`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='物流单与采购单勾稽表';

-- 销售单表
CREATE TABLE `sale` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `sale_no` VARCHAR(50) NOT NULL COMMENT '销售单号',
  `sale_date` DATE NOT NULL COMMENT '销售日期',
  `customer_id` INT NOT NULL COMMENT '客户ID',
  `total_amount` DECIMAL(10,2) NOT NULL COMMENT '销售总金额',
  `cost_amount` DECIMAL(10,2) DEFAULT 0 COMMENT '成本金额',
  `logistics_amount` DECIMAL(10,2) DEFAULT 0 COMMENT '物流费用',
  `gross_profit` DECIMAL(10,2) DEFAULT 0 COMMENT '毛利',
  `remark` VARCHAR(255) COMMENT '备注',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='销售单表';

-- 销售单与采购单勾稽表
CREATE TABLE `sale_purchase` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `sale_id` INT NOT NULL COMMENT '销售单ID',
  `purchase_id` INT NOT NULL COMMENT '采购单ID',
  `quantity` DECIMAL(10,2) NOT NULL COMMENT '勾稽数量',
  `amount` DECIMAL(10,2) NOT NULL COMMENT '勾稽金额',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`sale_id`) REFERENCES `sale`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`purchase_id`) REFERENCES `purchase`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='销售单与采购单勾稽表';

-- 销售单与物流单勾稽表
CREATE TABLE `sale_logistics` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `sale_id` INT NOT NULL COMMENT '销售单ID',
  `logistics_id` INT NOT NULL COMMENT '物流单ID',
  `amount` DECIMAL(10,2) NOT NULL COMMENT '勾稽金额',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`sale_id`) REFERENCES `sale`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`logistics_id`) REFERENCES `logistics`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='销售单与物流单勾稽表';

-- 收款单表
CREATE TABLE `receipt` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `receipt_no` VARCHAR(50) NOT NULL COMMENT '收款单号',
  `receipt_date` DATE NOT NULL COMMENT '收款日期',
  `customer_id` INT NOT NULL COMMENT '客户ID',
  `amount` DECIMAL(10,2) NOT NULL COMMENT '收款金额',
  `remark` VARCHAR(255) COMMENT '备注',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='收款单表';

-- 收款单与销售单勾稽表
CREATE TABLE `receipt_sale` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `receipt_id` INT NOT NULL COMMENT '收款单ID',
  `sale_id` INT NOT NULL COMMENT '销售单ID',
  `amount` DECIMAL(10,2) NOT NULL COMMENT '勾稽金额',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`receipt_id`) REFERENCES `receipt`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`sale_id`) REFERENCES `sale`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='收款单与销售单勾稽表';

-- 费用表
CREATE TABLE `expense` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `expense_no` VARCHAR(50) NOT NULL COMMENT '费用单号',
  `expense_date` DATE NOT NULL COMMENT '费用日期',
  `expense_type` VARCHAR(20) NOT NULL COMMENT '费用类型',
  `amount` DECIMAL(10,2) NOT NULL COMMENT '费用金额',
  `remark` VARCHAR(255) COMMENT '备注',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='费用表';

-- 发票表
CREATE TABLE `invoice` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `invoice_no` VARCHAR(50) NOT NULL COMMENT '发票号',
  `invoice_date` DATE NOT NULL COMMENT '发票日期',
  `invoice_type` VARCHAR(20) NOT NULL COMMENT '发票类型：采购发票、销售发票',
  `related_id` INT NOT NULL COMMENT '关联ID：采购单ID或销售单ID',
  `amount` DECIMAL(10,2) NOT NULL COMMENT '发票金额',
  `remark` VARCHAR(255) COMMENT '备注',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='发票表';

-- 供应商表
CREATE TABLE `supplier` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL COMMENT '供应商名称',
  `contact` VARCHAR(50) COMMENT '联系人',
  `phone` VARCHAR(20) COMMENT '联系电话',
  `address` VARCHAR(255) COMMENT '地址',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='供应商表';

-- 客户表
CREATE TABLE `customer` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL COMMENT '客户名称',
  `contact` VARCHAR(50) COMMENT '联系人',
  `phone` VARCHAR(20) COMMENT '联系电话',
  `address` VARCHAR(255) COMMENT '地址',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='客户表';

-- 承运商表
CREATE TABLE `carrier` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL COMMENT '承运商名称',
  `contact` VARCHAR(50) COMMENT '联系人',
  `phone` VARCHAR(20) COMMENT '联系电话',
  `address` VARCHAR(255) COMMENT '地址',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='承运商表';

-- 初始化数据
-- 插入默认供应商
INSERT INTO `supplier` (`name`, `contact`, `phone`, `address`) VALUES
('供应商1', '张三', '13800138001', '北京市朝阳区'),
('供应商2', '李四', '13900139001', '上海市浦东新区');

-- 插入默认客户
INSERT INTO `customer` (`name`, `contact`, `phone`, `address`) VALUES
('客户1', '王五', '13700137001', '广州市天河区'),
('客户2', '赵六', '13600136001', '深圳市南山区');

-- 插入默认承运商
INSERT INTO `carrier` (`name`, `contact`, `phone`, `address`) VALUES
('承运商1', '孙七', '13500135001', '杭州市西湖区'),
('承运商2', '周八', '13400134001', '成都市锦江区');
