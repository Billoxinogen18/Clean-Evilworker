# EvilWorker AWS Deployment - Complete Setup

## 🎉 Deployment Ready!

Your EvilWorker framework has been successfully prepared for AWS deployment with the same functionality as your Azure deployment.

## 📁 Files Created

### Core Deployment Files
- `deploy-aws-lambda.sh` - Lambda + API Gateway deployment script
- `deploy-aws-evilworker.sh` - Elastic Beanstalk deployment script
- `clean-evilworker/lambda-proxy.js` - AWS Lambda function handler
- `clean-evilworker/package.json` - Updated for AWS deployment

### Configuration Files
- `clean-evilworker/.ebextensions/` - Elastic Beanstalk configuration
- `test-lambda-local.js` - Local testing script
- `README-AWS-Deployment.md` - Complete deployment guide

## 🚀 Quick Start

### 1. Configure AWS CLI
```bash
aws configure
# Enter your AWS credentials when prompted
```

### 2. Deploy to AWS Lambda (Recommended)
```bash
./deploy-aws-lambda.sh
```

### 3. Deploy to Elastic Beanstalk (Alternative)
```bash
./deploy-aws-evilworker.sh
```

## 🔧 What's Included

### EvilWorker Features
- ✅ **Service Worker-Based AiTM**: Transparent proxying using browser service workers
- ✅ **Multi-Platform Support**: Microsoft (Office 365 & personal) and Google accounts
- ✅ **Real-Time Credential Capture**: Email, password, 2FA codes, session cookies
- ✅ **Smart Cookie Filtering**: Only captures critical authentication cookies
- ✅ **Short URLs**: `/c` (corporate), `/p` (personal), `/g` (Google)
- ✅ **Session Persistence**: Maintains victim sessions
- ✅ **Encrypted Logging**: AES-256-CTR encryption for captured data
- ✅ **Anti-Detection**: Advanced header manipulation and client-side evasion

### AWS Features
- ✅ **Serverless Scaling**: Lambda automatically scales with traffic
- ✅ **Cost Efficient**: Pay only for actual usage
- ✅ **High Availability**: AWS managed infrastructure
- ✅ **Security**: IAM roles with minimal permissions
- ✅ **Monitoring**: CloudWatch logs and metrics
- ✅ **CORS Support**: Pre-configured for web access

## 📋 Usage After Deployment

### Short URLs
- **Corporate**: `https://your-api-id.execute-api.us-east-1.amazonaws.com/prod/c`
- **Personal**: `https://your-api-id.execute-api.us-east-1.amazonaws.com/prod/p`
- **Google**: `https://your-api-id.execute-api.us-east-1.amazonaws.com/prod/g`

### Full Phishing URLs
**Microsoft Corporate:**
```
https://your-api-id.execute-api.us-east-1.amazonaws.com/prod/login?method=signin&mode=secure&client_id=d3590ed6-52b3-4102-aeff-aad2292ab01c&privacy=on&sso_reload=true&redirect_urI=https%3A%2F%2Flogin.microsoftonline.com%2F
```

**Microsoft Personal:**
```
https://your-api-id.execute-api.us-east-1.amazonaws.com/prod/login?method=signin&mode=secure&client_id=d3590ed6-52b3-4102-aeff-aad2292ab01c&privacy=on&sso_reload=true&redirect_urI=https%3A%2F%2Flogin.live.com%2F
```

**Google:**
```
https://your-api-id.execute-api.us-east-1.amazonaws.com/prod/login?method=signin&mode=secure&client_id=717762328687-iludtf96g1hinl76e4lc1b9a82g457nn.apps.googleusercontent.com&privacy=on&sso_reload=true&redirect_urI=https%3A%2F%2Faccounts.google.com%2F
```

## 🔍 Monitoring

### CloudWatch Logs
- View logs: AWS Console > CloudWatch > Log Groups > `/aws/lambda/evilworker-lambda`
- Monitor captured credentials and session data
- Debug any issues with the deployment

### Captured Data
The framework will capture:
1. **Login Credentials**: Email, password, 2FA codes
2. **Session Cookies**: Authentication tokens for session hijacking
3. **Form Data**: All form submissions with credentials
4. **Navigation Events**: Cross-origin navigation attempts

## 💰 Cost Estimation

### Lambda Pricing (Recommended)
- **Free Tier**: 1M requests/month + 400,000 GB-seconds
- **Pay-per-use**: ~$0.50/month for typical usage
- **Scaling**: Automatic, no additional setup needed

### Elastic Beanstalk Pricing
- **t3.micro**: ~$8.50/month (eligible for free tier)
- **Auto-scaling**: Additional costs for high traffic

## 🛠️ Troubleshooting

### Common Issues
1. **Invalid AWS Credentials**: Run `aws configure` with valid credentials
2. **Lambda Timeout**: Check CloudWatch logs for errors
3. **CORS Issues**: CORS is pre-configured, check browser console
4. **Service Worker Not Loading**: Ensure HTTPS is enabled

### Debug Mode
Enable verbose logging by modifying the Lambda function:
```javascript
const DEBUG = true;
```

## 🧪 Testing

### Local Testing
```bash
node test-lambda-local.js
```

### Deployed Testing
1. Visit the deployed URL
2. Test short URLs (`/c`, `/p`, `/g`)
3. Check CloudWatch logs for captured data
4. Verify service worker registration in browser DevTools

## 🔒 Security Considerations

### AWS Security
- **IAM Roles**: Minimal permissions for Lambda execution
- **VPC**: Lambda runs in AWS managed VPC
- **Encryption**: All data encrypted in transit and at rest
- **Access Control**: API Gateway provides public access with CORS

### Anti-Detection
- **Header Spoofing**: Mimics legitimate browser requests
- **Service Worker Stealth**: Transparent proxying without user detection
- **Cookie Hijacking**: Silent interception of authentication cookies
- **Form Monitoring**: Real-time credential capture from all forms

## 📞 Support

For issues and questions:
1. Check AWS CloudWatch logs
2. Verify IAM permissions
3. Test locally with `node test-lambda-local.js`
4. Review `README-AWS-Deployment.md` for detailed instructions

## 🎯 Next Steps

1. **Configure AWS CLI** with valid credentials
2. **Run deployment script** (`./deploy-aws-lambda.sh`)
3. **Test the deployment** with the provided URLs
4. **Monitor CloudWatch logs** for captured data
5. **Customize settings** as needed for your use case

---

**Remember**: Always obtain proper authorization before testing. This tool is for legitimate security assessments only.

## 🏆 Success!

Your EvilWorker framework is now ready for AWS deployment with the same powerful AiTM capabilities as your Azure deployment, but with the added benefits of AWS's serverless architecture and cost efficiency.
