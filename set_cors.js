const fs = require('fs');
const path = require('path');
const homedir = require('os').homedir();
const { execSync } = require('child_process');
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
  console.log('Refreshing Firebase CLI token...');
  try {
    execSync('firebase projects:list', { stdio: 'ignore' });
  } catch (err) {
    console.warn('Warning: Failed to run firebase projects:list:', err.message);
  }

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

  const projectId = 'my-line-55579';
  console.log(`Listing buckets for project: ${projectId}...`);

  const listOptions = {
    hostname: 'storage.googleapis.com',
    port: 443,
    path: `/storage/v1/b?project=${projectId}`,
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${accessToken}`
    }
  };

  try {
    const listRes = await makeRequest(listOptions);
    if (listRes.statusCode !== 200) {
      console.error(`Failed to list buckets: ${listRes.statusCode}`);
      console.error(listRes.body);
      process.exit(1);
    }

    const listData = JSON.parse(listRes.body);
    const buckets = listData.items || [];
    
    if (buckets.length === 0) {
      console.log('No buckets found in this project.');
      process.exit(0);
    }

    console.log(`Found ${buckets.length} bucket(s):`);
    for (const b of buckets) {
      console.log(`- ${b.id}`);
      
      console.log(`Applying CORS configuration to bucket: ${b.id}...`);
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
        path: `/storage/v1/b/${b.id}`,
        method: 'PATCH',
        headers: {
          'Authorization': `Bearer ${accessToken}`,
          'Content-Type': 'application/json',
          'Content-Length': data.length
        }
      };

      const patchRes = await makeRequest(patchOptions, data);
      if (patchRes.statusCode >= 200 && patchRes.statusCode < 300) {
        console.log(`Success! CORS configuration applied to ${b.id}`);
      } else {
        console.error(`Failed to apply CORS to ${b.id}: Status ${patchRes.statusCode}`);
        console.error(patchRes.body);
      }
    }
  } catch (error) {
    console.error('An error occurred:', error);
  }
}

main();
