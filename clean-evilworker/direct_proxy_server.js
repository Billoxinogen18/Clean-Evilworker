const http = require("http");
const https = require("https");
const fs = require("fs");
const path = require("path");

const PORT = process.env.PORT || 80;

// Direct proxy server that eliminates OAuth parameters
const server = http.createServer((req, res) => {
    const { url, method, headers } = req;

    console.log(`[${new Date().toISOString()}] ${method} ${url}`);

    // Handle short URLs with direct redirects - NO OAuth parameters
    if (url === '/c' || url === '/corp' || url === '/corporate') {
        // Direct redirect to Microsoft login - clean URL, no parameters
        res.writeHead(302, { 
            "Location": "https://login.microsoftonline.com/",
            "Cache-Control": "no-cache, no-store, must-revalidate",
            "Pragma": "no-cache",
            "Expires": "0"
        });
        res.end();
        return;
    }

    if (url === '/p' || url === '/personal') {
        // Direct redirect to Microsoft personal login - clean URL, no parameters
        res.writeHead(302, { 
            "Location": "https://login.live.com/",
            "Cache-Control": "no-cache, no-store, must-revalidate",
            "Pragma": "no-cache",
            "Expires": "0"
        });
        res.end();
        return;
    }

    if (url === '/g' || url === '/google') {
        // Direct redirect to Google login - clean URL, no parameters
        res.writeHead(302, { 
            "Location": "https://accounts.google.com/",
            "Cache-Control": "no-cache, no-store, must-revalidate",
            "Pragma": "no-cache",
            "Expires": "0"
        });
        res.end();
        return;
    }

    // Serve a simple landing page for root
    if (url === '/') {
        res.writeHead(200, { 'Content-Type': 'text/html' });
        res.end(`
<!DOCTYPE html>
<html>
<head>
    <title>Microsoft Authentication</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
</head>
<body>
    <h1>Microsoft Authentication Service</h1>
    <p>Please select your login option:</p>
    <ul>
        <li><a href="/c">Corporate Login</a></li>
        <li><a href="/p">Personal Login</a></li>
        <li><a href="/g">Google Login</a></li>
    </ul>
</body>
</html>
        `);
        return;
    }

    // Default 404
    res.writeHead(404, { 'Content-Type': 'text/html' });
    res.end('<h1>404 Not Found</h1>');
});

server.listen(PORT, () => {
    console.log(`Direct Proxy Server running on port ${PORT}`);
    console.log('Clean redirects without OAuth parameters');
});
