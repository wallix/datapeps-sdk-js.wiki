## Examples list

### Concepts

#### [Session](Session)

* __[Session establishment](session-establishment-example)__ &mdash; an identity [logs in](Session#Session-establishment) and [out](Session#Logging-out).

#### [Identity](Identity)

* __[Identity's registration](Registration-example)__ &mdash; an identity [registration](Identity#Identity-registration).

* __[Identities sharing graph creation](Identities-sharing-graph-example)__ &mdash; an identities [sharing graph](Identity#identities-sharing-graph) creation

#### [Resource](Resource)

* __[Sending a message](Sending-a-message-example)__ &mdash; [creating](Resource#creating-a-resource), [getting](Resource#getting-a-resource) and [using](Resource#using-a-resource) a resource.

* __[Deleting a resource](Deleting-a-resource-example)__ &mdash; [deleting a resource](Resource#deleting-a-resource).

#### [Delegated access](Delegated-access)

* __[Delegating access](Deleting-access-example)__ &mdash; [requesting](Delegated-access#requesting-delegated-access) and [resolving](Delegated-access#authorizing-delegated-access) delegated access to an [identity](Identity).


### Advanced topics

#### [Configuring public keys validation](Configuring-public-keys-validation)

* __[Trust policy configuration](Trust-policy-configuration-example)__ &mdash; [configuring a custom trust policy](Configuring-public-keys-validation) that uses [two-channel authentication method](Configuring-public-keys-validation#anchor-validation-multi-channel) for received public keys validation.

## Running examples

Here you can find the instructions on how to run the examples on different platforms.

### Running examples on Linux

You need to take the following steps to run examples on your Linux machine:

0. Make sure you have [git](https://git-scm.com/), [Node.js](https://nodejs.org/en/download/) and [npm](https://www.npmjs.com/get-npm) installed;

1. Create a new directory for DataPeps examples, change to it and run the following command to fetch examples code:

```bash
wget https://gist.githubusercontent.com/SergeyShpak/0310f86effc65370f0301ea3a61de927/raw/ba8d60a51b724f80ca5ab355720e861df9b433fa/getting-examples.sh && chmod +x ./getting-examples.sh && ./getting-examples.sh
```

2. If not done yet export the DataPeps IP address environment variable:

```bash
export PEPSCRYPTO_HOST=<datapeps-ip>
```
<br/>

Each examples are run with:

```bash
node <example-name>
```

Exact commands to run the examples are given in the [examples' sections](#examples-list).

## Running examples in the correct order

All examples use the identities that should be registered with DataPeps. To achieve that run the [*Registration example*](Registration-example) before executing other examples:

```bash
node register-identity/register-identity.js
```

in the examples directory before running other examples.
