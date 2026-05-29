const fs = require('fs');
const path = require('path');
const homedir = require('os').homedir();
const https = require('https');

function makeRequest(options, postData = null) {
  return new Promise((resolve, reject) => {
    const req = https.request(options, (res) => {
      let body = '';
      res.on('data', (chunk) => body += chunk);
      res.on('end', () => {
        resolve({
          statusCode: res.statusCode,
          headers: res.headers,
          body: body
        });
      });
    });

    req.on('error', (e) => reject(e));

    if (postData) {
      req.write(postData);
    }
    req.end();
  });
}

async function main() {
  const configPath = path.join(
    homedir,
    '.config',
    'configstore',
    'firebase-tools.json'
  );

  if (!fs.existsSync(configPath)) {
    console.error('Error: firebase-tools.json not found');
    process.exit(1);
  }

  const config = JSON.parse(fs.readFileSync(configPath, 'utf8'));
  const accessToken = config.tokens?.access_token;

  if (!accessToken) {
    console.error('Error: Access token not found');
    process.exit(1);
  }

  const bucket = 'my-line-55579.appspot.com';
  console.log(`Trying default bucket: ${bucket}...`);

  const corsConfig = {
    cors: [
      {
        origin: ['*'],
        method: ['GET', 'HEAD', 'PUT', 'POST', 'DELETE'],
        responseHeader: ['Content-Type', 'Authorization', 'x-goog-meta-author'],
        maxAgeSeconds: 3600
      }
    ]
  };

  const data = JSON.stringify(corsConfig);
  const patchOptions = {
    hostname: 'storage.googleapis.com',
    port: 443,
    path: `/storage/v1/b/${bucket}`,
    method: 'PATCH',
    headers: {
      'Authorization': `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
      'Content-Length': data.length
    }
  };

  try {
    const patchRes = await makeRequest(patchOptions, data);
    console.log(`Status code: ${patchRes.statusCode}`);
    console.log(patchRes.body);
  } catch (err) {
    console.error(err);
  }
}

main();
