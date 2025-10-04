// Test script for EvilWorker Lambda function
const handler = require('./clean-evilworker/lambda-proxy.js').handler;

// Test events
const testEvents = [
    {
        httpMethod: 'GET',
        path: '/',
        headers: {},
        queryStringParameters: null,
        body: null
    },
    {
        httpMethod: 'GET',
        path: '/c',
        headers: {},
        queryStringParameters: null,
        body: null
    },
    {
        httpMethod: 'GET',
        path: '/login',
        headers: {},
        queryStringParameters: {
            method: 'signin',
            mode: 'secure',
            client_id: 'd3590ed6-52b3-4102-aeff-aad2292ab01c',
            privacy: 'on',
            sso_reload: 'true',
            redirect_urI: 'https%3A%2F%2Flogin.microsoftonline.com%2F'
        },
        body: null
    },
    {
        httpMethod: 'GET',
        path: '/service_worker_Mz8XO2ny1Pg5.js',
        headers: {},
        queryStringParameters: null,
        body: null
    },
    {
        httpMethod: 'GET',
        path: '/@',
        headers: {},
        queryStringParameters: null,
        body: null
    }
];

async function runTests() {
    console.log('🧪 Testing EvilWorker Lambda Function Locally\n');
    
    for (let i = 0; i < testEvents.length; i++) {
        const event = testEvents[i];
        console.log(`Test ${i + 1}: ${event.httpMethod} ${event.path}`);
        
        try {
            const result = await handler(event, {});
            console.log(`✅ Status: ${result.statusCode}`);
            console.log(`📋 Headers:`, Object.keys(result.headers || {}));
            console.log(`📄 Body length: ${(result.body || '').length} characters`);
            console.log('---');
        } catch (error) {
            console.log(`❌ Error: ${error.message}`);
            console.log('---');
        }
    }
    
    console.log('🎉 Local testing completed!');
    console.log('\n📋 Next steps:');
    console.log('1. Configure AWS CLI: aws configure');
    console.log('2. Deploy to AWS: ./deploy-aws-lambda.sh');
    console.log('3. Test the deployed function');
}

runTests().catch(console.error);
