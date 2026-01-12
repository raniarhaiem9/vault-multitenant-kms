# Vault Transit Encryption with Terraform

This project demonstrates how to **automate HashiCorp Vault Transit Secrets Engine** using **Terraform**, providing encryption and decryption services without exposing encryption keys to applications.

It is designed with **security best practices**, **reproducibility**, and **multi-tenant scalability** in mind.

---

## 📌 Overview

HashiCorp Vault’s **Transit Secrets Engine** allows applications to perform cryptographic operations while Vault manages and protects the encryption keys.

This project uses **Terraform** to fully automate:
- Vault configuration
- Authentication setup
- Policy enforcement

![architecture](architecture/schema.png)

No manual Vault configuration is required.

---

## 🎯 Objectives

- Enable and configure the **Vault Transit Secrets Engine**
- Configure **AppRole authentication** for machine-to-machine access
- Define least-privilege **Vault policies**
- Automate the entire setup using **Terraform (Infrastructure as Code)**

---

## 🏗 Project Structure

Inside infrastrucutre folder you will find the following

### `main.tf`
- Enables the **Transit secrets engine** at path `tenant-transit`
- Enables the **AppRole authentication method**
- Creates an AppRole (`tenant-kms-role`)
- Defines and applies a Vault policy (`tenant-kms`) that allows:
  - Encryption
  - Decryption

### `variables.tf`
Defines required input variables, including:
- Vault token (used for Terraform authentication)
- Tenant definitions for multi-tenant support

### `outputs.tf`
Exposes important outputs:
- `kms_role_id` – AppRole Role ID

### `versions.tf`
Pins versions for:
- Terraform
- Vault provider  
to ensure consistent and reproducible deployments.

---

## 🔐 Security Notes

- All Vault resources are managed declaratively via Terraform
- Plaintext data must be **base64-encoded** before being sent to Vault Transit
- Naming conventions (`tenant-*`) support **logical multi-tenant isolation**
- AppRole authentication enforces **least privilege access**

---

## 🧩 Example Use Case

1. An application authenticates to Vault using **AppRole**
2. The application sends base64-encoded plaintext to Vault Transit
3. Vault returns encrypted ciphertext
4. The application can later request decryption without ever accessing the encryption key

This pattern is useful when:
- Centralized key management is required
- Applications must not handle raw encryption keys
- Cloud-agnostic encryption is needed

---

## 🚀 How to Use

### 1. Initialize Terraform

```bash
terraform init
```

### 2. Export required environment variables
```bash
export VAULT_TOKEN=<vault_token>
export AWS_ACCESS_KEY_ID=<key_id>
export AWS_SECRET_ACCESS_KEY=<secret_access_key>
```

These credentials are used to:

- Authenticate Terraform with Vault
- Store Terraform state remotely (DigitalOcean Spaces)

### 3. Define variables

Create a terraform.tfvars file:
```bash
tenants = ["tenant-a", "tenant-b"]
```

### 4. Apply the configuration

```bash
terraform apply
```
# 🧠 Design Considerations

- Infrastructure as Code ensures repeatability and auditability
- Remote Terraform state allows collaboration and prevents state drift
- AppRole authentication is well-suited for non-human workloads
- Transit engine removes the need for applications to manage encryption keys directly

# 📎 Notes

- AppRole Secret ID Handling

    This project intentionally does not generate or output AppRole Secret IDs via Terraform.

    Secret IDs are designed to be short-lived credentials and should be generated on demand and delivered securely to applications. Storing them in Terraform state or outputs would violate Vault security best practices.

- This project is intended as a demonstration of DevOps and security practices

- For production use, additional controls should be considered such as:

    - Secret ID rotation
    - Audit logging
    - HSM-backed keys

