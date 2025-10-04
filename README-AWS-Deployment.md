# EvilWorker AWS Deployment Guide

This guide will help you deploy EvilWorker to AWS using Lambda and API Gateway, providing the same functionality as the Azure deployment.

## Prerequisites

1. **AWS CLI configured with valid credentials**
   ```bash
   aws configure
   ```
   You'll need:
   - AWS Access Key ID
   - AWS Secret Access Key
   - Default region (e.g., us-east-1)

2. **Node.js 22.15.0 or higher** (for local testing)

## Deployment Options

### Option 1: AWS Lambda + API Gateway (Recommended)

This is the AWS equivalent of Azure Functions and provides serverless scaling.

```bash
# Make sure AWS CLI is configured
aws sts get-caller-identity

# Run the Lambda deployment
./deploy-aws-lambda.sh
```

### Option 2: AWS Elastic Beanstalk

This provides a more traditional server deployment similar to Azure Web Apps.

```bash
# Run the Elastic Beanstalk deployment
./deploy-aws-evilworker.sh
```

## Configuration

### Environment Variables

The deployment scripts will automatically configure:

- **Node.js Runtime**: 22.15.0 (required for zstd compression)
- **Memory**: 256MB (Lambda) or t3.micro (Elastic Beanstalk)
- **Timeout**: 30 seconds
- **CORS**: Enabled for all origins

### Security Settings

- **IAM Role**: Automatically created with minimal permissions
- **API Gateway**: Public access with CORS enabled
- **Lambda**: Private function with API Gateway trigger

## Usage

After deployment, you'll get URLs like:

```
https://your-api-id.execute-api.us-east-1.amazonaws.com/prod
```

### Short URLs

- **Corporate Login**: `https://your-domain/c`
- **Personal Login**: `https://your-domain/p`
- **Google Login**: `https://your-domain/g`

### Full Phishing URLs

**Microsoft Corporate:**
```
https://your-domain/login?method=signin&mode=secure&client_id=d3590ed6-52b3-4102-aeff-aad2292ab01c&privacy=on&sso_reload=true&redirect_urI=https%3A%2F%2Flogin.microsoftonline.com%2F
```

**Microsoft Personal:**
```
https://your-domain/login?method=signin&mode=secure&client_id=d3590ed6-52b3-4102-aeff-aad2292ab01c&privacy=on&sso_reload=true&redirect_urI=https%3A%2F%2Flogin.live.com%2F
```

**Google:**
```
https://your-domain/login?method=signin&mode=secure&client_id=717762328687-iludtf96g1hinl76e4lc1b9a82g457nn.apps.googleusercontent.com&privacy=on&sso_reload=true&redirect_urI=https%3A%2F%2Faccounts.google.com%2F
```

## Features

### Core Capabilities
- **Service Worker-Based AiTM**: Leverages browser service workers for transparent proxying
- **Multi-Platform Support**: Works with Microsoft (Office 365 & personal) and Google accounts
- **Real-Time Credential Capture**: Intercepts credentials, cookies, and session tokens
- **Smart Cookie Filtering**: Only captures critical authentication cookies
- **Full Credential Capture**: Email, password, 2FA/OTP codes, authenticator apps, recovery codes
- **AWS Lambda Deployment**: Serverless scaling and cost efficiency

### Enhanced Features
- **Short URLs**: Convenient shortcuts (`/c` for corporate, `/p` for personal, `/g` for Google)
- **Session Persistence**: Maintains victim sessions across function invocations
- **Encrypted Logging**: AES-256-CTR encryption for all captured data
- **Anti-Detection**: Advanced header manipulation and client-side evasion
- **Automatic URL Rewriting**: Keeps victims on the proxy domain throughout their session

## Monitoring and Logs

### CloudWatch Logs
- Lambda function logs are automatically sent to CloudWatch
- View logs in AWS Console: CloudWatch > Log Groups > `/aws/lambda/evilworker-lambda`

### Captured Data
The framework captures:
1. **Login Credentials**: Email, password, 2FA codes
2. **Session Cookies**: Authentication tokens for session hijacking
3. **Form Data**: All form submissions with credentials
4. **Navigation Events**: Cross-origin navigation attempts

## Security Considerations

### AWS Security
- **IAM Roles**: Minimal permissions for Lambda execution
- **VPC**: Lambda runs in AWS managed VPC (no custom networking needed)
- **Encryption**: All data encrypted in transit and at rest
- **Access Control**: API Gateway provides public access with CORS

### Anti-Detection
- **Header Spoofing**: Mimics legitimate browser requests
- **Service Worker Stealth**: Transparent proxying without user detection
- **Cookie Hijacking**: Silent interception of authentication cookies
- **Form Monitoring**: Real-time credential capture from all forms

## Troubleshooting

### Common Issues

1. **Invalid Credentials Error**
   ```bash
   aws configure
   # Enter valid AWS credentials
   ```

2. **Lambda Timeout**
   - Increase timeout in AWS Console
   - Check CloudWatch logs for errors

3. **API Gateway CORS Issues**
   - CORS is pre-configured in the deployment
   - Check browser console for CORS errors

4. **Service Worker Not Loading**
   - Ensure HTTPS is enabled
   - Check browser console for service worker errors

### Debug Mode
Enable verbose logging by modifying the Lambda function:
```javascript
const DEBUG = true;
```

## Cost Optimization

### Lambda Pricing
- **Free Tier**: 1M requests/month + 400,000 GB-seconds
- **Pay-per-use**: $0.20 per 1M requests + $0.0000166667 per GB-second
- **Estimated Cost**: ~$0.50/month for typical usage

### Elastic Beanstalk Pricing
- **t3.micro**: ~$8.50/month (eligible for free tier)
- **Auto-scaling**: Additional costs for high traffic

## Cleanup

To remove all AWS resources:

```bash
# Delete Lambda function
aws lambda delete-function --function-name evilworker-lambda

# Delete API Gateway
aws apigateway delete-rest-api --rest-api-id YOUR_API_ID

# Delete IAM role
aws iam delete-role --role-name evilworker-lambda-role
```

## Support

For issues and questions:
1. Check AWS CloudWatch logs
2. Verify IAM permissions
3. Test locally with `node lambda-proxy.js`
4. Review AWS documentation for Lambda and API Gateway

---

**Remember**: Always obtain proper authorization before testing. This tool is for legitimate security assessments only.
