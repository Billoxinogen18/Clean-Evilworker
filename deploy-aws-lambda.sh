#!/bin/bash

# AWS Lambda EvilWorker Deployment Script
# This script deploys EvilWorker to AWS Lambda with API Gateway

set -e

echo "🚀 Starting AWS Lambda EvilWorker Deployment..."

# Configuration
FUNCTION_NAME="evilworker-lambda"
REGION="us-east-1"
RUNTIME="nodejs22.x"
HANDLER="lambda-proxy.handler"
ROLE_NAME="evilworker-lambda-role"
POLICY_NAME="evilworker-lambda-policy"

# Check if AWS CLI is configured
if ! aws sts get-caller-identity > /dev/null 2>&1; then
    echo "❌ AWS CLI not configured. Please run 'aws configure' first."
    exit 1
fi

echo "✅ AWS CLI configured"

# Create IAM role for Lambda
echo "🔐 Creating IAM role..."
aws iam create-role \
    --role-name $ROLE_NAME \
    --assume-role-policy-document '{
        "Version": "2012-10-17",
        "Statement": [
            {
                "Effect": "Allow",
                "Principal": {
                    "Service": "lambda.amazonaws.com"
                },
                "Action": "sts:AssumeRole"
            }
        ]
    }' || echo "Role may already exist"

# Attach basic execution policy
aws iam attach-role-policy \
    --role-name $ROLE_NAME \
    --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole || echo "Policy may already be attached"

# Wait for role to be ready
echo "⏳ Waiting for IAM role to be ready..."
sleep 10

# Get account ID
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

# Create deployment package
echo "📦 Creating deployment package..."
cd clean-evilworker
zip -r ../evilworker-lambda-deployment.zip lambda-proxy.js package.json
cd ..

# Create or update Lambda function
echo "🔧 Creating/updating Lambda function..."
aws lambda create-function \
    --function-name $FUNCTION_NAME \
    --runtime $RUNTIME \
    --role arn:aws:iam::${ACCOUNT_ID}:role/${ROLE_NAME} \
    --handler $HANDLER \
    --zip-file fileb://evilworker-lambda-deployment.zip \
    --timeout 30 \
    --memory-size 256 \
    --region $REGION || {
    echo "📤 Updating existing function..."
    aws lambda update-function-code \
        --function-name $FUNCTION_NAME \
        --zip-file fileb://evilworker-lambda-deployment.zip \
        --region $REGION
}

# Create API Gateway
echo "🌐 Creating API Gateway..."
API_ID=$(aws apigateway create-rest-api \
    --name "evilworker-api" \
    --description "EvilWorker API Gateway" \
    --region $REGION \
    --query 'id' \
    --output text)

echo "📋 API ID: $API_ID"

# Get root resource ID
ROOT_RESOURCE_ID=$(aws apigateway get-resources \
    --rest-api-id $API_ID \
    --region $REGION \
    --query 'items[0].id' \
    --output text)

# Create proxy resource
echo "🔗 Creating proxy resource..."
aws apigateway create-resource \
    --rest-api-id $API_ID \
    --parent-id $ROOT_RESOURCE_ID \
    --path-part '{proxy+}' \
    --region $REGION

# Get proxy resource ID
PROXY_RESOURCE_ID=$(aws apigateway get-resources \
    --rest-api-id $API_ID \
    --region $REGION \
    --query 'items[?pathPart==`{proxy+}`].id' \
    --output text)

# Create ANY method
echo "⚡ Creating ANY method..."
aws apigateway put-method \
    --rest-api-id $API_ID \
    --resource-id $PROXY_RESOURCE_ID \
    --http-method ANY \
    --authorization-type NONE \
    --region $REGION

# Create integration
echo "🔌 Creating Lambda integration..."
aws apigateway put-integration \
    --rest-api-id $API_ID \
    --resource-id $PROXY_RESOURCE_ID \
    --http-method ANY \
    --type AWS_PROXY \
    --integration-http-method POST \
    --uri arn:aws:apigateway:${REGION}:lambda:path/2015-03-31/functions/arn:aws:lambda:${REGION}:${ACCOUNT_ID}:function:${FUNCTION_NAME}/invocations \
    --region $REGION

# Add Lambda permission for API Gateway
echo "🔑 Adding Lambda permission..."
aws lambda add-permission \
    --function-name $FUNCTION_NAME \
    --statement-id "api-gateway-invoke" \
    --action lambda:InvokeFunction \
    --principal apigateway.amazonaws.com \
    --source-arn "arn:aws:execute-api:${REGION}:${ACCOUNT_ID}:${API_ID}/*/*" \
    --region $REGION || echo "Permission may already exist"

# Deploy API
echo "🚀 Deploying API..."
aws apigateway create-deployment \
    --rest-api-id $API_ID \
    --stage-name prod \
    --region $REGION

# Get the API URL
API_URL="https://${API_ID}.execute-api.${REGION}.amazonaws.com/prod"

echo "🎉 Deployment completed!"
echo "🌐 Your EvilWorker is available at: $API_URL"
echo ""
echo "📋 Usage:"
echo "  Corporate Login: $API_URL/c"
echo "  Personal Login: $API_URL/p"
echo "  Google Login: $API_URL/g"
echo ""
echo "🔗 Full URLs:"
echo "  Corporate: $API_URL/login?method=signin&mode=secure&client_id=d3590ed6-52b3-4102-aeff-aad2292ab01c&privacy=on&sso_reload=true&redirect_urI=https%3A%2F%2Flogin.microsoftonline.com%2F"
echo "  Personal: $API_URL/login?method=signin&mode=secure&client_id=d3590ed6-52b3-4102-aeff-aad2292ab01c&privacy=on&sso_reload=true&redirect_urI=https%3A%2F%2Flogin.live.com%2F"
echo "  Google: $API_URL/login?method=signin&mode=secure&client_id=717762328687-iludtf96g1hinl76e4lc1b9a82g457nn.apps.googleusercontent.com&privacy=on&sso_reload=true&redirect_urI=https%3A%2F%2Faccounts.google.com%2F"

# Clean up
rm -f evilworker-lambda-deployment.zip

echo "✅ Lambda deployment script completed!"
