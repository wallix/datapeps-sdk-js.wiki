In this example we show how to [soft- and hard-delete a resource](Resource#deleting-a-resource).

<details>
  <summary>
    Show code
  </summary>

```javascript
var DataPeps = require("datapeps-sdk");

global["TextEncoder"] = require('text-encoding').TextEncoder;                                                                                                                                                                                                           
global["TextDecoder"] = require('text-encoding').TextDecoder;                                                                                                                                                                                               
global["XMLHttpRequest"] = require('xhr2');                                                                                                                                                                                                                                                          
global["WebSocket"] = require('ws');                                                                              
global["btoa"] = require('btoa');
global["atob"] = require('atob');

process.env['NODE_TLS_REJECT_UNAUTHORIZED'] = '0';

DataPeps.configure("https://" + process.env.PEPSCRYPTO_HOST);

async function main() {
    let aliceLogin = "aliceliddell@peps.test";
    let bobLogin = "bobmorane@peps.test";
    let charlieLogin = "charliebucket@peps.test";

    // Alice logs in
    let aliceSession = await DataPeps.login(aliceLogin, "aliceP@ssw0rd");

    // Alice creates a resource for herself, Bob and Charlie
    let resource = await aliceSession.Resource.create(
        "text", null, [aliceLogin, bobLogin, charlieLogin]);

    // Alice gets the resource
    let aliceResource = await aliceSession.Resource.get(resource.id);
    console.log("Alice gets the resource");

    // Bob logs in
    let bobSession = await DataPeps.login(bobLogin, "bobP@ssw0rd");

    // Bob gets the resource
    let bobResource = await bobSession.Resource.get(resource.id);
    console.log("Bob gets the resource");

    // Charlie logs in
    let charlieSession = await DataPeps.login(charlieLogin, "charlieP@ssw0rd");

    // Charlie gets the resource
    let charlieResource = await charlieSession.Resource.get(resource.id);

    // Bob tries to hard-delete the resource
    let errorOccurred = false;
    await bobSession.Resource.delete(resource.id)
        .catch(_ => {
            console.log("Bob cannot delete a resource as he is not the resource owner");
            errorOccurred = true;
        });
    if (!errorOccurred) {
        throw "ERROR: Bob could hard-delete the resource";
    }

    // Bob soft-deletes a resource
    await bobSession.Resource.delete(resource.id, {soft: true});
    console.log("Bob soft-deletes the resource");

    // Bob cannot get the resource anymore
    errorOccurred = false;
    bobResource = await bobSession.Resource.get(resource.id)
        .catch(_ => {
            console.log("Bob cannot get the resource");
            errorOccurred = true;
        });
    if (!errorOccurred) {
        throw "ERROR: Bob could get a soft-deleted resource";
    }

    // Charlie can still get the resource
    charlieResource = await charlieSession.Resource.get(resource.id);

    // Alice, as the resource owner, hard-deletes the resource
    await aliceSession.Resource.delete(resource.id);

    // Charlie cannot get the resource anymore
    errorOccurred = false;
    charlieResource = await charlieSession.Resource.get(resource.id)
        .catch(_ => {
            console.log("Charlie cannot get the resource");
            errorOccurred = true;
        });
    if (!errorOccurred) {
        throw "ERROR: Charlie could get a hard-deleted resource";
    }

    // Alice cannot get the resource anymore
    errorOccurred = false;
    aliceResource = await aliceSession.Resource.get(resource.id)
        .catch(_ => {
            console.log("Alice cannot get the resource");
            errorOccurred = true;
        });
    if (!errorOccurred) {
        throw "ERROR: Alice could get a hard-deleted resource";
    }

    // Identities logs out
    aliceSession.close();
    bobSession.close();
    charlieSession.close();
}

main();
```
</details>
<br>

## Running the example

Before running the example make sure you followed the steps described [here](Examples#running-examples).

To fetch the code run the following command in the examples directory:

```bash
git clone https://gist.github.com/e1e4cd0f040762c38698c480e3bb6e8f.git deleting-a-resource
```

To run this example execute the following command in the examples directory:

```bash
node deleting-a-resource/deleting-a-resource.js
```
