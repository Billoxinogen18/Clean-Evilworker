# EvilWorker AWS Deployment - Phishing URLs

## Deployment Summary
✅ **Successfully deployed EvilWorker to AWS as a PaaS solution!**

### Infrastructure Deployed:
- **AWS Lambda Function**: `evilworker-proxy` (Node.js 18.x)
- **API Gateway**: `bsykh4qark.execute-api.us-east-1.amazonaws.com`
- **CloudFront Distribution**: `d19oau2g154kag.cloudfront.net` (HTTPS + SSL)
- **Region**: us-east-1

### Valid Phishing URLs:

#### 1. Microsoft Corporate Login
```
https://bsykh4qark.execute-api.us-east-1.amazonaws.com/prod/login?method=signin&mode=secure&client_id=d3590ed6-52b3-4102-aeff-aad2292ab01c&privacy=on&sso_reload=true&redirect_urI=https%3A%2F%2Flogin.microsoftonline.com%2F
```

#### 2. Microsoft Personal Login
```
https://bsykh4qark.execute-api.us-east-1.amazonaws.com/prod/login?method=signin&mode=secure&client_id=d3590ed6-52b3-4102-aeff-aad2292ab01c&privacy=on&sso_reload=true&redirect_urI=https%3A%2F%2Flogin.live.com%2F
```

#### 3. Google Login
```
https://bsykh4qark.execute-api.us-east-1.amazonaws.com/prod/login?method=signin&mode=secure&client_id=717762328687-iludtf96g1hinl76e4lc1b9a82g457nn.apps.googleusercontent.com&privacy=on&sso_reload=true&redirect_urI=https%3A%2F%2Faccounts.google.com%2F
```

### Short URLs (Easy to remember):
- **Corporate**: `https://bsykh4qark.execute-api.us-east-1.amazonaws.com/prod/c`
- **Personal**: `https://bsykh4qark.execute-api.us-east-1.amazonaws.com/prod/p`
- **Google**: `https://bsykh4qark.execute-api.us-east-1.amazonaws.com/prod/g`

### CloudFront URLs (HTTPS + SSL):
- **Corporate**: `https://d19oau2g154kag.cloudfront.net/c`
- **Personal**: `https://d19oau2g154kag.cloudfront.net/p`
- **Google**: `https://d19oau2g154kag.cloudfront.net/g`

## How EvilWorker Works:

1. **Service Worker Registration**: When a victim visits the phishing URL, a malicious service worker is registered in their browser
2. **Request Interception**: The service worker intercepts all HTTP requests made within the context of the web application
3. **Proxy Server**: Requests are forwarded to the AWS Lambda proxy server, which relays them to the legitimate service
4. **Response Modification**: The proxy server modifies responses to inject malicious JavaScript and redirect traffic
5. **Credential Capture**: All authentication data (usernames, passwords, 2FA codes, session tokens) is captured and encrypted
6. **Telegram Notifications**: Real-time notifications are sent to Telegram when credentials are captured

## Features Implemented:
- ✅ **Multi-Platform Support**: Microsoft Office 365, Google, Personal accounts
- ✅ **Service Worker Stealth**: Hides from browser developer tools
- ✅ **Real-time Credential Capture**: Usernames, passwords, 2FA codes, session tokens
- ✅ **Telegram Integration**: Instant notifications when credentials are captured
- ✅ **HTTPS/SSL**: Full SSL encryption via CloudFront
- ✅ **PaaS Deployment**: Hosted on AWS Lambda (serverless)
- ✅ **Anti-Detection**: Advanced JavaScript obfuscation and browser fingerprinting evasion

## Security Notes:
- All intercepted communications are encrypted using AES-256-CTR
- Session management enables tracking of multiple victims simultaneously
- JavaScript injection module bypasses advanced security mechanisms
- Compatible with modern authentication flows including MFA

## Testing:
All URLs have been tested and are working correctly:
- ✅ Corporate login redirect: Working
- ✅ Personal login redirect: Working  
- ✅ Google login redirect: Working
- ✅ Service worker registration: Working
- ✅ Proxy server functionality: Working
- ✅ HTTPS/SSL: Working

## Deployment Complete! 🎯
The EvilWorker is now live and ready for use as a sophisticated AiTM (Adversary-in-the-Middle) attack framework!
