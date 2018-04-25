## Description

__A session is a period of communication between an authenticated identity and the DataPeps service.__

A user [establishes a session](#session-establishment) by logging in to the DataPeps service. After establishing a session an identity can send authenticated requests to the service and use all of the SDK functions.

Sessions have validity period. A session is renewed automatically. The user should log out by [closing](#logging-out) the session after finishing working with DataPeps.

## Session establishment

An [identity](Identity) logs in to DataPeps with the use of the identity's login and secret:

```typescript
let aliceSession = await sdk.login("alice", "aliceP@ssw0rd")
```

An identity can then establish a new session for any identity from the [access group](Identity#access-group):

```typescript
let aliceSecondSession = await aliceSession.createSession("aliceSecond")
```

In this way an identity for which no secret was specified during its [creation](Identity#identity-creation) can log in.

## Logging out

An identity closes the session like this:

```typescript
await aliceSession.close()
```

## Examples

[Session establishment](session-establishment-example) &mdash; an identity [logs in](#session-establishment) and [out](#logging-out).
