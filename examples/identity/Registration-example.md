In this example we register three [identities](Identity), Alice, Bob, and Charlie. Those users will be used in other examples.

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

let aliceLogin = "aliceliddell@peps.test",
    bobLogin = "bobmorane@peps.test",
    charlieLogin = "charliebucket@peps.test";

let alice = {
  login : aliceLogin,
  name : "Alice",
  admin : true,
  active : true,
  kind : "user",
  created : new Date(),
  payload : new TextEncoder().encode(JSON.stringify(
      {firstname : "Alice", lastname : "Liddell", tel : "555-0101"}))
};

let bob = {
  login : bobLogin,
  name : "Bob",
  admin : true,
  active : true,
  kind : "user",
  created : new Date(),
  payload : new TextEncoder().encode(JSON.stringify(
      {firstname : "Bob", lastname : "Morane", tel : "555-0102"}))
};

let charlie = {
  login : charlieLogin,
  name : "Charlie",
  admin : true,
  active : true,
  kind : "user",
  created : new Date(),
  payload : new TextEncoder().encode(JSON.stringify(
      {firstname : "Charlie", lastname : "Bucket", tel : "555-0103"}))
};

let aliceSecret = "aliceP@ssw0rd",
    bobSecret = "bobP@ssw0rd",
    charlieSecret = "charlieP@ssw0rd";

async function main() {
  Promise.all([
    registerUser(alice, aliceSecret), registerUser(bob, bobSecret),
    registerUser(charlie, charlieSecret)
  ]);
}

async function registerUser(user, userSecret) {
      let errorOccurred = false;
      return await DataPeps.register(user, userSecret).catch(e => {
        errorOccurred = true;
        if (e instanceof DataPeps.Error &&
            e.kind == DataPeps.ServerError.IdentityAlreadyExists) {
          console.log("User " + user.login + " already exists");
          return;
          }
        if (e instanceof DataPeps.Error &&
            e.kind == DataPeps.ServerError.IdentityInvalidLogin) {
          console.log("Login is invalid: " + user.login);
          return;
        }
        console.log("An unknown error occurred");
        return;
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
git clone https://gist.github.com/946a5c21f551c60cc5f9b1f84e6d8120.git register-identity
```

To run this example execute the following command in the examples directory:

```bash
node register-identity/register-identity.js
```
