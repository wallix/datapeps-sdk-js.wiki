In this example we create the identities sharing graph as described in [Identity concept description](Identity#anchor-identities-hierarchy).

The following sharing graph is created:

<p align="center">
[[/images/concepts/identity/users_group.png]]
</p>

<details>
  <summary>
    Show code
  </summary>

``` typescript
var DataPeps = require("datapeps-sdk");

global["TextEncoder"] = require('text-encoding').TextEncoder;                                                                                                                                                                                                                           
global["TextDecoder"] = require('text-encoding').TextDecoder;                                                                                                                                                                                              
global["XMLHttpRequest"] = require('xhr2');                                                                                                                                                                                                                                       
global["WebSocket"] = require('ws');                                                                      
global["btoa"] = require('btoa');
global["atob"] = require('atob');

process.env['NODE_TLS_REJECT_UNAUTHORIZED'] = '0';

DataPeps.configure("https://" + process.env.PEPSCRYPTO_HOST);

let aliceGroup = {
    login: "aliceGroup@peps.test",
    name: "Alice's Group",
    active: true,
    kind: "group",
    created: new Date(),
    payload: new TextEncoder().encode(JSON.stringify({
        description: "This is a group created by aliceliddell@peps.test"
    }))
};

let bobGroup = {
    login: "bobGroup@peps.test",
    name: "Bob's Group",
    active: true,
    kind: "group",
    created: new Date(),
    payload: new TextEncoder().encode(JSON.stringify({
        description: "This is a group created by bobmorane@peps.test"
    }))
};

async function groupCreation(session, group, sharingGroup) {
    await session.Identity.create(group, { sharingGroup: sharingGroup })
    .catch(e => {
        if (e instanceof DataPeps.Error
            && e.kind == DataPeps.ServerError.IdentityAlreadyExists) {
                console.log("Group " + group.login + " already exists");
                return;
        }
        throw e;
    })
}

async function encryptForGroup(
        session, group, kind, payload, data) {
    let groupResource =
        await session.Resource.create(kind, payload, [group]);
    let encryptedText = groupResource.encrypt(Buffer.from(data));
    return [groupResource.id, encryptedText];
}

async function main() {
    // Alice establishes a session
    let aliceSession =
        await DataPeps.login("aliceliddell@peps.test", "aliceP@ssw0rd");
    console.log("Alice creates a session");

    // Alice creates a group
    await groupCreation(aliceSession, aliceGroup,
        ["aliceliddell@peps.test", "bobmorane@peps.test"])
        .catch(_ => {
            console.log("An unknown error occurred");
        });
    console.log("Alice creates a group");

    // Bob establishes a session
    let bobSession = await DataPeps.login("bobmorane@peps.test", "bobP@ssw0rd");
    console.log("Bob creates a session");

    // Bob creates a group
    await groupCreation(bobSession, bobGroup,
        ["aliceGroup@peps.test", "charliebucket@peps.test"])
        .catch(_ => {
            console.log("An unknown error occurred");
        });
    console.log("Bob creates a group");

    // encrypting message for Alice's group
    let [aliceGroupResourceId, aliceGroupEncrypted] = await encryptForGroup(
        aliceSession,
        "aliceGroup@peps.test",
        "text",
        { description: "Text messages shared in Alice's group" },
        new TextEncoder("utf-8").encode("A message to Alice's group"));
    console.log("Alice encrypts a message for Alice's group");

    // checking that Alice has an acces to the resource
    let groupResourceForAlice;
    await aliceSession.Resource.get(
        aliceGroupResourceId, { assume: "aliceGroup@peps.test"})
    .catch(_ => {
        console.log("Could not get a resource created for Alice's group");
        return;
    })
    .then(r => groupResourceForAlice = r);
    let aliceDecryptedMessage =
        groupResourceForAlice.decrypt(aliceGroupEncrypted);
    console.log("Alice's decrypted message: "
        + new TextDecoder("utf-8").decode(aliceDecryptedMessage));

    // checking that Bob has an acces to the resource
    let groupResourceForBob;
    await bobSession.Resource.get(
        aliceGroupResourceId, { assume: "aliceGroup@peps.test"})
    .catch(_ => {
        console.log("Could not get a resource created for Alice's group");
        return;
    })
    .then(r => groupResourceForBob = r);
    let bobDecryptedMessage = groupResourceForBob.decrypt(aliceGroupEncrypted);
    console.log("Bob's decrypted message: "
        + new TextDecoder("utf-8").decode(bobDecryptedMessage));

    // checking that Charlie does not have an access to the resource
    let groupResourceForCharlie;
    let charlieSession =
        await DataPeps.login("charliebucket@peps.test", "charlieP@ssw0rd");
    await charlieSession.Resource.get(
        aliceGroupResourceId, { assume: "aliceGroup@peps.test"})
    .catch(_ => {
        console.log("Charlie cannot get a resource created for Alice's group");
    })
    .then(r => groupResourceForCharlie = r);

    // encrypting message for Bob's group
    let [bobGroupResourceId, bobGroupEncrypted] = await encryptForGroup(
        bobSession,
        "bobGroup@peps.test",
        "text",
        { description: "Text messages shared in Bob's group" },
        new TextEncoder("utf-8").encode("A message to Bob's group"));
    console.log("Bob encrypts a message for Bob's group");

    // checking that Alice has an acces to the resource
    await aliceSession.Resource.get(
        bobGroupResourceId, { assume: "bobGroup@peps.test"})
    .catch(_ => {
        console.log("Could not get a resource created for Bob's group");
        return;
    })
    .then(r => groupResourceForAlice = r);
    aliceDecryptedMessage =
        groupResourceForAlice.decrypt(bobGroupEncrypted);
    console.log("Alice's decrypted message: "
        + new TextDecoder("utf-8").decode(aliceDecryptedMessage));

    // checking that Bob has an acces to the resource
    await bobSession.Resource.get(
        bobGroupResourceId, { assume: "bobGroup@peps.test"})
    .catch(_ => {
        console.log("Could not get a resource created for Bob's group");
        return;
    })
    .then(r => groupResourceForBob = r);
    bobDecryptedMessage =
        groupResourceForBob.decrypt(bobGroupEncrypted);
    console.log("Bob's decrypted message: "
        + new TextDecoder("utf-8").decode(aliceDecryptedMessage));

    // checking that Charlie has an acces to the resource
    await charlieSession.Resource.get(
        bobGroupResourceId, { assume: "bobGroup@peps.test"})
    .catch(_ => {
        console.log("Could not get a resource created for Bob's group");
        return;
    })
    .then(r => groupResourceForCharlie = r);
    let charlieDecryptedMessage =
        groupResourceForCharlie.decrypt(bobGroupEncrypted);
    console.log("Charlie's decrypted message: "
        + new TextDecoder("utf-8").decode(charlieDecryptedMessage));
}

main();
```
</details>
<br>

## Running the example

Before running the example make sure you followed the steps described [here](Examples#running-examples).

To fetch the code run the following command in the examples directory:

```bash
git clone https://gist.github.com/8e9a0cce356d4d1bb2351a2ff223600c.git identities-sharing-graph
```

To run this example execute the following command in the examples directory:

```bash
node identities-sharing-graph/identities-sharing-graph.js
```
