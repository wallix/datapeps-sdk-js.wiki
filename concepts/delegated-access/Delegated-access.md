## Description

__A delegated access is a workflow that allows an identity to act on behalf of another identity.__

When Identity A obtains delegated access to Identity B, Identity A can access all Identity B resources and can perform any action on behalf of B.

Granting delegated access is a three-step process:

1. Identity A [requests](#requesting-delegated-access) the delegated access to Identity B.
2. Identity B [grants the access](#authorizing-delegated-access) to Identity A.
3. Identity A [establishes](#anchor-delegated-session-establishment) a new delegated session that allows to access the resources of Identity B.

## Requesting delegated access

To request delegated access an identity needs to authenticate and identity itself. For that the identity adds a signature to the delegated access request.

Here's how Alice requests delegated access to a Bob's identity:

```typescript
let signFunction = (bobLogin, bobPublicKey) => {
  let toSign = new Uint8Array(bobLogin.byteLength + bobPublicKey.byteLength)
  toSign.set(bobLogin, 0)
  toSign.set(bobPublicKey, bobLogin.byteLength)
  let signature = aliceSession.sign(toSign)
  return Promise.resolve({requester: alice.login, signature})
}
let aliceAccessRequest = await sdk.requestDelegatedAccess(bobLogin, signFunction)
```

The returned object is used for the [delegated session establishment](#anchor-delegated-session-establishment).

## Authorizing delegated access

After receiving a request for the delegated access(see the corresponding [section](Exchanging-message-for-granting-delegated-access)), identities can grant it like this:

```typescript
let bobAccessResolver = await bobSession.resolveAccessRequest(aliceAccessRequest.id)
await bobAccessResolver.resolve(bob.login)
```

An identity can also grant an access to an identity from its access group:

```typescript
let bobAccessResolver = await bobSession.resolveAccessRequest(aliceAccessRequest.id)
await bobAccessResolver.resolve(bobSecondIdentity.login)
```

<a name="anchor-delegated-session-establishment">After Bob has resolved the delegated access request, Alice can create a delegated session:

```typescript
let aliceDelegatedSession = await aliceAccessRequest.waitSession()
```

As Bob can delegate access to an identity from the access group, Alice should verify the login of the delegated session:

```typescript
let delegatedLogin = aliceDelegatedSession.login
```

## Examples

[Delegating access](Delegating-access-example) &mdash; [requesting](#requesting-delegated-access) and [resolving](#authorizing-delegated-access) delegated access to an [identity](Identity).
