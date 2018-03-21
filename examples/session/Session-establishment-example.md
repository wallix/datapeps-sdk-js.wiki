In this example Alice [logs in](session#session-establishment), [gets her public key](identity#getting-identitys-own-public-key) and [logs out](session#logging-out).

<details>
  <summary>
    Show code
  </summary>

```typescript
var DataPeps = require("datapeps-sdk");

global["TextEncoder"] = require('text-encoding').TextEncoder;                                                                                                                                                                                                                           
global["TextDecoder"] = require('text-encoding').TextDecoder;                                                                                                                                                                                              
global["XMLHttpRequest"] = require('xhr2');                                                                                                                                                                                                                                       
global["WebSocket"] = require('ws');                                                                      
global["btoa"] = require('btoa');
global["atob"] = require('atob');

process.env['NODE_TLS_REJECT_UNAUTHORIZED'] = '0';

DataPeps.configure("https://" + process.env.PEPSCRYPTO_HOST);

function printPublicKey(publicKey) {
    let publicKeyStr = Buffer.from(publicKey).toString('hex');
    console.log("Alice's public key: " + publicKeyStr);
}

async function main() {
    // Alice establishes a session
    let aliceSession =
        await DataPeps.login("aliceliddell@peps.test", "aliceP@ssw0rd");
    // Alice gets her public key
    let alicePublicKey = await aliceSession.getSessionPublicKey();
    printPublicKey(alicePublicKey.box);
    // Alice closes the session
    await aliceSession.close();
    // Alice tries to renew keys, but the exception occures,
    // as Alice has closed the session
    await aliceSession.renewKeys().catch(_ => {
        console.log("Session is closed, so Alice cannot renew her keys");
    })
}


main();
```
</details>
<br>

## Running the example

Before running the example make sure you followed the steps described [here](Examples#running-examples).

To fetch the code run the following command in the examples directory:

```bash
git clone https://gist.github.com/8236b508c31016386a8489c9c0deaedc.git session-establishment
```

To run this example execute the following command in the examples directory:

```bash
node session-establishment/session-establishment.js
```
