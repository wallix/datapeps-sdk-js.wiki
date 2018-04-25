## Description

__An identity is a stakeholder that shares data with other identities.__

<a name="anchor-identity-keys"/>An identity can be regarded as a set of cryptography keys (which we further call _"identity's keys"_), used for E2EE communications. Although multiple keypairs are associated with the identity, the SDK always works with the set of keys in a bulk, so we will refer to the identity's keypairs as to a single keypair.

Multiple identities can be associated with a user, which allows to control data sharing in a [fine-grained manner](#identities-sharing-graph).

## Sharing group

Each identity has a sharing group associated with it, which is a list of identities -- sharers -- that have some accesses to the identity.

<a name="anchor-sharer-access">A sharer:

* has access to the identity's [resources](Resource)
* can [log in](Session#session-establishment) as the identity
* can emit requests on behalf of the identity as described [here](assuming-identities).

## Access group

Each identity has an access group associated with it, which is a list of identities for which the identity is a sharer.

## Identities' sharing graph

A sharing graph is a digraph, in which nodes represent identities and edges represent [sharing](Identity#sharing-group)/[access](Identity#access-group) relations between them. <a name="anchor-accessible-identity">If there exists a path from an identity A to an identity B, then A has [access](#anchor-sharer-access) to B. Here's an example of such a graph:

<p align="center">
[[/images/concepts/identity/users_group.png]]
</p>

Such configuration of identities allows to share [resources](resource) between multiple identities in a simple way. In the example above Alice and Bob can establish E2EE communications with the _AliceFriends_ identity (Alice and Bob are _AliceFriends_ sharers). All the identities that can access _AliceFriends_ (i.e. Alice and Bob) and Charlie can establish communications with the _BobFriends_ identity (_AliceFriends_ and Charlie are _BobFriends_ sharers). In a social network, for example, _AliceFriends_ and _BobFriends_ could represent Alice's and Bob's friends respectively, that could share end-to-end encrypted messages, photos, videos, etc., with each other. In this example of the friends of Alice are also the friends of Bob.

[Further](#anchor-identities-sharing-graph-example) we'll see how to create such a sharing graph.

## Identity's sharing group management

A [sharer](#sharing-group) can manage an identity's [sharing group](#sharing-group) in several ways:

- <a name="anchor-sharing-group-extending">sharing group extending: a list of identities can be added to the sharing group;

```typescript
await aliceSession.Identity.extendSharingGroup(aliceGroup, [bob.login, charlie.login])
```

- sharing group replacing: the existing sharing group is replaced with the given list of identities.

```typescript
// Charlie is excluded from the sharing group
await bobSession.Identity.replaceSharingGroup(aliceGroup, [alice.login, bob.login])
```

Identities can also request information on the sharing and [access](#access-group) groups of another identity:

```typescript
let sharingGroup: IdentityShareLink[] = await aliceSession.Identity.getSharingGroup(aliceGroup)
let accessGroup: IdentityShareLink[] = await aliceSession.Identity.getAccessGroup(aliceGroup)
```

## Identity registration

To register a new identity, a user provides identity's data and secret (e.g. a password):

```typescript
let alice = {
   login: "alice@datapeps.com",
   name: "Alice Liddell",
   kind: "user",
   payload: new TextEncoder().encode(JSON.stringify({
       firstname: "Alice",
       lastname: "Liddell",
       tel: "5552368"
   }))
}
let aliceSecret = "aliceP@ssw0rd"

await sdk.register(alice, aliceSecret)
```

This method is reserved primarily for DataPeps administrators, thus the availability of this API endpoint depends on the configuration of the server.

<a name="anchor-registering-with-email-token">Another method requests using an email address. When registering, a user would link the email address with the DataPeps service, receive a registration token to this address, and use the token to complete the registration. Here is how it is done step-by-step:

Alice links an email address with the server and requests a registration token:

```typescript
let aliceEmail: String = "alice@example.com"
await sdk.getRegisteredEmail(aliceEmail)
```

The email is now linked with Alice's identity and she will use it as the login.

Alice has received an email with the token and registers herself with the DataPeps service:


```typescript
let token = "YSBmYW5jeSByZWdpc3RyYXRpb24gdG9rZW4="
let alice = {
 login: "alice@datapeps.com",
 ...
}
let aliceSecret: String = "aliceP@ssw0rd"

await sdk.register(token, alice, aliceSecret)
```

## Identity creation

Identity creation is different from [Identity registration](#identity-registration) in two ways:

1. Users can create identities only after [establishing a session](Session#session-establishment) with DataPeps;
2. A [sharing group](#sharing-group) can be specified for the newly created identity.

Here is an example of an identity creation:

```typescript
...
let aliceSession = await sdk.login(alice.login, aliceSecret)
let aliceGroup = {
    login: "aliceGroup@datapeps.com",
    name: "Alice Group",
    active: true,
    kind: "group",
    created: new Date(),
    payload: new TextEncoder().encode(JSON.stringify({
        description: "This is a group created by alice@datapeps.com."
    }))
}

await aliceSession.Identity.create(aliceGroup, {
  sharingGroup: [alice.login]
})
...
```

A client will be able to login as the created identity, if the identity's secret is specified during the creation:

```typescript
await aliceSession.Identity.create(aliceSecond,
  { sharingGroup: [alice.login],
    secret: "aliceSecondP@ssw0rd"
  })
```

## Identity's keys renewal

An identity's keys are renewed like this:

```typescript
let session: Peps.Session = await sdk.login(aliceSecond.login, aliceSecondSecret)
await session.renewKeys()
```

If an identity has been created without a secret, i.e. a user cannot log in as the identity, the keys can be renewed as described [here](assuming-identities#keys-renewal).

<a name="anchor-keys-versions">The identity's keypair has a version: when the keypair is created it has version one, after each renewal the version increments by one. DataPeps stores all versions of the identity's keypair to guarantee access to the data encrypted with an old keypair.

## Public keys fetching

After establishing a session, identity can [fetch](getting-identity-own-public-key) its own public key or [request](#fetching-latest-public-keys) public keys of other identities. It is possible [to fetch](#fetching-a-specific-version-of-public-keys) a particular [version](#anchor-keys-versions) of the public keys.

DataPeps allows users to [verify](#verification-of-the-public-keys-validity) the validity of the fetched public keys.

### Getting identity's own public key

In DataPeps an identity is identified by its public key. An identity can get its own public key like this:

```typescript
let alicePublicKey = await aliceSession.getSessionPublicKey()
```

### Fetching latest public keys

The [latest version](#anchor-keys-versions) of the identity's public key is retrieved like this:

```typescript
// for a single key
let bobKey: IdentityPublicKey = await aliceSession.getLatestPublicKey("bob")

// for a list of keys
let listOfKeys: IdentityPublicKey[] = await aliceSession.getLatestPublicKeys(["bob", "charlie"])
```

### Fetching a specific version of public keys

The identity's public key of a specific [version](#anchor-keys-versions) is retrieved like this:

```typescript
// for a single key
let bobKeyRequest = { login: "bob", version: 3 }
let bobOldKey = await aliceSession.getPublicKey(bobKeyRequest)

// for a list of keys
let charlieKeyRequest = { login: "charlie", version: 2 }
let listOfOldKeys = await aliceSession.getPublicKeys([bobKeyRequest, charlieKeyRequest])
```

### Verification of the public keys validity

To prevent a [Man-in-the-middle attack](https://en.wikipedia.org/wiki/Man-in-the-middle_attack) identities verify the validity of fetched public keys.

By default, the public keys are verified in accordance with the [TOFU security model](https://en.wikipedia.org/wiki/Trust_on_first_use). In short, when an identity receives a public key, he checks it the key is already present in the local keys cache. If it is the case, the user validates the received key with the use of the matching key in the cache. If not, the user trusts the received key and adds it to the cache.

DataPeps SDK allows to change this behavior, see [_Configuring public keys validation_](configuring-public-keys-validation) for details.

## Examples

[Identity's registration](Registration-example) &mdash; an identity [registration](#identity-registration).

<a name="anchor-identities-sharing-graph-example">[Identities sharing graph creation](Identities-sharing-graph-example) &mdash; an identities sharing graph creation as described [above](#identities-sharing-graph).
