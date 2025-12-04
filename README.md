# AWS RDS Free-Tier Database

This directory contains Terraform configuration for provisioning an AWS RDS PostgreSQL database using free-tier eligible resources.

## Infrastructure Overview

- **Database Engine**: PostgreSQL 16.3
- **Instance Class**: db.t3.micro (free tier eligible)
- **Storage**: 20 GB General Purpose SSD (gp2)
- **Multi-AZ**: Disabled (to stay within free tier)
- **Backup Retention**: 7 days
- **VPC**: Custom VPC with 2 subnets across availability zones

## Free Tier Limits

AWS RDS Free Tier includes:
- 750 hours per month of db.t3.micro instance usage
- 20 GB of General Purpose (SSD) storage
- 20 GB of backup storage

**Note**: Exceeding 750 hours/month will incur charges.

## Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform >= 1.2.0
- AWS account with free tier eligibility

## Usage

### Initialize Terraform

```bash
terraform init
```

### Review the Plan

```bash
terraform plan
```

### Apply the Configuration

```bash
terraform apply
```

### Get Database Connection Details

After successful deployment, retrieve the connection information:

```bash
# Get all outputs
terraform output

# Get the database endpoint
terraform output db_endpoint

# Get the database password (sensitive)
terraform output -raw db_password
```

### Connect to the Database

```bash
# Using psql (install if needed: brew install postgresql)
psql "postgresql://dbadmin:$(terraform output -raw db_password)@$(terraform output -raw db_endpoint | cut -d: -f1)/mydb"
```

## Configuration Details

### Database Credentials

- **Username**: `dbadmin`
- **Password**: Auto-generated (retrieve using `terraform output -raw db_password`)
- **Database Name**: `mydb`

### Network Configuration

- **VPC CIDR**: 10.0.0.0/16
- **Subnet 1**: 10.0.1.0/24 (eu-west-1a)
- **Subnet 2**: 10.0.2.0/24 (eu-west-1b)
- **Publicly Accessible**: No (for security)

### Security

The RDS instance is configured with:
- Security group allowing PostgreSQL traffic (port 5432) only from within the VPC
- No public accessibility
- Encrypted connections supported

## Cleanup

To destroy all resources and avoid charges:

```bash
terraform destroy
```

## Cost Considerations

This configuration is designed to stay within the AWS free tier limits. However, be aware:
- Running the instance 24/7 uses ~720 hours/month (within the 750-hour limit)
- Exceeding storage limits or running multiple instances may incur charges
- Always monitor your AWS billing dashboard

## Integration with Lambda

If you want to connect your Lambda function (in `lambda-app`) to this database:
1. Update Lambda to use the same VPC or set up VPC peering
2. Add the RDS security group ID to Lambda's security group rules
3. Use the connection details from Terraform outputs in your Lambda code
