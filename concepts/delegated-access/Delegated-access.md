## Description

__Delegated access is a mechanism of permissions delegation in DataPeps__

Identities can act on behalf of each other with the use of the delegated access mechanism. Delegating access to an identity means authorizing access to the resources created by and shared with the identity.

Granting delegated access is a three-step process:

1. Identity A [requests](#requesting-delegated-access) the delegated access to Identity B.
2. Identity B [grants the access](#authorizing-delegated-access) to Identity A.
3. Identity A [establishes](#anchor-delegated-session-establishment) a new delegated session that allows to access the resources of Identity B.

## Requesting delegated access

To request delegated access an identity needs to authenticate and identity itself. For that the identity adds a signature to the delegated access request.

Here's how Alice requests delegated access to a Bob's identity:

```javascript
let signFunction = info => {
    let toSign = new Uint8Array(info.login.byteLength + info.publicKey.byteLength);
    toSign.set(info.login, 0);
    toSign.set(info.publicKey, info.login.byteLength);
    let signature = aliceSession.sign(toSign);
    return Promise.resolve({ requester: alice.login, signature });
  };
let aliceAccessRequest = await DataPeps.DelegatedAccess.request(bobLogin, signFunction)
```

The returned object is used for the [delegated session establishment](#anchor-delegated-session-establishment).

## Authorizing delegated access

After receiving a request for the delegated access, identities can grant it like this:

```javascript
let resolver = await new DataPeps.DelegatedAccessAPI(bobSession).resolveAccessRequest(aliceAccessRequest.id);
await resolver.resolve(bobLogin);
```

An identity can also grant an access to an identity from its access group:

```javascript
let resolver = await new DataPeps.DelegatedAccessAPI(bobSession).resolveAccessRequest(aliceAccessRequest.id);
await resolver.resolve(bobSecondIdentity.login)
```

<a name="anchor-delegated-session-establishment">After Bob has resolved the delegated access request, Alice can create a delegated session:

```javascript
let aliceDelegatedSession = await aliceAccessRequest.waitSession();
```

As Bob can delegate access to an identity from the access group, Alice should verify the login of the delegated session:

```javascript
let delegatedLogin = aliceDelegatedSession.login
```

## Examples

[Delegating access](Delegated-access-example) &mdash; [requesting](#requesting-delegated-access) and [resolving](#authorizing-delegated-access) delegated access to an [identity](Identity).
