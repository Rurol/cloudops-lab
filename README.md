# CloudOps Lab — AWS Infrastructure as Code (Terraform)

這是一個雲端維運（CloudOps）與基礎架構即程式碼（Infrastructure as Code, IaC）的實作專案，使用 **Terraform** 自動化部署與管理基礎的 AWS 雲端環境。

## 專案架構與部署資源

本專案目前透過 `terraform-aws/` 目錄下的配置，自動化建立以下基礎 AWS 資源：

* **網路架構 (Amazon VPC)**：建立獨立的虛擬私有雲（VPC）、子網路（Subnet）、網際網路閘道（Internet Gateway）與路由表（Route Table），提供安全的網路隔離與對外連線能力。
* **運算資源 (Amazon EC2)**：配置安全群組（Security Group）防火牆規則，並部署基礎 Linux 虛擬主機（EC2 Instance）。
* **物件儲存 (Amazon S3)**：建立用於儲存資料或靜態檔案的 S3 Storage Bucket。

## 目錄結構

```text
cloudops-lab/
├── .gitignore                 # 排除 Terraform 狀態檔、本機快取與敏感憑證
└── terraform-aws/
    ├── .terraform.lock.hcl    # 鎖定 AWS Provider 版本，確保團隊與跨環境部署一致性
    └── main.tf                # 定義 VPC、EC2 與 S3 核心資源的 Terraform 主配置檔
```

## 環境需求與部署步驟

### 前置需求
* [Terraform](https://hashicorp.com) (v1.0+)
* [AWS CLI](https://amazon.com) 並已完成憑證設定 (`aws configure`)

### 快速啟動

1. **複製專案至本機**
   ```bash
   git clone https://github.com
   cd cloudops-lab/terraform-aws
   ```

2. **初始化 Terraform 工作目錄**（下載 AWS Provider 插件）
   ```bash
   terraform init
   ```

3. **預覽即將建立的雲端資源**
   ```bash
   terraform plan
   ```

4. **正式部署基礎架構至 AWS**
   ```bash
   terraform apply
   ```

5. **清理資源**（練習完畢後釋放資源以避免產生額外費用）
   ```bash
   terraform destroy
   ```

---
*維護者：[Rurol](https://github.com)*
