# Static Website Hosting — AWS S3 + CloudFront + OAC

A production-style static website deployment on AWS using S3 for storage, CloudFront as CDN, and Origin Access Control (OAC) to enforce HTTPS and block direct S3 access.

## Live Demo

> 🌐 [https://your-cloudfront-domain.cloudfront.net](https://your-cloudfront-domain.cloudfront.net)  
> *(Update this after deploying)*

## Architecture

```
User Browser
     │
     │  HTTPS only (HTTP → redirect)
     ▼
CloudFront Distribution
  ├── PriceClass_100 (US/Canada/Europe edge locations)
  ├── Gzip/Brotli compression enabled
  ├── Default TTL: 1 hour
  └── OAC (Origin Access Control)
           │
           │  sigv4-signed requests only
           ▼
      S3 Bucket (PRIVATE)
        ├── Versioning enabled
        ├── All public access blocked
        └── Bucket policy: allow only CloudFront OAC
```

**Why OAC instead of OAI?**  
Origin Access Control is AWS's modern replacement for Origin Access Identity (OAI). OAC supports additional S3 features (SSE-KMS, S3 Object Lambda) and uses short-lived sigv4-signed requests instead of a legacy IAM principal.

## Project Structure

```
s3-cloudfront-static-site/
├── main.tf          # S3 bucket, CloudFront distribution, OAC, bucket policy
├── variables.tf
├── outputs.tf
├── deploy.sh        # Upload files + invalidate cache in one command
└── website/
    └── index.html   # Sample static site
```

## Deployment

### 1. Prerequisites

- Terraform >= 1.3.0
- AWS CLI configured (`aws configure`)

### 2. Provision infrastructure

```bash
git clone https://github.com/tejasops/s3-cloudfront-static-site.git
cd s3-cloudfront-static-site

terraform init
terraform apply -var="bucket_name=your-unique-bucket-name-123"
```

After apply, note the outputs:
```
cloudfront_domain          = "https://d1abc123xyz.cloudfront.net"
cloudfront_distribution_id = "E1ABC123XYZ"
s3_bucket_name             = "your-unique-bucket-name-123"
```

### 3. Deploy website files

```bash
chmod +x deploy.sh
./deploy.sh your-unique-bucket-name-123 E1ABC123XYZ
```

### 4. Visit your site

Open the `cloudfront_domain` URL. CloudFront enforces HTTPS — HTTP requests are automatically redirected.

> ⚠️ First deploy can take 5–10 minutes for CloudFront to propagate globally.

## Cache Invalidation

When you update files and redeploy, CloudFront serves cached versions until TTL expires. Force a refresh:

```bash
aws cloudfront create-invalidation \
  --distribution-id YOUR_DISTRIBUTION_ID \
  --paths "/*"
```

The `deploy.sh` script does this automatically.

## What I Learned

- S3 static hosting exposes bucket URLs directly — OAC eliminates this by making the bucket private and only accepting CloudFront-signed requests
- CloudFront `PriceClass_100` reduces cost by limiting edge locations to US/Europe while still serving global traffic with reasonable latency
- Cache invalidation costs money (`$0.005/path` after 1000 free/month) — batch invalidations with `/*` rather than per-file paths

## Skills Demonstrated

- AWS S3, CloudFront, OAC, IAM policy documents
- Terraform resource dependencies and data sources
- Bash deployment scripting with AWS CLI
- CDN caching strategy and HTTPS enforcement
