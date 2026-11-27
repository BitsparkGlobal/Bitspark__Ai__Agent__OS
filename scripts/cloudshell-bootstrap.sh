#!/usr/bin/env bash
set -euo pipefail

# ABOS One-Time AWS Bootstrap Script (Run in AWS CloudShell or authenticated local shell)
# Uses your current AWS session (e.g. Google-federated AccountFullAccessRole) — no IAM User needed.

TARGET_ENV="${1:-dev}"
AWS_REGION="${AWS_REGION:-us-east-1}"

echo "==> Verifying AWS identity..."
ACCOUNT_ID=$(aws sts get-caller-identity --query 'Account' --output text)
echo "Authenticated to AWS Account: $ACCOUNT_ID (Region: $AWS_REGION)"

if ! command -v terraform >/dev/null 2>&1; then
  echo "==> Installing Terraform 1.10.3 in ~/bin..."
  mkdir -p "$HOME/bin"
  curl -fsSL "https://releases.hashicorp.com/terraform/1.10.3/terraform_1.10.3_linux_amd64.zip" -o /tmp/tf.zip
  unzip -qo /tmp/tf.zip -d "$HOME/bin"
  rm -f /tmp/tf.zip
  export PATH="$HOME/bin:$PATH"
fi

echo "==> 1/3 Bootstrapping Terraform remote state S3 bucket..."
pushd infrastructure/terraform/bootstrap >/dev/null
terraform init -input=false
terraform apply -auto-approve -input=false -var="aws_region=${AWS_REGION}"
TFSTATE_BUCKET=$(terraform output -raw tfstate_bucket_name)
popd >/dev/null

echo "==> 2/3 Updating terraform.tfvars with Account ID ($ACCOUNT_ID) and State Bucket ($TFSTATE_BUCKET)..."
for env in dev staging production; do
  sed -i "s/YOUR_AWS_ACCOUNT_ID/${ACCOUNT_ID}/g" "infrastructure/terraform/environments/${env}/terraform.tfvars"
done

echo "==> 3/3 Applying environment: ${TARGET_ENV}..."
pushd "infrastructure/terraform/environments/${TARGET_ENV}" >/dev/null
terraform init -backend-config="bucket=${TFSTATE_BUCKET}" -input=false
terraform apply -auto-approve -input=false

echo ""
echo "=================================================================="
echo "AWS Bootstrap Complete for '${TARGET_ENV}'!"
echo "Add these to GitHub Environment Secrets & Variables:"
echo "  Secret AWS_DEPLOY_ROLE_ARN = $(terraform output -raw github_deploy_app_role_arn)"
echo "  Secret AWS_INFRA_ROLE_ARN  = $(terraform output -raw github_deploy_infra_role_arn)"
echo "  Var    TFSTATE_BUCKET      = ${TFSTATE_BUCKET}"
echo "  Var    AWS_REGION          = ${AWS_REGION}"
echo "  Var    API_BASE_URL        = http://$(terraform output -raw alb_dns_name)"
echo "=================================================================="
popd >/dev/null
