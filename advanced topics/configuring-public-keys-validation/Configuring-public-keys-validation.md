When a user fetches public keys from the DataPeps service the keys are validated as described [here](Session#verification-of-the-public-keys-validity). The client can configure the security model for public keys validation.

In particular the client can change the public keys trust policy ([TOFU](https://en.wikipedia.org/wiki/Trust_on_first_use) by default) and the local keys cache organization (in-memory cache by default).

## How DataPeps validates public keys

In DataPeps each [identity](Identity) has a chain of public keys associated with it. When an identity is created it has only one key in the chain. When identity [renews its keys](Identity#identitys-keys-renewal), the new public key is added to the chain. In this way every key in the chain has a version, the versions start from one. All the keys except the first are signed by the previous key, so they form a chain of trust.

To validate a [fetched](Identity#public-keys-fetching) public key, the client traverses the chain of trust and verifies signatures validity. The trust policy that the client can [configure](#trust-policy-configuration) defines how the key with the version one is validated.

<a name="anchor-validation-multi-channel">Normally, the client validates a public key with the version one using a multi-channel authentication method; e.g. the client checks the authenticity of the received key in a public key ledger.

## Configuration by default

By default the DataPeps SDK uses TOFU security model of public keys validation. The user stores all the public keys received in the local in-memory key cache. If the requested key is already in the cache, the client uses it directly. If not, the client fetches the key from the server. If a previous version of the key is in the cache, the user validates the signatures in the chain of trust down to this version. If the key has not been seen before, the client adds it without any verifications (he trusts the key on the first use).

## Trust policy configuration

The client can define a custom trust policy that determines how to treat the key, if there are no previous versions of the key in the local keys cache. For example the client can use a side-channel to verify such a key. See the [example](Trust-policy-configuration-example) that demonstrates the process of the trust policy configuration.

## Memory key cache configuration

The client can define a memory key cache for public keys local storage and fetching.

## Examples

[Trust policy configuration](Trust-policy-configuration-example) &mdash; [configuring a custom trust policy](Configuring-public-keys-validation) that uses [two-channel authentication method](Configuring-public-keys-validation#anchor-validation-multi-channel) for received public keys validation.
