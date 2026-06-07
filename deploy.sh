#!/bin/bash
# deploy.sh — Upload website files to S3 and invalidate CloudFront cache
# Usage: ./deploy.sh <bucket-name> <distribution-id>

set -e

BUCKET_NAME=$1
DISTRIBUTION_ID=$2

if [ -z "$BUCKET_NAME" ] || [ -z "$DISTRIBUTION_ID" ]; then
  echo "Usage: ./deploy.sh <bucket-name> <distribution-id>"
  echo "Example: ./deploy.sh my-site-bucket E1ABC123XYZ"
  exit 1
fi

echo "🚀 Uploading website files to s3://$BUCKET_NAME ..."
aws s3 sync ./website/ s3://$BUCKET_NAME/ \
  --delete \
  --cache-control "max-age=3600" \
  --exclude "*.DS_Store"

echo "🔄 Invalidating CloudFront cache for distribution $DISTRIBUTION_ID ..."
aws cloudfront create-invalidation \
  --distribution-id $DISTRIBUTION_ID \
  --paths "/*"

echo "✅ Deploy complete!"
echo "🌐 Your site: https://$(aws cloudfront get-distribution --id $DISTRIBUTION_ID --query 'Distribution.DomainName' --output text)"
